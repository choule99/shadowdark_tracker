import SwiftUI

enum Allegiance: String, Codable, CaseIterable, Sendable {
    case ally
    case enemy
    case neutral

    var color: Color {
        switch self {
            case .ally: .green
            case .enemy: .red
            case .neutral: .gray
        }
    }

    var label: String {
        rawValue.capitalized
    }
}
