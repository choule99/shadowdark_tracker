import SFSafeSymbols
import ShadowdarkKit
import SwiftUI
import UniformTypeIdentifiers

struct CharacterListView: View {
    @Environment(CharacterStore.self) private var store
    @State private var showingImporter = false
    @State private var importError: String?

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.characters) { character in
                    NavigationLink(value: character.id) {
                        CharacterRowView(character: character)
                    }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            store.delete(character)
                        } label: {
                            Label("Delete", systemSymbol: .trash)
                        }
                    }
                }
            }
            .navigationTitle("Characters")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: UUID.self) { id in
                if let index = store.characters.firstIndex(where: { $0.id == id }) {
                    CharacterSheetView(character: store.characters[index])
                }
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    HStack(spacing: 12) {
                        Button {
                            showingImporter = true
                        } label: {
                            Image(systemSymbol: .squareAndArrowDown)
                        }
                        Button {
                            _ = store.createCharacter()
                        } label: {
                            Image(systemSymbol: .plus)
                        }
                    }
                }
            }
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [UTType.json],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                    case let .success(urls):
                        guard let url = urls.first else {
                            return
                        }
                        do {
                            guard url.startAccessingSecurityScopedResource() else {
                                importError = "Unable to access the selected file."
                                return
                            }
                            defer { url.stopAccessingSecurityScopedResource() }
                            let data = try Data(contentsOf: url)
                            try store.importCharacter(from: data)
                        } catch {
                            importError = error.localizedDescription
                        }
                    case let .failure(error):
                        importError = error.localizedDescription
                }
            }
            .alert("Import Failed", isPresented: Binding(
                get: { importError != nil },
                set: { if !$0 {
                    importError = nil
                } }
            )) {
                Button("OK") { importError = nil }
            } message: {
                if let error = importError {
                    Text(error)
                }
            }
            .overlay {
                if store.characters.isEmpty {
                    ContentUnavailableView(
                        "No Characters",
                        systemImage: SFSymbol.personSlash.rawValue,
                        description: Text("Tap + to create your first character.")
                    )
                }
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
