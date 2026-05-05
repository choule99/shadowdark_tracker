import Combine
import SFSafeSymbols
import ShadowdarkKit
import SwiftUI

enum ActiveSheet: Identifiable {
    case abilityCheck(label: String, modifier: Int)
    case rollAttack(Attack)
    case editAttack(Attack)
    case addTalent
    case editTalent(Talent)
    case rollTalent(result: RollResult, dice: DiceExpression)
    case addSpell
    case editSpell(Spell)
    case castSpell(spell: Spell, modifier: Int, abilityLabel: String?)
    case addGear
    case editGear(GearItem)
    case quickRoll

    var id: String {
        switch self {
            case let .abilityCheck(label, _): "abilityCheck-\(label)"
            case let .rollAttack(a): "rollAttack-\(a.id)"
            case let .editAttack(a): "editAttack-\(a.id)"
            case .addTalent: "addTalent"
            case let .editTalent(t): "editTalent-\(t.id)"
            case let .rollTalent(r, _): "rollTalent-\(r.id)"
            case .addSpell: "addSpell"
            case let .editSpell(s): "editSpell-\(s.id)"
            case let .castSpell(s, _, _): "castSpell-\(s.id)"
            case .addGear: "addGear"
            case let .editGear(g): "editGear-\(g.id)"
            case .quickRoll: "quickRoll"
        }
    }
}

private final class ThrottledSaver {
    let subject = PassthroughSubject<Void, Never>()
    var cancellable: AnyCancellable?
    var saveAction: (() -> Void)?
}

struct CharacterSheetView: View {
    @Environment(CharacterStore.self) private var store
    @State private var character: PlayerCharacter
    @State private var activeSheet: ActiveSheet?
    @State private var rollLogSaver = ThrottledSaver()
    @State private var selectedTab = 0

    init(character: PlayerCharacter) {
        _character = State(initialValue: character)
    }

