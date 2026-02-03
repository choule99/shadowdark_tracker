import Foundation

enum Alignment: String, Codable, CaseIterable, Sendable {
    case lawful
    case neutral
    case chaotic

    var label: String {
        rawValue.capitalized
    }
}
