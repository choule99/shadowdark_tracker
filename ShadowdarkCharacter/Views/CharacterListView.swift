import SwiftUI
import ShadowdarkKit

struct CharacterListView: View {
    @Environment(CharacterStore.self) private var store

    var body: some View {
        @Bindable var store = store
        NavigationSplitView {
            List(store.characters, selection: $store.selectedCharacterID) { character in
                NavigationLink(value: character.id) {
                    CharacterRowView(character: character)
                }
                .swipeActions(edge: .trailing) {
                    Button(role: .destructive) {
                        store.delete(character)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
            .navigationTitle("Characters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        _ = store.createCharacter()
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .overlay {
                if store.characters.isEmpty {
                    ContentUnavailableView(
                        "No Characters",
                        systemImage: "person.slash",
                        description: Text("Tap + to create your first character.")
                    )
                }
            }
        } detail: {
            if let id = store.selectedCharacterID,
               let index = store.characters.firstIndex(where: { $0.id == id }) {
                CharacterSheetView(character: store.characters[index])
                    .id(id)
            } else {
                ContentUnavailableView(
                    "Select a Character",
                    systemImage: "person.crop.circle",
                    description: Text("Choose a character from the sidebar or create a new one.")
                )
            }
        }
    }
}

private struct CharacterRowView: View {
    let character: PlayerCharacter

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(character.name)
                .font(AppFont.bodyBold)
            HStack(spacing: 8) {
                Text("Lv \(character.level)")
                    .font(AppFont.small)
                    .foregroundStyle(.secondary)
                Text(character.ancestry.label)
                    .font(AppFont.small)
                    .foregroundStyle(.secondary)
                Text(character.characterClass.label)
                    .font(AppFont.small)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}
