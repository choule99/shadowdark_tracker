import Foundation

enum LightMishap: Int, Codable, CaseIterable, Sendable {
    case dud = 1
    case fire = 2
    case air = 3
    case water = 4
    case earth = 5
    case spark = 6

    var title: String {
        switch self {
            case .dud: "Dud"
            case .fire: "Fire"
            case .air: "Air"
            case .water: "Water"
            case .earth: "Earth"
            case .spark: "Spark"
        }
    }

    var description: String {
        switch self {
            case .dud:
                "The light source goes out."
            case .fire:
                "The light source flares & burns the PC's hand (1 damage, DC 18 DEX save or drop it)."
            case .air:
                "A rogue wind or pocket of air blows through. DC 15 DEX or the light goes out."
            case .water:
                "A sudden rain. DC 15 DEX or the light goes out."
            case .earth:
                "Falling rock or mud. DC 12 DEX to protect the light source."
            case .spark:
                "Open flame sparks, causing 1d4 flammable objects to catch fire. DC 12 DEX to extinguish."
        }
    }

    static func roll() -> (value: Int, mishap: LightMishap) {
        let value = Int.random(in: 1 ... 6)
        return (value, LightMishap(rawValue: value)!)
    }
}
