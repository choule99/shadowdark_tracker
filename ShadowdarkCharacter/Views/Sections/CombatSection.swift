import SFSafeSymbols
import ShadowdarkKit
import SwiftUI

struct CombatSection: View {
    @Binding var character: PlayerCharacter
    @State private var hpDelta = 1

    var body: some View {
        Section("Combat") {
            HStack {
                Text("HP").font(AppFont.label)
                Spacer()
                TextField("Current", value: $character.currentHP, format: .number)
                    .keyboardType(.numberPad)
                    .font(AppFont.mono)
                    .frame(width: 50)
                    .multilineTextAlignment(.center)
                Text("/").font(AppFont.label)
                TextField("Max", value: $character.maxHP, format: .number)
                    .keyboardType(.numberPad)
                    .font(AppFont.mono)
                    .frame(width: 50)
                    .multilineTextAlignment(.center)
            }

            HStack {
                Stepper("\(hpDelta)", value: $hpDelta, in: 1 ... 999)
                    .font(AppFont.mono)
                Button("Heal") {
                    character.currentHP = min(character.currentHP + hpDelta, character.maxHP)
                }
                .font(AppFont.body)
                Button("Damage") {
                    character.currentHP = max(character.currentHP - hpDelta, 0)
                }
                .font(AppFont.body)
                .foregroundStyle(.red)
            }
            .buttonStyle(.borderless)

            HStack {
                Text("AC").font(AppFont.label)
                Spacer()
                Stepper("\(character.ac)", value: $character.ac, in: 0 ... 30)
                    .font(AppFont.mono)
            }

            Toggle("Luck Token", isOn: $character.hasLuckToken)
                .font(AppFont.body)

            // Conditions
            DisclosureGroup("Conditions (\(character.conditions.count))") {
                ForEach(Condition.allCases, id: \.self) { condition in
                    Toggle(condition.label, isOn: Binding(
                        get: { character.conditions.contains(condition) },
                        set: { on in
                            if on {
                                character.conditions.insert(condition)
                            } else {
                                character.conditions.remove(condition)
                            }
                        }
                    ))
                    .font(AppFont.body)
                }
            }
            .font(AppFont.body)

            // Movements
            DisclosureGroup("Movement") {
                ForEach($character.movements) { $movement in
                    HStack {
                        Picker("", selection: $movement.type) {
                            ForEach(MovementType.allCases, id: \.self) { type in
                                Text(type.label).tag(type)
                            }
                        }
                        .labelsHidden()
                        Stepper("\(movement.distance) ft", value: $movement.distance, in: 5 ... 120, step: 5)
                            .font(AppFont.mono)
                    }
                }
                .onDelete { indices in
                    character.movements.remove(atOffsets: indices)
                }
                Button("Add Movement") {
                    character.movements.append(MovementMode(type: .walk, distance: 30))
                }
                .font(AppFont.body)
            }
            .font(AppFont.body)
        }
    }
}

struct AttacksSection: View {
    @Binding var character: PlayerCharacter
    @Binding var activeSheet: ActiveSheet?
    @State private var isEditing = false
    @State private var newAttackName = ""
    @State private var newAttackBonus = 0
    @State private var newAttackDamage = "1d6"

