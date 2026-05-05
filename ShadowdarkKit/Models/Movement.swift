import Foundation

public enum MovementType: String, Codable, CaseIterable, Sendable {
    case walk
    case fly
    case swim

    public var label: String {
        switch self {
            case .walk: "Walk"
            case .fly: "Fly"
            case .swim: "Swim"
        }
    }

    public var icon: String {
        switch self {
            case .walk: "figure.walk"
            case .fly: "bird"
            case .swim: "figure.pool.swim"
        }
    }
}

public struct MovementMode: Codable, Identifiable, Equatable, Sendable {
    public let id: UUID
    public var type: MovementType
    public var distance: Int

    public init(id: UUID = UUID(), type: MovementType, distance: Int) {
        self.id = id
        self.type = type
        self.distance = distance
    }

    public var label: String {
        "\(type.label) \(distance) ft"
    }
}
