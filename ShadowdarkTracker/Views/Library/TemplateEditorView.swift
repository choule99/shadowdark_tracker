import SwiftUI
import ShadowdarkKit

struct TemplateEditorView: View {
    @Environment(TemplateStore.self) private var templateStore
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var kind: CombatantKind = .monster
    @State private var ac = 10
    @State private var maxHP = 10
    @State private var dexMod = 0
    @State private var walkSpeed = 30
    @State private var flySpeed = 0
    @State private var swimSpeed = 0
    @State private var level = 1
    @State private var alignment: ShadowdarkKit.Alignment = .neutral
    @State private var isDarkAdapted = false
    @State private var tags = ""

    // Ability scores
    @State private var str = 10
    @State private var dex = 10
    @State private var con = 10
    @State private var int = 10
    @State private var wis = 10
    @State private var cha = 10

    // Attacks
    @State private var attacks: [Attack] = []
    @State private var newAttackName = ""
    @State private var newAttackBonus = 0
    @State private var newAttackDamage = "1d6"

    // Special Abilities
    @State private var specialAbilities: [SpecialAbility] = []
    @State private var newAbilityName = ""
    @State private var newAbilityDesc = ""
    @State private var newAbilityDice = ""
    @State private var newAbilityDC = 0
    @State private var newAbilityDCAbility: Ability = .str

    // Spells
    @State private var spells: [Spell] = []
    @State private var newSpellName = ""
    @State private var newSpellTier = 1
    @State private var newSpellDC = 0
    @State private var newSpellRange: SpellRange = .near
    @State private var newSpellFocus = false
    @State private var newSpellDesc = ""
    @State private var newSpellEffectName = ""
    @State private var newSpellEffectDice = ""
    @State private var newSpellEffectTrigger: SpellEffectTrigger = .onSuccess
    @State private var pendingSpellEffects: [SpellEffect] = []
    @State private var newSpellDurationValue = 1
    @State private var newSpellDurationType: DurationType = .instant

