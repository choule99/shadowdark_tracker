import Combine
import Foundation
import ShadowdarkKit

struct DicePoolRequest: Equatable {
    let id: UUID
    var label: String
    var pool: [DiceExpression]
    var modifier: Int
}

@Observable final class EncounterManager {
    var encounter: Encounter = .init()
    var selectedCombatantID: UUID?
    var pendingDicePoolRequest: DicePoolRequest?
    private(set) var needsAutoSave = false
    let stateDidChange = PassthroughSubject<Void, Never>()

    var selectedCombatant: Combatant? {
        guard let id = selectedCombatantID else {
            return nil
        }
        return encounter.combatants.first { $0.id == id }
    }

    var sortedCombatants: [Combatant] {
        encounter.sortedByInitiative
    }

    var totalPCLevels: Int {
        encounter.combatants
            .filter { $0.kind == .pc }
            .compactMap(\.level)
            .reduce(0, +)
    }

    var totalEnemyLevels: Int {
        encounter.combatants
            .filter { $0.allegiance == .enemy }
            .compactMap(\.level)
            .reduce(0, +)
    }

    var encounterDifficulty: EncounterDifficulty {
        EncounterDifficulty.calculate(pcLevels: totalPCLevels, enemyLevels: totalEnemyLevels)
    }

    // MARK: - Combat Log

    private func log(_ description: String, event: CombatLogEvent, combatantName: String = "", diceValues: [Int] = [], modifier: Int = 0, total: Int = 0, mode: RollMode = .normal) {
        let entry = CombatLogEntry(
            combatantName: combatantName,
            round: encounter.currentRound,
            description: description,
            event: event,
            diceValues: diceValues,
            modifier: modifier,
            total: total,
            mode: mode
        )
        encounter.rollLog.insert(entry, at: 0)
        markDirty()
    }

    private func markDirty() {
        needsAutoSave = true
        stateDidChange.send()
    }

    // MARK: - Naming

    /// Returns the highest existing number for a base name in the encounter.
    /// "Skeleton" counts as 1, "Skeleton 3" counts as 3. Returns 0 if none found.
    func nextNumber(for baseName: String) -> Int {
        var maxNum = 0
        for combatant in encounter.combatants {
            if combatant.name == baseName {
                maxNum = max(maxNum, 1)
            } else if combatant.name.hasPrefix(baseName + " "),
                      let num = Int(combatant.name.dropFirst(baseName.count + 1)) {
                maxNum = max(maxNum, num)
            }
        }
        return maxNum
    }

    /// Generates names for `count` new combatants, continuing numbering from existing ones.
    func namesForAdding(baseName: String, count: Int) -> [String] {
        let existing = nextNumber(for: baseName)
        if count == 1, existing == 0 {
            return [baseName]
        }
        let start = existing + 1
        return (start ..< (start + count)).map { "\(baseName) \($0)" }
    }

    // MARK: - Combatant Management

    func addCombatant(_ combatant: Combatant) {
        encounter.combatants.append(combatant)
        log("\(combatant.name) enters the encounter", event: .combatantAdded, combatantName: combatant.name)
        encounter.modifiedAt = Date()
        if selectedCombatantID == nil {
            selectedCombatantID = combatant.id
        }
    }

    func removeCombatant(id: UUID) {
        if let combatant = encounter.combatants.first(where: { $0.id == id }) {
            log("\(combatant.name) removed from encounter", event: .combatantRemoved, combatantName: combatant.name)
        }
        encounter.combatants.removeAll { $0.id == id }
        if selectedCombatantID == id {
            selectedCombatantID = encounter.combatants.first?.id
        }
        encounter.modifiedAt = Date()
    }

    func updateCombatant(_ combatant: Combatant) {
        guard let idx = encounter.combatants.firstIndex(where: { $0.id == combatant.id }) else {
            return
        }
        encounter.combatants[idx] = combatant
        encounter.modifiedAt = Date()
        markDirty()
    }

    // MARK: - Party & Template

    func loadParty(_ party: Party) {
        for member in party.members {
            let fresh = Combatant(
                name: member.name, kind: .pc, allegiance: .ally,
                ac: member.ac, maxHP: member.maxHP, dexModifier: member.dexModifier,
                characterClass: member.characterClass, level: member.level
            )
            addCombatant(fresh)
        }
    }

    func addFromTemplate(_ template: CombatantTemplate) {
        addCombatant(template.instantiate())
    }

