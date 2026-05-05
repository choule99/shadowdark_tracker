import AppKit
import SFSafeSymbols
import SwiftUI

struct TemplateLibraryView: View {
    @Environment(EncounterManager.self) private var manager
    @Environment(TemplateStore.self) private var templateStore
    @Environment(\.dismiss) private var dismiss

    @State private var searchText = ""
    @State private var showEditor = false
    @State private var quantities: [UUID: Int] = [:]

    private var filtered: [CombatantTemplate] {
        if searchText.isEmpty {
            return templateStore.templates
        }
        let query = searchText.lowercased()
        return templateStore.templates.filter {
            $0.name.lowercased().contains(query) ||
                $0.tags.contains { $0.lowercased().contains(query) }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Monster & NPC Templates")
                    .font(AppFont.heading)
                Spacer()
                Button("Import...") {
                    templateStore.importTemplates()
                }
                .controlSize(.small)
                Button("New Template") { showEditor = true }
                    .controlSize(.small)
            }
            .padding()

            TextField("Search...", text: $searchText)
                .textFieldStyle(.roundedBorder)
                .font(AppFont.body)
                .padding(.horizontal)

            Divider()

            if filtered.isEmpty {
                ContentUnavailableView("No Templates", systemImage: SFSymbol.textDocument.rawValue, description: Text("Create reusable monster and NPC stat blocks"))
                    .frame(maxHeight: .infinity)
            } else {
                List(filtered) { template in
                    HStack(alignment: .center) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(template.name).font(AppFont.bodyBold)
                            TagFlowView(kind: template.kind.label, tags: template.tags)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Stepper(
                            "\(quantities[template.id, default: 1])",
                            value: Binding(
                                get: { quantities[template.id, default: 1] },
                                set: { quantities[template.id] = $0 }
                            ),
                            in: 1 ... 20
                        )
                        .font(AppFont.body)
                        .fixedSize()

                        Button("Add") {
                            let qty = quantities[template.id, default: 1]
                            let baseName = template.combatant.name
                            let names = manager.namesForAdding(baseName: baseName, count: qty)
                            for label in names {
                                var combatant = template.instantiate()
                                combatant.name = label
                                manager.addCombatant(combatant)
                            }
                            quantities[template.id] = 1
                        }
                        .controlSize(.small)
                        .buttonStyle(.borderedProminent)
                        .fixedSize()

                        Button(role: .destructive) {
                            templateStore.delete(template)
                        } label: {
                            Image(systemSymbol: .trash)
                        }
                        .controlSize(.small)
                        .fixedSize()
                        .help("Delete this template")
                    }
                    .frame(minHeight: 44)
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
        .frame(minWidth: 550, idealWidth: 700, maxWidth: .infinity, minHeight: 450, idealHeight: 600, maxHeight: .infinity)
        .background(ResizableSheet())
        .sheet(isPresented: $showEditor) {
            TemplateEditorView()
        }
    }
}

private struct TagWrapLayout: Layout {
    var spacing: CGFloat = 4
    var lineSpacing: CGFloat = 4

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        layoutSubviews(proposal: proposal, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layoutSubviews(proposal: proposal, subviews: subviews)
        for (index, offset) in result.offsets.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + offset.x, y: bounds.minY + offset.y), proposal: .unspecified)
        }
    }

    private func layoutSubviews(proposal: ProposedViewSize, subviews: Subviews) -> (offsets: [CGPoint], size: CGSize) {
        let maxWidth = proposal.width ?? .infinity
        var offsets: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxX: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + lineSpacing
                rowHeight = 0
            }
            offsets.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            maxX = max(maxX, x - spacing)
        }

        return (offsets, CGSize(width: maxX, height: y + rowHeight))
    }
}

private struct ResizableSheet: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            view.window?.styleMask.insert(.resizable)
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {}
}

private struct TagFlowView: View {
    let kind: String
    let tags: [String]

    var body: some View {
        TagWrapLayout {
            Text(kind)
                .font(AppFont.small)
                .padding(.horizontal, 4)
                .padding(.vertical, 1)
                .background(.secondary.opacity(0.2))
                .clipShape(Capsule())
            ForEach(tags, id: \.self) { tag in
                Text(tag)
                    .font(AppFont.small)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
