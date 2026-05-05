import SFSafeSymbols
import ShadowdarkKit
import SwiftUI

struct SpellCastSheet: View {
    let spell: Spell
    let baseModifier: Int
    let abilityLabel: String?
    var onRoll: ((RollResult) -> Void)?
    var hasLuckToken: Bool = false
    var onUseLuck: (() -> Void)?
    @Environment(\.dismiss) private var dismiss
    @State private var extraModifier = 0
    @State private var rollResult: RollResult?
    @State private var usedLuck = false
    @State private var lastMode: RollMode = .normal
    @State private var effectDiceTexts: [UUID: String] = [:]

    private var totalModifier: Int {
        baseModifier + extraModifier
    }

    private func effectDice(for effect: SpellEffect) -> String {
        effectDiceTexts[effect.id] ?? effect.dice.description
    }

    private func effectDiceBinding(for effect: SpellEffect) -> Binding<String> {
        Binding(
            get: { effectDice(for: effect) },
            set: { effectDiceTexts[effect.id] = $0 }
        )
    }

    private var modifierText: String {
        totalModifier >= 0 ? "+\(totalModifier)" : "\(totalModifier)"
    }

    var body: some View {
        NavigationStack {
            if let result = rollResult {
                ScrollView {
                    VStack(spacing: 10) {
                        HStack(spacing: 8) {
                            Text(spell.name)
                                .font(AppFont.bodyBold)
                            Text("T\(spell.tier)")
                                .font(AppFont.small)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(.blue.opacity(0.2))
                                .clipShape(Capsule())
                            Text("DC \(spell.dc)")
                                .font(AppFont.monoSmall)
                                .foregroundStyle(.secondary)
                        }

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
                    }
                    .padding()
                }
            } else {
                VStack(spacing: 16) {
                    HStack {
                        Text(spell.name)
                            .font(AppFont.title)
                        Text("T\(spell.tier)")
                            .font(AppFont.small)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.blue.opacity(0.2))
                            .clipShape(Capsule())
                    }

                    Text("DC \(spell.dc)")
                        .font(AppFont.monoBold)
                        .foregroundStyle(.secondary)

                    if let label = abilityLabel {
                        Text("\(label) modifier: \(modifierText)")
                            .font(AppFont.mono)
                            .foregroundStyle(.secondary)
                    } else {
                        Text("Modifier: \(modifierText)")
                            .font(AppFont.mono)
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        Text("Extra modifier")
                            .font(AppFont.body)
                        Stepper("\(extraModifier >= 0 ? "+\(extraModifier)" : "\(extraModifier)")", value: $extraModifier, in: -20 ... 20)
                            .font(AppFont.mono)
                    }
                    .padding(.horizontal)

                    if !spell.effects.isEmpty {
                        ForEach(spell.effects) { effect in
                            HStack {
                                Text(effect.name)
                                    .font(AppFont.label)
                                Text("(\(effect.trigger.label))")
                                    .font(AppFont.small)
                                    .foregroundStyle(.secondary)
                                Spacer()
                                TextField("e.g. 2d6", text: effectDiceBinding(for: effect))
                                    .font(AppFont.mono)
                                    .frame(width: 100)
                                    .multilineTextAlignment(.trailing)
                            }
                            .padding(.horizontal)
                        }
                    }

                    Divider()

                    Button { roll(mode: .normal) } label: {
                        Text("Normal")
                            .font(AppFont.body)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)

                    Button { roll(mode: .advantage) } label: {
                        Text("Advantage")
                            .font(AppFont.body)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(.green)

                    Button { roll(mode: .disadvantage) } label: {
                        Text("Disadvantage")
                            .font(AppFont.body)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(.red)
                }
                .padding()
            }
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Close") { dismiss() }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func roll(mode: RollMode) {
        lastMode = mode
        let check = DiceRoller.rollD20(modifier: totalModifier, mode: mode)
        let succeeded = check.isNat20 || (!check.isNat1 && check.total >= spell.dc)
        var rolls: [RollDetail] = []

        var spellCheck = RollDetail(
            label: "Spell Check (DC \(spell.dc))",
            diceValues: check.values,
            modifier: totalModifier,
            total: check.total,
            isNat20: check.isNat20,
            isNat1: check.isNat1,
            succeeded: succeeded
        )
        spellCheck.mode = mode
        rolls.append(spellCheck)

        let trigger: SpellEffectTrigger = succeeded ? .onSuccess : .onFailure
        for effect in spell.effects where effect.trigger == trigger {
            let baseDice = DiceParser.parse(effectDice(for: effect)) ?? effect.dice
            let dice: DiceExpression = if check.isNat20 {
                DiceExpression(count: baseDice.count * 2, sides: baseDice.sides, modifier: baseDice.modifier)
            } else {
                baseDice
            }
            let effectRoll = DiceRoller.roll(dice)
            rolls.append(RollDetail(
                label: check.isNat20 ? "\(effect.name) (CRIT)" : effect.name,
                diceValues: effectRoll.values,
                modifier: dice.modifier,
                total: effectRoll.total,
                isNat20: false,
                isNat1: false,
                succeeded: nil
            ))
        }

        let result = RollResult(title: spell.name, rolls: rolls)
        rollResult = result
        onRoll?(result)
    }

    private func rollDetailView(_ detail: RollDetail) -> some View {
        VStack(spacing: 4) {
            Text(detail.label)
                .font(AppFont.label)
                .foregroundStyle(.secondary)

            HStack(spacing: 6) {
                ForEach(Array(detail.diceValues.enumerated()), id: \.offset) { _, value in
                    Text("\(value)")
                        .font(AppFont.monoBold)
                        .frame(width: 32, height: 32)
                        .background(dieBackground(detail))
                        .foregroundStyle(dieForeground(detail))
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }

                if detail.modifier != 0 {
                    Text(detail.modifier > 0 ? "+\(detail.modifier)" : "\(detail.modifier)")
                        .font(AppFont.mono)
                        .foregroundStyle(.secondary)
                }
            }

            Text("\(detail.total)")
                .font(.system(size: 24, weight: .bold, design: .monospaced))
                .foregroundStyle(totalColor(detail))

            if detail.isNat20 {
                Text("NAT 20!")
                    .font(AppFont.smallBold)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 2)
                    .background(.green)
                    .clipShape(Capsule())
            } else if detail.isNat1 {
                Text("NAT 1")
                    .font(AppFont.smallBold)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 2)
                    .background(.red)
                    .clipShape(Capsule())
            }

            if let succeeded = detail.succeeded {
                Text(succeeded ? "Success" : "Failure")
                    .font(AppFont.bodyBold)
                    .foregroundStyle(succeeded ? .green : .red)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .background(.quaternary.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private func dieBackground(_ detail: RollDetail) -> Color {
        if detail.isNat20 {
            return .green
        }
        if detail.isNat1 {
            return .red
        }
        return .secondary.opacity(0.2)
    }

    private func dieForeground(_ detail: RollDetail) -> Color {
        if detail.isNat20 || detail.isNat1 {
            return .white
        }
        return .primary
    }

    private func totalColor(_ detail: RollDetail) -> Color {
        if detail.isNat20 {
            return .green
        }
        if detail.isNat1 {
            return .red
        }
        return .primary
    }
}
