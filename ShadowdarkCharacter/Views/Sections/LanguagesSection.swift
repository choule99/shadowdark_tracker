import SwiftUI
import ShadowdarkKit

struct LanguagesSection: View {
    @Binding var character: PlayerCharacter
    @State private var newLanguage = ""

    var body: some View {
        Section("Languages") {
            ForEach(character.languages, id: \.self) { language in
                Text(language).font(AppFont.body)
            }
            .onDelete { indices in
                character.languages.remove(atOffsets: indices)
            }

            HStack {
                TextField("Language", text: $newLanguage).font(AppFont.body)
                Button("Add") {
                    let trimmed = newLanguage.trimmingCharacters(in: .whitespaces)
                    guard !trimmed.isEmpty else { return }
                    character.languages.append(trimmed)
                    newLanguage = ""
                }
                .disabled(newLanguage.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
    }
}
