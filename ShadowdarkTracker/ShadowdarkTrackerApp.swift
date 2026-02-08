import SwiftUI

@main
struct ShadowdarkTrackerApp: App {
    @State private var manager = EncounterManager()
    @State private var partyStore = PartyStore()
    @State private var templateStore = TemplateStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(manager)
                .environment(partyStore)
                .environment(templateStore)
        }
        .windowStyle(.titleBar)
        .defaultSize(width: 1100, height: 700)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Encounter") {
                    manager.newEncounter()
                }
                .keyboardShortcut("n")

                Divider()

                Button("Save Encounter...") {
                    manager.saveEncounter()
                }
                .keyboardShortcut("s")

                Button("Load Encounter...") {
                    manager.loadEncounter()
                }
                .keyboardShortcut("o")

                Button("Import Encounters...") {
                    manager.importEncounters()
                }
                .keyboardShortcut("i", modifiers: [.command, .shift])
            }
        }
    }
}
