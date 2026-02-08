import SwiftUI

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

            Button("Roll") {
                manager.rollAttack(combatantID: combatantID, attack: attack, mode: .normal)
            }
            .controlSize(.regular)
            .buttonStyle(.borderedProminent)

            Button("Dis") {
                manager.rollAttack(combatantID: combatantID, attack: attack, mode: .disadvantage)
            }
            .controlSize(.regular)
            .tint(.red)
        }
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 6).fill(.background))
    }
}
