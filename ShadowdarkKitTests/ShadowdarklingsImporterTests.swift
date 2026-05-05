import Foundation
@testable import ShadowdarkKit
import Testing

@Suite("ShadowdarklingsImporter") struct ShadowdarklingsImporterTests {

    /// Ralina Baggins — Level 1 Halfling Thief from shadowdarklings.net
    static let ralinaBagginsJSON = """
    {
      "name": "Ralina Baggins",
      "stats": { "STR": 11, "DEX": 17, "CON": 11, "INT": 11, "WIS": 9, "CHA": 12 },
      "rolledStats": { "STR": 11, "DEX": 17, "CON": 11, "INT": 11, "WIS": 9, "CHA": 12 },
      "ancestry": "Halfling",
      "class": "Thief",
      "level": 1,
      "levels": [
        {
          "level": 1,
          "talentRolledDesc": "Gain advantage on initiative rolls",
          "talentRolledName": "AdvOnInitiative",
          "Rolled12TalentOrTwoStatPoints": "",
          "Rolled12ChosenTalentDesc": "",
          "Rolled12ChosenTalentName": "",
          "HitPointRoll": 3,
          "stoutHitPointRoll": 0
        }
      ],
      "XP": 0,
      "ambitionTalentLevel": {
        "level": 1, "talentRolledDesc": "", "talentRolledName": "",
        "Rolled12TalentOrTwoStatPoints": "", "Rolled12ChosenTalentDesc": "",
        "Rolled12ChosenTalentName": "", "HitPointRoll": 0, "stoutHitPointRoll": 0
      },
      "title": "Robber",
      "alignment": "Neutral",
      "background": "Scout",
      "deity": "Gede",
      "maxHitPoints": 3,
      "armorClass": 14,
      "gearSlotsTotal": 11,
      "gearSlotsUsed": 12,
      "bonuses": [
        {
          "sourceType": "Class", "sourceName": "Thief", "sourceCategory": "Talent",
          "gainedAtLevel": 1, "name": "AdvOnInitiative", "bonusTo": "", "bonusName": "AdvOnInitiative"
        }
      ],
      "goldRolled": 15,
      "gold": 101,
      "silver": 5,
      "copper": 0,
      "gear": [
        { "instanceId": "mlpsbqzi", "gearId": "w4", "name": "Dagger", "type": "weapon", "quantity": 1, "totalUnits": 1, "slots": 1, "cost": 1, "currency": "gp" },
        { "instanceId": "mlpsbsvb", "gearId": "w3", "name": "Crossbow", "type": "weapon", "quantity": 1, "totalUnits": 1, "slots": 1, "cost": 8, "currency": "gp" },
        { "instanceId": "mlpscbux", "gearId": "a1", "name": "Leather armor", "type": "armor", "quantity": 1, "totalUnits": 1, "slots": 1, "cost": 10, "currency": "gp" },
        { "instanceId": "mlpsci4r", "gearId": "s5", "name": "Crossbow bolts", "type": "sundry", "quantity": 1, "totalUnits": 20, "slots": 1, "cost": 1, "currency": "gp" },
        { "instanceId": "mlpsckps", "gearId": "s10", "name": "Iron spikes", "type": "sundry", "quantity": 1, "totalUnits": 10, "slots": 1, "cost": 1, "currency": "gp" },
        { "instanceId": "mlpscwo2", "gearId": "s16", "name": "Rope, 60'", "type": "sundry", "quantity": 1, "totalUnits": 1, "slots": 1, "cost": 1, "currency": "gp" },
        { "instanceId": "mlpscxcw", "gearId": "s17", "name": "Torch", "type": "sundry", "quantity": 3, "totalUnits": 3, "slots": 3, "cost": 15, "currency": "sp" },
        { "instanceId": "mlpsfap1", "gearId": "coins", "name": "Coins", "type": "sundry", "totalUnits": 6, "slots": 1, "quantity": 1, "cost": 0, "currency": "gp" }
      ],
      "treasures": [
        { "id": "mlpsepua", "name": "Pearl", "desc": "This is a pearl", "cost": 10, "currency": "gp", "slots": 1 }
      ],
      "magicItems": [
        {
          "id": "mlpsf5xo", "itemType": "sundry", "itemTypeId": "x", "magicItemType": "magicMisc",
          "name": "Amulet of Secrecy", "bonus": 0, "bonusNote": "This is anote", "attackNote": "",
          "features": "This is a feature",
          "spellDesc": "",
          "benefits": "You can't be detected by divination magic such as the scrying spell or a Crystal Ball while wearing this amulet.",
          "curses": "You constantly have the sensation of being watched.",
          "hasPersonality": false, "personalityVirtue": "", "personalityFlaws": "", "personalityTraits": "",
          "properties": [], "slots": 1
        }
      ],
      "attacks": [
        "CROSSBOW: +3 (F), 1d6 (skip move to reload, 2H)",
        "DAGGER: +3 (N), 1d4 (FIN)",
        "Backstab: +1 weapon die of damage with surprise attacks"
      ],
      "spellsKnown": "None",
      "languages": "Common",
      "creationMethod": "Design",
      "coreRulesOnly": true,
      "activeSources": ["SD", "SG"]
    }
    """.data(using: .utf8)!

