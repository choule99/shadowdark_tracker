import Foundation

struct Party: Codable, Identifiable, Sendable {
    let id: UUID
    var name: String
    var members: [Combatant]

    init(id: UUID = UUID(), name: String, members: [Combatant] = []) {
        self.id = id
        self.name = name
        self.members = members
    }
}
