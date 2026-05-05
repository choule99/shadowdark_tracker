import Foundation

enum WizardMishapTier: String, Codable, CaseIterable, Sendable {
    case tier1_2
    case tier3_4
    case tier5

    var label: String {
        switch self {
            case .tier1_2: "Tier 1-2"
            case .tier3_4: "Tier 3-4"
            case .tier5: "Tier 5"
        }
    }
}

enum WizardMishap: Int, Codable, CaseIterable, Sendable {
    case devastation = 1
    case result2 = 2
    case result3 = 3
    case result4 = 4
    case result5 = 5
    case result6 = 6
    case result7 = 7
    case result8 = 8
    case result9 = 9
    case result10 = 10
    case result11 = 11
    case result12 = 12

    func title(for tier: WizardMishapTier) -> String {
        switch (self, tier) {
            // Result 1 is always Devastation
            case (.devastation, _): "Devastation!"
            // Tier 1-2
            case (.result2, .tier1_2): "Explosion!"
            case (.result3, .tier1_2): "Refraction!"
            case (.result4, .tier1_2): "Your hand slipped!"
            case (.result5, .tier1_2): "Mind wound!"
            case (.result6, .tier1_2): "Discorporation!"
            case (.result7, .tier1_2): "Spell worm!"
            case (.result8, .tier1_2): "Harmonic failure!"
            case (.result9, .tier1_2): "Poof!"
            case (.result10, .tier1_2): "The horror!"
            case (.result11, .tier1_2): "Energy surge!"
            case (.result12, .tier1_2): "Unstable conduit!"
            // Tier 3-4
            case (.result2, .tier3_4): "Blast radius!"
            case (.result3, .tier3_4): "Duplicate refraction!"
            case (.result4, .tier3_4): "You flubbed the incantation!"
            case (.result5, .tier3_4): "Ethereal bandersnatch!"
            case (.result6, .tier3_4): "Arcano-mutagenesis!"
            case (.result7, .tier3_4): "Boom!"
            case (.result8, .tier3_4): "Petrification!"
            case (.result9, .tier3_4): "Stupefaction!"
            case (.result10, .tier3_4): "It cannot be unseen!"
            case (.result11, .tier3_4): "Radioactive energies!"
            case (.result12, .tier3_4): "Uncontained channeling!"
            // Tier 5
            case (.result2, .tier5): "Pyroclastic extrusion!"
            case (.result3, .tier5): "Astral incision!"
            case (.result4, .tier5): "The grimlow!"
            case (.result5, .tier5): "Dark plasma aura!"
            case (.result6, .tier5): "Gate!"
            case (.result7, .tier5): "Runaway arcana loop!"
            case (.result8, .tier5): "Arcane obstruction!"
            case (.result9, .tier5): "What lurks beyond the veil!"
            case (.result10, .tier5): "Ord's balance!"
            case (.result11, .tier5): "Unmitigated chain reaction!"
            case (.result12, .tier5): "Shred!"
        }
    }

