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
        case .instant: return "Instant"
        case .turns(let n): return n == 1 ? "1 turn" : "\(n) turns"
        case .rounds(let n): return n == 1 ? "1 round" : "\(n) rounds"
        case .minutes(let n): return n == 1 ? "1 minute" : "\(n) minutes"
        case .hours(let n): return n == 1 ? "1 hour" : "\(n) hours"
        case .days(let n): return n == 1 ? "1 day" : "\(n) days"
        case .focus: return "Focus"
        }
    }
}

public struct Spell: Codable, Identifiable, Equatable, Sendable {
    public let id: UUID
    public var name: String
    public var tier: Int
    public var dc: Int
    public var effects: [SpellEffect]
    public var range: SpellRange
    public var duration: SpellDuration
    public var requiresFocus: Bool
    public var description: String

    public init(
        id: UUID = UUID(),
        name: String,
        tier: Int = 1,
        dc: Int = 0,
        effects: [SpellEffect] = [],
        range: SpellRange = .near,
        duration: SpellDuration = .instant,
        requiresFocus: Bool = false,
        description: String = ""
    ) {
        self.id = id
        self.name = name
        self.tier = max(1, min(5, tier))
        self.dc = dc
        self.effects = effects
        self.range = range
        self.duration = duration
        self.requiresFocus = requiresFocus
        self.description = description
    }
}
