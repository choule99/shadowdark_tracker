import Foundation

struct DiceExpression: Codable, Equatable, Sendable {
    var count: Int
    var sides: Int
    var modifier: Int

    var description: String {
        let base = "\(count)d\(sides)"
        if modifier > 0 { return "\(base)+\(modifier)" }
        if modifier < 0 { return "\(base)\(modifier)" }
        return base
    }

    static let none = DiceExpression(count: 0, sides: 0, modifier: 0)
}
