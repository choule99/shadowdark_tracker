import Foundation

public struct AbilityScores: Codable, Equatable, Sendable {
    public var strength: Int
    public var dexterity: Int
    public var constitution: Int
    public var intelligence: Int
    public var wisdom: Int
    public var charisma: Int

    public init(strength: Int, dexterity: Int, constitution: Int, intelligence: Int, wisdom: Int, charisma: Int) {
        self.strength = strength
        self.dexterity = dexterity
        self.constitution = constitution
        self.intelligence = intelligence
        self.wisdom = wisdom
        self.charisma = charisma
    }

    public static func modifier(for score: Int) -> Int {
        switch score {
        case 1: -4
        case 2...3: -3
        case 4...5: -2
        case 6...7: -1
        case 8...9: 0
        case 10...11: 0
        case 12...13: 1
        case 14...15: 2
        case 16...17: 3
        case 18: 4
        default: score >= 19 ? 4 : -4
        }
    }

    public var strMod: Int { Self.modifier(for: strength) }
    public var dexMod: Int { Self.modifier(for: dexterity) }
    public var conMod: Int { Self.modifier(for: constitution) }
    public var intMod: Int { Self.modifier(for: intelligence) }
    public var wisMod: Int { Self.modifier(for: wisdom) }
    public var chaMod: Int { Self.modifier(for: charisma) }

    public static let zero = AbilityScores(strength: 10, dexterity: 10, constitution: 10, intelligence: 10, wisdom: 10, charisma: 10)
}
