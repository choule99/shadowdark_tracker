import Foundation
import AppKit

enum FileService {
    private static let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        e.outputFormatting = [.prettyPrinted, .sortedKeys]
        return e
    }()

    private static let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    private static var baseDirectory: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return docs.appendingPathComponent("ShadowdarkTracker", isDirectory: true)
    }

    static var encountersDirectory: URL {
        baseDirectory.appendingPathComponent("encounters", isDirectory: true)
    }

    static func ensureDirectories() {
        let fm = FileManager.default
        for dir in [encountersDirectory] {
            try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        }
    }

    // MARK: - Encounter

    @MainActor static func saveEncounter(_ encounter: Encounter) throws {
        ensureDirectories()
        let panel = NSSavePanel()
        panel.title = "Save Encounter"
        panel.nameFieldStringValue = "\(encounter.name).sdenc"
        panel.directoryURL = encountersDirectory

        guard panel.runModal() == .OK, let url = panel.url else { return }
        let data = try encoder.encode(encounter)
        try data.write(to: url)
    }

    @MainActor static func loadEncounter() throws -> Encounter? {
        let panel = NSOpenPanel()
        panel.title = "Load Encounter"
        panel.directoryURL = encountersDirectory

        guard panel.runModal() == .OK, let url = panel.url else { return nil }
        let data = try Data(contentsOf: url)
        return try decoder.decode(Encounter.self, from: data)
    }

    @MainActor static func importEncounters() throws -> Int {
        let panel = NSOpenPanel()
        panel.title = "Import Encounters"
        panel.allowsMultipleSelection = true
        panel.message = "Select one or more .sdenc files to import"

        guard panel.runModal() == .OK else { return 0 }

        ensureDirectories()
        let fm = FileManager.default
        var count = 0
        for url in panel.urls {
            let dest = encountersDirectory.appendingPathComponent(url.lastPathComponent)
            if fm.fileExists(atPath: dest.path) {
                try? fm.removeItem(at: dest)
            }
            try fm.copyItem(at: url, to: dest)
            count += 1
        }
        return count
    }

    // MARK: - Auto-Save

    static var autoSaveURL: URL {
        baseDirectory.appendingPathComponent("autosave.sdenc")
    }

    static func autoSaveEncounter(_ encounter: Encounter) {
        ensureDirectories()
        guard let data = try? encoder.encode(encounter) else { return }
        try? data.write(to: autoSaveURL)
    }

    static func loadAutoSave() -> Encounter? {
        guard let data = try? Data(contentsOf: autoSaveURL) else { return nil }
        return try? decoder.decode(Encounter.self, from: data)
    }

    static func removeAutoSave() {
        try? FileManager.default.removeItem(at: autoSaveURL)
    }

    // MARK: - Generic

    static func encode<T: Encodable>(_ value: T) throws -> Data {
        try encoder.encode(value)
    }

    static func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        try decoder.decode(type, from: data)
    }
}
