import SFSafeSymbols
import ShadowdarkKit
import SwiftUI

struct DiceRollerPanel: View {
    @Environment(EncounterManager.self) private var manager

    @State private var dicePool: [DiceExpression] = []
    @State private var flatModifier: Int = 0
    @State private var mode: RollMode = .normal
    @State private var isCritical: Bool = false
    @State private var label: String = ""

    // Quick-add state
    @State private var addCount: Int = 1
    @State private var addSides: Int = 20

    private let commonDice = [4, 6, 8, 10, 12, 20]

    private func addDice(count: Int, sides: Int) {
        if let idx = dicePool.firstIndex(where: { $0.sides == sides }) {
            dicePool[idx].count += count
        } else {
            dicePool.append(DiceExpression(count: count, sides: sides, modifier: 0))
        }
    }

    private func removeDice(at idx: Int) {
        if dicePool[idx].count > 1 {
            dicePool[idx].count -= 1
        } else {
            dicePool.remove(at: idx)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                TextField("Roll label (optional)", text: $label)
                    .textFieldStyle(.roundedBorder)
                    .font(AppFont.body)

                Button("Clear", systemSymbol: .trash) {
                    label = ""
                    flatModifier = 0
                    mode = .normal
                    isCritical = false
                    dicePool.removeAll()
                }
                .font(AppFont.body)
                .controlSize(.large)
                .buttonStyle(.borderless)
                .help("Clear dice pool and reset")
            }

            // Quick-add buttons
            HStack(spacing: 4) {
                ForEach(commonDice, id: \.self) { sides in
                    Button("d\(sides)") {
                        addDice(count: 1, sides: sides)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                    .font(AppFont.toolbarButton)
                    .help("Add 1d\(sides) to pool")
                }

                Spacer()

                // Modifier and Critical
                Text("Modifier:")
                    .font(AppFont.label)
                TextField("+/-", value: $flatModifier, format: .number)
                    .textFieldStyle(.roundedBorder)
                    .font(AppFont.body)
                    .frame(width: 56)

                Toggle(isOn: $isCritical) {
                    HStack(spacing: 4) {
                        Image(systemSymbol: .starFill)
                            .foregroundStyle(isCritical ? .yellow : .secondary)
                        Text("Critical")
                            .font(AppFont.label)
                    }
                }
                .toggleStyle(.button)
                .help("Double dice count for critical hits")
            }

            // Custom dice add
            HStack(spacing: 4) {
                TextField("#", value: $addCount, format: .number)
                    .textFieldStyle(.roundedBorder)
                    .font(AppFont.body)
                    .frame(width: 40)
                Text("d")
                    .font(AppFont.body)
                TextField("sides", value: $addSides, format: .number)
                    .textFieldStyle(.roundedBorder)
                    .font(AppFont.body)
                    .frame(width: 50)
                Button("Add") {
                    addDice(count: addCount, sides: addSides)
                }
                .controlSize(.large)
                .font(AppFont.toolbarButton)
                .help("Add custom dice to pool")
            }

            // Current pool display
            if !dicePool.isEmpty {
                FlowLayout(spacing: 6) {
                    ForEach(Array(dicePool.enumerated()), id: \.offset) { idx, expr in
                        HStack(spacing: 3) {
                            Text(expr.description)
                                .font(AppFont.mono)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(.blue.opacity(0.15))
                                .clipShape(Capsule())
                            Button {
                                removeDice(at: idx)
                            } label: {
                                Image(systemSymbol: .minus)
                                    .font(AppFont.small)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            HStack {
                // Roll button
                Button {
                    mode = .normal
                    performRoll()
                } label: {
                    Text("Roll 🎲")
                        .font(AppFont.bodyBold)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(dicePool.isEmpty)
                .help("Roll the dice pool")

                Button {
                    mode = .advantage
                    isCritical = false
                    dicePool = [
                        .init(count: 1, sides: 20, modifier: flatModifier)
                    ]
                    performRoll()
                } label: {
                    Text("🗡️ Adv.")
                        .font(AppFont.bodyBold)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .help("Quick roll 1d20 with advantage")

                Button {
                    mode = .disadvantage
                    isCritical = false
                    dicePool = [
                        .init(count: 1, sides: 20, modifier: flatModifier)
                    ]
                    performRoll()
                } label: {
                    Text("🥄 Dis.")
                        .font(AppFont.bodyBold)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .help("Quick roll 1d20 with disadvantage")

                Menu {
                    Button("Light Mishap") {
                        manager.rollLightMishap()
                    }
                    Divider()
                    ForEach(WizardMishapTier.allCases, id: \.self) { tier in
                        Button("Wizard \(tier.label)") {
                            manager.rollWizardMishap(tier: tier)
                        }
                    }
                } label: {
                    Label("Mishap", systemSymbol: .flame)
                        .font(AppFont.label)
                }
                .menuStyle(.borderlessButton)
                .fixedSize()
                .help("Roll spell mishap tables")
            }
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 8).fill(.quaternary))
        .onChange(of: manager.pendingDicePoolRequest?.id) {
            if let request = manager.pendingDicePoolRequest {
                dicePool = request.pool
                flatModifier = request.modifier
                label = request.label
                isCritical = false
                mode = .normal
            }
        }
    }

    private func performRoll() {
        var allValues: [Int] = []
        var grandTotal = 0

        // Apply critical: double dice count (not modifier)
        let effectivePool: [DiceExpression] = isCritical
            ? dicePool.map { DiceExpression(count: $0.count * 2, sides: $0.sides, modifier: $0.modifier) }
            : dicePool

        let isSingleD20 = dicePool.count == 1 && dicePool[0].count == 1 && dicePool[0].sides == 20

        if isSingleD20, !isCritical {
            let d20 = DiceRoller.rollD20(modifier: flatModifier, mode: mode)
            allValues = d20.values
            grandTotal = d20.total

            var desc = label.isEmpty ? "Custom d20 roll" : label
            desc += ": d20\(d20.values)"
            if flatModifier != 0 {
                desc += " + \(flatModifier)"
            }
            desc += " = \(grandTotal)"
            if mode == .advantage {
                desc = "[ADV] " + desc
            }
            if mode == .disadvantage {
                desc = "[DIS] " + desc
            }

            let event: CombatLogEvent
            if d20.isNat20 {
                desc += " (NAT 20!)"
                event = .criticalHit(damageTotal: 0)
            } else if d20.isNat1 {
                desc += " (NAT 1!)"
                event = .criticalMiss
            } else {
                event = .attackHit(damageTotal: 0)
            }

            let combatantName = manager.selectedCombatant?.name ?? ""
            let entry = CombatLogEntry(
                combatantName: combatantName,
                round: manager.encounter.currentRound,
                description: desc,
                event: event,
                diceValues: allValues,
                modifier: flatModifier,
                total: grandTotal,
                mode: mode
            )
            manager.encounter.rollLog.insert(entry, at: 0)
        } else if mode == .normal {
            for expr in effectivePool {
                let result = DiceRoller.roll(expr)
                allValues.append(contentsOf: result.values)
                grandTotal += result.total
            }
            grandTotal += flatModifier

            let poolDesc = effectivePool.map(\.description).joined(separator: " + ")
            var desc = label.isEmpty ? "Custom roll" : label
            if isCritical {
                desc = "[CRIT] " + desc
            }
            desc += ": \(poolDesc)"
            if flatModifier > 0 {
                desc += " + \(flatModifier)"
            }
            if flatModifier < 0 {
                desc += " \(flatModifier)"
            }
            desc += " = \(allValues) → \(grandTotal)"

            let combatantName = manager.selectedCombatant?.name ?? ""
            let entry = CombatLogEntry(
                combatantName: combatantName,
                round: manager.encounter.currentRound,
                description: desc,
                event: isCritical ? .criticalHit(damageTotal: grandTotal) : .customRoll(total: grandTotal),
                diceValues: allValues,
                modifier: flatModifier,
                total: grandTotal,
                mode: mode
            )
            manager.encounter.rollLog.insert(entry, at: 0)
        } else {
            // Advantage/Disadvantage: roll entire pool twice, pick best/worst
            var valuesA: [Int] = []
            var totalA = 0
            var valuesB: [Int] = []
            var totalB = 0

            for expr in effectivePool {
                let a = DiceRoller.roll(expr)
                valuesA.append(contentsOf: a.values)
                totalA += a.total
                let b = DiceRoller.roll(expr)
                valuesB.append(contentsOf: b.values)
                totalB += b.total
            }
            totalA += flatModifier
            totalB += flatModifier

            let pickFirst = mode == .advantage ? (totalA >= totalB) : (totalA <= totalB)
            allValues = pickFirst ? valuesA : valuesB
            grandTotal = pickFirst ? totalA : totalB
            let discardedValues = pickFirst ? valuesB : valuesA
            let discardedTotal = pickFirst ? totalB : totalA

            let poolDesc = effectivePool.map(\.description).joined(separator: " + ")
            let modeTag = mode == .advantage ? "[ADV]" : "[DIS]"
            var desc = label.isEmpty ? "Custom roll" : label
            if isCritical {
                desc = "[CRIT] " + desc
            }
            desc += ": \(poolDesc)"
            if flatModifier > 0 {
                desc += " + \(flatModifier)"
            }
            if flatModifier < 0 {
                desc += " \(flatModifier)"
            }
            desc += " = \(allValues)→\(grandTotal) vs \(discardedValues)→\(discardedTotal)"
            desc = "\(modeTag) " + desc

            let combatantName = manager.selectedCombatant?.name ?? ""
            let entry = CombatLogEntry(
                combatantName: combatantName,
                round: manager.encounter.currentRound,
                description: desc,
                event: isCritical ? .criticalHit(damageTotal: grandTotal) : .customRoll(total: grandTotal),
                diceValues: allValues,
                modifier: flatModifier,
                total: grandTotal,
                mode: mode
            )
            manager.encounter.rollLog.insert(entry, at: 0)
        }
    }
}
