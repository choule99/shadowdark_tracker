import SwiftUI

struct AttackActionView: View {
    let attack: Attack
    let combatantID: UUID
    @Environment(EncounterManager.self) private var manager

    @State private var targetAC: Int = 10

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

            HStack(spacing: 4) {
                Text("AC")
                    .font(AppFont.label)
                TextField("AC", value: $targetAC, format: .number)
                    .textFieldStyle(.roundedBorder)
                    .font(AppFont.body)
                    .frame(width: 50)
            }

            Button("Adv") {
                manager.rollAttack(combatantID: combatantID, attack: attack, targetAC: targetAC, mode: .advantage)
            }
            .controlSize(.regular)
            .tint(.green)

            Button("Roll") {
                manager.rollAttack(combatantID: combatantID, attack: attack, targetAC: targetAC, mode: .normal)
            }
            .controlSize(.regular)
            .buttonStyle(.borderedProminent)

            Button("Dis") {
                manager.rollAttack(combatantID: combatantID, attack: attack, targetAC: targetAC, mode: .disadvantage)
            }
            .controlSize(.regular)
            .tint(.red)
        }
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 6).fill(.background))
    }
}
