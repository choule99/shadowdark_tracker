import SwiftUI
import ShadowdarkKit
import SFSafeSymbols

struct MonsterDetailView: View {
    @Environment(EncounterManager.self) private var manager
    let combatant: Combatant

    @State private var hpAmount: Int = 0
    @State private var showConditions = false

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
                            Image(systemSymbol: .eye)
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
                FlowLayout(spacing: 20) {
                    StatBlock(label: "AC", value: "\(combatant.ac)")
                    StatBlock(label: "HP", value: "\(combatant.currentHP)/\(combatant.maxHP)")
                    ForEach(combatant.movements) { movement in
                        StatBlock(label: movement.type.label, value: "\(movement.distance) ft", icon: movement.type.icon)
                    }
                }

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

                // Ability scores
                if let scores = combatant.abilityScores {
                    FlowLayout(spacing: 12) {
                        AbilityView(name: "STR", score: scores.strength, combatantID: combatant.id)
                        AbilityView(name: "DEX", score: scores.dexterity, combatantID: combatant.id)
                        AbilityView(name: "CON", score: scores.constitution, combatantID: combatant.id)
                        AbilityView(name: "INT", score: scores.intelligence, combatantID: combatant.id)
                        AbilityView(name: "WIS", score: scores.wisdom, combatantID: combatant.id)
                        AbilityView(name: "CHA", score: scores.charisma, combatantID: combatant.id)
                    }
                }

                // Luck Token
                FlowLayout(spacing: 12) {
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
                        .help("Give this combatant a luck token")
                    }
                }
                .font(AppFont.label)

                // Damage/Heal
                HStack(spacing: 8) {
                    TextField("HP", value: $hpAmount, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .font(AppFont.body)
                        .frame(width: 56)
                    
                    Button("Damage") {
                        manager.applyDamage(to: combatant.id, amount: hpAmount)
                        hpAmount = 0
                    }
                    .font(AppFont.body)
                    .controlSize(.large)
                    .tint(.red)
                    .help("Apply damage to this combatant")

                    Button("Heal") {
                        manager.applyHealing(to: combatant.id, amount: hpAmount)
                        hpAmount = 0
                    }
                    .controlSize(.large)
                    .tint(.green)
                    .help("Heal this combatant")
                    Spacer()

                    Button {
                        manager.applyHealing(to: combatant.id, amount: combatant.maxHP - combatant.currentHP)
                    } label: {
                        Image(systemSymbol: .heartFill)
                    }
                    .controlSize(.large)
                    .tint(.green)
                    .font(AppFont.body)
                    .help("Full heal")

                    Button {
                        manager.applyDamage(to: combatant.id, amount: combatant.currentHP)
                    } label: {
                        Text("☠️")
                    }
                    .controlSize(.large)
                    .tint(.red)
                    .font(AppFont.body)
                    .help("Kill — set HP to 0")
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
    @Environment(EncounterManager.self) private var manager
    let name: String
    let score: Int
    let combatantID: UUID

    private var mod: Int { AbilityScores.modifier(for: score) }

    var body: some View {
        Menu {
            Button("Roll \(name) Check") {
                manager.rollAbilityCheck(combatantID: combatantID, abilityName: name, modifier: mod, mode: .normal)
            }
            Divider()
            Button("Advantage") {
                manager.rollAbilityCheck(combatantID: combatantID, abilityName: name, modifier: mod, mode: .advantage)
            }
            Button("Disadvantage") {
                manager.rollAbilityCheck(combatantID: combatantID, abilityName: name, modifier: mod, mode: .disadvantage)
            }
        } label: {
            VStack(spacing: 2) {
                Text(name).font(AppFont.small).foregroundStyle(.secondary)
                Text("\(score)").font(AppFont.mono)
                Text(mod >= 0 ? "+\(mod)" : "\(mod)")
                    .font(AppFont.monoSmall)
                    .foregroundStyle(mod >= 0 ? .green : .red)
            }
            .frame(minWidth: 44)
        }
        .buttonStyle(.plain)
        .help("Click to roll \(name) check")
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
                Text("DC \(spell.dc)")
                    .font(AppFont.label)
                    .foregroundStyle(.secondary)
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
        .frame(maxWidth: .infinity, alignment: .leading)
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
        HStack(spacing: 4) {
            Menu {
                Button("\(effect.name): \(effect.dice.description)") {
                    manager.rollSpellEffect(effect, spellName: spellName, combatantName: combatantName, isCritical: false)
                }
                Button("Critical (x2 dice)") {
                    manager.rollSpellEffect(effect, spellName: spellName, combatantName: combatantName, isCritical: true)
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemSymbol: effect.trigger == .onSuccess ? .checkmarkCircle : .xmarkCircle)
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

            Button {
                manager.sendToDicePool(label: "\(spellName) - \(effect.name)", dice: effect.dice)
            } label: {
                Image(systemSymbol: .squareAndPencil)
                    .font(AppFont.small)
            }
            .buttonStyle(.plain)
            .help("Send to dice pool for editing")
        }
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
                .help("Activate this ability")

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
                            Text("🎲").font(.body)
                            Text(dice.description).font(AppFont.mono)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.purple.opacity(0.2))
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)

                    Button {
                        manager.sendToDicePool(label: ability.name, dice: dice)
                    } label: {
                        Image(systemSymbol: .squareAndPencil)
                            .font(AppFont.small)
                    }
                    .buttonStyle(.plain)
                    .help("Send to dice pool for editing")
                }

                // Recharge button if applicable
                if ability.hasRecharge && !ability.isAvailable {
                    Button {
                        manager.rollRecharge(ability.id, on: combatantID)
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemSymbol: .arrowClockwise)
                            Text("Recharge")
                        }
                        .font(AppFont.label)
                    }
                    .buttonStyle(.bordered)
                    .tint(.orange)
                    .help("Roll to recharge this ability")
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(6)
        .background(RoundedRectangle(cornerRadius: 6).fill(.quaternary.opacity(0.5)))
    }
}
