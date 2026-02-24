import SwiftUI
import ShadowdarkKit
import SFSafeSymbols

struct PartyPickerView: View {
    @Environment(EncounterManager.self) private var manager
    @Environment(PartyStore.self) private var partyStore
    @Environment(\.dismiss) private var dismiss

    @State private var showSaveSheet = false
    @State private var editingParty: Party?
    @State private var newPartyName = ""

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Parties")
                    .font(AppFont.heading)
                Spacer()
                Button("New Party") {
                    editingParty = nil
                    newPartyName = ""
                    showSaveSheet = true
                }
                .controlSize(.small)

                Button("Save Current PCs") {
                    editingParty = nil
                    newPartyName = ""
                    showSaveSheet = true
                }
                .controlSize(.small)
                .disabled(manager.encounter.combatants.filter { $0.kind == .pc }.isEmpty)
            }
            .padding()

            Divider()

            if partyStore.parties.isEmpty {
                ContentUnavailableView("No Saved Parties", systemImage: SFSymbol.person3.rawValue, description: Text("Create a party or save current PCs"))
                    .frame(maxHeight: .infinity)
            } else {
                List(partyStore.parties) { party in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(party.name).font(AppFont.bodyBold)
                            Spacer()

                            Button("Load") {
                                manager.loadParty(party)
                                dismiss()
                            }
                            .controlSize(.small)
                            .buttonStyle(.borderedProminent)

                            Button("Update") {
                                updatePartyFromEncounter(party)
                            }
                            .controlSize(.small)
                            .disabled(manager.encounter.combatants.filter { $0.kind == .pc }.isEmpty)
                            .help("Replace members with current encounter PCs")

                            Button("Edit") {
                                editingParty = party
                                newPartyName = party.name
                                showSaveSheet = true
                            }
                            .controlSize(.small)

                            Button(role: .destructive) {
                                partyStore.delete(party)
                            } label: {
                                Image(systemSymbol: .trash)
                            }
                            .controlSize(.small)
                            .help("Delete this party")
                        }

                        ForEach(party.members) { member in
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(.green)
                                    .frame(width: 6, height: 6)
                                Text(member.name)
                                    .font(AppFont.label)
                                if let cls = member.characterClass {
                                    Text(cls.label)
                                        .font(AppFont.small)
                                        .foregroundStyle(.secondary)
                                }
                                if let lvl = member.level {
                                    Text("Lv\(lvl)")
                                        .font(AppFont.small)
                                        .foregroundStyle(.secondary)
                                }
                                Text("AC \(member.ac)")
                                    .font(AppFont.small)
                                    .foregroundStyle(.secondary)
                                Text("\(member.maxHP) HP")
                                    .font(AppFont.small)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.leading, 12)
                        }
                    }
                    .padding(.vertical, 4)
                }
                .listStyle(.plain)
            }

            HStack {
                Spacer()
                Button("Done") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
            .padding()
        }
        .frame(width: 550, height: 420)
        .sheet(isPresented: $showSaveSheet) {
            PartyEditorSheet(
                partyStore: partyStore,
                existingParty: editingParty,
                initialName: newPartyName,
                currentPCs: manager.encounter.combatants.filter { $0.kind == .pc }
            ) {
                showSaveSheet = false
            }
        }
    }

    private func updatePartyFromEncounter(_ party: Party) {
        let pcs = manager.encounter.combatants.filter { $0.kind == .pc }
        var updated = party
        updated.members = pcs
        try? partyStore.save(updated)
    }
}

struct PartyEditorSheet: View {
    let partyStore: PartyStore
    let existingParty: Party?
    let initialName: String
    let currentPCs: [Combatant]
    let onDone: () -> Void

    @State private var name: String = ""
    @State private var members: [Combatant] = []
    @State private var showAddMember = false

    // New member fields
    @State private var newName = ""
    @State private var newClass: CharacterClass? = nil
    @State private var newLevel = 0
    @State private var newAC = 10
    @State private var newMaxHP = 10
    @State private var newDexMod = 0

