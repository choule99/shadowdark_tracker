import Foundation

public enum CharacterClass: String, Codable, CaseIterable, Sendable {
    case fighter = "Fighter"
    case priest = "Priest"
    case thief = "Thief"
    case wizard = "Wizard"
    case ranger = "Ranger"
    case bard = "Bard"

    public var label: String {
        rawValue
    }

    public func spellcastingModifier(for scores: AbilityScores) -> Int? {
        switch self {
            case .wizard: scores.intMod
            case .priest: scores.wisMod
            case .bard: scores.chaMod
            case .ranger: scores.wisMod
            case .fighter,
                 .thief: nil
        }
    }

    public var spellcastingAbilityLabel: String? {
        switch self {
            case .wizard: "INT"
            case .priest: "WIS"
            case .bard: "CHA"
            case .ranger: "WIS"
            case .fighter,
                 .thief: nil
        }
    }
}
