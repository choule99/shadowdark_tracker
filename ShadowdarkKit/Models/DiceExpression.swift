import Foundation

public struct DiceExpression: Codable, Equatable, Sendable {
    public var count: Int
    public var sides: Int
    public var modifier: Int

    var isEmpty: Bool {
        count < 1
    }

    public init(count: Int, sides: Int, modifier: Int) {
        self.count = count
        self.sides = sides
        self.modifier = modifier
    }

    public var description: String {
        let base = "\(count)d\(sides)"
        if modifier > 0 {
            return "\(base)+\(modifier)"
        }
        if modifier < 0 {
            return "\(base)\(modifier)"
        }
        return base
    }

    public static let none = DiceExpression(count: 0, sides: 0, modifier: 0)
}
