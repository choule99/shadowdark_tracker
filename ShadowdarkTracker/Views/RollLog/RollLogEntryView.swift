import SwiftUI

struct CombatLogEntryView: View {
    let entry: CombatLogEntry

    private var icon: String {
        switch entry.event {
            case .attackHit: "checkmark.circle"
            case .attackMiss: "xmark.circle"
            case .criticalHit: "star.fill"
            case .criticalMiss: "exclamationmark.triangle"
            case .initiative: "flag"
            case .spellDC: "wand.and.stars"
            case .damageTaken: "bolt.fill"
            case .healed: "cross.fill"
            case .death: "skull"
            case .conditionAdded: "plus.circle"
            case .conditionRemoved: "minus.circle"
            case .turnStart: "arrowtriangle.right.fill"
            case .roundStart: "clock"
            case .customRoll: "dice"
            case .combatantAdded: "person.badge.plus"
            case .combatantRemoved: "person.badge.minus"
            case .luckTokenAwarded: "star.circle.fill"
            case .luckTokenUsed: "star.circle"
            case .lightMishap: "flame"
            case .wizardMishap: "wand.and.stars.inverse"
            case .spellEffect: "wand.and.stars"
            case .abilityUsed: "sparkles"
            case .abilityRoll: "sparkles"
            case .abilityRecharge: "arrow.clockwise"
            case .abilityCheck: "dice"
        }
    }

    private var color: Color {
        switch entry.event {
            case .attackHit: .green
            case .attackMiss: .secondary
            case .criticalHit: .yellow
            case .criticalMiss: .red
            case .initiative: .blue
            case let .spellDC(met): met ? .green : .red
            case .damageTaken: .red
            case .healed: .green
            case .death: .red
            case .conditionAdded: .orange
            case .conditionRemoved: .secondary
            case .turnStart: .accentColor
            case .roundStart: .primary
            case .customRoll: .purple
            case .combatantAdded: .blue
            case .combatantRemoved: .secondary
            case .luckTokenAwarded: .yellow
            case .luckTokenUsed: .yellow
            case .lightMishap: .orange
            case let .wizardMishap(_, _, isDevastation): isDevastation ? .red : .purple
            case let .spellEffect(_, _, isCritical): isCritical ? .yellow : .purple
            case .abilityUsed: .cyan
            case let .abilityRoll(_, _, isCritical): isCritical ? .yellow : .cyan
            case let .abilityRecharge(_, success): success ? .green : .secondary
            case .abilityCheck: .blue
        }
    }

    var body: some View {
        if case .roundStart = entry.event {
            HStack(spacing: 6) {
                Rectangle().fill(.secondary.opacity(0.3)).frame(height: 1)
                Text(entry.description)
                    .font(AppFont.smallBold)
                    .foregroundStyle(.secondary)
                Rectangle().fill(.secondary.opacity(0.3)).frame(height: 1)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
        } else if case .turnStart = entry.event {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(AppFont.label)
                    .foregroundStyle(color)
                Text(entry.description)
                    .font(AppFont.bodyBold)
                    .foregroundStyle(.primary)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
        } else {
            HStack(alignment: .top, spacing: 6) {
                Image(systemName: icon)
                    .font(AppFont.body)
                    .foregroundStyle(color)
                    .frame(width: 20)

                VStack(alignment: .leading, spacing: 2) {
                    if !entry.combatantName.isEmpty {
                        HStack {
                            Text(entry.combatantName)
                                .font(AppFont.bodyBold)
                            Spacer()
                            if entry.round > 0 {
                                Text("R\(entry.round)")
                                    .font(AppFont.label)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                    }
                    Text(entry.description)
                        .font(AppFont.body)
                        .foregroundStyle(color)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
        }
    }
}

typealias RollLogEntryView = CombatLogEntryView
