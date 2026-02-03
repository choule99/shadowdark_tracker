import Foundation

struct Spell: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    var name: String
    var dc: Int
    var damage: DiceExpression?
    var range: String
    var description: String

    init(id: UUID = UUID(), name: String, dc: Int = 0, damage: DiceExpression? = nil, range: String = "", description: String = "") {
        self.id = id
        self.name = name
        self.dc = dc
        self.damage = damage
        self.range = range
        self.description = description
    }
}
