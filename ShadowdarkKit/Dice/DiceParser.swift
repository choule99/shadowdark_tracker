import Foundation

public enum DiceParser {
    private nonisolated(unsafe) static let pattern = /(\d+)d(\d+)([+-]\d+)?/

    public static func parse(_ input: String) -> DiceExpression? {
        let trimmed = input.trimmingCharacters(in: .whitespaces).lowercased()
        guard let match = trimmed.wholeMatch(of: pattern) else {
            return nil
        }

        let count = Int(match.1) ?? 1
        let sides = Int(match.2) ?? 6
        let modifier = match.3.flatMap { Int($0) } ?? 0

        guard count > 0, sides > 0 else {
            return nil
        }
        return DiceExpression(count: count, sides: sides, modifier: modifier)
    }
}
