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
                    if let alignment = combatant.alignment {
                        Text(alignment.label)
                            .font(AppFont.label)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(.secondary.opacity(0.2))
                            .clipShape(Capsule())
                    }
                    if combatant.isDarkAdapted {
                        HStack(spacing: 2) {
                            Image(systemName: "eye")
                            Text("Dark")
                        }
                        .font(AppFont.label)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.purple.opacity(0.2))
                        .clipShape(Capsule())
                    }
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
                    ForEach(combatant.movements) { movement in
                        StatBlock(label: movement.type.label, value: "\(movement.distance) ft", icon: movement.type.icon)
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

                // Luck Token
                HStack(spacing: 12) {
                    if combatant.hasLuckToken {
                        HStack(spacing: 4) {
                            Image(systemName: "star.circle.fill")
                                .foregroundStyle(.yellow)
                            Text("Luck Token")
                                .font(AppFont.labelBold)
                        }
                        Button("Use") {
                            manager.useLuckToken(on: combatant.id)
                        }
                        .controlSize(.small)
                        .tint(.yellow)
                    } else {
                        Button {
                            manager.awardLuckToken(to: combatant.id)
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "star.circle")
                                Text("Award Luck Token")
                            }
                        }
                        .controlSize(.small)
                    }
                }
                .font(AppFont.label)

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
                        SpellRowView(spell: spell, combatantID: combatant.id, combatantName: combatant.name)
                    }
                }

                // Special abilities
                if !combatant.specialAbilities.isEmpty {
                    Text("Special Abilities")
                        .font(AppFont.heading)
                    ForEach(combatant.specialAbilities) { ability in
                        SpecialAbilityRowView(ability: ability, combatantID: combatant.id, combatantName: combatant.name)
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
    var icon: String? = nil

    var body: some View {
        VStack(spacing: 2) {
            HStack(spacing: 2) {
                if let icon {
                    Image(systemName: icon).font(AppFont.small)
                }
                Text(label).font(AppFont.small)
            }
            .foregroundStyle(.secondary)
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

private struct SpellRowView: View {
    @Environment(EncounterManager.self) private var manager
    let spell: Spell
    let combatantID: UUID
    let combatantName: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(spell.name).font(AppFont.bodyBold)
                Text("T\(spell.tier)")
                    .font(AppFont.small)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(.blue.opacity(0.2))
                    .clipShape(Capsule())
                if spell.requiresFocus {
                    Text("Focus")
                        .font(AppFont.small)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.orange.opacity(0.2))
                        .clipShape(Capsule())
                }
            }
            HStack(spacing: 12) {
                Text(spell.range.rawValue)
                    .font(AppFont.label)
                    .foregroundStyle(.secondary)
                Text(spell.duration.label)
                    .font(AppFont.label)
                    .foregroundStyle(.secondary)
                if spell.dc > 0 {
                    Text("DC \(spell.dc)")
                        .font(AppFont.label)
                        .foregroundStyle(.secondary)
                }
            }
            if !spell.effects.isEmpty {
                HStack(spacing: 8) {
                    ForEach(spell.effects) { effect in
                        SpellEffectButton(
                            effect: effect,
                            spellName: spell.name,
                            combatantName: combatantName
                        )
                    }
                }
            }
            if !spell.description.isEmpty {
                Text(spell.description)
                    .font(AppFont.label)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(6)
        .background(RoundedRectangle(cornerRadius: 6).fill(.quaternary.opacity(0.5)))
    }
}

private struct SpellEffectButton: View {
    @Environment(EncounterManager.self) private var manager
    let effect: SpellEffect
    let spellName: String
    let combatantName: String

    var body: some View {
        Menu {
            Button("\(effect.name): \(effect.dice.description)") {
                manager.rollSpellEffect(effect, spellName: spellName, combatantName: combatantName, isCritical: false)
            }
            Button("Critical (x2 dice)") {
                manager.rollSpellEffect(effect, spellName: spellName, combatantName: combatantName, isCritical: true)
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: effect.trigger == .onSuccess ? "checkmark.circle" : "xmark.circle")
                    .font(AppFont.small)
                Text("\(effect.name): \(effect.dice.description)")
                    .font(AppFont.mono)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(effect.trigger == .onSuccess ? .green.opacity(0.2) : .red.opacity(0.2))
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

private struct SpecialAbilityRowView: View {
    @Environment(EncounterManager.self) private var manager
    let ability: SpecialAbility
    let combatantID: UUID
    let combatantName: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(ability.name).font(AppFont.bodyBold)
                    .foregroundStyle(ability.canUse ? .primary : .secondary)

                if let check = ability.abilityCheck {
                    Text(check.label)
                        .font(AppFont.small)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.blue.opacity(0.2))
                        .clipShape(Capsule())
                }

                if let rechargeLabel = ability.rechargeLabel {
                    Text(rechargeLabel)
                        .font(AppFont.small)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(ability.isAvailable ? .green.opacity(0.2) : .red.opacity(0.2))
                        .clipShape(Capsule())
                }

                if let usage = ability.usageLabel {
                    Text(usage)
                        .font(AppFont.small)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.orange.opacity(0.2))
                        .clipShape(Capsule())
                }
            }

            if !ability.description.isEmpty {
                Text(ability.description)
                    .font(AppFont.label)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 8) {
                // Use ability button
                Button {
                    manager.useSpecialAbility(ability.id, on: combatantID)
                } label: {
                    Text("Use")
                        .font(AppFont.label)
                }
                .buttonStyle(.bordered)
                .disabled(!ability.canUse)

                // Roll dice if available
                if let dice = ability.dice {
                    Menu {
                        Button("\(dice.description)") {
                            manager.rollSpecialAbilityDice(ability.id, on: combatantID, isCritical: false)
                        }
                        Button("Critical (x2 dice)") {
                            manager.rollSpecialAbilityDice(ability.id, on: combatantID, isCritical: true)
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "dice")
                            Text(dice.description)
                        }
                        .font(AppFont.mono)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.purple.opacity(0.2))
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }

                // Recharge button if applicable
                if ability.hasRecharge && !ability.isAvailable {
                    Button {
                        manager.rollRecharge(ability.id, on: combatantID)
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.clockwise")
                            Text("Recharge")
                        }
                        .font(AppFont.label)
                    }
                    .buttonStyle(.bordered)
                    .tint(.orange)
                }
            }
        }
        .padding(6)
        .background(RoundedRectangle(cornerRadius: 6).fill(.quaternary.opacity(0.5)))
    }
}
