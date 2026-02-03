import Foundation

struct Encounter: Codable, Identifiable, Sendable {
    let id: UUID
    var name: String
    var combatants: [Combatant]
    var currentRound: Int
    var activeCombatantID: UUID?
    var rollLog: [RollLogEntry]
    var createdAt: Date
    var modifiedAt: Date

    init(
        id: UUID = UUID(),
        name: String = "New Encounter",
        combatants: [Combatant] = [],
        currentRound: Int = 0,
        activeCombatantID: UUID? = nil,
        rollLog: [RollLogEntry] = [],
        createdAt: Date = Date(),
        modifiedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.combatants = combatants
        self.currentRound = currentRound
        self.activeCombatantID = activeCombatantID
        self.rollLog = rollLog
        self.createdAt = createdAt
        self.modifiedAt = modifiedAt
    }

    var sortedByInitiative: [Combatant] {
        combatants.sorted { ($0.initiative ?? -1) > ($1.initiative ?? -1) }
    }
}