    // MARK: - Ability Checks

    func rollAbilityCheck(combatantID: UUID, abilityName: String, modifier: Int, mode: RollMode = .normal) {
        guard let combatant = encounter.combatants.first(where: { $0.id == combatantID }) else {
            return
        }

        let result = DiceRoller.rollD20(modifier: modifier, mode: mode)
        var desc = "\(abilityName) check: d20\(result.values) + (\(modifier)) = \(result.total)"
        if mode == .advantage {
            desc = "[ADV] " + desc
        }
        if mode == .disadvantage {
            desc = "[DIS] " + desc
        }

        log(
            desc,
            event: .abilityCheck(ability: abilityName, total: result.total),
            combatantName: combatant.name,
            diceValues: result.values,
            modifier: modifier,
            total: result.total,
            mode: mode
        )
    }

    // MARK: - Initiative

    func rollInitiativeForNPCs() {
        for i in encounter.combatants.indices where encounter.combatants[i].kind != .pc {
            let result = DiceRoller.rollInitiative(dexModifier: encounter.combatants[i].dexModifier)
            encounter.combatants[i].initiative = result.total

            log(
                "Initiative: d20[\(result.values[0])] + \(encounter.combatants[i].dexModifier) = \(result.total)",
                event: .initiative(total: result.total),
                combatantName: encounter.combatants[i].name,
                diceValues: result.values,
                modifier: encounter.combatants[i].dexModifier,
                total: result.total
            )
        }
        encounter.modifiedAt = Date()
    }

    func setInitiative(for combatantID: UUID, value: Int) {
        guard let idx = encounter.combatants.firstIndex(where: { $0.id == combatantID }) else {
            return
        }
        encounter.combatants[idx].initiative = value
        encounter.modifiedAt = Date()
        markDirty()
    }

    func startCombat() {
        encounter.currentRound = 1
        let sorted = encounter.sortedByInitiative
        encounter.activeCombatantID = sorted.first?.id
        selectedCombatantID = sorted.first?.id
        log("Round 1 begins", event: .roundStart(round: 1))
        if let first = sorted.first {
            log("\(first.name)'s turn", event: .turnStart, combatantName: first.name)
        }
        encounter.modifiedAt = Date()
    }

    // MARK: - Turn Management

    func nextTurn() {
        let sorted = sortedCombatants
        guard !sorted.isEmpty else {
            return
        }

        if let activeID = encounter.activeCombatantID,
           let idx = sorted.firstIndex(where: { $0.id == activeID }) {
            let nextIdx = sorted.index(after: idx)
            if nextIdx < sorted.endIndex {
                encounter.activeCombatantID = sorted[nextIdx].id
                log("\(sorted[nextIdx].name)'s turn", event: .turnStart, combatantName: sorted[nextIdx].name)
            } else {
                nextRound()
                return
            }
        } else {
            encounter.activeCombatantID = sorted.first?.id
            if let first = sorted.first {
                log("\(first.name)'s turn", event: .turnStart, combatantName: first.name)
            }
        }
        selectedCombatantID = encounter.activeCombatantID
    }

    func nextRound() {
        encounter.currentRound += 1
        let sorted = sortedCombatants
        encounter.activeCombatantID = sorted.first?.id
        selectedCombatantID = encounter.activeCombatantID
        log("Round \(encounter.currentRound) begins", event: .roundStart(round: encounter.currentRound))
        if let first = sorted.first {
            log("\(first.name)'s turn", event: .turnStart, combatantName: first.name)
        }
        encounter.modifiedAt = Date()
    }

    // MARK: - Dice Pool

    func sendToDicePool(label: String, dice: DiceExpression) {
        let pool = [DiceExpression(count: dice.count, sides: dice.sides, modifier: 0)]
        pendingDicePoolRequest = DicePoolRequest(id: UUID(), label: label, pool: pool, modifier: dice.modifier)
    }

    // MARK: - Combat Actions

