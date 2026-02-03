import Foundation

@Observable
final class EncounterManager {
    var encounter: Encounter = Encounter()
    var selectedCombatantID: UUID?

    var selectedCombatant: Combatant? {
        guard let id = selectedCombatantID else { return nil }
        return encounter.combatants.first { $0.id == id }
    }

    var sortedCombatants: [Combatant] {
        encounter.sortedByInitiative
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
        guard let idx = encounter.combatants.firstIndex(where: { $0.id == combatant.id }) else { return }
        encounter.combatants[idx] = combatant
        encounter.modifiedAt = Date()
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

    // MARK: - Initiative

    func rollInitiativeForAll() {
        for i in encounter.combatants.indices {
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
        guard !sorted.isEmpty else { return }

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

    // MARK: - Combat Actions

    func rollAttack(combatantID: UUID, attack: Attack, targetAC: Int, mode: RollMode = .normal) {
        guard let combatant = encounter.combatants.first(where: { $0.id == combatantID }) else { return }

        let d20 = DiceRoller.rollD20(modifier: attack.attackBonus, mode: mode)

        let event: CombatLogEvent
        let total = d20.total
        var desc = "\(attack.name): d20\(d20.values) + \(attack.attackBonus) = \(total)"
        if mode == .advantage { desc = "[ADV] " + desc }
        if mode == .disadvantage { desc = "[DIS] " + desc }

        if d20.isNat20 {
            let dmg1 = DiceRoller.roll(attack.damage)
            let dmg2 = DiceRoller.roll(attack.damage)
            let critDmg = dmg1.total + dmg2.total
            event = .criticalHit(damageTotal: critDmg)
            desc += " — CRITICAL HIT! \(critDmg) damage"
        } else if d20.isNat1 {
            event = .criticalMiss
            desc += " — FUMBLE!"
        } else if total >= targetAC {
            let dmg = DiceRoller.roll(attack.damage)
            event = .attackHit(damageTotal: dmg.total)
            desc += " — Hit vs AC \(targetAC), \(dmg.total) damage"
        } else {
            event = .attackMiss
            desc += " — Miss vs AC \(targetAC)"
        }

        log(desc, event: event, combatantName: combatant.name, diceValues: d20.values, modifier: attack.attackBonus, total: total, mode: mode)
        encounter.modifiedAt = Date()
    }

    func applyDamage(to combatantID: UUID, amount: Int) {
        guard let idx = encounter.combatants.firstIndex(where: { $0.id == combatantID }) else { return }
        let name = encounter.combatants[idx].name
        encounter.combatants[idx].currentHP = max(0, encounter.combatants[idx].currentHP - amount)
        let remaining = encounter.combatants[idx].currentHP

        log("\(name) takes \(amount) damage (\(remaining) HP remaining)",
            event: .damageTaken(amount: amount, remainingHP: remaining),
            combatantName: name)

        if remaining == 0 {
            log("\(name) has fallen!", event: .death, combatantName: name)
        }
        encounter.modifiedAt = Date()
    }

    func applyHealing(to combatantID: UUID, amount: Int) {
        guard let idx = encounter.combatants.firstIndex(where: { $0.id == combatantID }) else { return }
        let name = encounter.combatants[idx].name
        encounter.combatants[idx].currentHP = min(encounter.combatants[idx].maxHP, encounter.combatants[idx].currentHP + amount)
        let current = encounter.combatants[idx].currentHP

        log("\(name) healed for \(amount) (\(current) HP)",
            event: .healed(amount: amount, currentHP: current),
            combatantName: name)
        encounter.modifiedAt = Date()
    }

    func toggleCondition(_ condition: Condition, on combatantID: UUID) {
        guard let idx = encounter.combatants.firstIndex(where: { $0.id == combatantID }) else { return }
        let name = encounter.combatants[idx].name
        if encounter.combatants[idx].conditions.contains(condition) {
            encounter.combatants[idx].conditions.remove(condition)
            log("\(name): \(condition.label) removed",
                event: .conditionRemoved(condition),
                combatantName: name)
        } else {
            encounter.combatants[idx].conditions.insert(condition)
            log("\(name): \(condition.label) applied",
                event: .conditionAdded(condition),
                combatantName: name)
        }
        encounter.modifiedAt = Date()
    }

    // MARK: - Save/Load

    @MainActor func saveEncounter() {
        try? FileService.saveEncounter(encounter)
    }

    @MainActor func loadEncounter() {
        if let loaded = try? FileService.loadEncounter() {
            encounter = loaded
            selectedCombatantID = encounter.activeCombatantID ?? encounter.combatants.first?.id
        }
    }

    func newEncounter() {
        encounter = Encounter()
        selectedCombatantID = nil
    }
}
