import AppIntents
import CoreSpotlight
import Foundation

// MARK: - Notes schema entities
// These types adopt Apple's `.notes` domain so Siri / Apple Intelligence can
// treat HeySiri as a notes app even outside the Siri AI Developer Preview.

@AppEntity(schema: .notes.account)
struct NotesAccountEntity {
    static let defaultQuery = NotesAccountQuery()

    let id: String
    var name: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)")
    }

    init(id: String, name: String) {
        self.id = id
        self.name = name
    }

    init(record: AccountRecord) {
        self.init(id: record.id, name: record.name)
    }
}

struct NotesAccountQuery: EntityStringQuery {
    func entities(for identifiers: [NotesAccountEntity.ID]) async throws -> [NotesAccountEntity] {
        var result: [NotesAccountEntity] = []
        for id in identifiers {
            if let record = await NoteStore.shared.account(id: id) {
                result.append(NotesAccountEntity(record: record))
            }
        }
        return result
    }

    func entities(matching string: String) async throws -> [NotesAccountEntity] {
        await NoteStore.shared.allAccounts()
            .filter { $0.name.localizedCaseInsensitiveContains(string) }
            .map(NotesAccountEntity.init(record:))
    }

    func suggestedEntities() async throws -> [NotesAccountEntity] {
        await NoteStore.shared.allAccounts().map(NotesAccountEntity.init(record:))
    }
}

@AppEntity(schema: .notes.folder)
struct FolderEntity {
    static let defaultQuery = FolderEntityQuery()

    let id: String
    var name: String
    var parentFolder: FolderEntity?
    var account: NotesAccountEntity?

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)")
    }

    init(id: String, name: String, parentFolder: FolderEntity? = nil, account: NotesAccountEntity? = nil) {
        self.id = id
        self.name = name
        self.parentFolder = parentFolder
        self.account = account
    }
}

struct FolderEntityQuery: EntityStringQuery {
    func entities(for identifiers: [FolderEntity.ID]) async throws -> [FolderEntity] {
        var result: [FolderEntity] = []
        for id in identifiers {
            if let folder = await FolderEntity.make(id: id) {
                result.append(folder)
            }
        }
        return result
    }

    func entities(matching string: String) async throws -> [FolderEntity] {
        let folders = await NoteStore.shared.allFolders().filter {
            $0.name.localizedCaseInsensitiveContains(string)
        }
        var result: [FolderEntity] = []
        for folder in folders {
            if let entity = await FolderEntity.make(id: folder.id) {
                result.append(entity)
            }
        }
        return result
    }

    func suggestedEntities() async throws -> [FolderEntity] {
        var result: [FolderEntity] = []
        for folder in await NoteStore.shared.allFolders() {
            if let entity = await FolderEntity.make(id: folder.id) {
                result.append(entity)
            }
        }
        return result
    }
}

extension FolderEntity {
    static func make(id: String) async -> FolderEntity? {
        guard let record = await NoteStore.shared.folder(id: id) else { return nil }
        var parent: FolderEntity?
        if let parentID = record.parentFolderID, let parentRecord = await NoteStore.shared.folder(id: parentID) {
            parent = FolderEntity(id: parentRecord.id, name: parentRecord.name)
        }
        let accountRecord = record.id.contains("work") ? SeedData.workAccount : SeedData.personalAccount
        return FolderEntity(
            id: record.id,
            name: record.name,
            parentFolder: parent,
            account: NotesAccountEntity(record: accountRecord)
        )
    }
}

/// Primary note entity. Conforms to the `.notes.note` schema **and** `IndexedEntity`
/// so Siri AI can answer personal-context questions from the Spotlight semantic index.
@AppEntity(schema: .notes.note)
struct NoteEntity: IndexedEntity {
    static let defaultQuery = NoteEntityQuery()

    let id: String
    var name: AttributedString
    var content: AttributedString?
    var attachments: [IntentFile]
    var isPinned: Bool
    var creationDate: Date?
    var modificationDate: Date?
    var folder: FolderEntity?

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: "\(String(name.characters))",
            subtitle: isPinned ? "已釘選" : "備忘錄"
        )
    }

    init(
        id: String,
        name: AttributedString,
        content: AttributedString?,
        attachments: [IntentFile],
        isPinned: Bool,
        creationDate: Date?,
        modificationDate: Date?,
        folder: FolderEntity?
    ) {
        self.id = id
        self.name = name
        self.content = content
        self.attachments = attachments
        self.isPinned = isPinned
        self.creationDate = creationDate
        self.modificationDate = modificationDate
        self.folder = folder
    }

    static func make(from record: NoteRecord) async -> NoteEntity {
        NoteEntity(
            id: record.id,
            name: AttributedString(record.title),
            content: AttributedString(record.body),
            attachments: [],
            isPinned: record.isPinned,
            creationDate: record.createdAt,
            modificationDate: record.updatedAt,
            folder: await FolderEntity.make(id: record.folderID)
        )
    }

    static func makeAll(from records: [NoteRecord]) async -> [NoteEntity] {
        var result: [NoteEntity] = []
        for record in records {
            result.append(await make(from: record))
        }
        return result
    }
}

struct NoteEntityQuery: EntityStringQuery, IndexedEntityQuery {
    func entities(for identifiers: [NoteEntity.ID]) async throws -> [NoteEntity] {
        var result: [NoteEntity] = []
        for id in identifiers {
            if let record = await NoteStore.shared.note(id: id) {
                result.append(await NoteEntity.make(from: record))
            }
        }
        return result
    }

    func entities(matching string: String) async throws -> [NoteEntity] {
        await NoteEntity.makeAll(from: await NoteStore.shared.search(string))
    }

    func suggestedEntities() async throws -> [NoteEntity] {
        await NoteEntity.makeAll(from: await NoteStore.shared.allNotes())
    }

    func reindexEntities(for identifiers: [NoteEntity.ID], indexDescription: CSSearchableIndexDescription) async throws {
        let entities = try await entities(for: identifiers)
        try await CSSearchableIndex(name: SpotlightIndexer.indexName).indexAppEntities(entities)
    }

    func reindexAllEntities(indexDescription: CSSearchableIndexDescription) async throws {
        await SpotlightIndexer.reindexAll()
    }
}
