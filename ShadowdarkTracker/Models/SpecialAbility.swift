import Foundation

enum Ability: String, Codable, CaseIterable, Sendable {
    case str, dex, con, int, wis, cha

    var label: String { rawValue.uppercased() }
}

struct AbilityCheck: Codable, Equatable, Sendable {
    var dc: Int
    var ability: Ability

    var label: String { "DC \(dc) \(ability.label)" }
}

struct SpecialAbility: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    var name: String
    var description: String

    // Optional DC check (e.g., DC 11 WIS)
    var abilityCheck: AbilityCheck?

    // Optional dice pool for effects (can be doubled on crit)
    var dice: DiceExpression?

    // Usage limits (nil = unlimited)
    var maxUsesPerDay: Int?
    var usesRemaining: Int?

    // Recharge mechanism: roll 1d6 each round, recharges if roll >= rechargeOn
    // e.g., rechargeOn = 4 means recharges on 4, 5, or 6
    // nil = no recharge mechanic
    var rechargeOn: Int?
    var isAvailable: Bool

    init(
        id: UUID = UUID(),
        name: String,
        description: String = "",
        abilityCheck: AbilityCheck? = nil,
        dice: DiceExpression? = nil,
        maxUsesPerDay: Int? = nil,
        rechargeOn: Int? = nil
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.abilityCheck = abilityCheck
        self.dice = dice
        self.maxUsesPerDay = maxUsesPerDay
        self.usesRemaining = maxUsesPerDay
        self.rechargeOn = rechargeOn.map { max(1, min(6, $0)) }
        self.isAvailable = true
    }

    var hasRecharge: Bool { rechargeOn != nil }

    var rechargeLabel: String? {
        guard let min = rechargeOn else { return nil }
        if min == 6 {
            return "Recharge 6"
        } else {
            return "Recharge \(min)-6"
        }
    }

    var canUse: Bool {
        guard isAvailable else { return false }
        if let remaining = usesRemaining {
            return remaining > 0
        }
        return true
    }

    var usageLabel: String? {
        if let max = maxUsesPerDay, let remaining = usesRemaining {
            return "\(remaining)/\(max) per day"
        }
        return nil
    }
}