    // MARK: - Identity

    @Test func importName() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        #expect(pc.name == "Ralina Baggins")
    }

    @Test func importAncestry() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        #expect(pc.ancestry == .halfling)
    }

    @Test func importClass() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        #expect(pc.characterClass == .thief)
    }

    @Test func importLevel() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        #expect(pc.level == 1)
    }

    @Test func importXP() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        #expect(pc.xp == 0)
    }

    @Test func importTitle() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        #expect(pc.title == "Robber")
    }

    @Test func importAlignment() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        #expect(pc.alignment == .neutral)
    }

    @Test func importBackground() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        #expect(pc.background == "Scout")
    }

    @Test func importDeity() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        #expect(pc.deity == "Gede")
    }

    @Test func importLanguages() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        #expect(pc.languages == ["Common"])
    }

    // MARK: - Ability Scores

    @Test func importAbilityScores() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        #expect(pc.abilityScores.strength == 11)
        #expect(pc.abilityScores.dexterity == 17)
        #expect(pc.abilityScores.constitution == 11)
        #expect(pc.abilityScores.intelligence == 11)
        #expect(pc.abilityScores.wisdom == 9)
        #expect(pc.abilityScores.charisma == 12)
    }

    // MARK: - Combat Stats

    @Test func importHP() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        #expect(pc.maxHP == 3)
        #expect(pc.currentHP == 3)
    }

    @Test func importAC() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        #expect(pc.ac == 14)
    }

    // MARK: - Money

    @Test func importMoney() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        #expect(pc.money.gp == 101)
        #expect(pc.money.sp == 5)
        #expect(pc.money.cp == 0)
    }

    // MARK: - Gear

    @Test func importGearSkipsCoins() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        let coinItems = pc.gear.filter { $0.name == "Coins" }
        #expect(coinItems.isEmpty)
    }

    @Test func importGearBasicItems() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        let dagger = pc.gear.first { $0.name == "Dagger" }
        #expect(dagger != nil)
        #expect(dagger?.quantity == 1)
        #expect(dagger?.slots == 1)
        #expect(dagger?.bundleSize == nil)
    }

    @Test func importGearBundledItems() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        let bolts = pc.gear.first { $0.name == "Crossbow bolts" }
        #expect(bolts != nil)
        #expect(bolts?.quantity == 20)
        #expect(bolts?.bundleSize == 20)
    }

    @Test func importGearIronSpikes() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        let spikes = pc.gear.first { $0.name == "Iron spikes" }
        #expect(spikes != nil)
        #expect(spikes?.quantity == 10)
        #expect(spikes?.bundleSize == 10)
    }

    @Test func importGearTorches() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        let torch = pc.gear.first { $0.name == "Torch" }
        #expect(torch != nil)
        #expect(torch?.quantity == 3)
        #expect(torch?.slots == 3)
        #expect(torch?.bundleSize == nil) // totalUnits == quantity, not bundled
    }

    @Test func importTreasures() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        let pearl = pc.gear.first { $0.name == "Pearl" }
        #expect(pearl != nil)
        #expect(pearl?.description == "This is a pearl")
    }

    @Test func importMagicItems() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        let amulet = pc.gear.first { $0.name == "Amulet of Secrecy" }
        #expect(amulet != nil)
        #expect(amulet?.description.isEmpty == false)
    }

    @Test func importGearCount() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        // 7 gear items (coins skipped) + 1 treasure + 1 magic item = 9
        #expect(pc.gear.count == 9)
    }

    // MARK: - Attacks

    @Test func importCrossbowAttack() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        let crossbow = pc.attacks.first { $0.name == "Crossbow" }
        #expect(crossbow != nil)
        #expect(crossbow?.attackBonus == 3)
        #expect(crossbow?.damage.count == 1)
        #expect(crossbow?.damage.sides == 6)
        #expect(crossbow?.damage.modifier == 0)
    }

    @Test func importDaggerAttack() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        let dagger = pc.attacks.first { $0.name == "Dagger" }
        #expect(dagger != nil)
        #expect(dagger?.attackBonus == 3)
        #expect(dagger?.damage.count == 1)
        #expect(dagger?.damage.sides == 4)
        #expect(dagger?.damage.modifier == 0)
    }

    @Test func importUnparseableAttackBecomesTalent() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        // "Backstab: +1 weapon die of damage..." has no dice expression → talent
        let backstab = pc.talents.first { $0.name == "Backstab" }
        #expect(backstab != nil)
        #expect(backstab?.description.contains("weapon die") == true)
    }

    @Test func importAttackCount() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        #expect(pc.attacks.count == 2)
    }

    // MARK: - Talents

    @Test func importLevelTalent() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        let initTalent = pc.talents.first { $0.description == "Gain advantage on initiative rolls" }
        #expect(initTalent != nil)
    }

    @Test func importBonusTalent() throws {
        let pc = try ShadowdarklingsImporter.importCharacter(from: Self.ralinaBagginsJSON)
        // bonuses array has "AdvOnInitiative"
        let bonus = pc.talents.first { $0.name == "AdvOnInitiative" && $0.description == "AdvOnInitiative" }
        #expect(bonus != nil)
    }

    // MARK: - Edge Cases

    @Test func importInvalidJSONThrows() {
        let bad = "not json".data(using: .utf8)!
        #expect(throws: ShadowdarklingsImporter.ImportError.self) {
            try ShadowdarklingsImporter.importCharacter(from: bad)
        }
    }

    @Test func importMinimalJSON() throws {
        let minimal = """
        { "name": "Test", "class": "Fighter", "ancestry": "Human", "alignment": "Lawful", "level": 1 }
        """.data(using: .utf8)!
        let pc = try ShadowdarklingsImporter.importCharacter(from: minimal)
        #expect(pc.name == "Test")
        #expect(pc.characterClass == .fighter)
        #expect(pc.ancestry == .human)
        #expect(pc.alignment == .lawful)
    }

    @Test func importHalfOrcAncestry() throws {
        let json = """
        { "name": "Grok", "ancestry": "Half-Orc" }
        """.data(using: .utf8)!
        let pc = try ShadowdarklingsImporter.importCharacter(from: json)
        #expect(pc.ancestry == .halfOrc)
    }

    @Test func importEmptyJSON() throws {
        let empty = "{}".data(using: .utf8)!
        let pc = try ShadowdarklingsImporter.importCharacter(from: empty)
        #expect(pc.name == "Imported Character")
        #expect(pc.ancestry == .human)
        #expect(pc.characterClass == .fighter)
    }
}
