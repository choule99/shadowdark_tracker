import Combine
import SwiftUI

@main struct ShadowdarkTrackerApp: App {
    @State private var manager = EncounterManager()
    @State private var partyStore = PartyStore()
    @State private var templateStore = TemplateStore()
    @State private var showTemplateEditor = false
    @State private var hasLoadedAutoSave = false

    private let willTerminate = NotificationCenter.default.publisher(for: NSApplication.willTerminateNotification)

    var body: some Scene {
        WindowGroup {
            ContentView(showTemplateEditor: $showTemplateEditor)
                .environment(manager)
                .environment(partyStore)
                .environment(templateStore)
                .onAppear {
                    if !hasLoadedAutoSave {
                        manager.loadAutoSavedEncounter()
                        hasLoadedAutoSave = true
                    }
                }
                .onReceive(manager.stateDidChange.throttle(for: .seconds(5), scheduler: RunLoop.main, latest: true)) { _ in
                    manager.autoSave()
                }
                .onReceive(willTerminate) { _ in
                    manager.autoSave()
                }
        }
        .windowStyle(.titleBar)
        .defaultSize(width: 1100, height: 700)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Encounter") {
                    manager.newEncounter()
                }
                .keyboardShortcut("n")

                Button("New Template...") {
                    showTemplateEditor = true
                }
                .keyboardShortcut("n", modifiers: [.command, .shift])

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