    func rollAttack(combatantID: UUID, attack: Attack, mode: RollMode = .normal) {
        guard let combatant = encounter.combatants.first(where: { $0.id == combatantID }) else {
            return
        }

        let d20 = DiceRoller.rollD20(modifier: attack.attackBonus, mode: mode)

        let event: CombatLogEvent
        let total = d20.total
        var desc = "\(attack.name): d20\(d20.values) + \(attack.attackBonus) = \(total)"
        if mode == .advantage {
            desc = "[ADV] " + desc
        }
        if mode == .disadvantage {
            desc = "[DIS] " + desc
        }

        if d20.isNat20 {
            let dmg1 = DiceRoller.roll(attack.damage)
            let dmg2 = DiceRoller.roll(attack.damage)
            let critDmg = dmg1.total + dmg2.total
            event = .criticalHit(damageTotal: critDmg)
            desc += " — CRITICAL HIT!"
            let dmgDesc1 = Self.formatDamage(attack.damage, values: dmg1.values, total: dmg1.total)
            let dmgDesc2 = Self.formatDamage(attack.damage, values: dmg2.values, total: dmg2.total)
            desc += "\n\(attack.damage.description) x2: (\(dmgDesc1)) + (\(dmgDesc2)) = \(critDmg) damage"
        } else if d20.isNat1 {
            event = .criticalMiss
            desc += " — FUMBLE!"
        } else {
            let dmg = DiceRoller.roll(attack.damage)
            event = .attackHit(damageTotal: dmg.total)
            desc += "\n\(attack.damage.description): \(Self.formatDamage(attack.damage, values: dmg.values, total: dmg.total)) = \(dmg.total) damage"
        }

        log(desc, event: event, combatantName: combatant.name, diceValues: d20.values, modifier: attack.attackBonus, total: total, mode: mode)
        encounter.modifiedAt = Date()
    }

    private static func formatDamage(_ expr: DiceExpression, values: [Int], total: Int) -> String {
        var s = "\(values)"
        if expr.modifier > 0 {
            s += " + \(expr.modifier)"
        }
        if expr.modifier < 0 {
            s += " - \(-expr.modifier)"
        }
        return s
    }

    func applyDamage(to combatantID: UUID, amount: Int) {
        guard amount > 0 else {
            return
        }
        guard let idx = encounter.combatants.firstIndex(where: { $0.id == combatantID }) else {
            return
        }
        let name = encounter.combatants[idx].name
        encounter.combatants[idx].currentHP = max(0, encounter.combatants[idx].currentHP - amount)
        let remaining = encounter.combatants[idx].currentHP

        log(
            "\(name) takes \(amount) damage (\(remaining) HP remaining)",
            event: .damageTaken(amount: amount, remainingHP: remaining),
            combatantName: name
        )

        if remaining == 0 {
            log("\(name) has fallen!", event: .death, combatantName: name)
        }
        encounter.modifiedAt = Date()
    }

    func applyHealing(to combatantID: UUID, amount: Int) {
        guard amount > 0 else {
            return
        }
        guard let idx = encounter.combatants.firstIndex(where: { $0.id == combatantID }) else {
            return
        }
        let name = encounter.combatants[idx].name
        encounter.combatants[idx].currentHP = min(encounter.combatants[idx].maxHP, encounter.combatants[idx].currentHP + amount)
        let current = encounter.combatants[idx].currentHP

        log(
            "\(name) healed for \(amount) (\(current) HP)",
            event: .healed(amount: amount, currentHP: current),
            combatantName: name
        )
        encounter.modifiedAt = Date()
    }

    func toggleCondition(_ condition: Condition, on combatantID: UUID) {
        guard let idx = encounter.combatants.firstIndex(where: { $0.id == combatantID }) else {
            return
        }
        let name = encounter.combatants[idx].name
        if encounter.combatants[idx].conditions.contains(condition) {
            encounter.combatants[idx].conditions.remove(condition)
            log(
                "\(name): \(condition.label) removed",
                event: .conditionRemoved(condition),
                combatantName: name
            )
        } else {
            encounter.combatants[idx].conditions.insert(condition)
            log(
                "\(name): \(condition.label) applied",
                event: .conditionAdded(condition),
                combatantName: name
            )
        }
        encounter.modifiedAt = Date()
    }

    // MARK: - Luck Token

    func awardLuckToken(to combatantID: UUID) {
        guard let idx = encounter.combatants.firstIndex(where: { $0.id == combatantID }) else {
            return
        }
        let name = encounter.combatants[idx].name
        encounter.combatants[idx].hasLuckToken = true
        log("\(name) awarded a Luck Token", event: .luckTokenAwarded, combatantName: name)
        encounter.modifiedAt = Date()
    }

