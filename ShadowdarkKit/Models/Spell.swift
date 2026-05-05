import Foundation

public enum SpellRange: String, Codable, CaseIterable, Sendable {
    case `self` = "Self"
    case close = "Close"
    case near = "Near"
    case far = "Far"
}

public enum SpellEffectTrigger: String, Codable, CaseIterable, Sendable {
    case onSuccess
    case onFailure

    public var label: String {
        switch self {
            case .onSuccess: "On Success"
            case .onFailure: "On Failure"
        }
    }
}

public struct SpellEffect: Codable, Identifiable, Equatable, Sendable {
    public let id: UUID
    public var name: String
    public var dice: DiceExpression
    public var trigger: SpellEffectTrigger

    public init(id: UUID = UUID(), name: String, dice: DiceExpression, trigger: SpellEffectTrigger = .onSuccess) {
        self.id = id
        self.name = name
        self.dice = dice
        self.trigger = trigger
    }
}

public enum SpellDuration: Codable, Equatable, Sendable {
    case instant
    case turns(Int)
    case rounds(Int)
    case minutes(Int)
    case hours(Int)
    case days(Int)
    case focus

    public var label: String {
        switch self {
            case .instant: "Instant"
            case let .turns(n): n == 1 ? "1 turn" : "\(n) turns"
            case let .rounds(n): n == 1 ? "1 round" : "\(n) rounds"
            case let .minutes(n): n == 1 ? "1 minute" : "\(n) minutes"
            case let .hours(n): n == 1 ? "1 hour" : "\(n) hours"
            case let .days(n): n == 1 ? "1 day" : "\(n) days"
            case .focus: "Focus"
        }
    }
}

public struct Spell: Codable, Identifiable, Equatable, Sendable {
    public let id: UUID
    public var name: String
    public var tier: Int
    public var dc: Int {
        10 + tier
    }

    public var effects: [SpellEffect]
    public var range: SpellRange
    public var duration: SpellDuration
    public var requiresFocus: Bool
    public var description: String

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case tier
        case effects
        case range
        case duration
        case requiresFocus
        case description
    }

    public init(
        id: UUID = UUID(),
        name: String,
        tier: Int = 1,
        effects: [SpellEffect] = [],
        range: SpellRange = .near,
        duration: SpellDuration = .instant,
        requiresFocus: Bool = false,
        description: String = ""
    ) {
        self.id = id
        self.name = name
        self.tier = max(1, min(5, tier))
        self.effects = effects
        self.range = range
        self.duration = duration
        self.requiresFocus = requiresFocus
        self.description = description
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        tier = try container.decodeIfPresent(Int.self, forKey: .tier) ?? 1
        effects = try container.decodeIfPresent([SpellEffect].self, forKey: .effects) ?? []
        range = try container.decodeIfPresent(SpellRange.self, forKey: .range) ?? .near
        duration = try container.decodeIfPresent(SpellDuration.self, forKey: .duration) ?? .instant
        requiresFocus = try container.decodeIfPresent(Bool.self, forKey: .requiresFocus) ?? false
        description = try container.decodeIfPresent(String.self, forKey: .description) ?? ""
    }
}
