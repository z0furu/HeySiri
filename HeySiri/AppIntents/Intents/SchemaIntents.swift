import AppIntents
import Foundation
import GeoToolbox

// MARK: - App Schema intents
// `.notes.createNote` and `.notes.appendText` are already available to Siri,
// so they must **not** also be marked `@AppIntent(.tool)`.
// `.journal.createEntry` is Shortcuts-only; on iOS 27.3 you may promote it with
// `@AppIntent(.tool, schema: .journal.createEntry)` if you want Siri to call it.

@AppIntent(schema: .notes.createNote)
struct CreateNoteSchemaIntent {
    var name: AttributedString
    var content: AttributedString?
    var attachments: [IntentFile]
    var isPinned: Bool
    var folder: FolderEntity?

    func perform() async throws -> some ReturnsValue<NoteEntity> {
        let title = String(name.characters)
        let body = content.map { String($0.characters) } ?? ""
        let record = await NoteStore.shared.createNote(
            title: title.isEmpty ? "未命名備忘錄" : title,
            body: body,
            folderID: folder?.id ?? "folder-life",
            isPinned: isPinned
        )
        await SpotlightIndexer.index(note: record)
        return .result(value: await NoteEntity.make(from: record))
    }
}

@AppIntent(schema: .notes.appendText)
struct AppendNoteTextSchemaIntent {
    var content: AttributedString
    var target: NoteEntity

    func perform() async throws -> some ReturnsValue<NoteEntity> {
        let text = String(content.characters)
        guard let record = await NoteStore.shared.append(noteID: target.id, text: text) else {
            throw $target.needsValueError("找不到這則備忘錄。")
        }
        await SpotlightIndexer.index(note: record)
        return .result(value: await NoteEntity.make(from: record))
    }
}

@AppIntent(schema: .journal.createEntry)
struct CreateJournalEntrySchemaIntent {
    var message: AttributedString
    var title: String?
    var location: GeoToolbox.PlaceDescriptor?
    var mediaItems: [IntentFile]
    var entryDate: Date?

    func perform() async throws -> some ReturnsValue<JournalEntryEntity> {
        let record = await JournalStore.shared.create(
            title: title,
            message: String(message.characters),
            date: entryDate ?? Date()
        )
        return .result(value: JournalEntryEntity(record: record))
    }
}

/// Opens a note when the person taps a Spotlight result or a Siri card.
@AppIntent(schema: .system.open)
struct OpenNoteIntent: OpenIntent {
    static let title: LocalizedStringResource = "打開備忘錄"
    static let supportedModes: IntentModes = .foreground(.immediate)

    @Parameter(title: "備忘錄")
    var target: NoteEntity

    @MainActor
    func perform() async throws -> some IntentResult {
        AppNavigator.shared.openNote(id: target.id)
        return .result()
    }
}
