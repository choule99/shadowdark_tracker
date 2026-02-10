import SwiftUI
import ShadowdarkKit

struct TalentsSection: View {
    @Binding var character: PlayerCharacter
    @State private var newTalentName = ""
    @State private var newTalentDesc = ""
    @State private var newTalentDice = ""
    @State private var rollResult: RollResult?

    var body: some View {
        Section("Talents (\(character.talents.count))") {
            ForEach(character.talents) { talent in
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text(talent.name).font(AppFont.bodyBold)
                        if let dice = talent.dice {
                            Spacer()
                            Text(dice.description)
                                .font(AppFont.monoSmall)
                                .foregroundStyle(.secondary)
                        }
                    }
                    if !talent.description.isEmpty {
                        Text(talent.description)
                            .font(AppFont.small)
                            .foregroundStyle(.secondary)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    if let dice = talent.dice { rollTalent(talent, dice: dice) }
                }
            }
            .onDelete { indices in
                character.talents.remove(atOffsets: indices)
            }

            HStack {
                TextField("Name", text: $newTalentName).font(AppFont.body)
                TextField("Dice", text: $newTalentDice)
                    .font(AppFont.mono)
                    .frame(width: 70)
                Button("Add") {
                    guard !newTalentName.isEmpty else { return }
                    let dice = DiceParser.parse(newTalentDice)
                    character.talents.append(Talent(name: newTalentName, description: newTalentDesc, dice: dice))
                    newTalentName = ""
                    newTalentDesc = ""
                    newTalentDice = ""
                }
                .disabled(newTalentName.isEmpty)
            }
            if !newTalentName.isEmpty {
                TextField("Description", text: $newTalentDesc).font(AppFont.body)
            }
        }
        .sheet(item: $rollResult) { result in
            RollResultSheet(result: result)
        }
    }

    private func rollTalent(_ talent: Talent, dice: DiceExpression) {
        let roll = DiceRoller.roll(dice)
        let detail = RollDetail(
            label: dice.description,
            diceValues: roll.values,
            modifier: dice.modifier,
            total: roll.total,
            isNat20: false,
            isNat1: false,
            succeeded: nil
        )
        rollResult = RollResult(title: talent.name, rolls: [detail])
    }
}
