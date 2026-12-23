import Foundation

actor NoteStore {
    static let shared = NoteStore()

    private var notes: [NoteRecord] = []
    private var folders: [FolderRecord] = []
    private var accounts: [AccountRecord] = []

    func bootstrap(notes: [NoteRecord], folders: [FolderRecord], accounts: [AccountRecord]) {
        if self.notes.isEmpty {
            self.notes = notes
            self.folders = folders
            self.accounts = accounts
        }
    }

    func allNotes() -> [NoteRecord] {
        notes.sorted { lhs, rhs in
            if lhs.isPinned != rhs.isPinned { return lhs.isPinned && !rhs.isPinned }
            return lhs.updatedAt > rhs.updatedAt
        }
    }

    func note(id: String) -> NoteRecord? {
        notes.first { $0.id == id }
    }

    func search(_ query: String) -> [NoteRecord] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return allNotes() }
        return allNotes().filter {
            $0.title.localizedCaseInsensitiveContains(trimmed) ||
            $0.body.localizedCaseInsensitiveContains(trimmed)
        }
    }

    func folder(id: String) -> FolderRecord? {
        folders.first { $0.id == id }
    }

    func allFolders() -> [FolderRecord] { folders }
    func allAccounts() -> [AccountRecord] { accounts }
    func account(id: String) -> AccountRecord? { accounts.first { $0.id == id } }

    @discardableResult
    func createNote(title: String, body: String, folderID: String, isPinned: Bool) -> NoteRecord {
        let now = Date()
        let note = NoteRecord(
            id: UUID().uuidString,
            title: title,
            body: body,
            folderID: folderID,
            isPinned: isPinned,
            createdAt: now,
            updatedAt: now
        )
        notes.insert(note, at: 0)
        return note
    }

    @discardableResult
    func append(noteID: String, text: String) -> NoteRecord? {
        guard let index = notes.firstIndex(where: { $0.id == noteID }) else { return nil }
        notes[index].body += (notes[index].body.isEmpty ? "" : "\n") + text
        notes[index].updatedAt = Date()
        return notes[index]
    }

    @discardableResult
    func setPinned(noteID: String, isPinned: Bool) -> NoteRecord? {
        guard let index = notes.firstIndex(where: { $0.id == noteID }) else { return nil }
        notes[index].isPinned = isPinned
        notes[index].updatedAt = Date()
        return notes[index]
    }

    @discardableResult
    func rename(noteID: String, title: String) -> NoteRecord? {
        guard let index = notes.firstIndex(where: { $0.id == noteID }) else { return nil }
        notes[index].title = title
        notes[index].updatedAt = Date()
        return notes[index]
    }
}
