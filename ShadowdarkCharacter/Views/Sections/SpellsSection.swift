import ShadowdarkKit
import SwiftUI

struct SpellsSection: View {
    @Binding var character: PlayerCharacter
    @Binding var activeSheet: ActiveSheet?
    @State private var isEditing = false

    var body: some View {
        Section {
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
                        Text("DC \(spell.dc)")
                            .font(AppFont.monoSmall)
                            .foregroundStyle(.secondary)
                        Text(spell.range.rawValue)
                            .font(AppFont.small)
                            .foregroundStyle(.secondary)
                        Text(spell.duration.label)
                            .font(AppFont.small)
                            .foregroundStyle(.secondary)
                    }
                    if !spell.effects.isEmpty {
                        HStack(spacing: 6) {
                            ForEach(spell.effects) { effect in
                                Text("\(effect.name): \(effect.dice.description)")
                                    .font(AppFont.monoSmall)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(effect.trigger == .onSuccess ? .green.opacity(0.2) : .red.opacity(0.2))
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    if !spell.description.isEmpty {
                        Text(spell.description)
                            .font(AppFont.small)
                            .foregroundStyle(.secondary)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    if isEditing {
                        activeSheet = .editSpell(spell)
                    } else {
                        let modifier = character.characterClass.spellcastingModifier(for: character.abilityScores) ?? 0
                        let label = character.characterClass.spellcastingAbilityLabel
                        activeSheet = .castSpell(spell: spell, modifier: modifier, abilityLabel: label)
                    }
                }
            }
            .onDelete { indices in
                if isEditing {
                    character.spells.remove(atOffsets: indices)
                }
            }

            if isEditing || character.spells.isEmpty {
                Button("Add Spell") { activeSheet = .addSpell }
                    .font(AppFont.body)
            }
        } header: {
            HStack {
                Text("Spells (\(character.spells.count))")
                Spacer()
                if !character.spells.isEmpty {
                    Button(isEditing ? "Done" : "Edit") {
                        isEditing.toggle()
                    }
                    .font(AppFont.body)
                    .textCase(nil)
                }
            }
        }
    }
}

struct AddSpellSheet: View {
    let onAdd: (Spell) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var tier = 1
    @State private var range: SpellRange = .near
    @State private var desc = ""
    @State private var effects: [SpellEffect] = []
    @State private var newEffectName = ""
    @State private var newEffectDice = ""
    @State private var newEffectTrigger: SpellEffectTrigger = .onSuccess

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $name)
                    .font(AppFont.body)
                HStack {
                    Text("Tier").font(AppFont.label)
                    Stepper("\(tier)", value: $tier, in: 1 ... 5)
                        .font(AppFont.mono)
                }
                HStack {
                    Text("DC").font(AppFont.label)
                    Spacer()
                    Text("\(10 + tier)")
                        .font(AppFont.mono)
                        .foregroundStyle(.secondary)
                }
                Picker("Range", selection: $range) {
                    ForEach(SpellRange.allCases, id: \.self) { r in
                        Text(r.rawValue).tag(r)
                    }
                }
                .font(AppFont.body)
                TextField("Description", text: $desc, axis: .vertical)
                    .font(AppFont.body)
                    .lineLimit(3 ... 6)

