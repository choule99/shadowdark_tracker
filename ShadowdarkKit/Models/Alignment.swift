import Foundation

public enum Alignment: String, Codable, CaseIterable, Sendable {
    case lawful
    case neutral
    case chaotic

    public var label: String {
        rawValue.capitalized
    }
}
