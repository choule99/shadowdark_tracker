import SFSafeSymbols
import SwiftUI

struct RollLogView: View {
    @Environment(EncounterManager.self) private var manager

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Combat Log")
                    .font(AppFont.heading)
                Spacer()
                Button("Clear", systemSymbol: .trash) {
                    manager.encounter.rollLog.removeAll()
                }
                .controlSize(.regular)
                .buttonStyle(.borderless)
                .help("Clear all combat log entries")
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

            Divider()

            if manager.encounter.rollLog.isEmpty {
                ContentUnavailableView("No Activity", systemImage: SFSymbol.scroll.rawValue, description: Text("Combat actions will appear here"))
                    .frame(maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        ForEach(manager.encounter.rollLog) { entry in
                            CombatLogEntryView(entry: entry)
                                .contextMenu {
                                    Button("Delete Entry", role: .destructive) {
                                        manager.encounter.rollLog.removeAll { $0.id == entry.id }
                                    }
                                }
                            Divider().padding(.leading, 28)
                        }
                    }
                }
            }
        }
    }
}
