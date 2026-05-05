import Foundation

@Observable final class PartyStore {
    var parties: [Party] = []

    private var directory: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return docs.appendingPathComponent("ShadowdarkTracker/parties", isDirectory: true)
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
        parties = files
            .filter { $0.pathExtension == "sdparty" }
            .compactMap { url in
                guard let data = try? Data(contentsOf: url) else {
                    return nil
                }
                return try? FileService.decode(Party.self, from: data)
            }
            .sorted { $0.name < $1.name }
    }

    func save(_ party: Party) throws {
        let url = directory.appendingPathComponent("\(party.id.uuidString).sdparty")
        let data = try FileService.encode(party)
        try data.write(to: url)
        loadAll()
    }

    func delete(_ party: Party) {
        let url = directory.appendingPathComponent("\(party.id.uuidString).sdparty")
        try? FileManager.default.removeItem(at: url)
        loadAll()
    }
}
