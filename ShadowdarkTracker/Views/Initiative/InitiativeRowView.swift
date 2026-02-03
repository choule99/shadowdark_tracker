import SwiftUI

struct InitiativeRowView: View {
    let combatant: Combatant
    let isActive: Bool
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 8) {
            Text(combatant.initiative.map { String($0) } ?? "--")
                .font(AppFont.monoBold)
                .frame(width: 34)

            Circle()
                .fill(combatant.allegiance.color)
                .frame(width: 10, height: 10)

            VStack(alignment: .leading, spacing: 2) {
                Text(combatant.name)
                    .font(isActive ? AppFont.bodyBold : AppFont.body)
                    .lineLimit(1)

                HStack(spacing: 4) {
                    Text("AC \(combatant.ac)")
                        .font(AppFont.label)
                    Text("\(combatant.currentHP)/\(combatant.maxHP)")
                        .font(AppFont.monoSmall)
                        .foregroundStyle(combatant.currentHP > 0 ? Color.secondary : Color.red)
                }
            }

            Spacer()

            if !combatant.conditions.isEmpty {
                Text("\(combatant.conditions.count)")
                    .font(AppFont.small)
                    .padding(4)
                    .background(.orange.opacity(0.3))
                    .clipShape(Circle())
            }
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 8)
        .background {
            if isActive {
                RoundedRectangle(cornerRadius: 6)
                    .fill(.blue.opacity(0.15))
            } else if isSelected {
                RoundedRectangle(cornerRadius: 6)
                    .fill(.selection.opacity(0.3))
            }
        }
        .contentShape(Rectangle())
    }
}
