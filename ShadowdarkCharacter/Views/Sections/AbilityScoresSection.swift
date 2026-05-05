import SFSafeSymbols
import ShadowdarkKit
import SwiftUI

struct AbilityScoresSection: View {
    @Binding var character: PlayerCharacter
    @Binding var activeSheet: ActiveSheet?
    @State private var isEditing = false

    var body: some View {
        Section {
            AbilityRow(
                label: "STR",
                score: $character.abilityScores.strength,
                bonus: $character.abilityScores.strengthBonus,
                isEditing: isEditing,
                onTap: { tapAbility("STR", modifier: character.abilityScores.strMod) }
            )
            AbilityRow(
                label: "DEX",
                score: $character.abilityScores.dexterity,
                bonus: $character.abilityScores.dexterityBonus,
                isEditing: isEditing,
                onTap: { tapAbility("DEX", modifier: character.abilityScores.dexMod) }
            )
            AbilityRow(
                label: "CON",
                score: $character.abilityScores.constitution,
                bonus: $character.abilityScores.constitutionBonus,
                isEditing: isEditing,
                onTap: { tapAbility("CON", modifier: character.abilityScores.conMod) }
            )
            AbilityRow(
                label: "INT",
                score: $character.abilityScores.intelligence,
                bonus: $character.abilityScores.intelligenceBonus,
                isEditing: isEditing,
                onTap: { tapAbility("INT", modifier: character.abilityScores.intMod) }
            )
            AbilityRow(
                label: "WIS",
                score: $character.abilityScores.wisdom,
                bonus: $character.abilityScores.wisdomBonus,
                isEditing: isEditing,
                onTap: { tapAbility("WIS", modifier: character.abilityScores.wisMod) }
            )
            AbilityRow(
                label: "CHA",
                score: $character.abilityScores.charisma,
                bonus: $character.abilityScores.charismaBonus,
                isEditing: isEditing,
                onTap: { tapAbility("CHA", modifier: character.abilityScores.chaMod) }
            )
        } header: {
            HStack {
                Text("Ability Scores")
                Spacer()
                Button(isEditing ? "Done" : "Edit") {
                    isEditing.toggle()
                }
                .font(AppFont.body)
                .textCase(nil)
            }
        }
    }

    private func tapAbility(_ label: String, modifier: Int) {
        if !isEditing {
            activeSheet = .abilityCheck(label: label, modifier: modifier)
        }
    }
}

private struct AbilityRow: View {
    let label: String
    @Binding var score: Int
    @Binding var bonus: Int
    let isEditing: Bool
    let onTap: () -> Void

    private var baseModifier: Int {
        AbilityScores.modifier(for: score)
    }

    private var effectiveModifier: Int {
        baseModifier + bonus
    }

    private var modifierText: String {
        effectiveModifier >= 0 ? "+\(effectiveModifier)" : "\(effectiveModifier)"
    }

    var body: some View {
        if isEditing {
            HStack {
                Text(label)
                    .font(AppFont.labelBold)
                    .frame(width: 40, alignment: .leading)
                Stepper("\(score)", value: $score, in: 1 ... 20)
                    .font(AppFont.mono)
                Text(modifierText)
                    .font(AppFont.monoBold)
                    .foregroundStyle(effectiveModifier > 0 ? .green : effectiveModifier < 0 ? .red : .secondary)
                    .frame(width: 36, alignment: .trailing)
            }
            HStack {
                Spacer().frame(width: 40)
                Text("Mod bonus")
                    .font(AppFont.small)
                    .foregroundStyle(.secondary)
                Spacer()
                Button { bonus -= 1 } label: {
                    Image(systemSymbol: .minusCircle)
                }
                .disabled(bonus <= -10)
                Text("\(bonus >= 0 ? "+\(bonus)" : "\(bonus)")")
                    .font(AppFont.mono)
                    .frame(width: 36, alignment: .center)
                Button { bonus += 1 } label: {
                    Image(systemSymbol: .plusCircle)
                }
                .disabled(bonus >= 10)
            }
            .buttonStyle(.borderless)
            .font(AppFont.body)
        } else {
            HStack {
                Text(label)
                    .font(AppFont.labelBold)
                    .frame(width: 40, alignment: .leading)
                Text("\(score)")
                    .font(AppFont.mono)
                Spacer()
                Text(modifierText)
                    .font(AppFont.monoBold)
                    .foregroundStyle(effectiveModifier > 0 ? .green : effectiveModifier < 0 ? .red : .secondary)
                if bonus != 0 {
                    Text("(\(bonus >= 0 ? "+\(bonus)" : "\(bonus)"))")
                        .font(AppFont.monoSmall)
                        .foregroundStyle(.secondary)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { onTap() }
        }
    }
}