    var body: some View {
        VStack(spacing: 0) {
            Text("New Template")
                .font(AppFont.heading)
                .padding()

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    // MARK: - Basic
                    EditorSection("Basic") {
                        HStack(spacing: 12) {
                            TextField("Name", text: $name)
                                .textFieldStyle(.roundedBorder)
                                .font(AppFont.body)
                            Picker("", selection: $kind) {
                                Text("Monster").tag(CombatantKind.monster)
                                Text("NPC").tag(CombatantKind.npc)
                            }
                            .labelsHidden()
                            .frame(width: 120)
                        }
                        HStack(spacing: 12) {
                            CompactField("AC", value: $ac)
                            CompactField("HP", value: $maxHP)
                            CompactField("DEX", value: $dexMod)
                            CompactField("LV", value: $level)
                            Picker("", selection: $alignment) {
                                ForEach(ShadowdarkKit.Alignment.allCases, id: \.self) { a in
                                    Text(a.label).tag(a)
                                }
                            }
                            .labelsHidden()
                            .frame(width: 120)
                            Toggle("Dark", isOn: $isDarkAdapted)
                                .toggleStyle(.checkbox)
                                .font(AppFont.label)
                        }
                        TextField("Tags (comma-separated)", text: $tags)
                            .textFieldStyle(.roundedBorder)
                            .font(AppFont.body)
                    }

                    // MARK: - Movement
                    EditorSection("Movement (ft)") {
                        HStack(spacing: 16) {
                            CompactField("Walk", value: $walkSpeed, width: 60)
                            CompactField("Fly", value: $flySpeed, width: 60)
                            CompactField("Swim", value: $swimSpeed, width: 60)
                        }
                    }

                    // MARK: - Ability Scores
                    EditorSection("Ability Scores") {
                        HStack(spacing: 12) {
                            CompactField("STR", value: $str)
                            CompactField("DEX", value: $dex)
                            CompactField("CON", value: $con)
                            CompactField("INT", value: $int)
                            CompactField("WIS", value: $wis)
                            CompactField("CHA", value: $cha)
                        }
                    }

                    // MARK: - Attacks
                    EditorSection("Attacks") {
                        ForEach(attacks) { attack in
                            HStack {
                                Text(attack.name).font(AppFont.labelBold)
                                Text("+\(attack.attackBonus) to hit").font(AppFont.label).foregroundStyle(.secondary)
                                Text(attack.damage.description).font(AppFont.monoSmall)
                                Spacer()
                                Button(role: .destructive) {
                                    attacks.removeAll { $0.id == attack.id }
                                } label: {
                                    Image(systemName: "trash").font(AppFont.small)
                                }
                                .buttonStyle(.plain)
                                .foregroundStyle(.secondary)
                            }
                        }
                        HStack(spacing: 8) {
                            TextField("Name", text: $newAttackName)
                                .textFieldStyle(.roundedBorder)
                                .font(AppFont.body)
                            TextField("+Hit", value: $newAttackBonus, format: .number)
                                .textFieldStyle(.roundedBorder)
                                .font(AppFont.mono)
                                .frame(width: 56)
                            TextField("Dmg", text: $newAttackDamage)
                                .textFieldStyle(.roundedBorder)
                                .font(AppFont.mono)
                                .frame(width: 80)
                            Button("Add") {
                                if let dmg = DiceParser.parse(newAttackDamage) {
                                    attacks.append(Attack(name: newAttackName, attackBonus: newAttackBonus, damage: dmg))
                                    newAttackName = ""
                                    newAttackBonus = 0
                                    newAttackDamage = "1d6"
                                }
                            }
                            .disabled(newAttackName.isEmpty)
                        }
                    }

                    // MARK: - Special Abilities
                    EditorSection("Special Abilities") {
                        ForEach(specialAbilities) { ability in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack {
                                        Text(ability.name).font(AppFont.labelBold)
                                        if let check = ability.abilityCheck {
                                            Text(check.label)
                                                .font(AppFont.small)
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(.blue.opacity(0.2))
                                                .clipShape(Capsule())
                                        }
                                        if let dice = ability.dice {
                                            Text(dice.description)
                                                .font(AppFont.monoSmall)
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(.purple.opacity(0.2))
                                                .clipShape(Capsule())
                                        }
                                    }
                                    if !ability.description.isEmpty {
                                        Text(ability.description)
                                            .font(AppFont.small)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                Spacer()
                                Button(role: .destructive) {
                                    specialAbilities.removeAll { $0.id == ability.id }
                                } label: {
                                    Image(systemName: "trash").font(AppFont.small)
                                }
                                .buttonStyle(.plain)
                                .foregroundStyle(.secondary)
                            }
                        }
                        HStack(spacing: 8) {
                            TextField("Name", text: $newAbilityName)
                                .textFieldStyle(.roundedBorder)
                                .font(AppFont.body)
                            TextField("Dice", text: $newAbilityDice)
                                .textFieldStyle(.roundedBorder)
                                .font(AppFont.mono)
                                .frame(width: 80)
                            TextField("DC", value: $newAbilityDC, format: .number)
                                .textFieldStyle(.roundedBorder)
                                .font(AppFont.mono)
                                .frame(width: 50)
                            Picker("", selection: $newAbilityDCAbility) {
                                ForEach(Ability.allCases, id: \.self) { a in
                                    Text(a.label).tag(a)
                                }
                            }
                            .labelsHidden()
                            .frame(width: 80)
                        }
                        TextField("Description", text: $newAbilityDesc)
                            .textFieldStyle(.roundedBorder)
                            .font(AppFont.body)
                        Button("Add Ability") {
                            let dice = DiceParser.parse(newAbilityDice)
                            let check = newAbilityDC > 0 ? AbilityCheck(dc: newAbilityDC, ability: newAbilityDCAbility) : nil
                            specialAbilities.append(SpecialAbility(
                                name: newAbilityName,
                                description: newAbilityDesc,
                                abilityCheck: check,
                                dice: dice
                            ))
                            newAbilityName = ""
                            newAbilityDesc = ""
                            newAbilityDice = ""
                            newAbilityDC = 0
                        }
                        .disabled(newAbilityName.isEmpty)
                    }

                    // MARK: - Spells
                    EditorSection("Spells") {
                        ForEach(spells) { spell in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack {
                                        Text(spell.name).font(AppFont.labelBold)
                                        Text("T\(spell.tier)")
                                            .font(AppFont.small)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(.blue.opacity(0.2))
                                            .clipShape(Capsule())
                                        Text(spell.range.rawValue).font(AppFont.small).foregroundStyle(.secondary)
                                        Text(spell.duration.label).font(AppFont.small).foregroundStyle(.secondary)
                                        if spell.dc > 0 {
                                            Text("DC \(spell.dc)").font(AppFont.small).foregroundStyle(.secondary)
                                        }
                                        if spell.requiresFocus {
                                            Text("Focus")
                                                .font(AppFont.small)
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(.orange.opacity(0.2))
                                                .clipShape(Capsule())
                                        }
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
                                        Text(spell.description).font(AppFont.small).foregroundStyle(.secondary)
                                    }
                                }
                                Spacer()
                                Button(role: .destructive) {
                                    spells.removeAll { $0.id == spell.id }
                                } label: {
                                    Image(systemName: "trash").font(AppFont.small)
                                }
                                .buttonStyle(.plain)
                                .foregroundStyle(.secondary)
                            }
                        }
                        HStack(spacing: 8) {
                            TextField("Name", text: $newSpellName)
                                .textFieldStyle(.roundedBorder)
                                .font(AppFont.body)
                            TextField("Tier", value: $newSpellTier, format: .number)
                                .textFieldStyle(.roundedBorder)
                                .font(AppFont.mono)
                                .frame(width: 50)
                            TextField("DC", value: $newSpellDC, format: .number)
                                .textFieldStyle(.roundedBorder)
                                .font(AppFont.mono)
                                .frame(width: 50)
                        }
                        HStack(spacing: 8) {
                            Picker("Range", selection: $newSpellRange) {
                                ForEach(SpellRange.allCases, id: \.self) { r in
                                    Text(r.rawValue).tag(r)
                                }
                            }
                            .frame(width: 140)
                            Picker("Duration", selection: $newSpellDurationType) {
                                ForEach(DurationType.allCases, id: \.self) { d in
                                    Text(d.rawValue).tag(d)
                                }
                            }
                            .frame(width: 150)
                            if newSpellDurationType.needsValue {
                                TextField("", value: $newSpellDurationValue, format: .number)
                                    .textFieldStyle(.roundedBorder)
                                    .font(AppFont.mono)
                                    .frame(width: 50)
                            }
                            Toggle("Focus", isOn: $newSpellFocus)
                                .toggleStyle(.checkbox)
                                .font(AppFont.label)
                        }
                        TextField("Description", text: $newSpellDesc)
                            .textFieldStyle(.roundedBorder)
                            .font(AppFont.body)

                        if !pendingSpellEffects.isEmpty {
                            HStack(spacing: 6) {
                                ForEach(pendingSpellEffects) { effect in
                                    Text("\(effect.name): \(effect.dice.description)")
                                        .font(AppFont.monoSmall)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(effect.trigger == .onSuccess ? .green.opacity(0.2) : .red.opacity(0.2))
                                        .clipShape(Capsule())
                                }
                            }
                        }
                        HStack(spacing: 8) {
                            TextField("Effect name", text: $newSpellEffectName)
                                .textFieldStyle(.roundedBorder)
                                .font(AppFont.body)
                            TextField("Dice", text: $newSpellEffectDice)
                                .textFieldStyle(.roundedBorder)
                                .font(AppFont.mono)
                                .frame(width: 80)
                            Picker("", selection: $newSpellEffectTrigger) {
                                Text("On Success").tag(SpellEffectTrigger.onSuccess)
                                Text("On Failure").tag(SpellEffectTrigger.onFailure)
                            }
                            .labelsHidden()
                            .frame(width: 120)
                            Button("+ Effect") {
                                if let dice = DiceParser.parse(newSpellEffectDice), !newSpellEffectName.isEmpty {
                                    pendingSpellEffects.append(SpellEffect(name: newSpellEffectName, dice: dice, trigger: newSpellEffectTrigger))
                                    newSpellEffectName = ""
                                    newSpellEffectDice = ""
                                }
                            }
                            .disabled(newSpellEffectName.isEmpty || newSpellEffectDice.isEmpty)
                        }
                        Button("Add Spell") {
                            let duration = newSpellDurationType.toSpellDuration(value: newSpellDurationValue)
                            spells.append(Spell(
                                name: newSpellName,
                                tier: newSpellTier,
                                dc: newSpellDC,
                                effects: pendingSpellEffects,
                                range: newSpellRange,
                                duration: duration,
                                requiresFocus: newSpellFocus,
                                description: newSpellDesc
                            ))
                            newSpellName = ""
                            newSpellTier = 1
                            newSpellDC = 0
                            newSpellRange = .near
                            newSpellDurationType = .instant
                            newSpellDurationValue = 1
                            newSpellFocus = false
                            newSpellDesc = ""
                            pendingSpellEffects = []
                        }
                        .disabled(newSpellName.isEmpty)
                    }
                }
                .padding()
            }

            Divider()

            HStack {
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Spacer()
                Button("Save") {
                    let scores = AbilityScores(strength: str, dexterity: dex, constitution: con, intelligence: int, wisdom: wis, charisma: cha)
                    let allegiance: Allegiance = kind == .monster ? .enemy : .neutral

                    var movements: [MovementMode] = []
                    if walkSpeed > 0 {
                        movements.append(MovementMode(type: .walk, distance: walkSpeed))
                    }
                    if flySpeed > 0 {
                        movements.append(MovementMode(type: .fly, distance: flySpeed))
                    }
                    if swimSpeed > 0 {
                        movements.append(MovementMode(type: .swim, distance: swimSpeed))
                    }

                    let combatant = Combatant(
                        name: name, kind: kind, allegiance: allegiance,
                        ac: ac, maxHP: maxHP, dexModifier: dexMod,
                        abilityScores: scores, attacks: attacks,
                        spells: spells, specialAbilities: specialAbilities,
                        movements: movements, level: level,
                        alignment: alignment, isDarkAdapted: isDarkAdapted
                    )
                    let tagList = tags.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
                    let template = CombatantTemplate(name: name, kind: kind, combatant: combatant, tags: tagList)
                    try? templateStore.save(template)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(name.isEmpty)
            }
            .padding()
        }
        .frame(minWidth: 700, idealWidth: 750, minHeight: 600, idealHeight: 750)
    }
}

