import SFSafeSymbols
import ShadowdarkKit
import SwiftUI

struct RollDetail {
    let label: String
    let diceValues: [Int]
    let modifier: Int
    let total: Int
    let isNat20: Bool
    let isNat1: Bool
    let succeeded: Bool?
    var mode: RollMode?
}

struct RollResult: Identifiable {
    let id = UUID()
    let title: String
    let rolls: [RollDetail]
}

struct RollResultSheet: View {
    @State private var result: RollResult
    var onRoll: ((RollResult) -> Void)?
    var hasLuckToken: Bool = false
    var onUseLuck: (() -> Void)?
    var reroll: (() -> RollResult)?
    @Environment(\.dismiss) private var dismiss
    @State private var usedLuck = false

    init(result: RollResult, onRoll: ((RollResult) -> Void)? = nil, hasLuckToken: Bool = false, onUseLuck: (() -> Void)? = nil, reroll: (() -> RollResult)? = nil) {
        _result = State(initialValue: result)
        self.onRoll = onRoll
        self.hasLuckToken = hasLuckToken
        self.onUseLuck = onUseLuck
        self.reroll = reroll
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text(result.title)
                    .font(AppFont.title)

                ForEach(Array(result.rolls.enumerated()), id: \.offset) { _, detail in
                    rollDetailView(detail)
                }

                if hasLuckToken, !usedLuck, reroll != nil {
                    Button {
                        usedLuck = true
                        onUseLuck?()
                        let newResult = reroll!()
                        result = newResult
                        onRoll?(newResult)
                    } label: {
                        Label("Re-roll (Luck)", systemSymbol: .sparkles)
                            .font(AppFont.body)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(.orange)
                }

                Spacer()
            }
            .padding()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .onAppear { onRoll?(result) }
        .presentationDetents([.medium])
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
                .font(.system(size: 32, weight: .bold, design: .monospaced))
                .foregroundStyle(totalColor(detail))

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

            if let succeeded = detail.succeeded {
                Text(succeeded ? "Success" : "Failure")
                    .font(AppFont.bodyBold)
                    .foregroundStyle(succeeded ? .green : .red)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(.quaternary.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 12))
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
