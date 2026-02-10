import Foundation

public enum Condition: String, Codable, CaseIterable, Sendable, Comparable {
    case blinded
    case charmed
    case deafened
    case frightened
    case grappled
    case incapacitated
    case invisible
    case paralyzed
    case petrified
    case poisoned
    case prone
    case restrained
    case stunned
    case surprised
    case unconscious

    public var label: String {
        rawValue.capitalized
    }

    public static func < (lhs: Condition, rhs: Condition) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