    var body: some View {
        VStack(spacing: 12) {
            Text(existingParty == nil ? "New Party" : "Edit Party")
                .font(AppFont.heading)

            TextField("Party Name", text: $name)
                .textFieldStyle(.roundedBorder)
                .font(AppFont.body)

            Divider()

            HStack {
                Text("Members")
                    .font(AppFont.labelBold)
                Spacer()
                if !currentPCs.isEmpty && existingParty == nil {
                    Button("Add Current PCs") {
                        for pc in currentPCs where !members.contains(where: { $0.name == pc.name }) {
                            members.append(pc)
                        }
                    }
                    .controlSize(.small)
                }
                Button("Add Member") { showAddMember = true }
                    .controlSize(.small)
            }

            if members.isEmpty {
                Text("No members yet")
                    .font(AppFont.label)
                    .foregroundStyle(.secondary)
                    .frame(maxHeight: .infinity)
            } else {
                List {
                    ForEach(members) { member in
                        HStack {
                            Text(member.name).font(AppFont.body)
                            if let cls = member.characterClass {
                                Text(cls.label)
                                    .font(AppFont.label)
                                    .foregroundStyle(.secondary)
                            }
                            if let lvl = member.level {
                                Text("Lv\(lvl)")
                                    .font(AppFont.label)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("AC \(member.ac)")
                                .font(AppFont.label)
                                .foregroundStyle(.secondary)
                            Text("\(member.maxHP) HP")
                                .font(AppFont.label)
                                .foregroundStyle(.secondary)
                            Button(role: .destructive) {
                                members.removeAll { $0.id == member.id }
                            } label: {
                                Image(systemSymbol: .minusCircle)
                            }
                            .buttonStyle(.plain)
                            .help("Remove member")
                        }
                    }
                }
                .listStyle(.plain)
            }

            Divider()

            HStack {
                Button("Cancel") { onDone() }
                    .keyboardShortcut(.cancelAction)
                Spacer()
                Button("Save") {
                    if var party = existingParty {
                        party.name = name
                        party.members = members
                        try? partyStore.save(party)
                    } else {
                        let party = Party(name: name, members: members)
                        try? partyStore.save(party)
                    }
                    onDone()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(name.isEmpty)
            }
        }
        .padding()
        .frame(width: 450, height: 420)
        .onAppear {
            name = initialName
            if let existing = existingParty {
                members = existing.members
            }
        }
        .sheet(isPresented: $showAddMember) {
            VStack(spacing: 12) {
                Text("Add Party Member").font(AppFont.heading)
                Form {
                    TextField("Name", text: $newName)
                        .font(AppFont.body)
                    Picker("Class", selection: $newClass) {
                        Text("None").tag(CharacterClass?.none)
                        ForEach(CharacterClass.allCases, id: \.self) { cls in
                            Text(cls.label).tag(Optional(cls))
                        }
                    }
                    .font(AppFont.body)
                    TextField("Level", value: $newLevel, format: .number)
                        .font(AppFont.body)
                    TextField("AC", value: $newAC, format: .number)
                        .font(AppFont.body)
                    TextField("Max HP", value: $newMaxHP, format: .number)
                        .font(AppFont.body)
                    TextField("DEX Modifier", value: $newDexMod, format: .number)
                        .font(AppFont.body)
                }
                .formStyle(.grouped)
                HStack {
                    Button("Cancel") { showAddMember = false }
                        .keyboardShortcut(.cancelAction)
                    Spacer()
                    Button("Add") {
                        let member = Combatant(
                            name: newName, kind: .pc, allegiance: .ally,
                            ac: newAC, maxHP: newMaxHP, dexModifier: newDexMod,
                            characterClass: newClass, level: newLevel
                        )
                        members.append(member)
                        newName = ""
                        newClass = nil
                        newLevel = 0
                        newAC = 10
                        newMaxHP = 10
                        newDexMod = 0
                        showAddMember = false
                    }
                    .keyboardShortcut(.defaultAction)
                    .disabled(newName.isEmpty)
                }
            }
            .padding()
            .frame(width: 350, height: 380)
        }
    }
}
