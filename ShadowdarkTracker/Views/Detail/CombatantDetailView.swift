import SFSafeSymbols
import ShadowdarkKit
import SwiftUI

struct CombatantDetailView: View {
    @Environment(EncounterManager.self) private var manager

    var body: some View {
        VStack(spacing: 0) {
            if let combatant = manager.selectedCombatant {
                switch combatant.kind {
                    case .pc:
                        PCDetailView(combatant: combatant)
                    case .monster,
                         .npc:
                        MonsterDetailView(combatant: combatant)
                }
            } else {
                ContentUnavailableView("No Selection", systemImage: SFSymbol.personCropCircle.rawValue, description: Text("Select a combatant from the initiative list"))
            }

            Spacer(minLength: 0)

            Divider()

            DiceRollerPanel()
        }
    }
}