    func useLuckToken(on combatantID: UUID) {
        guard let idx = encounter.combatants.firstIndex(where: { $0.id == combatantID }) else {
            return
        }
        guard encounter.combatants[idx].hasLuckToken else {
            return
        }
        let name = encounter.combatants[idx].name
        encounter.combatants[idx].hasLuckToken = false
        log("\(name) used their Luck Token for a re-roll", event: .luckTokenUsed, combatantName: name)
        encounter.modifiedAt = Date()
    }

    // MARK: - Light Mishap

    func rollLightMishap() {
        let result = LightMishap.roll()
        let mishap = result.mishap
        let desc = "Light Mishap (d6: \(result.value)) — \(mishap.title): \(mishap.description)"
        log(desc, event: .lightMishap(mishap), diceValues: [result.value], total: result.value)
    }

    // MARK: - Wizard Mishap

    func rollWizardMishap(tier: WizardMishapTier) {
        let result = WizardMishap.roll(tier: tier)
        var desc: String
        if result.isDevastation {
            let diceStr = result.diceValues.map(String.init).joined(separator: ", ")
            desc = "Wizard Mishap \(tier.label) (d12: \(diceStr)) — Devastation!"
            for mishap in result.mishaps {
                desc += "\n  \(mishap.title(for: tier)): \(mishap.description(for: tier))"
            }
        } else {
            let mishap = result.mishaps[0]
            desc = "Wizard Mishap \(tier.label) (d12: \(result.diceValues[0])) — \(mishap.title(for: tier)): \(mishap.description(for: tier))"
        }
        log(
            desc,
            event: .wizardMishap(tier: tier, mishaps: result.mishaps, isDevastation: result.isDevastation),
            diceValues: result.diceValues,
            total: result.diceValues[0]
        )
    }

    // MARK: - Spell Effects

    func rollSpellEffect(_ effect: SpellEffect, spellName: String, combatantName: String, isCritical: Bool) {
        let effectiveDice = isCritical
            ? DiceExpression(count: effect.dice.count * 2, sides: effect.dice.sides, modifier: effect.dice.modifier)
            : effect.dice

        let result = DiceRoller.roll(effectiveDice)

        var desc = "\(spellName) - \(effect.name)"
        if isCritical {
            desc = "[CRIT] " + desc
        }
        desc += ": \(effectiveDice.description) = \(result.values) → \(result.total)"
        desc += " (\(effect.trigger.label))"

        log(
            desc,
            event: .spellEffect(name: effect.name, total: result.total, isCritical: isCritical),
            combatantName: combatantName,
            diceValues: result.values,
            total: result.total
        )
    }

    // MARK: - Special Abilities

    func useSpecialAbility(_ abilityID: UUID, on combatantID: UUID) {
        guard let cIdx = encounter.combatants.firstIndex(where: { $0.id == combatantID }),
              let aIdx = encounter.combatants[cIdx].specialAbilities.firstIndex(where: { $0.id == abilityID }) else {
            return
        }

        var ability = encounter.combatants[cIdx].specialAbilities[aIdx]
        guard ability.canUse else {
            return
        }

        let name = encounter.combatants[cIdx].name

        // Decrement uses if limited
        if ability.usesRemaining != nil {
            ability.usesRemaining! -= 1
        }

        // If recharge ability, mark as unavailable after use
        if ability.hasRecharge {
            ability.isAvailable = false
        }

        encounter.combatants[cIdx].specialAbilities[aIdx] = ability

        var desc = "\(ability.name)"
        if let check = ability.abilityCheck {
            desc += " (\(check.label))"
        }
        log(desc, event: .abilityUsed(name: ability.name), combatantName: name)
        encounter.modifiedAt = Date()
    }

    func rollSpecialAbilityDice(_ abilityID: UUID, on combatantID: UUID, isCritical: Bool) {
        guard let cIdx = encounter.combatants.firstIndex(where: { $0.id == combatantID }),
              let ability = encounter.combatants[cIdx].specialAbilities.first(where: { $0.id == abilityID }),
              let dice = ability.dice else {
            return
        }

        let name = encounter.combatants[cIdx].name
        let effectiveDice = isCritical
            ? DiceExpression(count: dice.count * 2, sides: dice.sides, modifier: dice.modifier)
            : dice

        let result = DiceRoller.roll(effectiveDice)

        var desc = "\(ability.name)"
        if isCritical {
            desc = "[CRIT] " + desc
        }
        desc += ": \(effectiveDice.description) = \(result.values) → \(result.total)"

        log(
            desc,
            event: .abilityRoll(name: ability.name, total: result.total, isCritical: isCritical),
            combatantName: name,
            diceValues: result.values,
            total: result.total
        )
    }

