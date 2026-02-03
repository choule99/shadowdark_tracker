import SwiftUI

struct MonsterDetailView: View {
    @Environment(EncounterManager.self) private var manager
    let combatant: Combatant

    @State private var damageAmount: Int = 0
    @State private var healAmount: Int = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Header
                HStack {
                    Text(combatant.name)
                        .font(AppFont.title2)
                    Text(combatant.kind.label)
                        .font(AppFont.label)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(combatant.allegiance.color.opacity(0.2))
                        .clipShape(Capsule())
                    Spacer()
                    if let level = combatant.level {
                        Text("LV \(level)")
                            .font(AppFont.label)
                            .foregroundStyle(.secondary)
                    }
                }

                HPBar(current: combatant.currentHP, max: combatant.maxHP)

                // Stats row
                HStack(spacing: 20) {
                    StatBlock(label: "AC", value: "\(combatant.ac)")
                    StatBlock(label: "HP", value: "\(combatant.currentHP)/\(combatant.maxHP)")
                    if let move = combatant.movement {
                        StatBlock(label: "Move", value: move)
                    }
                }

                // Ability scores
                if let scores = combatant.abilityScores {
                    HStack(spacing: 12) {
                        AbilityView(name: "STR", score: scores.strength)
                        AbilityView(name: "DEX", score: scores.dexterity)
                        AbilityView(name: "CON", score: scores.constitution)
                        AbilityView(name: "INT", score: scores.intelligence)
                        AbilityView(name: "WIS", score: scores.wisdom)
                        AbilityView(name: "CHA", score: scores.charisma)
                    }
                }

                // Damage/Heal
                HStack(spacing: 8) {
                    TextField("Dmg", value: $damageAmount, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .font(AppFont.body)
                        .frame(width: 56)
                    Button("Damage") {
                        manager.applyDamage(to: combatant.id, amount: damageAmount)
                        damageAmount = 0
                    }
                    .controlSize(.regular)
                    .tint(.red)

                    Spacer()

                    TextField("Heal", value: $healAmount, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .font(AppFont.body)
                        .frame(width: 56)
                    Button("Heal") {
                        manager.applyHealing(to: combatant.id, amount: healAmount)
                        healAmount = 0
                    }
                    .controlSize(.regular)
                    .tint(.green)
                }

                Divider()

                // Attacks
                if !combatant.attacks.isEmpty {
                    Text("Attacks")
                        .font(AppFont.heading)
                    ForEach(combatant.attacks) { attack in
                        AttackActionView(attack: attack, combatantID: combatant.id)
                    }
                }

                // Spells
                if !combatant.spells.isEmpty {
                    Text("Spells")
                        .font(AppFont.heading)
                    ForEach(combatant.spells) { spell in
                        VStack(alignment: .leading) {
                            Text(spell.name).font(AppFont.bodyBold)
                            if spell.dc > 0 {
                                Text("DC \(spell.dc)").font(AppFont.label)
                            }
                            if !spell.description.isEmpty {
                                Text(spell.description).font(AppFont.label).foregroundStyle(.secondary)
                            }
                        }
                        .padding(6)
                    }
                }

                // Special abilities
                if !combatant.specialAbilities.isEmpty {
                    Text("Special Abilities")
                        .font(AppFont.heading)
                    ForEach(combatant.specialAbilities) { ability in
                        VStack(alignment: .leading) {
                            Text(ability.name).font(AppFont.bodyBold)
                            Text(ability.description).font(AppFont.label).foregroundStyle(.secondary)
                        }
                        .padding(6)
                    }
                }

                Divider()

                Text("Conditions")
                    .font(AppFont.heading)
                ConditionToggles(combatantID: combatant.id, conditions: combatant.conditions)
            }
            .padding()
        }
    }
}

private struct StatBlock: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 2) {
            Text(label).font(AppFont.small).foregroundStyle(.secondary)
            Text(value).font(AppFont.monoBold)
        }
        .frame(minWidth: 50)
        .padding(6)
        .background(RoundedRectangle(cornerRadius: 6).fill(.quaternary))
    }
}

private struct AbilityView: View {
    let name: String
    let score: Int

    var body: some View {
        VStack(spacing: 2) {
            Text(name).font(AppFont.small).foregroundStyle(.secondary)
            Text("\(score)").font(AppFont.mono)
            let mod = AbilityScores.modifier(for: score)
            Text(mod >= 0 ? "+\(mod)" : "\(mod)")
                .font(AppFont.monoSmall)
                .foregroundStyle(mod >= 0 ? .green : .red)
        }
        .frame(minWidth: 44)
    }
}
