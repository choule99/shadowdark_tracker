import Foundation

public struct GearItem: Codable, Identifiable, Equatable, Sendable {
    public let id: UUID
    public var name: String
    public var description: String
    public var quantity: Int
    public var slots: Int
    /// For bundled items (e.g. arrows): how many units fit in one slot.
    /// nil means normal per-unit slot cost.
    public var bundleSize: Int?

    public init(id: UUID = UUID(), name: String, description: String = "", quantity: Int = 1, slots: Int = 1, bundleSize: Int? = nil) {
        self.id = id
        self.name = name
        self.description = description
        self.quantity = quantity
        self.slots = slots
        self.bundleSize = bundleSize
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        description = try container.decodeIfPresent(String.self, forKey: .description) ?? ""
        quantity = try container.decode(Int.self, forKey: .quantity)
        slots = try container.decode(Int.self, forKey: .slots)
        bundleSize = try container.decodeIfPresent(Int.self, forKey: .bundleSize)
    }

    public var totalSlots: Int {
        if let bundle = bundleSize, bundle > 0 {
            guard quantity > 0 else {
                return 0
            }
            return (quantity + bundle - 1) / bundle
        }
        return quantity * slots
    }
}
