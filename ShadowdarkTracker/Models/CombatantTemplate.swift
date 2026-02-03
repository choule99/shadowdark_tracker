import Foundation

struct CombatantTemplate: Codable, Identifiable, Sendable {
    let id: UUID
    var name: String
    var kind: CombatantKind
    var combatant: Combatant
    var tags: [String]

    init(id: UUID = UUID(), name: String, kind: CombatantKind = .monster, combatant: Combatant, tags: [String] = []) {
        self.id = id
        self.name = name
        self.kind = kind
        self.combatant = combatant
        self.tags = tags
    }

    func instantiate() -> Combatant {
        Combatant(
            name: combatant.name,
            kind: combatant.kind,
            allegiance: combatant.allegiance,
            ac: combatant.ac,
            maxHP: combatant.maxHP,
            dexModifier: combatant.dexModifier,
            abilityScores: combatant.abilityScores,
            attacks: combatant.attacks,
            spells: combatant.spells,
            specialAbilities: combatant.specialAbilities,
            movements: combatant.movements,
            level: combatant.level,
            alignment: combatant.alignment,
            isDarkAdapted: combatant.isDarkAdapted
        )
    }
}
