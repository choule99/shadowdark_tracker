import SwiftUI
import ShadowdarkKit
import SFSafeSymbols

struct AbilityCheckSheet: View {
    let label: String
    let modifier: Int
    var onRoll: ((RollResult) -> Void)? = nil
    var hasLuckToken: Bool = false
    var onUseLuck: (() -> Void)? = nil
    @Environment(\.dismiss) private var dismiss
    @State private var extraModifier = 0
    @State private var rollResult: RollResult?
    @State private var usedLuck = false
    @State private var lastMode: RollMode = .normal
    @State private var bonusDice = ""

    private var modifierText: String {
        let total = modifier + extraModifier
        return total >= 0 ? "+\(total)" : "\(total)"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("\(label) Check")
                    .font(AppFont.title)

                if let result = rollResult {
                    let hasBonus = result.rolls.count > 1
                    rollDetailView(result.rolls[0], compact: hasBonus)

                    if result.rolls.count > 1 {
                        HStack(spacing: 6) {
                            Text("+")
                                .font(AppFont.mono)
                                .foregroundStyle(.secondary)
                            Text(result.rolls[1].label)
                                .font(AppFont.label)
                                .foregroundStyle(.secondary)
                            ForEach(Array(result.rolls[1].diceValues.enumerated()), id: \.offset) { _, value in
                                Text("\(value)")
                                    .font(AppFont.monoBold)
                                    .frame(width: 28, height: 28)
                                    .background(.secondary.opacity(0.2))
                                    .clipShape(RoundedRectangle(cornerRadius: 4))
                            }
                            if result.rolls[1].modifier != 0 {
                                Text(result.rolls[1].modifier > 0 ? "+\(result.rolls[1].modifier)" : "\(result.rolls[1].modifier)")
                                    .font(AppFont.monoSmall)
                                    .foregroundStyle(.secondary)
                            }
                            Text("= \(result.rolls[1].total)")
                                .font(AppFont.monoBold)
                        }

                        let grandTotal = result.rolls[0].total + result.rolls[1].total
                        Text("\(grandTotal)")
                            .font(.system(size: 32, weight: .bold, design: .monospaced))
                            .foregroundStyle(result.rolls[0].isNat20 ? .green : result.rolls[0].isNat1 ? .red : .primary)
                    }
                    if hasLuckToken && !usedLuck {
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
                    Text("Modifier: \(modifierText)")
                        .font(AppFont.mono)
                        .foregroundStyle(.secondary)

                    HStack {
                        Text("Extra modifier")
                            .font(AppFont.body)
                        Stepper("\(extraModifier >= 0 ? "+\(extraModifier)" : "\(extraModifier)")", value: $extraModifier, in: -20...20)
                            .font(AppFont.mono)
                    }
                    .padding(.horizontal)

                    HStack {
                        Text("Bonus dice")
                            .font(AppFont.label)
                        Spacer()
                        TextField("e.g. 1d4", text: $bonusDice)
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

                Spacer()
            }
            .padding()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func roll(mode: RollMode) {
        lastMode = mode
        let totalMod = modifier + extraModifier
        let hit = DiceRoller.rollD20(modifier: totalMod, mode: mode)

        var detail = RollDetail(
            label: "\(label) Check",
            diceValues: hit.values,
            modifier: totalMod,
            total: hit.total,
            isNat20: hit.isNat20,
            isNat1: hit.isNat1,
            succeeded: nil
        )
        detail.mode = mode

        var rolls = [detail]
        if let bonus = DiceParser.parse(bonusDice) {
            let bonusRoll = DiceRoller.roll(bonus)
            rolls.append(RollDetail(
                label: "Bonus (\(bonus.description))",
                diceValues: bonusRoll.values,
                modifier: bonus.modifier,
                total: bonusRoll.total,
                isNat20: false,
                isNat1: false,
                succeeded: nil
            ))
        }

        let result = RollResult(title: "\(label) Check", rolls: rolls)
        rollResult = result
        onRoll?(result)
    }

    @ViewBuilder
    private func rollDetailView(_ detail: RollDetail, compact: Bool = false) -> some View {
        VStack(spacing: compact ? 4 : 8) {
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

                if compact {
                    Text("= \(detail.total)")
                        .font(AppFont.monoBold)
                }
            }

            if !compact {
                Text("\(detail.total)")
                    .font(.system(size: 32, weight: .bold, design: .monospaced))
                    .foregroundStyle(detail.isNat20 ? .green : detail.isNat1 ? .red : .primary)
            }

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
        .padding(compact ? 8 : 16)
        .frame(maxWidth: .infinity)
        .background(.quaternary.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