    private var characterExcludingRollLog: PlayerCharacter {
        var c = character
        c.rollLog = []
        return c
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Character", systemImage: SFSymbol.personFill.rawValue, value: 0) {
                Form {
                    IdentitySection(character: $character)
                    AbilityScoresSection(character: $character, activeSheet: $activeSheet)
                    LanguagesSection(character: $character)
                }
            }
            Tab("Combat", systemImage: SFSymbol.shieldFill.rawValue, value: 1) {
                Form {
                    CombatSection(character: $character)
                    AttacksSection(character: $character, activeSheet: $activeSheet)
                    Section("Quick Roll") {
                        Button {
                            activeSheet = .quickRoll
                        } label: {
                            Label("Roll Dice", systemSymbol: .dice)
                                .font(AppFont.body)
                        }
                    }
                }
            }
            Tab("Powers", systemImage: SFSymbol.sparkles.rawValue, value: 2) {
                Form {
                    TalentsSection(character: $character, activeSheet: $activeSheet)
                    SpellsSection(character: $character, activeSheet: $activeSheet)
                }
            }
            Tab("Gear", systemImage: SFSymbol.backpackFill.rawValue, value: 3) {
                Form {
                    GearSection(character: $character, activeSheet: $activeSheet)
                }
            }
            Tab("History", systemImage: SFSymbol.clockArrowTriangleheadCounterclockwiseRotate90.rawValue, value: 4) {
                RollLogSection(rollLog: $character.rollLog)
            }
        }
        .tabViewStyle(.sidebarAdaptable)
        .navigationTitle(character.name)
        #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
        #endif
            .toolbar {
                if selectedTab == 4, !character.rollLog.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(role: .destructive) {
                            character.rollLog.removeAll()
                        } label: {
                            Image(systemSymbol: .trash)
                        }
                    }
                }
            }
            .onAppear {
                rollLogSaver.cancellable = rollLogSaver.subject
                    .throttle(for: .seconds(5), scheduler: RunLoop.main, latest: true)
                    .sink { [rollLogSaver] in
                        rollLogSaver.saveAction?()
                    }
            }
            .onDisappear {
                rollLogSaver.saveAction?()
            }
            .onChange(of: characterExcludingRollLog) {
                store.updateCharacter(character)
            }
            .onChange(of: character.rollLog) {
                rollLogSaver.saveAction = { [character, store] in
                    store.updateCharacter(character)
                }
                rollLogSaver.subject.send()
            }
            .sheet(item: $activeSheet) { sheet in
                sheetContent(sheet)
            }
    }

    private func consumeLuck() {
        character.hasLuckToken = false
    }

    private func logRoll(_ result: RollResult) {
        let entry = RollLogEntry(
            title: result.title,
            rolls: result.rolls.map { detail in
                RollDetailEntry(
                    label: detail.label,
                    diceValues: detail.diceValues,
                    modifier: detail.modifier,
                    total: detail.total,
                    isNat20: detail.isNat20,
                    isNat1: detail.isNat1,
                    succeeded: detail.succeeded,
                    mode: detail.mode
                )
            }
        )
        character.rollLog.insert(entry, at: 0)
        if character.rollLog.count > 50 {
            character.rollLog = Array(character.rollLog.prefix(50))
        }
    }

    @ViewBuilder private func sheetContent(_ sheet: ActiveSheet) -> some View {
        switch sheet {
            case let .abilityCheck(label, modifier):
                AbilityCheckSheet(label: label, modifier: modifier, onRoll: logRoll, hasLuckToken: character.hasLuckToken, onUseLuck: consumeLuck)
            case let .rollAttack(attack):
                AttackRollSheet(attack: attack, onRoll: logRoll, hasLuckToken: character.hasLuckToken, onUseLuck: consumeLuck)
            case let .editAttack(attack):
                EditAttackSheet(attack: attack) { updated in
                    if let idx = character.attacks.firstIndex(where: { $0.id == updated.id }) {
                        character.attacks[idx] = updated
                    }
                }
            case .addTalent:
                AddTalentSheet { talent in
                    character.talents.append(talent)
                }
            case let .editTalent(talent):
                EditTalentSheet(talent: talent) { updated in
                    if let idx = character.talents.firstIndex(where: { $0.id == updated.id }) {
                        character.talents[idx] = updated
                    }
                }
            case let .rollTalent(result, dice):
                RollResultSheet(
                    result: result,
                    onRoll: logRoll,
                    hasLuckToken: character.hasLuckToken,
                    onUseLuck: consumeLuck,
                    reroll: {
                        let roll = DiceRoller.roll(dice)
                        let detail = RollDetail(
                            label: dice.description,
                            diceValues: roll.values,
                            modifier: dice.modifier,
                            total: roll.total,
                            isNat20: false,
                            isNat1: false,
                            succeeded: nil
                        )
                        return RollResult(title: result.title, rolls: [detail])
                    }
                )
            case .addSpell:
                AddSpellSheet { spell in
                    character.spells.append(spell)
                }
            case let .editSpell(spell):
                EditSpellSheet(spell: spell) { updated in
                    if let idx = character.spells.firstIndex(where: { $0.id == updated.id }) {
                        character.spells[idx] = updated
                    }
                }
            case let .castSpell(spell, modifier, abilityLabel):
                SpellCastSheet(spell: spell, baseModifier: modifier, abilityLabel: abilityLabel, onRoll: logRoll, hasLuckToken: character.hasLuckToken, onUseLuck: consumeLuck)
            case .addGear:
                AddGearItemSheet { item in
                    character.gear.append(item)
                }
            case let .editGear(item):
                EditGearItemSheet(item: item) { updated in
                    if let idx = character.gear.firstIndex(where: { $0.id == updated.id }) {
                        character.gear[idx] = updated
                    }
                }
            case .quickRoll:
                QuickRollSheet(onRoll: logRoll, hasLuckToken: character.hasLuckToken, onUseLuck: consumeLuck)
        }
    }
}
