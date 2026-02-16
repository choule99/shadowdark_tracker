import SwiftUI
import ShadowdarkKit

struct RollLogSection: View {
    @Binding var rollLog: [RollLogEntry]

    var body: some View {
        List {
            if rollLog.isEmpty {
                Text("No rolls yet")
                    .font(AppFont.body)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(rollLog) { entry in
                    rollEntryRow(entry)
                }
            }
        }
    }

    @ViewBuilder
    private func rollEntryRow(_ entry: RollLogEntry) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(entry.title)
                            .font(AppFont.bodyBold)
                        if let mode = entry.rolls.first?.mode, mode != .normal {
                            Text(mode == .advantage ? "ADV" : "DIS")
                                .font(AppFont.smallBold)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(mode == .advantage ? .green : .red)
                                .clipShape(Capsule())
                        }
                    }
                    Text(entry.timestamp.formatted(.relative(presentation: .named)))
                        .font(AppFont.small)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                rollSummary(entry)
            }

            ForEach(Array(entry.rolls.enumerated()), id: \.offset) { _, detail in
                rollDetailRow(detail)
            }
        }
    }

    @ViewBuilder
    private func rollSummary(_ entry: RollLogEntry) -> some View {
        if let first = entry.rolls.first {
            HStack(spacing: 6) {
                if first.isNat20 {
                    Text("NAT 20")
                        .font(AppFont.smallBold)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.green)
                        .clipShape(Capsule())
                } else if first.isNat1 {
                    Text("NAT 1")
                        .font(AppFont.smallBold)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.red)
                        .clipShape(Capsule())
                }

                if let succeeded = first.succeeded {
                    Text(succeeded ? "Pass" : "Fail")
                        .font(AppFont.smallBold)
                        .foregroundStyle(succeeded ? .green : .red)
                }

                let total = entry.rolls.reduce(0) { $0 + $1.total }
                Text("\(total)")
                    .font(AppFont.monoBold)
            }
        }
    }

    @ViewBuilder
    private func rollDetailRow(_ detail: RollDetailEntry) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(detail.label)
                .font(AppFont.label)
                .foregroundStyle(.secondary)

            HStack(spacing: 4) {
                ForEach(Array(detail.diceValues.enumerated()), id: \.offset) { _, value in
                    Text("\(value)")
                        .font(AppFont.monoBold)
                        .frame(width: 28, height: 28)
                        .background(detail.isNat20 ? .green : detail.isNat1 ? .red : .secondary.opacity(0.2))
                        .foregroundStyle(detail.isNat20 || detail.isNat1 ? .white : .primary)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                }

                if detail.modifier != 0 {
                    Text(detail.modifier > 0 ? "+\(detail.modifier)" : "\(detail.modifier)")
                        .font(AppFont.monoSmall)
                        .foregroundStyle(.secondary)
                }

                Text("= \(detail.total)")
                    .font(AppFont.monoBold)

                if let succeeded = detail.succeeded {
                    Text(succeeded ? "Success" : "Failure")
                        .font(AppFont.smallBold)
                        .foregroundStyle(succeeded ? .green : .red)
                }
            }
        }
        .padding(.vertical, 2)
        .padding(.leading, 8)
    }
}
