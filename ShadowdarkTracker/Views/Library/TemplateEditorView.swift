import SwiftUI

struct TemplateEditorView: View {
    @Environment(TemplateStore.self) private var templateStore
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var kind: CombatantKind = .monster
    @State private var ac = 10
    @State private var maxHP = 10
    @State private var dexMod = 0
    @State private var walkSpeed = 30
    @State private var flySpeed = 0
    @State private var swimSpeed = 0
    @State private var level = 1
    @State private var alignment: Alignment = .neutral
    @State private var isDarkAdapted = false
    @State private var tags = ""

    // Ability scores
    @State private var str = 10
    @State private var dex = 10
    @State private var con = 10
    @State private var int = 10
    @State private var wis = 10
    @State private var cha = 10

    // Attacks
    @State private var attacks: [Attack] = []
    @State private var newAttackName = ""
    @State private var newAttackBonus = 0
    @State private var newAttackDamage = "1d6"

    var body: some View {
        VStack(spacing: 0) {
            Text("New Template")
                .font(AppFont.heading)
                .padding()

            Form {
                Section("Basic") {
                    TextField("Name", text: $name)
                        .font(AppFont.body)
                    Picker("Kind", selection: $kind) {
                        Text("Monster").tag(CombatantKind.monster)
                        Text("NPC").tag(CombatantKind.npc)
                    }
                    .font(AppFont.body)
                    TextField("AC", value: $ac, format: .number)
                        .font(AppFont.body)
                    TextField("Max HP", value: $maxHP, format: .number)
                        .font(AppFont.body)
                    TextField("DEX Modifier", value: $dexMod, format: .number)
                        .font(AppFont.body)
                    TextField("Level", value: $level, format: .number)
                        .font(AppFont.body)
                    Picker("Alignment", selection: $alignment) {
                        ForEach(Alignment.allCases, id: \.self) { a in
                            Text(a.label).tag(a)
                        }
                    }
                    .font(AppFont.body)
                    Toggle("Dark-Adapted", isOn: $isDarkAdapted)
                        .font(AppFont.body)
                    TextField("Tags (comma-separated)", text: $tags)
                        .font(AppFont.body)
                }

                Section("Movement (ft)") {
                    HStack {
                        VStack {
                            Text("Walk").font(AppFont.label)
                            TextField("Walk", value: $walkSpeed, format: .number)
                                .textFieldStyle(.roundedBorder)
                                .font(AppFont.mono)
                                .frame(width: 60)
                        }
                        VStack {
                            Text("Fly").font(AppFont.label)
                            TextField("Fly", value: $flySpeed, format: .number)
                                .textFieldStyle(.roundedBorder)
                                .font(AppFont.mono)
                                .frame(width: 60)
                        }
                        VStack {
                            Text("Swim").font(AppFont.label)
                            TextField("Swim", value: $swimSpeed, format: .number)
                                .textFieldStyle(.roundedBorder)
                                .font(AppFont.mono)
                                .frame(width: 60)
                        }
                    }
                }

                Section("Ability Scores") {
                    HStack {
                        ScoreField("STR", value: $str)
                        ScoreField("DEX", value: $dex)
                        ScoreField("CON", value: $con)
                        ScoreField("INT", value: $int)
                        ScoreField("WIS", value: $wis)
                        ScoreField("CHA", value: $cha)
                    }
                }

                Section("Attacks") {
                    ForEach(attacks) { attack in
                        Text("\(attack.name): +\(attack.attackBonus), \(attack.damage.description)")
                            .font(AppFont.label)
                    }
                    HStack {
                        TextField("Name", text: $newAttackName)
                            .font(AppFont.body)
                            .frame(width: 100)
                        TextField("Bonus", value: $newAttackBonus, format: .number)
                            .font(AppFont.body)
                            .frame(width: 50)
                        TextField("Damage", text: $newAttackDamage)
                            .font(AppFont.mono)
                            .frame(width: 80)
                        Button("Add") {
                            if let dmg = DiceParser.parse(newAttackDamage) {
                                attacks.append(Attack(name: newAttackName, attackBonus: newAttackBonus, damage: dmg))
                                newAttackName = ""
                                newAttackBonus = 0
                                newAttackDamage = "1d6"
                            }
                        }
                        .disabled(newAttackName.isEmpty)
                    }
                }
            }
            .formStyle(.grouped)

            HStack {
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Spacer()
                Button("Save") {
                    let scores = AbilityScores(strength: str, dexterity: dex, constitution: con, intelligence: int, wisdom: wis, charisma: cha)
                    let allegiance: Allegiance = kind == .monster ? .enemy : .neutral

                    var movements: [MovementMode] = []
                    if walkSpeed > 0 {
                        movements.append(MovementMode(type: .walk, distance: walkSpeed))
                    }
                    if flySpeed > 0 {
                        movements.append(MovementMode(type: .fly, distance: flySpeed))
                    }
                    if swimSpeed > 0 {
                        movements.append(MovementMode(type: .swim, distance: swimSpeed))
                    }

                    let combatant = Combatant(
                        name: name, kind: kind, allegiance: allegiance,
                        ac: ac, maxHP: maxHP, dexModifier: dexMod,
                        abilityScores: scores, attacks: attacks,
                        movements: movements, level: level,
                        alignment: alignment, isDarkAdapted: isDarkAdapted
                    )
                    let tagList = tags.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
                    let template = CombatantTemplate(name: name, kind: kind, combatant: combatant, tags: tagList)
                    try? templateStore.save(template)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(name.isEmpty)
            }
            .padding()
        }
        .frame(width: 500, height: 550)
    }
}

private struct ScoreField: View {
    let label: String
    @Binding var value: Int

    init(_ label: String, value: Binding<Int>) {
        self.label = label
        self._value = value
    }

    var body: some View {
        VStack {
            Text(label).font(AppFont.labelBold)
            TextField(label, value: $value, format: .number)
                .textFieldStyle(.roundedBorder)
                .font(AppFont.mono)
                .frame(width: 44)
        }
    }
}