private struct EditorSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(AppFont.heading)
            VStack(alignment: .leading, spacing: 8) {
                content
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 8).fill(.quaternary.opacity(0.5)))
        }
    }
}

private struct CompactField: View {
    let label: String
    @Binding var value: Int
    var width: CGFloat = 50

    init(_ label: String, value: Binding<Int>, width: CGFloat = 50) {
        self.label = label
        self._value = value
        self.width = width
    }

    var body: some View {
        VStack(spacing: 2) {
            Text(label)
                .font(AppFont.labelBold)
                .foregroundStyle(.secondary)
            TextField("", value: $value, format: .number)
                .textFieldStyle(.roundedBorder)
                .font(AppFont.mono)
                .frame(width: width)
                .multilineTextAlignment(.center)
        }
    }
}

private enum DurationType: String, CaseIterable {
    case instant = "Instant"
    case rounds = "Rounds"
    case turns = "Turns"
    case minutes = "Minutes"
    case hours = "Hours"
    case focus = "Focus"

    var needsValue: Bool {
        switch self {
        case .instant, .focus: false
        case .rounds, .turns, .minutes, .hours: true
        }
    }

    func toSpellDuration(value: Int) -> SpellDuration {
        switch self {
        case .instant: .instant
        case .rounds: .rounds(value)
        case .turns: .turns(value)
        case .minutes: .minutes(value)
        case .hours: .hours(value)
        case .focus: .focus
        }
    }
}
