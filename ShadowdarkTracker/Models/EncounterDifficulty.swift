import Foundation
import SwiftUI

enum EncounterDifficulty: String, Codable, CaseIterable, Sendable {
    case veryEasy
    case easy
    case average
    case difficult
    case veryDifficult
    case legendary

    var label: String {
        switch self {
            case .veryEasy: "Very Easy"
            case .easy: "Easy"
            case .average: "Average"
            case .difficult: "Difficult"
            case .veryDifficult: "Very Difficult"
            case .legendary: "Legendary"
        }
    }

    var color: Color {
        switch self {
            case .veryEasy: .green
            case .easy: .mint
            case .average: .blue
            case .difficult: .orange
            case .veryDifficult: .red
            case .legendary: .purple
        }
    }

    /// Calculate difficulty based on total PC levels vs total enemy levels
    /// - Parameters:
    ///   - pcLevels: Total levels of all PCs
    ///   - enemyLevels: Total levels of all enemies
    /// - Returns: The encounter difficulty rating
    static func calculate(pcLevels: Int, enemyLevels: Int) -> EncounterDifficulty {
        guard pcLevels > 0 else {
            return .legendary
        }

        let ratio = Double(enemyLevels) / Double(pcLevels)

        switch ratio {
            case ..<0.6: return .veryEasy // 10 vs 5 or less
            case 0.6 ..< 0.9: return .easy // 10 vs 6-8
            case 0.9 ..< 1.15: return .average // 10 vs 9-11
            case 1.15 ..< 1.35: return .difficult // 10 vs 12-13
            case 1.35 ..< 1.65: return .veryDifficult // 10 vs 14-16
            default: return .legendary // 10 vs 17+
        }
    }
}
