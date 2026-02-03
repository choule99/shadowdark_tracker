import SwiftUI

struct InitiativeListView: View {
    @Environment(EncounterManager.self) private var manager

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Initiative")
                    .font(AppFont.heading)
                Spacer()
                Text("Round \(manager.encounter.currentRound)")
                    .font(AppFont.label)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

            Divider()

            if manager.encounter.combatants.isEmpty {
                ContentUnavailableView("No Combatants", systemImage: "person.3", description: Text("Add PCs and monsters to begin"))
                    .frame(maxHeight: .infinity)
            } else {
                List(manager.sortedCombatants, selection: Binding(
                    get: { manager.selectedCombatantID },
                    set: { manager.selectedCombatantID = $0 }
                )) { combatant in
                    InitiativeRowView(
                        combatant: combatant,
                        isActive: combatant.id == manager.encounter.activeCombatantID,
                        isSelected: combatant.id == manager.selectedCombatantID
                    )
                    .tag(combatant.id)
                    .listRowInsets(EdgeInsets(top: 2, leading: 4, bottom: 2, trailing: 4))
                }
                .listStyle(.plain)
            }
        }
    }
}
