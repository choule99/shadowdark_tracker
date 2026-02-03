import SwiftUI

struct TemplateLibraryView: View {
    @Environment(EncounterManager.self) private var manager
    @Environment(TemplateStore.self) private var templateStore
    @Environment(\.dismiss) private var dismiss

    @State private var searchText = ""
    @State private var showEditor = false

    private var filtered: [CombatantTemplate] {
        if searchText.isEmpty { return templateStore.templates }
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
                ContentUnavailableView("No Templates", systemImage: "doc.text", description: Text("Create reusable monster and NPC stat blocks"))
                    .frame(maxHeight: .infinity)
            } else {
                List(filtered) { template in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(template.name).font(AppFont.bodyBold)
                            HStack(spacing: 4) {
                                Text(template.kind.label)
                                    .font(AppFont.small)
                                    .padding(.horizontal, 4)
                                    .padding(.vertical, 1)
                                    .background(.secondary.opacity(0.2))
                                    .clipShape(Capsule())
                                ForEach(template.tags, id: \.self) { tag in
                                    Text(tag)
                                        .font(AppFont.small)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        Spacer()
                        Button("Add") {
                            manager.addFromTemplate(template)
                            dismiss()
                        }
                        .controlSize(.small)
                        .buttonStyle(.borderedProminent)

                        Button(role: .destructive) {
                            templateStore.delete(template)
                        } label: {
                            Image(systemName: "trash")
                        }
                        .controlSize(.small)
                    }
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
        .frame(width: 500, height: 450)
        .sheet(isPresented: $showEditor) {
            TemplateEditorView()
        }
    }
}
