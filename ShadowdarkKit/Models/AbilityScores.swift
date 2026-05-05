import Foundation

public struct AbilityScores: Codable, Equatable, Sendable {
    public var strength: Int
    public var dexterity: Int
    public var constitution: Int
    public var intelligence: Int
    public var wisdom: Int
    public var charisma: Int

    public var strengthBonus: Int
    public var dexterityBonus: Int
    public var constitutionBonus: Int
    public var intelligenceBonus: Int
    public var wisdomBonus: Int
    public var charismaBonus: Int

    public init(
        strength: Int, dexterity: Int, constitution: Int,
        intelligence: Int, wisdom: Int, charisma: Int,
        strengthBonus: Int = 0, dexterityBonus: Int = 0, constitutionBonus: Int = 0,
        intelligenceBonus: Int = 0, wisdomBonus: Int = 0, charismaBonus: Int = 0
    ) {
        self.strength = strength
        self.dexterity = dexterity
        self.constitution = constitution
        self.intelligence = intelligence
        self.wisdom = wisdom
        self.charisma = charisma
        self.strengthBonus = strengthBonus
        self.dexterityBonus = dexterityBonus
        self.constitutionBonus = constitutionBonus
        self.intelligenceBonus = intelligenceBonus
        self.wisdomBonus = wisdomBonus
        self.charismaBonus = charismaBonus
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        strength = try container.decode(Int.self, forKey: .strength)
        dexterity = try container.decode(Int.self, forKey: .dexterity)
        constitution = try container.decode(Int.self, forKey: .constitution)
        intelligence = try container.decode(Int.self, forKey: .intelligence)
        wisdom = try container.decode(Int.self, forKey: .wisdom)
        charisma = try container.decode(Int.self, forKey: .charisma)
        strengthBonus = try container.decodeIfPresent(Int.self, forKey: .strengthBonus) ?? 0
        dexterityBonus = try container.decodeIfPresent(Int.self, forKey: .dexterityBonus) ?? 0
        constitutionBonus = try container.decodeIfPresent(Int.self, forKey: .constitutionBonus) ?? 0
        intelligenceBonus = try container.decodeIfPresent(Int.self, forKey: .intelligenceBonus) ?? 0
        wisdomBonus = try container.decodeIfPresent(Int.self, forKey: .wisdomBonus) ?? 0
        charismaBonus = try container.decodeIfPresent(Int.self, forKey: .charismaBonus) ?? 0
    }

    public static func modifier(for score: Int) -> Int {
        switch score {
            case ...3: -4
            case 4 ... 5: -3
            case 6 ... 7: -2
            case 8 ... 9: -1
            case 10 ... 11: 0
            case 12 ... 13: 1
            case 14 ... 15: 2
            case 16 ... 17: 3
            default: 4
        }
    }

    public var strMod: Int {
        Self.modifier(for: strength) + strengthBonus
    }

    public var dexMod: Int {
        Self.modifier(for: dexterity) + dexterityBonus
    }

    public var conMod: Int {
        Self.modifier(for: constitution) + constitutionBonus
    }

    public var intMod: Int {
        Self.modifier(for: intelligence) + intelligenceBonus
    }

    public var wisMod: Int {
        Self.modifier(for: wisdom) + wisdomBonus
    }

    public var chaMod: Int {
        Self.modifier(for: charisma) + charismaBonus
    }

    public static let zero = AbilityScores(strength: 10, dexterity: 10, constitution: 10, intelligence: 10, wisdom: 10, charisma: 10)
}