    func rollRecharge(_ abilityID: UUID, on combatantID: UUID) {
        guard let cIdx = encounter.combatants.firstIndex(where: { $0.id == combatantID }),
              let aIdx = encounter.combatants[cIdx].specialAbilities.firstIndex(where: { $0.id == abilityID }) else {
            return
        }

        var ability = encounter.combatants[cIdx].specialAbilities[aIdx]
        guard let rechargeMin = ability.rechargeOn, !ability.isAvailable else {
            return
        }

        let name = encounter.combatants[cIdx].name
        let roll = Int.random(in: 1 ... 6)
        let success = roll >= rechargeMin

        if success {
            ability.isAvailable = true
            encounter.combatants[cIdx].specialAbilities[aIdx] = ability
        }

        let rangeLabel = rechargeMin == 6 ? "6" : "\(rechargeMin)-6"
        let desc = "\(ability.name) recharge \(rangeLabel) (d6: \(roll)) — \(success ? "Recharged!" : "Not yet")"
        log(
            desc,
            event: .abilityRecharge(name: ability.name, success: success),
            combatantName: name,
            diceValues: [roll],
            total: roll
        )
        encounter.modifiedAt = Date()
    }

    func resetDailyAbilities(for combatantID: UUID) {
        guard let cIdx = encounter.combatants.firstIndex(where: { $0.id == combatantID }) else {
            return
        }

        for aIdx in encounter.combatants[cIdx].specialAbilities.indices {
            if let max = encounter.combatants[cIdx].specialAbilities[aIdx].maxUsesPerDay {
                encounter.combatants[cIdx].specialAbilities[aIdx].usesRemaining = max
            }
            encounter.combatants[cIdx].specialAbilities[aIdx].isAvailable = true
        }
        encounter.modifiedAt = Date()
    }

    // MARK: - Auto-Save

    private static let maxAutoSaveLogEntries = 100

    func autoSave() {
        guard needsAutoSave else {
            return
        }
        var copy = encounter
        if copy.rollLog.count > Self.maxAutoSaveLogEntries {
            copy.rollLog = Array(copy.rollLog.prefix(Self.maxAutoSaveLogEntries))
        }
        FileService.autoSaveEncounter(copy)
        needsAutoSave = false
    }

    func loadAutoSavedEncounter() {
        guard let loaded = FileService.loadAutoSave() else {
            return
        }
        encounter = loaded
        selectedCombatantID = encounter.activeCombatantID ?? encounter.combatants.first?.id
    }

    // MARK: - Save/Load

    @MainActor func saveEncounter() {
        try? FileService.saveEncounter(encounter)
    }

    @MainActor func loadEncounter() {
        let currentPCs = encounter.combatants.filter { $0.kind == .pc }

        if let loaded = try? FileService.loadEncounter() {
            encounter = loaded
            numberDuplicateNames()
            preservePCs(currentPCs)
            selectedCombatantID = encounter.activeCombatantID ?? encounter.combatants.first?.id
        }
    }

    private func preservePCs(_ pcs: [Combatant]) {
        guard !pcs.isEmpty else {
            return
        }
        // Remove any PCs that came from the loaded file
        encounter.combatants.removeAll { $0.kind == .pc }
        // Add the preserved PCs (with their current state)
        encounter.combatants.append(contentsOf: pcs)
    }

    private func numberDuplicateNames() {
        var nameCounts: [String: Int] = [:]
        for combatant in encounter.combatants {
            nameCounts[combatant.name, default: 0] += 1
        }
        let duplicates = Set(nameCounts.filter { $0.value > 1 }.map(\.key))
        guard !duplicates.isEmpty else {
            return
        }

        var counters: [String: Int] = [:]
        for i in encounter.combatants.indices {
            let name = encounter.combatants[i].name
            if duplicates.contains(name) {
                let num = counters[name, default: 0] + 1
                counters[name] = num
                encounter.combatants[i].name = "\(name) \(num)"
            }
        }
    }

    @discardableResult @MainActor func importEncounters() -> Int {
        (try? FileService.importEncounters()) ?? 0
    }

    func newEncounter() {
        encounter = Encounter()
        selectedCombatantID = nil
        needsAutoSave = false
        FileService.removeAutoSave()
    }
}