                Section("Effects") {
                    ForEach(effects) { effect in
                        HStack {
                            Text(effect.name).font(AppFont.label)
                            Text(effect.dice.description).font(AppFont.monoSmall)
                            Spacer()
                            Text(effect.trigger.label)
                                .font(AppFont.small)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .onDelete { indices in
                        effects.remove(atOffsets: indices)
                    }

                    HStack(spacing: 8) {
                        TextField("Name", text: $newEffectName)
                            .font(AppFont.body)
                        TextField("Dice", text: $newEffectDice)
                            .font(AppFont.mono)
                            .frame(width: 80)
                        Picker("", selection: $newEffectTrigger) {
                            ForEach(SpellEffectTrigger.allCases, id: \.self) { t in
                                Text(t.label).tag(t)
                            }
                        }
                        .labelsHidden()
                        .frame(width: 110)
                        Button("Add") {
                            if let dice = DiceParser.parse(newEffectDice), !newEffectName.isEmpty {
                                effects.append(SpellEffect(name: newEffectName, dice: dice, trigger: newEffectTrigger))
                                newEffectName = ""
                                newEffectDice = ""
                            }
                        }
                        .buttonStyle(.borderless)
                        .disabled(newEffectName.isEmpty || newEffectDice.isEmpty)
                    }
                }
            }
            .navigationTitle("Add Spell")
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
                        let spell = Spell(
                            name: name,
                            tier: tier,
                            effects: effects,
                            range: range,
                            description: desc
                        )
                        onAdd(spell)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

struct EditSpellSheet: View {
    let spell: Spell
    let onSave: (Spell) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    @State private var tier: Int
    @State private var range: SpellRange
    @State private var desc: String
    @State private var effects: [SpellEffect]
    @State private var newEffectName = ""
    @State private var newEffectDice = ""
    @State private var newEffectTrigger: SpellEffectTrigger = .onSuccess

    init(spell: Spell, onSave: @escaping (Spell) -> Void) {
        self.spell = spell
        self.onSave = onSave
        _name = State(initialValue: spell.name)
        _tier = State(initialValue: spell.tier)
        _range = State(initialValue: spell.range)
        _desc = State(initialValue: spell.description)
        _effects = State(initialValue: spell.effects)
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $name)
                    .font(AppFont.body)
                HStack {
                    Text("Tier").font(AppFont.label)
                    Stepper("\(tier)", value: $tier, in: 1 ... 5)
                        .font(AppFont.mono)
                }
                HStack {
                    Text("DC").font(AppFont.label)
                    Spacer()
                    Text("\(10 + tier)")
                        .font(AppFont.mono)
                        .foregroundStyle(.secondary)
                }
                Picker("Range", selection: $range) {
                    ForEach(SpellRange.allCases, id: \.self) { r in
                        Text(r.rawValue).tag(r)
                    }
                }
                .font(AppFont.body)
                TextField("Description", text: $desc, axis: .vertical)
                    .font(AppFont.body)
                    .lineLimit(3 ... 6)

                Section("Effects") {
                    ForEach(effects) { effect in
                        HStack {
                            Text(effect.name).font(AppFont.label)
                            Text(effect.dice.description).font(AppFont.monoSmall)
                            Spacer()
                            Text(effect.trigger.label)
                                .font(AppFont.small)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .onDelete { indices in
                        effects.remove(atOffsets: indices)
                    }

                    HStack(spacing: 8) {
                        TextField("Name", text: $newEffectName)
                            .font(AppFont.body)
                        TextField("Dice", text: $newEffectDice)
                            .font(AppFont.mono)
                            .frame(width: 80)
                        Picker("", selection: $newEffectTrigger) {
                            ForEach(SpellEffectTrigger.allCases, id: \.self) { t in
                                Text(t.label).tag(t)
                            }
                        }
                        .labelsHidden()
                        .frame(width: 110)
                        Button("Add") {
                            if let dice = DiceParser.parse(newEffectDice), !newEffectName.isEmpty {
                                effects.append(SpellEffect(name: newEffectName, dice: dice, trigger: newEffectTrigger))
                                newEffectName = ""
                                newEffectDice = ""
                            }
                        }
                        .buttonStyle(.borderless)
                        .disabled(newEffectName.isEmpty || newEffectDice.isEmpty)
                    }
                }
            }
            .navigationTitle("Edit Spell")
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
                        var updated = spell
                        updated.name = name
                        updated.tier = tier
                        updated.range = range
                        updated.description = desc
                        updated.effects = effects
                        onSave(updated)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
