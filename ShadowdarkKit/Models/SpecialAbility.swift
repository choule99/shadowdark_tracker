import Foundation

public enum Ability: String, Codable, CaseIterable, Sendable {
    case str
    case dex
    case con
    case int
    case wis
    case cha

    public var label: String {
        rawValue.uppercased()
    }
}

public struct AbilityCheck: Codable, Equatable, Sendable {
    public var dc: Int
    public var ability: Ability

    public init(dc: Int, ability: Ability) {
        self.dc = dc
        self.ability = ability
    }

    public var label: String {
        "DC \(dc) \(ability.label)"
    }
}

public struct SpecialAbility: Codable, Identifiable, Equatable, Sendable {
    public let id: UUID
    public var name: String
    public var description: String

    public var abilityCheck: AbilityCheck?
    public var dice: DiceExpression?
    public var maxUsesPerDay: Int?
    public var usesRemaining: Int?
    public var rechargeOn: Int?
    public var isAvailable: Bool

    public init(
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

    public var hasRecharge: Bool {
        rechargeOn != nil
    }

    public var rechargeLabel: String? {
        guard let min = rechargeOn else {
            return nil
        }
        if min == 6 {
            return "Recharge 6"
        } else {
            return "Recharge \(min)-6"
        }
    }

    public var canUse: Bool {
        guard isAvailable else {
            return false
        }
        if let remaining = usesRemaining {
            return remaining > 0
        }
        return true
    }

    public var usageLabel: String? {
        if let max = maxUsesPerDay, let remaining = usesRemaining {
            return "\(remaining)/\(max) per day"
        }
        return nil
    }
}
