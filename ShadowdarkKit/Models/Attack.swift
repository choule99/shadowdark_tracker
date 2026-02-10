import Foundation

public struct Attack: Codable, Identifiable, Equatable, Sendable {
    public let id: UUID
    public var name: String
    public var attackBonus: Int
    public var damage: DiceExpression
    public var quantity: Int

    public init(id: UUID = UUID(), name: String, attackBonus: Int, damage: DiceExpression, quantity: Int = 1) {
        self.id = id
        self.name = name
        self.attackBonus = attackBonus
        self.damage = damage
        self.quantity = quantity
    }
}
