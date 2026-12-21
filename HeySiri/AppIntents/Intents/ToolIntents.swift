import AppIntents
import Foundation

// MARK: - Custom tool intents
// Official 27.3 form: `@AppIntent(.tool)`.
// Do **not** add `.tool` to intents that already adopt a Siri-supported schema
// such as `.notes.createNote` or `.system.open`.

#if HEYSIRI_SIRI_AI_SDK
@AppIntent(.tool)
#endif
struct CreateQuickNoteToolIntent: AppIntent {
    static let title: LocalizedStringResource = "快速新增備忘錄"
    static let description = IntentDescription("在 HeySiri 新增一則備忘錄，可指定標題、內容與是否釘選。")
    static let supportedModes: IntentModes = .background

    @Parameter(title: "標題", description: "備忘錄標題，例如「週末採買」。")
    var title: String

    @Parameter(title: "內容", description: "備忘錄本文。")
    var body: String

    @Parameter(title: "釘選", description: "是否釘選在列表最上方。", default: false)
    var isPinned: Bool

    func perform() async throws -> some IntentResult & ReturnsValue<NoteEntity> & ProvidesDialog {
        let record = await NoteStore.shared.createNote(
            title: title,
            body: body,
            folderID: "folder-life",
            isPinned: isPinned
        )
        await SpotlightIndexer.index(note: record)
        let entity = await NoteEntity.make(from: record)
        return .result(value: entity, dialog: "已新增備忘錄「\(title)」。")
    }
}

#if HEYSIRI_SIRI_AI_SDK
@AppIntent(.tool)
#endif
struct SearchNotesToolIntent: AppIntent {
    static let title: LocalizedStringResource = "搜尋備忘錄"
    static let description = IntentDescription("用關鍵字搜尋 HeySiri 裡的備忘錄。")
    static let supportedModes: IntentModes = .background

    @Parameter(title: "關鍵字", description: "要搜尋的字詞，例如「三杯雞」或「象山」。")
    var query: String

    func perform() async throws -> some IntentResult & ReturnsValue<[NoteEntity]> & ProvidesDialog {
        let records = await NoteStore.shared.search(query)
        let entities = await NoteEntity.makeAll(from: records)
        let dialog: IntentDialog = records.isEmpty
            ? "找不到符合「\(query)」的備忘錄。"
            : "找到 \(records.count) 則和「\(query)」相關的備忘錄。"
        return .result(value: entities, dialog: dialog)
    }
}

#if HEYSIRI_SIRI_AI_SDK
@AppIntent(.tool)
#endif
struct PinNoteToolIntent: AppIntent {
    static let title: LocalizedStringResource = "釘選備忘錄"
    static let description = IntentDescription("把指定的 HeySiri 備忘錄釘選或取消釘選。")
    static let supportedModes: IntentModes = .background

    @Parameter(title: "備忘錄", description: "要釘選的備忘錄。")
    var note: NoteEntity

    @Parameter(title: "釘選", description: "true 表示釘選，false 表示取消釘選。", default: true)
    var isPinned: Bool

    func perform() async throws -> some IntentResult & ReturnsValue<NoteEntity> & ProvidesDialog {
        guard let record = await NoteStore.shared.setPinned(noteID: note.id, isPinned: isPinned) else {
            throw $note.needsValueError("找不到這則備忘錄。")
        }
        await SpotlightIndexer.index(note: record)
        let entity = await NoteEntity.make(from: record)
        let dialog: IntentDialog = isPinned ? "已釘選「\(record.title)」。" : "已取消釘選「\(record.title)」。"
        return .result(value: entity, dialog: dialog)
    }
}

#if HEYSIRI_SIRI_AI_SDK
@AppIntent(.tool)
#endif
struct SearchTripsToolIntent: AppIntent {
    static let title: LocalizedStringResource = "搜尋週末行程"
    static let description = IntentDescription("依出發地、目的地、日期與交通方式，從 HeySiri 備忘錄找出相關行程。")
    static let supportedModes: IntentModes = .background

    @Parameter(title: "搜尋條件", description: "由自然語言填入的行程條件。")
    var search: TripSearchEntity

    func perform() async throws -> some IntentResult & ReturnsValue<[NoteEntity]> & ProvidesDialog {
        let keyword = [search.destination, search.origin, search.dateDescription]
            .filter { !$0.isEmpty }
            .joined(separator: " ")
        let records = await NoteStore.shared.search(search.destination.isEmpty ? keyword : search.destination)
        let entities = await NoteEntity.makeAll(from: records)
        return .result(
            value: entities,
            dialog: "已用「\(search.origin) → \(search.destination)」搜尋，找到 \(records.count) 則相關備忘錄。"
        )
    }
}

#if HEYSIRI_SIRI_AI_SDK
@AppIntent(.tool)
#endif
struct ReadWalletBalanceToolIntent: AppIntent {
    static let title: LocalizedStringResource = "查詢帳戶餘額"
    static let description = IntentDescription("查詢 HeySiri 錢包帳戶餘額。這是敏感資料，需要驗證身分。")
    static let supportedModes: IntentModes = .background
    static let authenticationPolicy: IntentAuthenticationPolicy = .requiresLocalDeviceAuthentication

    @Parameter(title: "帳戶", description: "要查詢的錢包帳戶。")
    var account: WalletAccountEntity

    func perform() async throws -> some IntentResult & ReturnsValue<WalletAccountEntity> & ProvidesDialog {
        guard let record = await WalletStore.shared.account(id: account.id) else {
            throw $account.needsValueError("找不到這個帳戶。")
        }
        let entity = WalletAccountEntity(record: record)
        let formatted = NumberFormatter.twd.string(from: NSDecimalNumber(decimal: record.balanceTWD)) ?? "\(record.balanceTWD)"
        return .result(value: entity, dialog: "「\(record.nickname)」目前餘額為新台幣 \(formatted) 元。")
    }
}

extension NumberFormatter {
    static let twd: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter
    }()
}
