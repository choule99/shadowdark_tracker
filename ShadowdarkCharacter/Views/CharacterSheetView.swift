import SwiftUI
import ShadowdarkKit

struct CharacterSheetView: View {
    @Environment(CharacterStore.self) private var store
    @State private var character: PlayerCharacter

    init(character: PlayerCharacter) {
        _character = State(initialValue: character)
    }

    var body: some View {
        Form {
            IdentitySection(character: $character)
            AbilityScoresSection(character: $character)
            CombatSection(character: $character)
            SpellsSection(character: $character)
            TalentsSection(character: $character)
            GearSection(character: $character)
            LanguagesSection(character: $character)
        }
        .navigationTitle(character.name)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .onChange(of: character) {
            store.updateCharacter(character)
        }
    }
}
