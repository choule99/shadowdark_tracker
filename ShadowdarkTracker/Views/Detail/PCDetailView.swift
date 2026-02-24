import SwiftUI
import ShadowdarkKit
import SFSafeSymbols

struct PCDetailView: View {
    @Environment(EncounterManager.self) private var manager
    let combatant: Combatant

    @State private var name: String = ""
    @State private var ac: Int = 10
    @State private var maxHP: Int = 1
    @State private var currentHP: Int = 1
    @State private var dexMod: Int = 0
    @State private var characterClass: CharacterClass? = nil
    @State private var level: Int = 0
    @State private var armorPreventsStealth: Bool = false
    @State private var armorPreventsSwimming: Bool = false
    @State private var hasShield: Bool = false
    @State private var initiative: Int = 0
    @State private var hpAmount: Int = 0
    @State private var showConditions = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    TextField("Name", text: $name)
                        .textFieldStyle(.roundedBorder)
                        .font(AppFont.title2)
                        .onSubmit { save() }

                    Text(combatant.kind.label)
                        .font(AppFont.label)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(combatant.allegiance.color.opacity(0.2))
                        .clipShape(Capsule())
                }

                HStack(spacing: 16) {
                    HStack {
                        Text("Class")
                            .font(AppFont.label)
                            .foregroundStyle(.secondary)
                        Picker("", selection: $characterClass) {
                            Text("None").tag(CharacterClass?.none)
                            ForEach(CharacterClass.allCases, id: \.self) { cls in
                                Text(cls.label).tag(Optional(cls))
                            }
                        }
                        .labelsHidden()
                        .frame(width: 150)
                        .onChange(of: characterClass) { _, _ in save() }
                    }
                    LabeledContent("Level") {
                        TextField("Lvl", value: $level, format: .number)
                            .textFieldStyle(.roundedBorder)
                            .font(AppFont.body)
                            .frame(width: 50)
                            .onChange(of: level) { _, _ in save() }
                    }
                    .font(AppFont.label)
                }

                HPBar(current: currentHP, max: maxHP)

                HStack(spacing: 16) {
                    LabeledContent("AC") {
                        TextField("AC", value: $ac, format: .number)
                            .textFieldStyle(.roundedBorder)
                            .font(AppFont.body)
                            .frame(width: 56)
                            .onChange(of: ac) { _, _ in save() }
                    }
                    LabeledContent("Max HP") {
                        TextField("HP", value: $maxHP, format: .number)
                            .textFieldStyle(.roundedBorder)
                            .font(AppFont.body)
                            .frame(width: 56)
                            .onChange(of: maxHP) { _, newVal in
                                currentHP = min(currentHP, newVal)
                                save()
                            }
                    }
                    LabeledContent("DEX Mod") {
                        TextField("DEX", value: $dexMod, format: .number)
                            .textFieldStyle(.roundedBorder)
                            .font(AppFont.body)
                            .frame(width: 56)
                            .onChange(of: dexMod) { _, _ in save() }
                    }
                    LabeledContent("Initiative") {
                        TextField("Init", value: $initiative, format: .number)
                            .textFieldStyle(.roundedBorder)
                            .font(AppFont.body)
                            .frame(width: 56)
                            .onChange(of: initiative) { _, newVal in
                                manager.setInitiative(for: combatant.id, value: newVal)
                            }
                    }
                }
                .font(AppFont.label)

                HStack(spacing: 16) {
                    Toggle("Armor prevents stealth", isOn: $armorPreventsStealth)
                        .onChange(of: armorPreventsStealth) { _, _ in save() }
                    Toggle("Armor prevents swimming", isOn: $armorPreventsSwimming)
                        .onChange(of: armorPreventsSwimming) { _, _ in save() }
                    Toggle("Has shield", isOn: $hasShield)
                        .onChange(of: hasShield) { _, _ in save() }
                }
                .toggleStyle(.checkbox)
                .font(AppFont.label)

                // Luck Token
                HStack(spacing: 12) {
                    if combatant.hasLuckToken {
                        HStack(spacing: 4) {
                            Image(systemSymbol: .starCircleFill)
                                .foregroundStyle(.yellow)
                            Text("Luck Token")
                                .font(AppFont.labelBold)
                        }
                        Button("Use") {
                            manager.useLuckToken(on: combatant.id)
                        }
                        .controlSize(.small)
                        .tint(.yellow)
                        .help("Spend luck token for a re-roll")
                    } else {
                        Button {
                            manager.awardLuckToken(to: combatant.id)
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemSymbol: .starCircle)
                                Text("Award Luck Token")
                            }
                        }
                        .controlSize(.small)
                        .help("Give this PC a luck token")
                    }
                }
                .font(AppFont.label)

                Divider()

                // Conditions
                FlowLayout(spacing: 6) {
                    Button {
                        showConditions.toggle()
                    } label: {
                        Image(systemSymbol: .plusCircle)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
                    .help("Add/remove conditions")
                    .popover(isPresented: $showConditions) {
                        ConditionToggles(combatantID: combatant.id, conditions: combatant.conditions)
                            .padding()
                            .frame(width: 320)
                    }

                    ForEach(combatant.conditions.sorted(), id: \.self) { condition in
                        Text(condition.label)
                            .font(AppFont.small)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.orange.opacity(0.3))
                            .clipShape(Capsule())
                    }
                }

                Divider()

                HStack(spacing: 8) {
                    TextField("HP", value: $hpAmount, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .font(AppFont.body)
                        .frame(width: 56)
                    
                    Button("Damage") {
                        manager.applyDamage(to: combatant.id, amount: hpAmount)
                        currentHP = max(0, currentHP - hpAmount)
                        hpAmount = 0
                    }
                    .controlSize(.large)
                    .tint(.red)
                    .help("Apply damage to this combatant")

                    Button("Heal") {
                        manager.applyHealing(to: combatant.id, amount: hpAmount)
                        currentHP = min(maxHP, currentHP + hpAmount)
                        hpAmount = 0
                    }
                    .controlSize(.large)
                    .tint(.green)
                    .help("Heal this combatant")
                    Spacer()

                    Button {
                        manager.applyHealing(to: combatant.id, amount: combatant.maxHP - combatant.currentHP)
                        currentHP = maxHP
                    } label: {
                        Image(systemSymbol: .heartFill)
                    }
                    .controlSize(.large)
                    .tint(.green)
                    .help("Full heal")

                    Button {
                        manager.applyDamage(to: combatant.id, amount: combatant.currentHP)
                        currentHP = 0
                    } label: {
                        Text("☠️")
                    }
                    .controlSize(.large)
                    .tint(.red)
                    .help("Kill — set HP to 0")
                }
            }
            .padding()
        }
        .onAppear { loadFromCombatant() }
        .onChange(of: combatant) { _, _ in loadFromCombatant() }
    }

    private func loadFromCombatant() {
        name = combatant.name
        ac = combatant.ac
        maxHP = combatant.maxHP
        currentHP = combatant.currentHP
        dexMod = combatant.dexModifier
        characterClass = combatant.characterClass
        level = combatant.level ?? 0
        armorPreventsStealth = combatant.armorPreventsStealth
        armorPreventsSwimming = combatant.armorPreventsSwimming
        hasShield = combatant.hasShield
        initiative = combatant.initiative ?? 0
    }

    private func save() {
        var updated = combatant
        updated.name = name
        updated.ac = ac
        updated.maxHP = maxHP
        updated.currentHP = currentHP
        updated.dexModifier = dexMod
        updated.characterClass = characterClass
        updated.level = level
        updated.armorPreventsStealth = armorPreventsStealth
        updated.armorPreventsSwimming = armorPreventsSwimming
        updated.hasShield = hasShield
        manager.updateCombatant(updated)
    }
}

struct ConditionToggles: View {
    let combatantID: UUID
    let conditions: Set<Condition>
    @Environment(EncounterManager.self) private var manager

    var body: some View {
        FlowLayout(spacing: 6) {
            ForEach(Condition.allCases, id: \.self) { condition in
                Button {
                    manager.toggleCondition(condition, on: combatantID)
                } label: {
                    Text(condition.label)
                        .font(AppFont.label)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(conditions.contains(condition) ? Color.orange.opacity(0.5) : Color.secondary.opacity(0.1))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }
}
