import Foundation

enum CharacterClass: String, Codable, CaseIterable, Sendable {
    case fighter = "Fighter"
    case priest = "Priest"
    case thief = "Thief"
    case wizard = "Wizard"
    case ranger = "Ranger"
    case bard = "Bard"

    var label: String { rawValue }
}

enum CombatantKind: String, Codable, CaseIterable, Sendable {
    case pc
    case monster
    case npc

    var label: String {
        switch self {
        case .pc: "PC"
        case .monster: "Monster"
        case .npc: "NPC"
        }
    }
}

struct Combatant: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    var name: String
    var kind: CombatantKind
    var allegiance: Allegiance

    var ac: Int
    var maxHP: Int
    var currentHP: Int
    var initiative: Int?
    var conditions: Set<Condition>
    var dexModifier: Int

    var abilityScores: AbilityScores?
    var attacks: [Attack]
    var spells: [Spell]
    var specialAbilities: [SpecialAbility]
    var characterClass: CharacterClass?
    var armorPreventsStealth: Bool
    var armorPreventsSwimming: Bool
    var hasShield: Bool
    var movements: [MovementMode]
    var level: Int?
    var alignment: Alignment?
    var isDarkAdapted: Bool
    var hasLuckToken: Bool

    var isAlive: Bool { currentHP > 0 }

    init(
        id: UUID = UUID(),
        name: String,
        kind: CombatantKind,
        allegiance: Allegiance,
        ac: Int = 10,
        maxHP: Int = 1,
        currentHP: Int? = nil,
        initiative: Int? = nil,
        conditions: Set<Condition> = [],
        dexModifier: Int = 0,
        abilityScores: AbilityScores? = nil,
        attacks: [Attack] = [],
        spells: [Spell] = [],
        specialAbilities: [SpecialAbility] = [],
        characterClass: CharacterClass? = nil,
        armorPreventsStealth: Bool = false,
        armorPreventsSwimming: Bool = false,
        hasShield: Bool = false,
        movements: [MovementMode] = [],
        level: Int? = nil,
        alignment: Alignment? = nil,
        isDarkAdapted: Bool = false,
        hasLuckToken: Bool = false
    ) {
        self.id = id
        self.name = name
        self.kind = kind
        self.allegiance = allegiance
        self.ac = ac
        self.maxHP = maxHP
        self.currentHP = currentHP ?? maxHP
        self.initiative = initiative
        self.conditions = conditions
        self.dexModifier = dexModifier
        self.abilityScores = abilityScores
        self.attacks = attacks
        self.spells = spells
        self.specialAbilities = specialAbilities
        self.characterClass = characterClass
        self.armorPreventsStealth = armorPreventsStealth
        self.armorPreventsSwimming = armorPreventsSwimming
        self.hasShield = hasShield
        self.movements = movements
        self.level = level.map { max(1, min(10, $0)) }
        self.alignment = alignment
        self.isDarkAdapted = isDarkAdapted
        self.hasLuckToken = hasLuckToken
    }

    static func newPC(name: String, ac: Int = 10, maxHP: Int = 1, dexModifier: Int = 0) -> Combatant {
        Combatant(name: name, kind: .pc, allegiance: .ally, ac: ac, maxHP: maxHP, dexModifier: dexModifier)
    }

    static func newMonster(name: String, ac: Int = 10, maxHP: Int = 1, dexModifier: Int = 0, level: Int = 1) -> Combatant {
        Combatant(name: name, kind: .monster, allegiance: .enemy, ac: ac, maxHP: maxHP, dexModifier: dexModifier, level: level)
    }
}
