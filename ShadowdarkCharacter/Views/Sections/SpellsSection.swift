import SwiftUI
import ShadowdarkKit

struct SpellsSection: View {
    @Binding var character: PlayerCharacter
    @State private var newSpellName = ""
    @State private var newSpellTier = 1
    @State private var newSpellDC = 11
    @State private var newSpellRange: SpellRange = .near
    @State private var newSpellDesc = ""

    var body: some View {
        Section("Spells (\(character.spells.count))") {
            ForEach(character.spells) { spell in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(spell.name).font(AppFont.bodyBold)
                        Spacer()
                        Text("T\(spell.tier)")
                            .font(AppFont.small)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.blue.opacity(0.2))
                            .clipShape(Capsule())
                    }
                    HStack(spacing: 8) {
                        if spell.dc > 0 {
                            Text("DC \(spell.dc)")
                                .font(AppFont.monoSmall)
                                .foregroundStyle(.secondary)
                        }
                        Text(spell.range.rawValue)
                            .font(AppFont.small)
                            .foregroundStyle(.secondary)
                        Text(spell.duration.label)
                            .font(AppFont.small)
                            .foregroundStyle(.secondary)
                    }
                    if !spell.description.isEmpty {
                        Text(spell.description)
                            .font(AppFont.small)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .onDelete { indices in
                character.spells.remove(atOffsets: indices)
            }

            DisclosureGroup("Add Spell") {
                TextField("Name", text: $newSpellName).font(AppFont.body)
                HStack {
                    Text("Tier").font(AppFont.label)
                    Stepper("\(newSpellTier)", value: $newSpellTier, in: 1...5).font(AppFont.mono)
                }
                HStack {
                    Text("DC").font(AppFont.label)
                    Stepper("\(newSpellDC)", value: $newSpellDC, in: 0...20).font(AppFont.mono)
                }
                Picker("Range", selection: $newSpellRange) {
                    ForEach(SpellRange.allCases, id: \.self) { r in
                        Text(r.rawValue).tag(r)
                    }
                }.font(AppFont.body)
                TextField("Description", text: $newSpellDesc).font(AppFont.body)
                Button("Add Spell") {
                    guard !newSpellName.isEmpty else { return }
                    character.spells.append(Spell(
                        name: newSpellName,
                        tier: newSpellTier,
                        dc: newSpellDC,
                        range: newSpellRange,
                        description: newSpellDesc
                    ))
                    newSpellName = ""
                    newSpellTier = 1
                    newSpellDC = 11
                    newSpellRange = .near
                    newSpellDesc = ""
                }
                .disabled(newSpellName.isEmpty)
            }
            .font(AppFont.body)
        }
    }
}
