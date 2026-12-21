import AppIntents
import CoreSpotlight
import Foundation

enum SpotlightIndexer {
    static let indexName = "HeySiriNotes"

    static func reindexAll() async {
        do {
            let notes = await NoteStore.shared.allNotes()
            let entities = await NoteEntity.makeAll(from: notes)
            try await CSSearchableIndex(name: indexName).indexAppEntities(entities)
        } catch {
            print("Spotlight index failed: \(error)")
        }
    }

    static func index(note: NoteRecord) async {
        do {
            let entity = await NoteEntity.make(from: note)
            try await CSSearchableIndex(name: indexName).indexAppEntities([entity])
        } catch {
            print("Spotlight index failed: \(error)")
        }
    }
}
