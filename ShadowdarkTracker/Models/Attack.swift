import Foundation

struct Attack: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    var name: String
    var attackBonus: Int
    var damage: DiceExpression
    var quantity: Int

    init(id: UUID = UUID(), name: String, attackBonus: Int, damage: DiceExpression, quantity: Int = 1) {
        self.id = id
        self.name = name
        self.attackBonus = attackBonus
        self.damage = damage
        self.quantity = quantity
    }
}
