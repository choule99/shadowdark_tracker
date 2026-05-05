import ShadowdarkKit
import SwiftUI

struct LanguagesSection: View {
    @Binding var character: PlayerCharacter
    @State private var showingAddSheet = false

    var body: some View {
        Section("Languages") {
            ForEach(character.languages, id: \.self) { language in
                Text(language).font(AppFont.body)
            }
            .onDelete { indices in
                character.languages.remove(atOffsets: indices)
            }

            Button("Add Language") { showingAddSheet = true }
                .font(AppFont.body)
        }
        .sheet(isPresented: $showingAddSheet) {
            AddLanguageSheet { language in
                character.languages.append(language)
            }
        }
    }
}

private struct AddLanguageSheet: View {
    let onAdd: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField("Language", text: $name)
                    .font(AppFont.body)
            }
            .navigationTitle("Add Language")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let trimmed = name.trimmingCharacters(in: .whitespaces)
                        guard !trimmed.isEmpty else {
                            return
                        }
                        onAdd(trimmed)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
