import Foundation

enum MovementType: String, Codable, CaseIterable, Sendable {
    case walk
    case fly
    case swim

    var label: String {
        switch self {
        case .walk: "Walk"
        case .fly: "Fly"
        case .swim: "Swim"
        }
    }

    var icon: String {
        switch self {
        case .walk: "figure.walk"
        case .fly: "bird"
        case .swim: "figure.pool.swim"
        }
    }
}

struct MovementMode: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    var type: MovementType
    var distance: Int

    init(id: UUID = UUID(), type: MovementType, distance: Int) {
        self.id = id
        self.type = type
        self.distance = distance
    }

    var label: String {
        "\(type.label) \(distance) ft"
    }
}
