import Foundation

public struct PlayerCharacter: Codable, Identifiable, Equatable, Sendable {
    public let id: UUID

    // Identity
    public var name: String
    public var ancestry: Ancestry
    public var characterClass: CharacterClass
    public var level: Int
    public var xp: Int
    public var title: String
    public var alignment: Alignment
    public var background: String
    public var deity: String
    public var languages: [String]

    // Stats
    public var abilityScores: AbilityScores
    public var maxHP: Int
    public var currentHP: Int
    public var ac: Int

    // Combat
    public var attacks: [Attack]
    public var spells: [Spell]
    public var talents: [Talent]
    public var conditions: Set<Condition>
    public var hasLuckToken: Bool
    public var movements: [MovementMode]

    // Gear
    public var gear: [GearItem]
    public var money: Money

    // Metadata
    public var createdAt: Date
    public var modifiedAt: Date

    public init(
        id: UUID = UUID(),
        name: String = "New Character",
        ancestry: Ancestry = .human,
        characterClass: CharacterClass = .fighter,
        level: Int = 1,
        xp: Int = 0,
        title: String = "",
        alignment: Alignment = .neutral,
        background: String = "",
        deity: String = "",
        languages: [String] = ["Common"],
        abilityScores: AbilityScores = .zero,
        maxHP: Int = 1,
        currentHP: Int? = nil,
        ac: Int = 10,
        attacks: [Attack] = [],
        spells: [Spell] = [],
        talents: [Talent] = [],
        conditions: Set<Condition> = [],
        hasLuckToken: Bool = false,
        movements: [MovementMode] = [],
        gear: [GearItem] = [],
        money: Money = Money(),
        createdAt: Date = Date(),
        modifiedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.ancestry = ancestry
        self.characterClass = characterClass
        self.level = max(1, min(10, level))
        self.xp = xp
        self.title = title
        self.alignment = alignment
        self.background = background
        self.deity = deity
        self.languages = languages
        self.abilityScores = abilityScores
        self.maxHP = maxHP
        self.currentHP = currentHP ?? maxHP
        self.ac = ac
        self.attacks = attacks
        self.spells = spells
        self.talents = talents
        self.conditions = conditions
        self.hasLuckToken = hasLuckToken
        self.movements = movements
        self.gear = gear
        self.money = money
        self.createdAt = createdAt
        self.modifiedAt = modifiedAt
    }

    public var totalGearSlots: Int {
        gear.reduce(0) { $0 + $1.totalSlots } + money.slots
    }

    public var maxGearSlots: Int {
        abilityScores.strength
    }

    public var isEncumbered: Bool {
        totalGearSlots > maxGearSlots
    }
}
