import SwiftUI
import ShadowdarkKit

struct GearSection: View {
    @Binding var character: PlayerCharacter
    @State private var newItemName = ""
    @State private var newItemSlots = 1
    @State private var newItemBundled = false
    @State private var newItemBundleSize = 20

    var body: some View {
        Section {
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
                        if let bundle = itemBinding.wrappedValue.bundleSize {
                            let slots = itemBinding.wrappedValue.totalSlots
                            Text("\(bundle) per slot (\(slots) slot\(slots == 1 ? "" : "s"))")
                                .font(AppFont.small)
                                .foregroundStyle(.secondary)
                        } else {
                            let slots = itemBinding.wrappedValue.slots
                            Text("\(slots) slot\(slots == 1 ? "" : "s") each")
                                .font(AppFont.small)
                                .foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                    Stepper("x\(itemBinding.wrappedValue.quantity)", value: itemBinding.quantity, in: 1...999)
                        .font(AppFont.mono)
                        .fixedSize()
                }
            }
            .onDelete { indices in
                character.gear.remove(atOffsets: indices)
            }

            HStack {
                TextField("Item name", text: $newItemName).font(AppFont.body)
                if newItemBundled {
                    Stepper("\(newItemBundleSize)/slot", value: $newItemBundleSize, in: 2...100)
                        .font(AppFont.mono)
                        .fixedSize()
                } else {
                    Stepper("\(newItemSlots) slot\(newItemSlots == 1 ? "" : "s")", value: $newItemSlots, in: 0...10)
                        .font(AppFont.mono)
                        .fixedSize()
                }
                Button("Add") {
                    guard !newItemName.isEmpty else { return }
                    let item = GearItem(
                        name: newItemName,
                        slots: newItemBundled ? 1 : newItemSlots,
                        bundleSize: newItemBundled ? newItemBundleSize : nil
                    )
                    character.gear.append(item)
                    newItemName = ""
                    newItemSlots = 1
                    newItemBundleSize = 20
                }
                .disabled(newItemName.isEmpty)
            }
            Toggle("Bundled (e.g. arrows)", isOn: $newItemBundled)
                .font(AppFont.small)
        } header: {
            Text("Gear & Inventory")
        }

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
