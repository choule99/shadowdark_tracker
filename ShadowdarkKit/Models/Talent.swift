import Foundation

public struct Talent: Codable, Identifiable, Equatable, Sendable {
    public let id: UUID
    public var name: String
    public var description: String
    public var dice: DiceExpression?

    public init(id: UUID = UUID(), name: String, description: String = "", dice: DiceExpression? = nil) {
        self.id = id
        self.name = name
        self.description = description
        self.dice = dice
    }
}
