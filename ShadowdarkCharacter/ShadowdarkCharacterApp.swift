import SwiftUI

@main
struct ShadowdarkCharacterApp: App {
    @State private var store = CharacterStore()

    var body: some Scene {
        WindowGroup {
            CharacterListView()
                .environment(store)
        }
    }
}
