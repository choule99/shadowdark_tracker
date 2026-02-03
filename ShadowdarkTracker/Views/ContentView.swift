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
            ToolbarItemGroup(placement: .primaryAction) {
                Button {
                    manager.rollInitiativeForAll()
                } label: {
                    Label("Roll Initiative", systemImage: "dice")
                }
                .disabled(manager.encounter.combatants.isEmpty)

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

                Button {
                    manager.loadEncounter()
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
