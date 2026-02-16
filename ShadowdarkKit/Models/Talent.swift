import Foundation

public struct Talent: Codable, Identifiable, Equatable, Sendable {
    public let id: UUID
    public var name: String
    public var description: String
    public var dice: DiceExpression?
    /// nil means unlimited uses; non-nil tracks limited uses (e.g. 3/day).
    public var maxCharges: Int?
    public var currentCharges: Int

    public init(id: UUID = UUID(), name: String, description: String = "", dice: DiceExpression? = nil, maxCharges: Int? = nil) {
        self.id = id
        self.name = name
        self.description = description
        self.dice = dice
        self.maxCharges = maxCharges
        self.currentCharges = maxCharges ?? 0
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        description = try container.decode(String.self, forKey: .description)
        dice = try container.decodeIfPresent(DiceExpression.self, forKey: .dice)
        maxCharges = try container.decodeIfPresent(Int.self, forKey: .maxCharges)
        currentCharges = try container.decodeIfPresent(Int.self, forKey: .currentCharges) ?? (maxCharges ?? 0)
    }
}
