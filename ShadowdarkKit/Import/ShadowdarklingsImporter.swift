import Foundation

public enum ShadowdarklingsImporter {

    public enum ImportError: Error, LocalizedError {
        case decodingFailed(String)

        public var errorDescription: String? {
            switch self {
                case let .decodingFailed(detail): "Failed to parse character data: \(detail)"
            }
        }
    }

    public static func importCharacter(from data: Data) throws -> PlayerCharacter {
        let raw: ShadowdarklingsJSON
        do {
            raw = try JSONDecoder().decode(ShadowdarklingsJSON.self, from: data)
        } catch {
            throw ImportError.decodingFailed(error.localizedDescription)
        }

        let ancestry = mapAncestry(raw.ancestry ?? "") ?? .human
        let characterClass = CharacterClass(rawValue: raw.characterClass ?? "Fighter") ?? .fighter
        let alignment = Alignment(rawValue: (raw.alignment ?? "neutral").lowercased()) ?? .neutral

        let languages = (raw.languages ?? "Common")
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        let stats = raw.stats ?? ShadowdarklingsStats()
        let abilityScores = AbilityScores(
            strength: stats.STR ?? 10,
            dexterity: stats.DEX ?? 10,
            constitution: stats.CON ?? 10,
            intelligence: stats.INT ?? 10,
            wisdom: stats.WIS ?? 10,
            charisma: stats.CHA ?? 10
        )

        // Gear
        var gear: [GearItem] = []
        for item in raw.gear ?? [] {
            guard item.gearId != "coins" else {
                continue
            }
            let totalUnits = item.totalUnits ?? item.quantity ?? 1
            let rawQuantity = item.quantity ?? 1
            let bundleSize: Int?
            let quantity: Int
            if totalUnits > rawQuantity {
                quantity = totalUnits
                bundleSize = totalUnits / rawQuantity
            } else {
                quantity = rawQuantity
                bundleSize = nil
            }
            gear.append(GearItem(
                name: item.name ?? "Unknown",
                quantity: quantity,
                slots: item.slots ?? 1,
                bundleSize: bundleSize
            ))
        }

        for treasure in raw.treasures ?? [] {
            gear.append(GearItem(
                name: treasure.name ?? "Treasure",
                description: treasure.desc ?? "",
                quantity: 1,
                slots: treasure.slots ?? 0
            ))
        }

        for magic in raw.magicItems ?? [] {
            let parts = [magic.features, magic.benefits, magic.curses, magic.bonusNote]
                .compactMap(\.self)
                .filter { !$0.isEmpty }
            gear.append(GearItem(
                name: magic.name ?? "Magic Item",
                description: parts.joined(separator: " — "),
                quantity: 1,
                slots: magic.slots ?? 0
            ))
        }

        // Attacks & talents
        var attacks: [Attack] = []
        var talents: [Talent] = []

        for attackStr in raw.attacks ?? [] {
            if let attack = parseAttack(attackStr) {
                attacks.append(attack)
            } else {
                // Unparseable attacks (e.g. "Backstab: ...") become talents
                let parts = attackStr.split(separator: ":", maxSplits: 1)
                let name = parts.first.map(String.init) ?? attackStr
                let desc = parts.count > 1 ? parts[1].trimmingCharacters(in: .whitespaces) : attackStr
                talents.append(Talent(name: name, description: desc))
            }
        }

        for bonus in raw.bonuses ?? [] {
            let name = bonus.name ?? bonus.bonusName ?? "Bonus"
            guard !name.isEmpty else {
                continue
            }
            talents.append(Talent(name: name, description: name))
        }

        for level in raw.levels ?? [] {
            if let desc = level.talentRolledDesc, !desc.isEmpty {
                talents.append(Talent(
                    name: level.talentRolledName ?? desc,
                    description: desc
                ))
            }
        }

        let maxHP = raw.maxHitPoints ?? 1

        return PlayerCharacter(
            name: raw.name ?? "Imported Character",
            ancestry: ancestry,
            characterClass: characterClass,
            level: raw.level ?? 1,
            xp: raw.XP ?? 0,
            title: raw.title ?? "",
            alignment: alignment,
            background: raw.background ?? "",
            deity: raw.deity ?? "",
            languages: languages,
            abilityScores: abilityScores,
            maxHP: maxHP,
            currentHP: maxHP,
            ac: raw.armorClass ?? 10,
            attacks: attacks,
            talents: talents,
            gear: gear,
            money: Money(gp: raw.gold ?? 0, sp: raw.silver ?? 0, cp: raw.copper ?? 0)
        )
    }

