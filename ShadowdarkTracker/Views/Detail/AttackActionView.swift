import SwiftUI
import ShadowdarkKit
import SFSafeSymbols

struct AttackActionView: View {
    let attack: Attack
    let combatantID: UUID
    @Environment(EncounterManager.self) private var manager

    var body: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading) {
                Text(attack.name)
                    .font(AppFont.bodyBold)
                Text("+\(attack.attackBonus) to hit, \(attack.damage.description) dmg")
                    .font(AppFont.label)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button("Adv") {
                manager.rollAttack(combatantID: combatantID, attack: attack, mode: .advantage)
            }
            .controlSize(.regular)
            .tint(.green)
            .help("Roll attack with advantage")

            Button("Roll") {
                manager.rollAttack(combatantID: combatantID, attack: attack, mode: .normal)
            }
            .controlSize(.regular)
            .buttonStyle(.borderedProminent)
            .help("Roll attack")

            Button("Dis") {
                manager.rollAttack(combatantID: combatantID, attack: attack, mode: .disadvantage)
            }
            .controlSize(.regular)
            .tint(.red)
            .help("Roll attack with disadvantage")

            Button {
                manager.sendToDicePool(label: "\(attack.name) damage", dice: attack.damage)
            } label: {
                Image(systemSymbol: .squareAndPencil)
                    .font(AppFont.label)
            }
            .buttonStyle(.bordered)
            .controlSize(.regular)
            .help("Send to dice pool for editing")
        }
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 6).fill(.background))
    }
}
