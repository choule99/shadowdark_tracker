import SwiftUI
import ShadowdarkKit

struct CombatSection: View {
    @Binding var character: PlayerCharacter
    @State private var newAttackName = ""
    @State private var newAttackBonus = 0
    @State private var newAttackDamage = "1d6"
    @State private var rollResult: RollResult?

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
                Text("AC").font(AppFont.label)
                Spacer()
                Stepper("\(character.ac)", value: $character.ac, in: 0...30)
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
                            if on { character.conditions.insert(condition) }
                            else { character.conditions.remove(condition) }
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
                        Stepper("\(movement.distance) ft", value: $movement.distance, in: 5...120, step: 5)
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

            // Attacks
            DisclosureGroup("Attacks (\(character.attacks.count))") {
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
                    .onTapGesture { rollAttack(attack) }
                }
                .onDelete { indices in
                    character.attacks.remove(atOffsets: indices)
                }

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
            }
            .font(AppFont.body)
        }
        .sheet(item: $rollResult) { result in
            RollResultSheet(result: result)
        }
    }

    private func rollAttack(_ attack: Attack) {
        let hit = DiceRoller.rollD20(modifier: attack.attackBonus)
        var rolls: [RollDetail] = []

        rolls.append(RollDetail(
            label: "To Hit",
            diceValues: hit.values,
            modifier: attack.attackBonus,
            total: hit.total,
            isNat20: hit.isNat20,
            isNat1: hit.isNat1,
            succeeded: nil
        ))

        let damageExpr: DiceExpression
        if hit.isNat20 {
            damageExpr = DiceExpression(count: attack.damage.count * 2, sides: attack.damage.sides, modifier: attack.damage.modifier)
        } else {
            damageExpr = attack.damage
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

        rollResult = RollResult(title: attack.name, rolls: rolls)
    }
}
