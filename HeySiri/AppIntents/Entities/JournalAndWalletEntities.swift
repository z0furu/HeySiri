import AppIntents
import CoreSpotlight
import Foundation
import GeoToolbox

@AppEntity(schema: .journal.entry)
struct JournalEntryEntity: IndexedEntity {
    static let defaultQuery = JournalEntryQuery()

    let id: String
    var title: String?
    var message: AttributedString?
    var mediaItems: [IntentFile]
    var entryDate: Date?
    var location: GeoToolbox.PlaceDescriptor?

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(title ?? "日記")")
    }

    init(
        id: String,
        title: String?,
        message: AttributedString?,
        mediaItems: [IntentFile],
        entryDate: Date?,
        location: GeoToolbox.PlaceDescriptor?
    ) {
        self.id = id
        self.title = title
        self.message = message
        self.mediaItems = mediaItems
        self.entryDate = entryDate
        self.location = location
    }

    init(record: JournalRecord) {
        self.init(
            id: record.id,
            title: record.title,
            message: AttributedString(record.message),
            mediaItems: [],
            entryDate: record.entryDate,
            location: nil
        )
    }
}

struct JournalEntryQuery: EntityStringQuery {
    func entities(for identifiers: [JournalEntryEntity.ID]) async throws -> [JournalEntryEntity] {
        var result: [JournalEntryEntity] = []
        for id in identifiers {
            if let record = await JournalStore.shared.entry(id: id) {
                result.append(JournalEntryEntity(record: record))
            }
        }
        return result
    }

    func entities(matching string: String) async throws -> [JournalEntryEntity] {
        await JournalStore.shared.allEntries()
            .filter {
                $0.title.localizedCaseInsensitiveContains(string) ||
                $0.message.localizedCaseInsensitiveContains(string)
            }
            .map(JournalEntryEntity.init(record:))
    }

    func suggestedEntities() async throws -> [JournalEntryEntity] {
        await JournalStore.shared.allEntries().map(JournalEntryEntity.init(record:))
    }
}

/// Custom (non-schema) entity used by capability 06.
/// Sensitive values such as balance should require authentication before Siri reads them aloud.
struct WalletAccountEntity: AppEntity, IndexedEntity {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "錢包帳戶")
    static let defaultQuery = WalletAccountQuery()

    /// Entity-level policy. On iOS 27.3 this also gates Siri responses for the whole entity.
    /// Property-level policies (`@Property(..., authenticationPolicy:)`) require the 27.3 SDK.
    static let authenticationPolicy: IntentAuthenticationPolicy = .alwaysAllowed

    var id: String

    #if HEYSIRI_SIRI_AI_SDK
    @Property(title: "暱稱", description: "帳戶暱稱，例如「薪轉帳戶」。", authenticationPolicy: .requiresAuthentication)
    var nickname: String

    @Property(title: "分行", description: "開戶分行或帳戶類型。", authenticationPolicy: .requiresAuthentication)
    var branch: String

    @Property(
        title: "餘額",
        description: "目前餘額，單位為新台幣元。",
        authenticationPolicy: .requiresLocalDeviceAuthentication
    )
    var balanceTWD: Double

    /// Internal-only: Siri and Shortcuts never see this property.
    @Property(title: "內部代碼", visibility: .internal)
    var routingNumber: String
    #else
    @Property(title: "暱稱")
    var nickname: String

    @Property(title: "分行")
    var branch: String

    @Property(title: "餘額")
    var balanceTWD: Double

    @Property(title: "內部代碼")
    var routingNumber: String
    #endif

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(nickname)", subtitle: "\(branch)")
    }

    init(record: WalletAccount) {
        self.id = record.id
        self.nickname = record.nickname
        self.branch = record.branch
        self.balanceTWD = NSDecimalNumber(decimal: record.balanceTWD).doubleValue
        self.routingNumber = record.routingNumber
    }
}

struct WalletAccountQuery: EntityStringQuery {
    func entities(for identifiers: [WalletAccountEntity.ID]) async throws -> [WalletAccountEntity] {
        var result: [WalletAccountEntity] = []
        for id in identifiers {
            if let record = await WalletStore.shared.account(id: id) {
                result.append(WalletAccountEntity(record: record))
            }
        }
        return result
    }

    func entities(matching string: String) async throws -> [WalletAccountEntity] {
        await WalletStore.shared.allAccounts()
            .filter { $0.nickname.localizedCaseInsensitiveContains(string) }
            .map(WalletAccountEntity.init(record:))
    }

    func suggestedEntities() async throws -> [WalletAccountEntity] {
        await WalletStore.shared.allAccounts().map(WalletAccountEntity.init(record:))
    }
}

/// Generable search criteria. Siri can fill this from a sentence without querying the app.
/// Official 27.3 form:
/// ```
/// @AppEntity(.generable)
/// struct TripSearchEntity: TransientAppEntity { ... }
/// ```
#if HEYSIRI_SIRI_AI_SDK
@AppEntity(.generable)
#endif
struct TripSearchEntity: TransientAppEntity {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "行程搜尋條件")

    #if HEYSIRI_SIRI_AI_SDK
    @Property(title: "出發地", description: "出發城市或車站，例如「台北」。")
    var origin: String

    @Property(title: "目的地", description: "目的地城市或景點，例如「象山」。")
    var destination: String

    @Property(title: "日期", description: "自然語言日期，例如「這週六早上」。")
    var dateDescription: String

    @Property(title: "交通方式", description: "例如「捷運」、「步行」、「高鐵」。")
    var cabin: String
    #else
    @Property(title: "出發地")
    var origin: String

    @Property(title: "目的地")
    var destination: String

    @Property(title: "日期")
    var dateDescription: String

    @Property(title: "交通方式")
    var cabin: String
    #endif

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(origin) → \(destination)")
    }

    init() {
        origin = ""
        destination = ""
        dateDescription = ""
        cabin = ""
    }

    init(origin: String, destination: String, dateDescription: String, cabin: String) {
        self.origin = origin
        self.destination = destination
        self.dateDescription = dateDescription
        self.cabin = cabin
    }
}

enum CabinStyle: String, AppEnum {
    case metro
    case walk
    case hsr

    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "交通方式")
    static let caseDisplayRepresentations: [CabinStyle: DisplayRepresentation] = [
        .metro: "捷運",
        .walk: "步行",
        .hsr: "高鐵"
    ]
}
