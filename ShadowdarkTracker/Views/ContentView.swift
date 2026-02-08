import SwiftUI

struct ContentView: View {
    @Environment(EncounterManager.self) private var manager
    @Environment(PartyStore.self) private var partyStore
    @Environment(TemplateStore.self) private var templateStore

    @State private var showAddPC = false
    @State private var showAddMonster = false
    @State private var showAddNPC = false
    @State private var showPartyPicker = false
    @State private var showTemplateLibrary = false

    var body: some View {
        HSplitView {
            InitiativeListView()
                .frame(minWidth: 200, idealWidth: 250, maxWidth: .infinity, maxHeight: .infinity)

            CombatantDetailView()
                .frame(minWidth: 350, idealWidth: 450, maxWidth: .infinity, maxHeight: .infinity)

            RollLogView()
                .frame(minWidth: 200, idealWidth: 300, maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .toolbar {
            ToolbarItemGroup(placement: .navigation) {
                if manager.totalPCLevels > 0 || manager.totalEnemyLevels > 0 {
                    HStack(spacing: 4) {
                        Text("PC Lvl \(manager.totalPCLevels)")
                            .font(AppFont.small)
                            .foregroundStyle(.secondary)
                        Text("vs")
                            .font(AppFont.small)
                            .foregroundStyle(.tertiary)
                        Text("Enemy Lvl \(manager.totalEnemyLevels)")
                            .font(AppFont.small)
                            .foregroundStyle(.secondary)
                        Text(manager.encounterDifficulty.label)
                            .font(AppFont.labelBold)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(manager.encounterDifficulty.color.opacity(0.2))
                            .foregroundStyle(manager.encounterDifficulty.color)
                            .clipShape(Capsule())
                    }
                    .fixedSize()
                }
            }

            ToolbarItemGroup(placement: .primaryAction) {
                Button {
                    manager.rollInitiativeForNPCs()
                } label: {
                    Label("Roll NPC Initiative", systemImage: "dice")
                }
                .disabled(manager.encounter.combatants.filter { $0.kind != .pc }.isEmpty)

                Button {
                    manager.startCombat()
                } label: {
                    Label("Start Combat", systemImage: "flag.checkered")
                }
                .disabled(manager.encounter.combatants.isEmpty || manager.encounter.currentRound > 0)

                Button {
                    manager.nextTurn()
                } label: {
                    Label("Next Turn", systemImage: "forward")
                }
                .disabled(manager.encounter.currentRound == 0)

                Divider()

                Menu {
                    Button("Add PC") { showAddPC = true }
                    Button("Add Monster") { showAddMonster = true }
                    Button("Add NPC") { showAddNPC = true }
                    Divider()
                    Button("Load Party...") { showPartyPicker = true }
                    Button("Template Library...") { showTemplateLibrary = true }
                } label: {
                    Label("Add", systemImage: "plus")
                }

                Divider()

                Button {
                    manager.saveEncounter()
                } label: {
                    Label("Save", systemImage: "square.and.arrow.down")
                }

                Menu {
                    Button("Load Encounter...") {
                        manager.loadEncounter()
                    }
                    Button("Import Encounters...") {
                        manager.importEncounters()
                    }
                } label: {
                    Label("Load", systemImage: "square.and.arrow.up")
                }

                Button {
                    manager.newEncounter()
                } label: {
                    Label("New", systemImage: "doc.badge.plus")
                }
            }
        }
        .navigationTitle(manager.encounter.name)
        .sheet(isPresented: $showAddPC) {
            AddCombatantSheet(kind: .pc) { manager.addCombatant($0) }
        }
        .sheet(isPresented: $showAddMonster) {
            AddCombatantSheet(kind: .monster) { manager.addCombatant($0) }
        }
        .sheet(isPresented: $showAddNPC) {
            AddCombatantSheet(kind: .npc) { manager.addCombatant($0) }
        }
        .sheet(isPresented: $showPartyPicker) {
            PartyPickerView()
        }
        .sheet(isPresented: $showTemplateLibrary) {
            TemplateLibraryView()
        }
    }
}
