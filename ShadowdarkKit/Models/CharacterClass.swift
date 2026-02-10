import Foundation

public enum CharacterClass: String, Codable, CaseIterable, Sendable {
    case fighter = "Fighter"
    case priest = "Priest"
    case thief = "Thief"
    case wizard = "Wizard"
    case ranger = "Ranger"
    case bard = "Bard"

    public var label: String { rawValue }
}
