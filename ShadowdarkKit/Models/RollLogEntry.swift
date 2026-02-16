import Foundation

public struct RollLogEntry: Codable, Identifiable, Equatable, Sendable {
    public let id: UUID
    public let title: String
    public let rolls: [RollDetailEntry]
    public let timestamp: Date

    public init(id: UUID = UUID(), title: String, rolls: [RollDetailEntry], timestamp: Date = Date()) {
        self.id = id
        self.title = title
        self.rolls = rolls
        self.timestamp = timestamp
    }
}

public struct RollDetailEntry: Codable, Equatable, Sendable {
    public let label: String
    public let diceValues: [Int]
    public let modifier: Int
    public let total: Int
    public let isNat20: Bool
    public let isNat1: Bool
    public let succeeded: Bool?
    public let mode: RollMode?

    public init(label: String, diceValues: [Int], modifier: Int, total: Int, isNat20: Bool, isNat1: Bool, succeeded: Bool?, mode: RollMode? = nil) {
        self.label = label
        self.diceValues = diceValues
        self.modifier = modifier
        self.total = total
        self.isNat20 = isNat20
        self.isNat1 = isNat1
        self.succeeded = succeeded
        self.mode = mode
    }
}
