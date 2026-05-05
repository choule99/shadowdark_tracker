import AppKit
import Foundation

@Observable final class TemplateStore {
    var templates: [CombatantTemplate] = []

    private var directory: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return docs.appendingPathComponent("ShadowdarkTracker/templates", isDirectory: true)
    }

    init() {
        ensureDirectory()
        loadAll()
    }

    private func ensureDirectory() {
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    func loadAll() {
        guard let files = try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil) else {
            return
        }
        templates = files
            .filter { $0.pathExtension == "sdtemplate" }
            .compactMap { url in
                guard let data = try? Data(contentsOf: url) else {
                    return nil
                }
                return try? FileService.decode(CombatantTemplate.self, from: data)
            }
            .sorted { $0.name < $1.name }
    }

    func save(_ template: CombatantTemplate) throws {
        let url = directory.appendingPathComponent("\(template.id.uuidString).sdtemplate")
        let data = try FileService.encode(template)
        try data.write(to: url)
        loadAll()
    }

    @discardableResult @MainActor func importTemplates() -> Int {
        let panel = NSOpenPanel()
        panel.title = "Import Templates"
        panel.allowsMultipleSelection = true
        panel.message = "Select one or more .sdtemplate files to import"

        guard panel.runModal() == .OK else {
            return 0
        }

        var count = 0
        for url in panel.urls {
            guard let data = try? Data(contentsOf: url),
                  let template = try? FileService.decode(CombatantTemplate.self, from: data) else {
                continue
            }
            try? save(template)
            count += 1
        }
        return count
    }

    func delete(_ template: CombatantTemplate) {
        let url = directory.appendingPathComponent("\(template.id.uuidString).sdtemplate")
        try? FileManager.default.removeItem(at: url)
        loadAll()
    }
}
