import ShadowdarkKit
import SwiftUI

struct TalentsSection: View {
    @Binding var character: PlayerCharacter
    @Binding var activeSheet: ActiveSheet?
    @State private var isEditing = false

    var body: some View {
        Section {
            ForEach($character.talents) { $talent in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack {
                            Text(talent.name).font(AppFont.bodyBold)
                            if let dice = talent.dice {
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
                    Spacer()
                    if let max = talent.maxCharges {
                        Stepper(
                            "\(talent.currentCharges)/\(max)",
                            value: $talent.currentCharges,
                            in: 0 ... max
                        )
                        .font(AppFont.mono)
                        .fixedSize()
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    if isEditing {
                        activeSheet = .editTalent(talent)
                    } else {
                        tapTalent($talent)
                    }
                }
            }
            .onDelete { indices in
                if isEditing {
                    character.talents.remove(atOffsets: indices)
                }
            }

            if isEditing || character.talents.isEmpty {
                Button("Add Talent") { activeSheet = .addTalent }
                    .font(AppFont.body)
            }
        } header: {
            HStack {
                Text("Talents (\(character.talents.count))")
                Spacer()
                if !character.talents.isEmpty {
                    Button(isEditing ? "Done" : "Edit") {
                        isEditing.toggle()
                    }
                    .font(AppFont.body)
                    .textCase(nil)
                }
            }
        }
    }

    private func tapTalent(_ talent: Binding<Talent>) {
        guard let dice = talent.wrappedValue.dice else {
            return
        }
        if talent.wrappedValue.maxCharges != nil {
            guard talent.wrappedValue.currentCharges > 0 else {
                return
            }
            talent.wrappedValue.currentCharges -= 1
        }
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
        activeSheet = .rollTalent(result: RollResult(title: talent.wrappedValue.name, rolls: [detail]), dice: dice)
    }
}

struct AddTalentSheet: View {
    let onAdd: (Talent) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var desc = ""
    @State private var diceText = ""
    @State private var hasCharges = false
    @State private var maxCharges = 3

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $name)
                    .font(AppFont.body)
                TextField("Description", text: $desc, axis: .vertical)
                    .font(AppFont.body)
                    .lineLimit(2 ... 4)
                HStack {
                    Text("Dice").font(AppFont.label)
                    Spacer()
                    TextField("e.g. 2d6", text: $diceText)
                        .font(AppFont.mono)
                        .frame(width: 80)
                        .multilineTextAlignment(.trailing)
                }
                Toggle("Limited uses", isOn: $hasCharges)
                    .font(AppFont.body)
                if hasCharges {
                    Stepper("Max charges: \(maxCharges)", value: $maxCharges, in: 1 ... 20)
                        .font(AppFont.mono)
                }
            }
            .navigationTitle("Add Talent")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        guard !name.isEmpty else {
                            return
                        }
                        let talent = Talent(
                            name: name,
                            description: desc,
                            dice: DiceParser.parse(diceText),
                            maxCharges: hasCharges ? maxCharges : nil
                        )
                        onAdd(talent)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

struct EditTalentSheet: View {
    let talent: Talent
    let onSave: (Talent) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    @State private var desc: String
    @State private var diceText: String
    @State private var hasCharges: Bool
    @State private var maxCharges: Int

    init(talent: Talent, onSave: @escaping (Talent) -> Void) {
        self.talent = talent
        self.onSave = onSave
        _name = State(initialValue: talent.name)
        _desc = State(initialValue: talent.description)
        _diceText = State(initialValue: talent.dice?.description ?? "")
        _hasCharges = State(initialValue: talent.maxCharges != nil)
        _maxCharges = State(initialValue: talent.maxCharges ?? 3)
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $name)
                    .font(AppFont.body)
                TextField("Description", text: $desc, axis: .vertical)
                    .font(AppFont.body)
                    .lineLimit(2 ... 4)
                HStack {
                    Text("Dice").font(AppFont.label)
                    Spacer()
                    TextField("e.g. 2d6", text: $diceText)
                        .font(AppFont.mono)
                        .frame(width: 80)
                        .multilineTextAlignment(.trailing)
                }
                Toggle("Limited uses", isOn: $hasCharges)
                    .font(AppFont.body)
                if hasCharges {
                    Stepper("Max charges: \(maxCharges)", value: $maxCharges, in: 1 ... 20)
                        .font(AppFont.mono)
                }
            }
            .navigationTitle("Edit Talent")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard !name.isEmpty else {
                            return
                        }
                        var updated = talent
                        updated.name = name
                        updated.description = desc
                        updated.dice = DiceParser.parse(diceText)
                        let newMax = hasCharges ? maxCharges : nil
                        if newMax != talent.maxCharges {
                            updated.maxCharges = newMax
                            updated.currentCharges = newMax ?? 0
                        }
                        onSave(updated)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
