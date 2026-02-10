import SwiftUI
import ShadowdarkKit

struct TalentsSection: View {
    @Binding var character: PlayerCharacter
    @State private var newTalentName = ""
    @State private var newTalentDesc = ""

    var body: some View {
        Section("Talents (\(character.talents.count))") {
            ForEach(character.talents) { talent in
                VStack(alignment: .leading, spacing: 2) {
                    Text(talent.name).font(AppFont.bodyBold)
                    if !talent.description.isEmpty {
                        Text(talent.description)
                            .font(AppFont.small)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .onDelete { indices in
                character.talents.remove(atOffsets: indices)
            }

            HStack {
                TextField("Name", text: $newTalentName).font(AppFont.body)
                Button("Add") {
                    guard !newTalentName.isEmpty else { return }
                    character.talents.append(Talent(name: newTalentName, description: newTalentDesc))
                    newTalentName = ""
                    newTalentDesc = ""
                }
                .disabled(newTalentName.isEmpty)
            }
            if !newTalentName.isEmpty {
                TextField("Description", text: $newTalentDesc).font(AppFont.body)
            }
        }
    }
}