    func description(for tier: WizardMishapTier) -> String {
        switch (self, tier) {
            case (.devastation, _):
                "Roll twice and combine both effects (reroll any further 1s)."
            // Tier 1-2
            case (.result2, .tier1_2): "You take 1d8 damage."
            case (.result3, .tier1_2): "You target yourself with the spell."
            case (.result4, .tier1_2): "You target a random ally with the spell."
            case (.result5, .tier1_2): "You can't cast this spell again for a week."
            case (.result6, .tier1_2): "One random piece of your gear disappears forever."
            case (.result7, .tier1_2):
                "You lose the ability to cast a random spell on each of your turns until you pass a DC 12 Constitution check. You regain the ability to cast those spells after completing a rest."
            case (.result8, .tier1_2): "You lose the ability to cast a random spell until you complete a rest."
            case (.result9, .tier1_2):
                "You suppress all light within a near distance from you, including sunlight and magical light, for 10 rounds."
            case (.result10, .tier1_2):
                "You scream uncontrollably for 3 rounds in Primordial, drawing lots of attention."
            case (.result11, .tier1_2):
                "You glow bright purple for 10 rounds, granting enemies advantage on attacks against you."
            case (.result12, .tier1_2):
                "You have disadvantage on casting spells of the same tier for 10 rounds."
            // Tier 3-4
            case (.result2, .tier3_4): "You and all near creatures take 2d6 damage."
            case (.result3, .tier3_4):
                "You target yourself and the nearest ally with two identical copies of the spell."
            case (.result4, .tier3_4):
                "You cast a random spell from your known spells at the same targets, even if it would not normally be possible."
            case (.result5, .tier3_4): "Two random pieces of your gear disappear forever."
            case (.result6, .tier3_4):
                "You must pass a DC 12 Constitution check or a random stat drops to 3 (-4) until you successfully complete a rest."
            case (.result7, .tier3_4):
                "You open a 30-foot deep sinkhole in the ground with you at the center. You and all near creatures must pass a DC 15 Dexterity check or fall in."
            case (.result8, .tier3_4): "1d4 of your limbs petrify for the next 24 hours."
            case (.result9, .tier3_4):
                "You lose the ability to cast all spells of the same tier until you complete a rest."
            case (.result10, .tier3_4):
                "You must pass a DC 12 Wisdom check or descend into mad raving for 1d10 rounds."
            case (.result11, .tier3_4):
                "You whirl with repulsive energies, drawing the hostility and attacks of all enemies who can see you for the next 1d4 rounds."
            case (.result12, .tier3_4):
                "You have disadvantage on casting spells of the same tier and lower for 10 rounds."
            // Tier 5
            case (.result2, .tier5): "You deal 3d8 damage to yourself and all creatures within near."
            case (.result3, .tier5):
                "An otherworldly blade cuts into your memory. You permanently forget one random spell."
            case (.result4, .tier5):
                "You accidentally summon a hostile grimlow in a space near to you. It persists for 2d4 rounds before disappearing whence it came."
            case (.result5, .tier5):
                "Attacks against you pass through a vile aura, dealing double damage for the next 2d6 rounds."
            case (.result6, .tier5):
                "You open a magic portal to another location, whether on this plane or another. Something dreadful will come through in 1d4 rounds unless you close it with a DC 18 Intelligence check on your turn."
            case (.result7, .tier5):
                "Your spell targets a random creature you can see, even if it would not normally be possible. Each subsequent turn, you must pass a spellcasting check for that spell or you cast it on another random creature in the same way (effect ends on success)."
            case (.result8, .tier5):
                "You lose the ability to cast all spells of a random tier until you complete a rest."
            case (.result9, .tier5):
                "You must pass a DC 15 Wisdom check or fall into mad raving for 1d4 hours."
            case (.result10, .tier5):
                "You must either permanently sacrifice a magic item or the ability to cast a tier 3+ spell you know."
            case (.result11, .tier5):
                "You have disadvantage on casting all spells for the next 10 rounds."
            case (.result12, .tier5):
                "You tear a large hole in the fabric of the universe close to you; the lightless tear grows larger every round."
        }
    }

    /// Roll on the Wizard Mishap table for a given tier.
    /// Returns the d12 roll value(s) and the resulting mishap(s).
    /// On a 1 (Devastation), rolls twice more, rerolling any further 1s.
    static func roll(tier: WizardMishapTier) -> (diceValues: [Int], mishaps: [WizardMishap], isDevastation: Bool) {
        let value = Int.random(in: 1 ... 12)
        if value == 1 {
            // Devastation: roll twice more, rerolling 1s
            var subValues: [Int] = []
            var subMishaps: [WizardMishap] = []
            for _ in 0 ..< 2 {
                var v: Int
                repeat {
                    v = Int.random(in: 1 ... 12)
                } while v == 1
                subValues.append(v)
                subMishaps.append(WizardMishap(rawValue: v)!)
            }
            return (diceValues: [value] + subValues, mishaps: subMishaps, isDevastation: true)
        } else {
            return (diceValues: [value], mishaps: [WizardMishap(rawValue: value)!], isDevastation: false)
        }
    }
}
