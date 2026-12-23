# HeySiri

[![iOS Build](https://github.com/z0furu/HeySiri/actions/workflows/ios-build.yml/badge.svg)](https://github.com/z0furu/HeySiri/actions/workflows/ios-build.yml)

HeySiri 是一份 **純 UIKit** 的 iOS 參考範例，用來說明既有 UIKit App 能如何接到 **iOS 27.3 Siri AI Developer Preview**（建立在 App Intents 之上）。介面、種子資料、測試語句與本文件皆使用 **繁體中文（zh-TW）**。

目標讀者是已經有 UIKit 專案的工程師：看完應能判斷每一項能力的整合點、邊界，以及哪些程式可以原樣搬到其他 App。

## 這個範例刻意遵守的架構

- App 畫面全部使用 UIKit：`AppDelegate` + `SceneDelegate`、`UINavigationController`、`UITableViewController` / `UIViewController`、程式化 Auto Layout。
- **唯一例外**：Siri 的 inline 卡片（`CardSnippet` / `SnippetRepresentableEntity`）必須提供 SwiftUI `View`。這段程式被隔離在 `HeySiri/Capabilities/05-VisualSnippets/NoteSnippetCard.swift`。其餘畫面維持 100% UIKit。
- 畫面感知使用 UIKit API：`NSUserActivity.appEntityIdentifier`、`UIView.appEntityIdentifier`、`UITableViewAppIntentsDataSource`。

## 建置環境（請先讀）

本機撰寫環境與 GitHub Actions 驗證環境如下：

| 項目 | 本機撰寫環境 | GitHub Actions（`xcode-27`） |
| --- | --- | --- |
| Xcode | **27.2**（27B52） | **27.3**（27C47），路徑 `/Applications/Xcode_27.3.app` |
| iOS SDK | **27.2** | **27.3** |
| 用途 | 27.2 fallback 可編譯 | 編譯真正的 27.3 Siri AI API |

GitHub Actions 會在 push / pull request 時，用 Xcode 27.3 產生專案並開啟 `HEYSIRI_SIRI_AI_SDK`，編譯 `@AppIntent(.tool)`、`@AppEntity(.generable)`、`CardSnippet` 等 27.3 API。同一條 workflow 也會用 Xcode 27.2 再編一次 fallback。目前 `xcode-27` runner 映像 `20261216.0451.1` 有 iOS 27.3 SDK，但沒有預裝 iOS 27.3 Simulator runtime，因此 27.3 建置使用 `generic/platform=iOS Simulator` 搭配 `iphonesimulator27.3`。CI 只能證明 **編譯通過**；Siri 是否真的呼叫 Tool、朗讀卡片或跳出驗證，仍需要 iOS 27.3 實機。

Apple 文件寫明，下列 API 屬於 **iOS 27.3+ / Xcode 27.3+**：

- `@AppIntent(.tool)` / `ToolIntent`
- `@AppEntity(.generable)` / `GenerableEntity`
- `@Property(..., description:authenticationPolicy:visibility:)`
- `SnippetRepresentableEntity` / `CardSnippet`
- `Skills.skillsbundle` 的編譯與驗證

因此本專案用 `Scripts/generate-project.sh` 偵測 SDK：

- **Xcode 27.3+**：定義 `HEYSIRI_SIRI_AI_SDK`，編譯真正的 27.3 API。
- **Xcode 27.2**：仍可完整建置。27.3 專屬寫法保留在 `#if HEYSIRI_SIRI_AI_SDK` 與註解中，並提供 27.2 可編譯的 fallback（一般 `AppIntent`、`TransientAppEntity`、Intent 層級驗證政策、UIKit 卡片預覽）。

請不要把 27.2 fallback 誤認為 27.3 的正式簽章。正式簽章以 Apple 文件為準：

- [App Intents updates](https://developer.apple.com/documentation/updates/appintents)
- [Siri AI Developer Preview](https://developer.apple.com/documentation/appintents/siri-ai-developer-preview)
- [Bringing custom actions and content to Siri](https://developer.apple.com/documentation/appintents/bringing-custom-actions-and-content-to-siri)

## 系統需求（實機測試 Siri AI）

- Xcode 27.3 或更新
- iOS 27.3 或更新
- 支援 Apple Intelligence 的裝置：iPhone 15 Pro 或後續機型（含 iPhone 16 系列）
- 裝置語言與 Siri 語言都設為 **繁體中文**
- 已開啟 Apple Intelligence
- 以開發者簽章從 Xcode 安裝，或發給 **內部** TestFlight 測試者

Apple 於 **2026 年 12 月 15 日** 隨 iOS 27.3 推出繁體中文 Siri AI（Beta）。Siri AI 目前無法在歐盟或中國大陸使用。

Developer Preview 的自訂 Tool / Generable / Skills **只在開發簽署或內部 TestFlight 生效**。外部 TestFlight 與 App Store 安裝會忽略這些 API，Siri 只理解系統 schema。

模擬器可以跑本 App 的 UIKit 畫面與本機 Intent 模擬，但 **不能** 完整驗證 Siri AI。

## 如何產生專案並建置

```bash
cd HeySiri
./Scripts/generate-project.sh
open HeySiri.xcodeproj
```

命令列建置（模擬器）：

```bash
xcodebuild -project HeySiri.xcodeproj -scheme HeySiri \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro' \
  build
```

部署目標目前是 **iOS 27.2**，這樣在只有 27.2 SDK 的機器上也能編譯。Siri AI 實機測試仍需要 27.3。

## 能力對照表

| # | 能力 | 能做什麼 | 不能做什麼 | UIKit 專案怎麼接 |
| --- | --- | --- | --- | --- |
| 01 | Custom Tool Intents | 讓 Siri AI 用自然語言呼叫自訂動作 | 不能把 Widget 設定、無 `perform()`、或高風險付款直接做成 Tool；已支援 Siri 的 schema 不要再加 `.tool` | Intent 呼叫既有 Store；畫面不必改 SwiftUI |
| 02 | Generable Entities | Siri 直接從一句話建立並填入暫態實體 | 不能包含需 Query 的一般 App Entity；屬性必須是可生成型別 | 把搜尋條件 / 草稿建成 `TransientAppEntity` |
| 03 | Spotlight 個人情境 | 索引後，Siri 可回答「我之前寫過什麼」並標示來源 | 沒索引就找不到；不會自動同步 | 在資料層寫入後呼叫 `indexAppEntities` |
| 04 | 畫面感知 | 使用者可說「這則」「第三則」 | 沒標註的畫面，系統只能讀像素文字 | `userActivity.appEntityIdentifier`、`UIView.appEntityIdentifier`、table/collection data source |
| 05 | 自訂視覺卡片 | Siri 用品牌卡片顯示實體 | 卡片是預先封存的 SwiftUI 快照，不能非同步載入 | 只新增隔離的 SwiftUI 卡片檔 |
| 06 | 驗證政策 | 敏感資料先驗證再揭露 | 屬性層級政策只影響 Siri 回應；Intent 回傳值仍要自己設政策 | UI 鎖與 Intent 鎖都要做 |
| 07 | App Skills | 提供多步驟任務的領域指引 | 不能保證逐步、確定性執行 | 與 UI 無關，是 App 資源 |
| 08 | App Schemas | 符合系統領域時，Siri 較能對上日常說法 | Journal schema 預設只給 Shortcuts；schema 欄位不能任意改名 | `.system.open` 負責回到 UIKit 詳情頁 |

## 各能力的正式 API（27.3）

### 01 Custom Tool Intents

```swift
@AppIntent(.tool)
struct SearchNotesToolIntent: AppIntent {
    static let title: LocalizedStringResource = "搜尋備忘錄"
    static let description = IntentDescription("用關鍵字搜尋 HeySiri 裡的備忘錄。")

    @Parameter(title: "關鍵字", description: "要搜尋的字詞，例如「三杯雞」。")
    var query: String

    func perform() async throws -> some IntentResult { ... }
}
```

一旦 App 提供任何 Tool Intent，Siri 不再使用 App Shortcuts。請保留 App Shortcuts，因為 Spotlight 與動作按鈕仍需要它們。

### 02 Generable Entities

```swift
@AppEntity(.generable)
struct TripSearchEntity: TransientAppEntity {
    @Property(title: "出發地", description: "出發城市或車站，例如「台北」。")
    var origin: String
    // 其餘屬性也必須是可生成型別
}
```

### 03 Spotlight

```swift
struct NoteEntity: IndexedEntity { ... }

try await CSSearchableIndex(name: "HeySiriNotes").indexAppEntities(entities)
```

請使用具名 index，不要用 default index。實作 `IndexedEntityQuery` 以支援系統重建索引。

### 04 UIKit 畫面感知

單一內容頁：

```swift
let activity = NSUserActivity(activityType: "com.heysiri.HeySiri.viewNote")
activity.appEntityIdentifier = EntityIdentifier(for: NoteEntity.self, identifier: note.id)
userActivity = activity
view.appEntityIdentifier = activity.appEntityIdentifier
```

列表：

```swift
tableView.appIntentsDataSource = self

func tableView(_ tableView: UITableView, appEntityIdentifierForRowAt indexPath: IndexPath) -> EntityIdentifier? {
    EntityIdentifier(for: NoteEntity.self, identifier: notes[indexPath.row].id)
}
```

### 05 自訂視覺卡片

見 `NoteSnippetCard.swift`。只有這個檔案使用 SwiftUI。

### 06 驗證政策

```swift
static let authenticationPolicy: IntentAuthenticationPolicy = .requiresLocalDeviceAuthentication

@Property(
    title: "餘額",
    description: "目前餘額，單位為新台幣元。",
    authenticationPolicy: .requiresLocalDeviceAuthentication
)
var balanceTWD: Double
```

屬性層級寫法需要 27.3 SDK。本範例的查詢餘額 Intent 在 27.2 也會設定 Intent 層級政策。

### 07 App Skills

```
HeySiri/Resources/Skills.skillsbundle/
└── Skills/
    ├── plan-xiangshan-weekend/SKILL.md
    └── review-wallet-safely/SKILL.md
```

`SKILL.md` 只能有 `name`、`description` 兩個 frontmatter 欄位，以及 Markdown 本文。

### 08 App Schemas 與自訂 Tool

- 優先採用符合的 schema：`.notes.createNote`、`.notes.appendText`、`.system.open`
- `.journal.createEntry` 目前文件標示支援 Shortcuts。若要讓 Siri AI 呼叫，27.3 可寫 `@AppIntent(.tool, schema: .journal.createEntry)`
- schema 沒有的動作（搜尋、釘選、查餘額）再用自訂 Tool

## Info.plist、權能與測試

本範例使用的設定：

- `CFBundleDevelopmentRegion` / `CFBundleLocalizations`：`zh-Hant`
- `NSUserActivityTypes`：畫面續接與畫面感知
- `NSFaceIDUsageDescription`：本機驗證餘額
- App Intents 由編譯器產生 metadata，不需額外 SiriKit entitlement

### 建議測試步驟

1. 用 Xcode 27.3+ 執行 `./Scripts/generate-project.sh`，安裝到 iOS 27.3 實機。
2. 確認裝置與 Siri 都是繁體中文，並開啟 Apple Intelligence。
3. 先打開 HeySiri，讓種子資料完成 Spotlight 索引。
4. 在各能力畫面複製測試語句，對 Siri 說出。
5. 測試畫面感知時，先進入某一則備忘錄詳情，再說「這則備忘錄在說什麼？」。
6. 測試驗證政策時，鎖定裝置後再問餘額，確認系統先要求驗證。
7. 在模擬器上，可用各畫面的「模擬」按鈕確認 Intent 與資料流。

## 目錄

```
HeySiri/
  App/                 AppDelegate、SceneDelegate
  Models/              記憶體 Store 與 zh-TW 種子資料
  AppIntents/          Entity、Tool、Schema、Spotlight、App Shortcuts
  Capabilities/01…08   八個能力畫面
  UI/                  共用 UIKit 元件、列表、詳情
  Resources/Skills.skillsbundle
```

## 授權

此倉庫作為整合參考範例提供。App Intents 與 Siri AI 行為以 Apple 最新文件為準；Developer Preview 期間 API 仍可能變動。
