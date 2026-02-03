import SwiftUI

struct AddCombatantSheet: View {
    let kind: CombatantKind
    let onAdd: (Combatant) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var characterClass: CharacterClass? = nil
    @State private var ac = 10
    @State private var maxHP = 10
    @State private var dexMod = 0

    var body: some View {
        VStack(spacing: 16) {
            Text("Add \(kind.label)")
                .font(AppFont.heading)

            Form {
                TextField("Name", text: $name)
                    .font(AppFont.body)
                if kind == .pc {
                    Picker("Class", selection: $characterClass) {
                        Text("None").tag(CharacterClass?.none)
                        ForEach(CharacterClass.allCases, id: \.self) { cls in
                            Text(cls.label).tag(Optional(cls))
                        }
                    }
                    .font(AppFont.body)
                }
                TextField("AC", value: $ac, format: .number)
                    .font(AppFont.body)
                TextField("Max HP", value: $maxHP, format: .number)
                    .font(AppFont.body)
                TextField("DEX Modifier", value: $dexMod, format: .number)
                    .font(AppFont.body)
            }
            .formStyle(.grouped)

            HStack {
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Spacer()
                Button("Add") {
                    let allegiance: Allegiance = switch kind {
                    case .pc: .ally
                    case .monster: .enemy
                    case .npc: .neutral
                    }
                    let combatant = Combatant(
                        name: name, kind: kind, allegiance: allegiance,
                        ac: ac, maxHP: maxHP, dexModifier: dexMod,
                        characterClass: characterClass
                    )
                    onAdd(combatant)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(name.isEmpty)
            }
            .padding()
        }
        .frame(width: 350, height: 300)
    }
}
