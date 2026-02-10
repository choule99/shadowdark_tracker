import SwiftUI
import ShadowdarkKit

struct AbilityScoresSection: View {
    @Binding var character: PlayerCharacter

    var body: some View {
        Section("Ability Scores") {
            AbilityRow(label: "STR", score: $character.abilityScores.strength)
            AbilityRow(label: "DEX", score: $character.abilityScores.dexterity)
            AbilityRow(label: "CON", score: $character.abilityScores.constitution)
            AbilityRow(label: "INT", score: $character.abilityScores.intelligence)
            AbilityRow(label: "WIS", score: $character.abilityScores.wisdom)
            AbilityRow(label: "CHA", score: $character.abilityScores.charisma)
        }
    }
}

private struct AbilityRow: View {
    let label: String
    @Binding var score: Int

    private var modifier: Int {
        AbilityScores.modifier(for: score)
    }

    private var modifierText: String {
        modifier >= 0 ? "+\(modifier)" : "\(modifier)"
    }

    var body: some View {
        HStack {
            Text(label)
                .font(AppFont.labelBold)
                .frame(width: 40, alignment: .leading)
            Stepper("\(score)", value: $score, in: 1...20)
                .font(AppFont.mono)
            Text(modifierText)
                .font(AppFont.monoBold)
                .foregroundStyle(modifier > 0 ? .green : modifier < 0 ? .red : .secondary)
                .frame(width: 36, alignment: .trailing)
        }
    }
}
