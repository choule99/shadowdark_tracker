import SFSafeSymbols
import ShadowdarkKit
import SwiftUI

struct QuickRollSheet: View {
    var onRoll: ((RollResult) -> Void)?
    var hasLuckToken: Bool = false
    var onUseLuck: (() -> Void)?
    @Environment(\.dismiss) private var dismiss
    @State private var label = ""
    @State private var diceText = ""
    @State private var rollResult: RollResult?
    @State private var usedLuck = false
    @State private var lastMode: RollMode = .normal
    @State private var lastExpr: DiceExpression?

    private var parsedExpression: DiceExpression? {
        DiceParser.parse(diceText)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("Quick Roll")
                    .font(AppFont.title)

                if let result = rollResult {
                    ForEach(Array(result.rolls.enumerated()), id: \.offset) { _, detail in
                        rollDetailView(detail)
                    }

                    if hasLuckToken, !usedLuck {
                        Button {
                            usedLuck = true
                            onUseLuck?()
                            if let expr = lastExpr {
                                roll(expr: expr, mode: lastMode)
                            }
                        } label: {
                            Label("Re-roll (Luck)", systemSymbol: .sparkles)
                                .font(AppFont.body)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .tint(.orange)
                    }

                    Button("Roll Again") {
                        rollResult = nil
                    }
                    .font(AppFont.body)
                } else {
                    HStack {
                        Text("Label")
                            .font(AppFont.label)
                        Spacer()
                        TextField("Optional", text: $label)
                            .font(AppFont.body)
                            .multilineTextAlignment(.trailing)
                    }
                    .padding(.horizontal)

                    HStack {
                        Text("Dice")
                            .font(AppFont.label)
                        Spacer()
                        TextField("e.g. 2d6+3", text: $diceText)
                            .font(AppFont.mono)
                            .frame(width: 120)
                            .multilineTextAlignment(.trailing)
                    }
                    .padding(.horizontal)

                    Divider()

                    Button {
                        guard let expr = parsedExpression else {
                            return
                        }
                        roll(expr: expr, mode: .normal)
                    } label: {
                        Text("Normal")
                            .font(AppFont.body)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .disabled(parsedExpression == nil)

                    Button {
                        guard let expr = parsedExpression else {
                            return
                        }
                        roll(expr: expr, mode: .advantage)
                    } label: {
                        Text("Advantage")
                            .font(AppFont.body)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(.green)
                    .disabled(parsedExpression == nil)

                    Button {
                        guard let expr = parsedExpression else {
                            return
                        }
                        roll(expr: expr, mode: .disadvantage)
                    } label: {
                        Text("Disadvantage")
                            .font(AppFont.body)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(.red)
                    .disabled(parsedExpression == nil)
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

    private func roll(expr: DiceExpression, mode: RollMode) {
        lastMode = mode
        lastExpr = expr

        let title = label.isEmpty ? "Quick Roll" : label
        let isSingleD20 = expr.count == 1 && expr.sides == 20

        if isSingleD20 {
            let d20 = DiceRoller.rollD20(modifier: expr.modifier, mode: mode)
            var detail = RollDetail(
                label: expr.description,
                diceValues: d20.values,
                modifier: expr.modifier,
                total: d20.total,
                isNat20: d20.isNat20,
                isNat1: d20.isNat1,
                succeeded: nil
            )
            detail.mode = mode
            let result = RollResult(title: title, rolls: [detail])
            rollResult = result
            onRoll?(result)
        } else if mode == .normal {
            let rolled = DiceRoller.roll(expr)
            let detail = RollDetail(
                label: expr.description,
                diceValues: rolled.values,
                modifier: expr.modifier,
                total: rolled.total,
                isNat20: false,
                isNat1: false,
                succeeded: nil
            )
            let result = RollResult(title: title, rolls: [detail])
            rollResult = result
            onRoll?(result)
        } else {
            // Advantage/disadvantage for non-d20: roll twice, pick best/worst
            let rollA = DiceRoller.roll(expr)
            let rollB = DiceRoller.roll(expr)

            let pickFirst = mode == .advantage
                ? (rollA.total >= rollB.total)
                : (rollA.total <= rollB.total)
            let chosen = pickFirst ? rollA : rollB

            var detail = RollDetail(
                label: expr.description,
                diceValues: chosen.values,
                modifier: expr.modifier,
                total: chosen.total,
                isNat20: false,
                isNat1: false,
                succeeded: nil
            )
            detail.mode = mode
            let result = RollResult(title: title, rolls: [detail])
            rollResult = result
            onRoll?(result)
        }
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

            if let mode = detail.mode, mode != .normal {
                Text(mode == .advantage ? "Advantage" : "Disadvantage")
                    .font(AppFont.smallBold)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(mode == .advantage ? .green : .red)
                    .clipShape(Capsule())
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(.quaternary.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
