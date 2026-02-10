import Foundation

public struct GearItem: Codable, Identifiable, Equatable, Sendable {
    public let id: UUID
    public var name: String
    public var quantity: Int
    public var slots: Int
    /// For bundled items (e.g. arrows): how many units fit in one slot.
    /// nil means normal per-unit slot cost.
    public var bundleSize: Int?

    public init(id: UUID = UUID(), name: String, quantity: Int = 1, slots: Int = 1, bundleSize: Int? = nil) {
        self.id = id
        self.name = name
        self.quantity = quantity
        self.slots = slots
        self.bundleSize = bundleSize
    }

    public var totalSlots: Int {
        if let bundle = bundleSize, bundle > 0 {
            guard quantity > 0 else { return 0 }
            return (quantity + bundle - 1) / bundle
        }
        return quantity * slots
    }
}
