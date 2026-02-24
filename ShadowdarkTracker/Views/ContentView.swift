import SwiftUI
import SFSafeSymbols

struct ContentView: View {
    @Environment(EncounterManager.self) private var manager
    @Environment(PartyStore.self) private var partyStore
    @Environment(TemplateStore.self) private var templateStore

    @State private var showAddPC = false
    @State private var showAddMonster = false
    @State private var showAddNPC = false
    @State private var showPartyPicker = false
    @State private var showTemplateLibrary = false
    @Binding var showTemplateEditor: Bool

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
                @Bindable var mgr = manager
                TextField("Encounter Name", text: $mgr.encounter.name)
                    .textFieldStyle(.plain)
                    .font(AppFont.heading)
                    .fixedSize()
                    .frame(maxWidth: 300, alignment: .leading)
                    .lineLimit(1)
                    .truncationMode(.tail)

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
                Menu {
                    Button {
                        manager.newEncounter()
                    } label: {
                        Label("New", systemSymbol: .documentBadgePlus)
                    }
                    Button("Load Encounter...", systemSymbol: .internaldrive) {
                        manager.loadEncounter()
                    }
                    Button("Import Encounters...", systemSymbol: .archivebox) {
                        manager.importEncounters()
                    }
                    Button {
                        manager.saveEncounter()
                    } label: {
                        Label("Save Encounter", systemSymbol: .squareAndArrowDown)
                    }
                    Divider()
                    Button("Load Party...", systemSymbol: .figure2) { showPartyPicker = true }
                    Button("Add PC", systemSymbol: .figureStand) { showAddPC = true }
                    Divider()
                    Button("Template Library...", systemSymbol: .documentViewfinder) { showTemplateLibrary = true }
                    Button("Add Monster", systemSymbol: .hare) { showAddMonster = true }
                    Button("Add NPC", systemSymbol: .theatermasks) { showAddNPC = true }
                } label: {
                    Label("Add", systemSymbol: .plus)
                }
                .help("Add combatants and manage encounters")
            }
        }
        .navigationTitle("")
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
        .sheet(isPresented: $showTemplateEditor) {
            TemplateEditorView()
        }
    }
}
