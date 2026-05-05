import Foundation
import ShadowdarkKit

@Observable final class CharacterStore {
    var characters: [PlayerCharacter] = []
    var selectedCharacterID: UUID?

    private var directory: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return docs.appendingPathComponent("ShadowdarkCharacter/characters", isDirectory: true)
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
        characters = files
            .filter { $0.pathExtension == "sdchar" }
            .compactMap { url in
                guard let data = try? Data(contentsOf: url) else {
                    return nil
                }
                return try? ShadowdarkCoder.decode(PlayerCharacter.self, from: data)
            }
            .sorted { $0.modifiedAt > $1.modifiedAt }
    }

    func save(_ character: PlayerCharacter) {
        let url = directory.appendingPathComponent("\(character.id.uuidString).sdchar")
        guard let data = try? ShadowdarkCoder.encode(character) else {
            return
        }
        try? data.write(to: url)
    }

    func createCharacter() -> PlayerCharacter {
        let character = PlayerCharacter()
        save(character)
        characters.insert(character, at: 0)
        selectedCharacterID = character.id
        return character
    }

    func updateCharacter(_ character: PlayerCharacter) {
        var updated = character
        updated.modifiedAt = Date()
        save(updated)
        if let index = characters.firstIndex(where: { $0.id == character.id }) {
            characters[index] = updated
        }
        characters.sort { $0.modifiedAt > $1.modifiedAt }
    }

    @discardableResult func importCharacter(from data: Data) throws -> PlayerCharacter {
        let character = try ShadowdarklingsImporter.importCharacter(from: data)
        save(character)
        characters.insert(character, at: 0)
        selectedCharacterID = character.id
        return character
    }

    func delete(_ character: PlayerCharacter) {
        let url = directory.appendingPathComponent("\(character.id.uuidString).sdchar")
        try? FileManager.default.removeItem(at: url)
        characters.removeAll { $0.id == character.id }
        if selectedCharacterID == character.id {
            selectedCharacterID = characters.first?.id
        }
    }
}
