import Foundation

struct AbilityScores: Codable, Equatable, Sendable {
    var strength: Int
    var dexterity: Int
    var constitution: Int
    var intelligence: Int
    var wisdom: Int
    var charisma: Int

    static func modifier(for score: Int) -> Int {
        switch score {
        case 1: -4
        case 2...3: -3
        case 4...5: -2
        case 6...7: -1
        case 8...9: 0
        case 10...11: 0
        case 12...13: 1
        case 14...15: 2
        case 16...17: 3
        case 18: 4
        default: score >= 19 ? 4 : -4
        }
    }

    var strMod: Int { Self.modifier(for: strength) }
    var dexMod: Int { Self.modifier(for: dexterity) }
    var conMod: Int { Self.modifier(for: constitution) }
    var intMod: Int { Self.modifier(for: intelligence) }
    var wisMod: Int { Self.modifier(for: wisdom) }
    var chaMod: Int { Self.modifier(for: charisma) }

    static let zero = AbilityScores(strength: 10, dexterity: 10, constitution: 10, intelligence: 10, wisdom: 10, charisma: 10)
}
