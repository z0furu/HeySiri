import Foundation

struct NoteRecord: Identifiable, Hashable, Sendable {
    var id: String
    var title: String
    var body: String
    var folderID: String
    var isPinned: Bool
    var createdAt: Date
    var updatedAt: Date
}

struct FolderRecord: Identifiable, Hashable, Sendable {
    var id: String
    var name: String
    var parentFolderID: String?
}

struct AccountRecord: Identifiable, Hashable, Sendable {
    var id: String
    var name: String
}

struct JournalRecord: Identifiable, Hashable, Sendable {
    var id: String
    var title: String
    var message: String
    var entryDate: Date
}

struct WalletAccount: Identifiable, Hashable, Sendable {
    var id: String
    var nickname: String
    var branch: String
    var balanceTWD: Decimal
    var routingNumber: String
}

struct TripSearchDraft: Hashable, Sendable {
    var origin: String
    var destination: String
    var dateDescription: String
    var cabin: String
}
