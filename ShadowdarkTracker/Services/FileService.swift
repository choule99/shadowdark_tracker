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
        panel.allowedContentTypes = [.json]
        panel.allowsOtherFileTypes = false
        panel.nameFieldStringValue = "\(encounter.name).sdenc"
        panel.directoryURL = encountersDirectory

        guard panel.runModal() == .OK, let url = panel.url else { return }
        let data = try encoder.encode(encounter)
        try data.write(to: url)
    }

    @MainActor static func loadEncounter() throws -> Encounter? {
        let panel = NSOpenPanel()
        panel.title = "Load Encounter"
        panel.allowedContentTypes = [.json]
        panel.allowsOtherFileTypes = true
        panel.directoryURL = encountersDirectory

        guard panel.runModal() == .OK, let url = panel.url else { return nil }
        let data = try Data(contentsOf: url)
        return try decoder.decode(Encounter.self, from: data)
    }

    // MARK: - Generic

    static func encode<T: Encodable>(_ value: T) throws -> Data {
        try encoder.encode(value)
    }

    static func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        try decoder.decode(type, from: data)
    }
}
