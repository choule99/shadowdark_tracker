import SwiftUI
import ShadowdarkKit

struct SpellsSection: View {
    @Binding var character: PlayerCharacter
    @State private var newSpellName = ""
    @State private var newSpellTier = 1
    @State private var newSpellDC = 11
    @State private var newSpellRange: SpellRange = .near
    @State private var newSpellDesc = ""
    @State private var rollResult: RollResult?

    var body: some View {
        Section("Spells (\(character.spells.count))") {
            ForEach(character.spells) { spell in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(spell.name).font(AppFont.bodyBold)
                        Spacer()
                        Text("T\(spell.tier)")
                            .font(AppFont.small)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.blue.opacity(0.2))
                            .clipShape(Capsule())
                    }
                    HStack(spacing: 8) {
                        if spell.dc > 0 {
                            Text("DC \(spell.dc)")
                                .font(AppFont.monoSmall)
                                .foregroundStyle(.secondary)
                        }
                        Text(spell.range.rawValue)
                            .font(AppFont.small)
                            .foregroundStyle(.secondary)
                        Text(spell.duration.label)
                            .font(AppFont.small)
                            .foregroundStyle(.secondary)
                    }
                    if !spell.description.isEmpty {
                        Text(spell.description)
                            .font(AppFont.small)
                            .foregroundStyle(.secondary)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    if spell.dc > 0 { rollSpellCheck(spell) }
                }
            }
            .onDelete { indices in
                character.spells.remove(atOffsets: indices)
            }

            DisclosureGroup("Add Spell") {
                TextField("Name", text: $newSpellName).font(AppFont.body)
                HStack {
                    Text("Tier").font(AppFont.label)
                    Stepper("\(newSpellTier)", value: $newSpellTier, in: 1...5).font(AppFont.mono)
                }
                HStack {
                    Text("DC").font(AppFont.label)
                    Stepper("\(newSpellDC)", value: $newSpellDC, in: 0...20).font(AppFont.mono)
                }
                Picker("Range", selection: $newSpellRange) {
                    ForEach(SpellRange.allCases, id: \.self) { r in
                        Text(r.rawValue).tag(r)
                    }
                }.font(AppFont.body)
                TextField("Description", text: $newSpellDesc).font(AppFont.body)
                Button("Add Spell") {
                    guard !newSpellName.isEmpty else { return }
                    character.spells.append(Spell(
                        name: newSpellName,
                        tier: newSpellTier,
                        dc: newSpellDC,
                        range: newSpellRange,
                        description: newSpellDesc
                    ))
                    newSpellName = ""
                    newSpellTier = 1
                    newSpellDC = 11
                    newSpellRange = .near
                    newSpellDesc = ""
                }
                .disabled(newSpellName.isEmpty)
            }
            .font(AppFont.body)
        }
        .sheet(item: $rollResult) { result in
            RollResultSheet(result: result)
        }
    }

    private func rollSpellCheck(_ spell: Spell) {
        let check = DiceRoller.rollD20(modifier: 0)
        let succeeded = check.total >= spell.dc
        var rolls: [RollDetail] = []

        rolls.append(RollDetail(
            label: "Spell Check (DC \(spell.dc))",
            diceValues: check.values,
            modifier: 0,
            total: check.total,
            isNat20: check.isNat20,
            isNat1: check.isNat1,
            succeeded: succeeded
        ))

        if succeeded {
            for effect in spell.effects where effect.trigger == .onSuccess {
                let effectRoll = DiceRoller.roll(effect.dice)
                rolls.append(RollDetail(
                    label: effect.name,
                    diceValues: effectRoll.values,
                    modifier: effect.dice.modifier,
                    total: effectRoll.total,
                    isNat20: false,
                    isNat1: false,
                    succeeded: nil
                ))
            }
        } else {
            for effect in spell.effects where effect.trigger == .onFailure {
                let effectRoll = DiceRoller.roll(effect.dice)
                rolls.append(RollDetail(
                    label: effect.name,
                    diceValues: effectRoll.values,
                    modifier: effect.dice.modifier,
                    total: effectRoll.total,
                    isNat20: false,
                    isNat1: false,
                    succeeded: nil
                ))
            }
        }

        rollResult = RollResult(title: spell.name, rolls: rolls)
    }
}
