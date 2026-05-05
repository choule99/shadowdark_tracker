import ShadowdarkKit
import SwiftUI

struct AddCombatantSheet: View {
    let kind: CombatantKind
    let onAdd: (Combatant) -> Void
    @Environment(EncounterManager.self) private var manager
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var characterClass: CharacterClass?
    @State private var ac = 10
    @State private var maxHP = 10
    @State private var dexMod = 0
    @State private var quantity = 1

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
                if kind != .pc {
                    Stepper("Quantity: \(quantity)", value: $quantity, in: 1 ... 20)
                        .font(AppFont.body)
                }
            }
            .formStyle(.grouped)

            HStack {
                Button("Done") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Spacer()
                Button("Add") {
                    let allegiance: Allegiance = switch kind {
                        case .pc: .ally
                        case .monster: .enemy
                        case .npc: .neutral
                    }
                    let names = manager.namesForAdding(baseName: name, count: quantity)
                    for label in names {
                        let combatant = Combatant(
                            name: label, kind: kind, allegiance: allegiance,
                            ac: ac, maxHP: maxHP, dexModifier: dexMod,
                            characterClass: characterClass
                        )
                        onAdd(combatant)
                    }
                    name = ""
                    characterClass = nil
                    ac = 10
                    maxHP = 10
                    dexMod = 0
                    quantity = 1
                }
                .keyboardShortcut(.defaultAction)
                .disabled(name.isEmpty)
            }
            .padding()
        }
        .frame(width: 350, height: 300)
    }
}
