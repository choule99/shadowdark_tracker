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
    }
}
