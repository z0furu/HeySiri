import Foundation

actor JournalStore {
    static let shared = JournalStore()

    private var entries: [JournalRecord] = []

    func bootstrap(_ entries: [JournalRecord]) {
        if self.entries.isEmpty {
            self.entries = entries
        }
    }

    func allEntries() -> [JournalRecord] {
        entries.sorted { $0.entryDate > $1.entryDate }
    }

    func entry(id: String) -> JournalRecord? {
        entries.first { $0.id == id }
    }

    @discardableResult
    func create(title: String?, message: String, date: Date) -> JournalRecord {
        let entry = JournalRecord(
            id: UUID().uuidString,
            title: title ?? "未命名日記",
            message: message,
            entryDate: date
        )
        entries.insert(entry, at: 0)
        return entry
    }
}