    var body: some View {
        Section {
            ForEach(character.attacks) { attack in
                VStack(alignment: .leading, spacing: 2) {
                    Text(attack.name).font(AppFont.bodyBold)
                    HStack {
                        Text("+\(attack.attackBonus) to hit")
                            .font(AppFont.monoSmall)
                            .foregroundStyle(.secondary)
                        Text(attack.damage.description)
                            .font(AppFont.monoSmall)
                            .foregroundStyle(.secondary)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    if isEditing {
                        activeSheet = .editAttack(attack)
                    } else {
                        activeSheet = .rollAttack(attack)
                    }
                }
            }
            .onDelete { indices in
                if isEditing {
                    character.attacks.remove(atOffsets: indices)
                }
            }

            if isEditing {
                HStack {
                    TextField("Name", text: $newAttackName)
                        .font(AppFont.body)
                    TextField("+Hit", value: $newAttackBonus, format: .number)
                        .keyboardType(.numberPad)
                        .font(AppFont.mono)
                        .frame(width: 50)
                    TextField("Dmg", text: $newAttackDamage)
                        .font(AppFont.mono)
                        .frame(width: 60)
                    Button("Add") {
                        if let dmg = DiceParser.parse(newAttackDamage), !newAttackName.isEmpty {
                            character.attacks.append(Attack(name: newAttackName, attackBonus: newAttackBonus, damage: dmg))
                            newAttackName = ""
                            newAttackBonus = 0
                            newAttackDamage = "1d6"
                        }
                    }
                    .disabled(newAttackName.isEmpty)
                }
                .buttonStyle(.borderless)
            }
        } header: {
            HStack {
                Text("Attacks (\(character.attacks.count))")
                Spacer()
                Button(isEditing ? "Done" : "Edit") {
                    isEditing.toggle()
                }
                .font(AppFont.body)
                .textCase(nil)
            }
        }
    }
}

struct AttackRollSheet: View {
    let attack: Attack
    var onRoll: ((RollResult) -> Void)?
    var hasLuckToken: Bool = false
    var onUseLuck: (() -> Void)?
    @Environment(\.dismiss) private var dismiss
    @State private var rollResult: RollResult?
    @State private var usedLuck = false
    @State private var lastMode: RollMode = .normal
    @State private var damageDice: String
    @State private var attackBonus: Int

    init(attack: Attack, onRoll: ((RollResult) -> Void)? = nil, hasLuckToken: Bool = false, onUseLuck: (() -> Void)? = nil) {
        self.attack = attack
        self.onRoll = onRoll
        self.hasLuckToken = hasLuckToken
        self.onUseLuck = onUseLuck
        _damageDice = State(initialValue: attack.damage.description)
        _attackBonus = State(initialValue: attack.attackBonus)
    }

