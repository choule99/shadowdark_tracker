import Foundation

public enum Ancestry: String, Codable, CaseIterable, Sendable {
    case human
    case elf
    case dwarf
    case halfling
    case halfOrc
    case goblin

    public var label: String {
        switch self {
            case .human: "Human"
            case .elf: "Elf"
            case .dwarf: "Dwarf"
            case .halfling: "Halfling"
            case .halfOrc: "Half-Orc"
            case .goblin: "Goblin"
        }
    }
}
