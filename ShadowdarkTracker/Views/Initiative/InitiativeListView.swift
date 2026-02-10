import SwiftUI

struct InitiativeListView: View {
    @Environment(EncounterManager.self) private var manager

    @State private var isEditingInitiative = false
    @State private var editValues: [UUID: String] = [:]

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12){

                Button {
                    if isEditingInitiative {
                        commitAllValues()
                    } else {
                        loadAllValues()
                    }
                    isEditingInitiative.toggle()
                } label: {
                    Image(systemName: isEditingInitiative ? "checkmark.circle.fill" : "pencil.circle")
                }
                .foregroundStyle(isEditingInitiative ? .blue : .secondary)
                .help(isEditingInitiative ? "Done editing initiative" : "Edit initiative scores")
                
                Text("Initiative")
                    .font(AppFont.heading)

                Text("Round \(manager.encounter.currentRound)")
                    .font(AppFont.label)
                    .foregroundStyle(.secondary)

                Spacer()

                Button {
                    manager.rollInitiativeForNPCs()
                } label: {
                    Image(systemName: "dice")
                }
                .help("Roll NPC Initiative")
                .disabled(manager.encounter.combatants.filter { $0.kind != .pc }.isEmpty)

                Button {
                    manager.startCombat()
                } label: {
                    Image(systemName: "flag.checkered")
                }
                .help("Start Combat")
                .disabled(manager.encounter.combatants.isEmpty || manager.encounter.currentRound > 0)

                Button {
                    manager.nextTurn()
                } label: {
                    Image(systemName: "forward")
                }
                .help("Next Turn")
                .disabled(manager.encounter.currentRound == 0)
            }
            .buttonStyle(.plain)
            .font(AppFont.toolbarButton)
            .foregroundStyle(.secondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

            Divider()

            if manager.encounter.combatants.isEmpty {
                ContentUnavailableView("No Combatants", systemImage: "person.3", description: Text("Add PCs and monsters to begin"))
                    .frame(maxHeight: .infinity)
            } else if isEditingInitiative {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(manager.sortedCombatants) { combatant in
                            InitiativeRowView(
                                combatant: combatant,
                                isActive: combatant.id == manager.encounter.activeCombatantID,
                                isSelected: combatant.id == manager.selectedCombatantID,
                                isEditingInitiative: true,
                                editText: Binding(
                                    get: { editValues[combatant.id, default: ""] },
                                    set: { editValues[combatant.id] = $0 }
                                ),
                                onInitiativeChange: { manager.setInitiative(for: combatant.id, value: $0) }
                            )
                            Divider()
                        }
                    }
                }
            } else {
                List(manager.sortedCombatants, selection: Binding(
                    get: { manager.selectedCombatantID },
                    set: { manager.selectedCombatantID = $0 }
                )) { combatant in
                    InitiativeRowView(
                        combatant: combatant,
                        isActive: combatant.id == manager.encounter.activeCombatantID,
                        isSelected: combatant.id == manager.selectedCombatantID,
                        isEditingInitiative: false,
                        editText: .constant(""),
                        onInitiativeChange: { manager.setInitiative(for: combatant.id, value: $0) }
                    )
                    .tag(combatant.id)
                    .listRowInsets(EdgeInsets(top: 2, leading: 4, bottom: 2, trailing: 4))
                }
                .listStyle(.plain)
            }
        }
    }

    private func loadAllValues() {
        editValues = [:]
        for combatant in manager.encounter.combatants {
            editValues[combatant.id] = combatant.initiative.map { String($0) } ?? ""
        }
    }

    private func commitAllValues() {
        for (id, text) in editValues {
            if let value = Int(text) {
                manager.setInitiative(for: id, value: value)
            }
        }
        editValues = [:]
    }
}