    private var parsedDamage: DiceExpression? {
        DiceParser.parse(damageDice)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text(attack.name)
                    .font(AppFont.title)

                if let result = rollResult {
                    ForEach(Array(result.rolls.enumerated()), id: \.offset) { _, detail in
                        rollDetailView(detail)
                    }
                    if hasLuckToken, !usedLuck {
                        Button {
                            usedLuck = true
                            onUseLuck?()
                            roll(mode: lastMode)
                        } label: {
                            Label("Re-roll (Luck)", systemSymbol: .sparkles)
                                .font(AppFont.body)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .tint(.orange)
                    }
                } else {
                    HStack {
                        Text("To Hit")
                            .font(AppFont.label)
                        Spacer()
                        Stepper(attackBonus >= 0 ? "+\(attackBonus)" : "\(attackBonus)", value: $attackBonus, in: -10 ... 30)
                            .font(AppFont.mono)
                    }
                    .padding(.horizontal)

                    HStack {
                        Text("Damage")
                            .font(AppFont.label)
                        Spacer()
                        TextField("e.g. 1d8+2", text: $damageDice)
                            .font(AppFont.mono)
                            .frame(width: 100)
                            .multilineTextAlignment(.trailing)
                    }
                    .padding(.horizontal)

                    Divider()

                    Button { roll(mode: .normal) } label: {
                        Text("Normal")
                            .font(AppFont.body)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .disabled(parsedDamage == nil)

                    Button { roll(mode: .advantage) } label: {
                        Text("Advantage")
                            .font(AppFont.body)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(.green)
                    .disabled(parsedDamage == nil)

                    Button { roll(mode: .disadvantage) } label: {
                        Text("Disadvantage")
                            .font(AppFont.body)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(.red)
                    .disabled(parsedDamage == nil)
                }

                Spacer()
            }
            .padding()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func rollDetailView(_ detail: RollDetail) -> some View {
        VStack(spacing: 8) {
            Text(detail.label)
                .font(AppFont.label)
                .foregroundStyle(.secondary)

            HStack(spacing: 6) {
                ForEach(Array(detail.diceValues.enumerated()), id: \.offset) { _, value in
                    Text("\(value)")
                        .font(AppFont.monoBold)
                        .frame(width: 36, height: 36)
                        .background(detail.isNat20 ? .green : detail.isNat1 ? .red : .secondary.opacity(0.2))
                        .foregroundStyle(detail.isNat20 || detail.isNat1 ? .white : .primary)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }

                if detail.modifier != 0 {
                    Text(detail.modifier > 0 ? "+\(detail.modifier)" : "\(detail.modifier)")
                        .font(AppFont.mono)
                        .foregroundStyle(.secondary)
                }
            }

            Text("\(detail.total)")
                .font(.system(size: 32, weight: .bold, design: .monospaced))
                .foregroundStyle(detail.isNat20 ? .green : detail.isNat1 ? .red : .primary)

            if detail.isNat20 {
                Text("NAT 20!")
                    .font(AppFont.smallBold)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(.green)
                    .clipShape(Capsule())
            } else if detail.isNat1 {
                Text("NAT 1")
                    .font(AppFont.smallBold)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(.red)
                    .clipShape(Capsule())
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(.quaternary.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func roll(mode: RollMode) {
        lastMode = mode
        let hit = DiceRoller.rollD20(modifier: attackBonus, mode: mode)
        var rolls: [RollDetail] = []

        var toHit = RollDetail(
            label: "To Hit",
            diceValues: hit.values,
            modifier: attackBonus,
            total: hit.total,
            isNat20: hit.isNat20,
            isNat1: hit.isNat1,
            succeeded: nil
        )
        toHit.mode = mode
        rolls.append(toHit)

        let baseDamage = parsedDamage ?? attack.damage
        let damageExpr: DiceExpression = if hit.isNat20 {
            DiceExpression(count: baseDamage.count * 2, sides: baseDamage.sides, modifier: baseDamage.modifier)
        } else {
            baseDamage
        }
        let dmg = DiceRoller.roll(damageExpr)

        rolls.append(RollDetail(
            label: hit.isNat20 ? "Damage (CRIT)" : "Damage",
            diceValues: dmg.values,
            modifier: damageExpr.modifier,
            total: dmg.total,
            isNat20: false,
            isNat1: false,
            succeeded: nil
        ))

        let result = RollResult(title: attack.name, rolls: rolls)
        rollResult = result
        onRoll?(result)
    }
}

struct EditAttackSheet: View {
    let attack: Attack
    let onSave: (Attack) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    @State private var attackBonus: Int
    @State private var damageText: String

    init(attack: Attack, onSave: @escaping (Attack) -> Void) {
        self.attack = attack
        self.onSave = onSave
        _name = State(initialValue: attack.name)
        _attackBonus = State(initialValue: attack.attackBonus)
        _damageText = State(initialValue: attack.damage.description)
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $name)
                    .font(AppFont.body)
                HStack {
                    Text("Attack Bonus").font(AppFont.label)
                    Spacer()
                    TextField("+Hit", value: $attackBonus, format: .number)
                        .keyboardType(.numberPad)
                        .font(AppFont.mono)
                        .frame(width: 60)
                        .multilineTextAlignment(.trailing)
                }
                HStack {
                    Text("Damage").font(AppFont.label)
                    Spacer()
                    TextField("Dice", text: $damageText)
                        .font(AppFont.mono)
                        .frame(width: 80)
                        .multilineTextAlignment(.trailing)
                }
            }
            .navigationTitle("Edit Attack")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard !name.isEmpty, let dmg = DiceParser.parse(damageText) else {
                            return
                        }
                        var updated = attack
                        updated.name = name
                        updated.attackBonus = attackBonus
                        updated.damage = dmg
                        onSave(updated)
                        dismiss()
                    }
                    .disabled(name.isEmpty || DiceParser.parse(damageText) == nil)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
