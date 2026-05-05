import ShadowdarkKit
import SwiftUI

struct IdentitySection: View {
    @Binding var character: PlayerCharacter

    var body: some View {
        Section("Identity") {
            TextField("Name", text: $character.name)
                .font(AppFont.body)

            Picker("Ancestry", selection: $character.ancestry) {
                ForEach(Ancestry.allCases, id: \.self) { ancestry in
                    Text(ancestry.label).tag(ancestry)
                }
            }
            .font(AppFont.body)

            Picker("Class", selection: $character.characterClass) {
                ForEach(CharacterClass.allCases, id: \.self) { cls in
                    Text(cls.label).tag(cls)
                }
            }
            .font(AppFont.body)

            HStack {
                Text("Level").font(AppFont.label)
                Spacer()
                Stepper("\(character.level)", value: $character.level, in: 1 ... 10)
                    .font(AppFont.mono)
            }

            HStack {
                Text("XP").font(AppFont.label)
                Spacer()
                TextField("XP", value: $character.xp, format: .number)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .font(AppFont.mono)
                    .frame(width: 80)
            }

            TextField("Title", text: $character.title)
                .font(AppFont.body)

            Picker("Alignment", selection: $character.alignment) {
                ForEach(ShadowdarkKit.Alignment.allCases, id: \.self) { alignment in
                    Text(alignment.label).tag(alignment)
                }
            }
            .font(AppFont.body)

            TextField("Background", text: $character.background)
                .font(AppFont.body)

            TextField("Deity", text: $character.deity)
                .font(AppFont.body)
        }
    }
}
