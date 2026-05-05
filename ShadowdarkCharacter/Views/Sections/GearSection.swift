import ShadowdarkKit
import SwiftUI

struct GearSection: View {
    @Binding var character: PlayerCharacter
    @Binding var activeSheet: ActiveSheet?

    var body: some View {
        Section("Money") {
            MoneyRow(label: "GP", value: $character.money.gp)
            MoneyRow(label: "SP", value: $character.money.sp)
            MoneyRow(label: "CP", value: $character.money.cp)
            HStack {
                Text("Coin slots").font(AppFont.small).foregroundStyle(.secondary)
                Spacer()
                Text("\(character.money.slots)").font(AppFont.monoSmall).foregroundStyle(.secondary)
            }
        }

        Section("Gear & Inventory") {
            HStack {
                Text("Gear Slots")
                    .font(AppFont.label)
                Spacer()
                Text("\(character.totalGearSlots) / \(character.maxGearSlots)")
                    .font(AppFont.monoBold)
                    .foregroundStyle(character.isEncumbered ? .red : .primary)
            }

            ForEach($character.gear) { itemBinding in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(itemBinding.wrappedValue.name).font(AppFont.body)
                        if !itemBinding.wrappedValue.description.isEmpty {
                            Text(itemBinding.wrappedValue.description)
                                .font(AppFont.small)
                                .foregroundStyle(.secondary)
                        }
                        if let bundle = itemBinding.wrappedValue.bundleSize {
                            let slots = itemBinding.wrappedValue.totalSlots
                            Text("\(bundle) per slot · \(slots) slot\(slots == 1 ? "" : "s")")
                                .font(AppFont.small)
                                .foregroundStyle(.secondary)
                        } else {
                            let slots = itemBinding.wrappedValue.slots
                            if itemBinding.wrappedValue.quantity > 1 {
                                let total = itemBinding.wrappedValue.totalSlots
                                Text("x\(itemBinding.wrappedValue.quantity) · \(slots) slot\(slots == 1 ? "" : "s") each · \(total) slot\(total == 1 ? "" : "s")")
                                    .font(AppFont.small)
                                    .foregroundStyle(.secondary)
                            } else {
                                Text("\(slots) slot\(slots == 1 ? "" : "s")")
                                    .font(AppFont.small)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    Spacer()
                    if itemBinding.wrappedValue.bundleSize != nil {
                        Stepper("\(itemBinding.wrappedValue.quantity)", value: itemBinding.quantity, in: 0 ... 999)
                            .font(AppFont.mono)
                            .fixedSize()
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture { activeSheet = .editGear(itemBinding.wrappedValue) }
            }
            .onDelete { indices in
                character.gear.remove(atOffsets: indices)
            }

            Button("Add Item") { activeSheet = .addGear }
                .font(AppFont.body)
        }
    }
}

private struct MoneyRow: View {
    let label: String
    @Binding var value: Int

    var body: some View {
        HStack {
            Text(label).font(AppFont.labelBold).frame(width: 30, alignment: .leading)
            Spacer()
            TextField("", value: $value, format: .number)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .font(AppFont.mono)
                .frame(width: 80)
        }
    }
}

struct AddGearItemSheet: View {
    let onAdd: (GearItem) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var desc = ""
    @State private var slots = 1
    @State private var isBundled = false
    @State private var bundleSize = 20

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $name)
                    .font(AppFont.body)
                TextField("Description", text: $desc, axis: .vertical)
                    .font(AppFont.body)
                    .lineLimit(2 ... 4)
                Toggle("Bundled (e.g. arrows)", isOn: $isBundled)
                    .font(AppFont.body)
                if isBundled {
                    Stepper("\(bundleSize) per slot", value: $bundleSize, in: 2 ... 100)
                        .font(AppFont.mono)
                } else {
                    Stepper("\(slots) slot\(slots == 1 ? "" : "s")", value: $slots, in: 0 ... 10)
                        .font(AppFont.mono)
                }
            }
            .navigationTitle("Add Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        guard !name.isEmpty else {
                            return
                        }
                        let item = GearItem(
                            name: name,
                            description: desc,
                            quantity: isBundled ? bundleSize : 1,
                            slots: isBundled ? 1 : slots,
                            bundleSize: isBundled ? bundleSize : nil
                        )
                        onAdd(item)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

struct EditGearItemSheet: View {
    let item: GearItem
    let onSave: (GearItem) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    @State private var desc: String
    @State private var quantity: Int
    @State private var slots: Int
    @State private var isBundled: Bool
    @State private var bundleSize: Int

    init(item: GearItem, onSave: @escaping (GearItem) -> Void) {
        self.item = item
        self.onSave = onSave
        _name = State(initialValue: item.name)
        _desc = State(initialValue: item.description)
        _quantity = State(initialValue: item.quantity)
        _slots = State(initialValue: item.slots)
        _isBundled = State(initialValue: item.bundleSize != nil)
        _bundleSize = State(initialValue: item.bundleSize ?? 20)
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $name)
                    .font(AppFont.body)
                TextField("Description", text: $desc, axis: .vertical)
                    .font(AppFont.body)
                    .lineLimit(2 ... 4)
                HStack {
                    Text("Quantity").font(AppFont.label)
                    Spacer()
                    TextField("Qty", value: $quantity, format: .number)
                        .keyboardType(.numberPad)
                        .font(AppFont.mono)
                        .frame(width: 60)
                        .multilineTextAlignment(.trailing)
                }
                Toggle("Bundled", isOn: $isBundled)
                    .font(AppFont.body)
                if isBundled {
                    Stepper("\(bundleSize) per slot", value: $bundleSize, in: 2 ... 100)
                        .font(AppFont.mono)
                } else {
                    Stepper("\(slots) slot\(slots == 1 ? "" : "s")", value: $slots, in: 0 ... 10)
                        .font(AppFont.mono)
                }
            }
            .navigationTitle("Edit Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard !name.isEmpty else {
                            return
                        }
                        var updated = item
                        updated.name = name
                        updated.description = desc
                        updated.quantity = max(0, quantity)
                        updated.slots = isBundled ? 1 : slots
                        updated.bundleSize = isBundled ? bundleSize : nil
                        onSave(updated)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