    // MARK: - Ancestry mapping

    private static func mapAncestry(_ string: String) -> Ancestry? {
        let lowered = string.lowercased()
        for ancestry in Ancestry.allCases {
            if ancestry.label.lowercased() == lowered {
                return ancestry
            }
        }
        return nil
    }

    // MARK: - Attack string parser

    private nonisolated(unsafe) static let bonusPattern = /[+-]\d+/
    private nonisolated(unsafe) static let dicePattern = /(\d+)d(\d+)([+-]\d+)?/

    private static func parseAttack(_ string: String) -> Attack? {
        // Format: "CROSSBOW: +3 (F), 1d6 (skip move to reload, 2H)"
        let parts = string.split(separator: ":", maxSplits: 1)
        guard parts.count == 2 else {
            return nil
        }

        let name = parts[0].trimmingCharacters(in: .whitespaces)
        let rest = String(parts[1])

        // Extract attack bonus
        guard let bonusMatch = rest.firstMatch(of: bonusPattern) else {
            return nil
        }
        let attackBonus = Int(bonusMatch.0) ?? 0

        // Extract damage dice
        guard let diceMatch = rest.firstMatch(of: dicePattern) else {
            return nil
        }
        let count = Int(diceMatch.1) ?? 1
        let sides = Int(diceMatch.2) ?? 6
        let modifier = diceMatch.3.flatMap { Int($0) } ?? 0

        return Attack(
            name: name.capitalized,
            attackBonus: attackBonus,
            damage: DiceExpression(count: count, sides: sides, modifier: modifier)
        )
    }
}

// MARK: - Shadowdarklings JSON structures

struct ShadowdarklingsJSON: Decodable {
    let name: String?
    let ancestry: String?
    let characterClass: String?
    let level: Int?
    let XP: Int?
    let title: String?
    let alignment: String?
    let background: String?
    let deity: String?
    let languages: String?
    let stats: ShadowdarklingsStats?
    let maxHitPoints: Int?
    let armorClass: Int?
    let gold: Int?
    let silver: Int?
    let copper: Int?
    let gear: [ShadowdarklingsGear]?
    let treasures: [ShadowdarklingsTreasure]?
    let magicItems: [ShadowdarklingsMagicItem]?
    let attacks: [String]?
    let bonuses: [ShadowdarklingsBonus]?
    let levels: [ShadowdarklingsLevel]?

    enum CodingKeys: String, CodingKey {
        case name
        case ancestry
        case level
        case XP
        case title
        case alignment
        case background
        case deity
        case languages
        case stats
        case maxHitPoints
        case armorClass
        case gold
        case silver
        case copper
        case gear
        case treasures
        case magicItems
        case attacks
        case bonuses
        case levels
        case characterClass = "class"
    }
}

struct ShadowdarklingsStats: Decodable {
    let STR: Int?
    let DEX: Int?
    let CON: Int?
    let INT: Int?
    let WIS: Int?
    let CHA: Int?

    init(STR: Int? = 10, DEX: Int? = 10, CON: Int? = 10, INT: Int? = 10, WIS: Int? = 10, CHA: Int? = 10) {
        self.STR = STR; self.DEX = DEX; self.CON = CON
        self.INT = INT; self.WIS = WIS; self.CHA = CHA
    }
}

struct ShadowdarklingsGear: Decodable {
    let gearId: String?
    let name: String?
    let quantity: Int?
    let slots: Int?
    let totalUnits: Int?
}

struct ShadowdarklingsTreasure: Decodable {
    let name: String?
    let desc: String?
    let slots: Int?
}

struct ShadowdarklingsMagicItem: Decodable {
    let name: String?
    let features: String?
    let benefits: String?
    let curses: String?
    let bonusNote: String?
    let slots: Int?
}

struct ShadowdarklingsBonus: Decodable {
    let name: String?
    let bonusName: String?
}

struct ShadowdarklingsLevel: Decodable {
    let talentRolledName: String?
    let talentRolledDesc: String?
}
