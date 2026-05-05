import Foundation
import ShadowdarkKit

enum CombatLogEvent: Codable, Equatable, Sendable {
    // Dice rolls
    case attackHit(damageTotal: Int)
    case attackMiss
    case criticalHit(damageTotal: Int)
    case criticalMiss
    case initiative(total: Int)
    case spellDC(met: Bool)

    // Combat actions
    case damageTaken(amount: Int, remainingHP: Int)
    case healed(amount: Int, currentHP: Int)
    case death
    case conditionAdded(Condition)
    case conditionRemoved(Condition)

    // Turn structure
    case turnStart
    case roundStart(round: Int)

    /// Custom
    case customRoll(total: Int)

    // Encounter management
    case combatantAdded
    case combatantRemoved

    // Luck tokens
    case luckTokenAwarded
    case luckTokenUsed

    // Mishaps
    case lightMishap(LightMishap)
    case wizardMishap(tier: WizardMishapTier, mishaps: [WizardMishap], isDevastation: Bool)

    /// Spell effects
    case spellEffect(name: String, total: Int, isCritical: Bool)

    // Special abilities
    case abilityUsed(name: String)
    case abilityRoll(name: String, total: Int, isCritical: Bool)
    case abilityRecharge(name: String, success: Bool)
    case abilityCheck(ability: String, total: Int)
}

struct CombatLogEntry: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    var timestamp: Date
    var combatantName: String
    var round: Int
    var description: String
    var event: CombatLogEvent

    // Optional dice details (only for roll events)
    var diceValues: [Int]
    var modifier: Int
    var total: Int
    var mode: RollMode

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        combatantName: String = "",
        round: Int = 0,
        description: String,
        event: CombatLogEvent,
        diceValues: [Int] = [],
        modifier: Int = 0,
        total: Int = 0,
        mode: RollMode = .normal
    ) {
        self.id = id
        self.timestamp = timestamp
        self.combatantName = combatantName
        self.round = round
        self.description = description
        self.event = event
        self.diceValues = diceValues
        self.modifier = modifier
        self.total = total
        self.mode = mode
    }
}

/// Keep typealias for migration ease
typealias RollLogEntry = CombatLogEntry
