import UIKit

final class SchemaCapabilityViewController: CapabilityScrollViewController {
    private let resultLabel = makeBodyLabel("尚未執行 schema Intent。")

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "08 App Schemas"
        addInteractiveHeader("系統 schema 與自訂 Tool 並存")

        let panel = makePanel()
        let hint = makeBodyLabel("""
        • `.notes.createNote` / `.notes.appendText`：Siri 已支援，不要再加 `.tool`
        • `.journal.createEntry`：目前只給 Shortcuts；若要給 Siri AI，27.3 可改成 `@AppIntent(.tool, schema: .journal.createEntry)`
        • `.system.open`：點 Spotlight 結果或 Siri 卡片時打開 UIKit 詳情頁
        • 自訂 Tool：搜尋、釘選、查餘額等 schema 沒有涵蓋的動作
        """)
        let create = UIButton(type: .system)
        create.setTitle("模擬 schema：建立「市場採買」", for: .normal)
        create.addAction(UIAction { [weak self] _ in self?.createNote() }, for: .touchUpInside)

        let journal = UIButton(type: .system)
        journal.setTitle("查看日記種子資料", for: .normal)
        journal.addAction(UIAction { [weak self] _ in self?.showJournals() }, for: .touchUpInside)

        let inner = UIStackView(arrangedSubviews: [hint, create, journal, resultLabel])
        inner.axis = .vertical
        inner.spacing = 10
        inner.translatesAutoresizingMaskIntoConstraints = false
        panel.addSubview(inner)
        NSLayoutConstraint.activate([
            inner.topAnchor.constraint(equalTo: panel.topAnchor, constant: 14),
            inner.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: 14),
            inner.trailingAnchor.constraint(equalTo: panel.trailingAnchor, constant: -14),
            inner.bottomAnchor.constraint(equalTo: panel.bottomAnchor, constant: -14)
        ])
        stack.addArrangedSubview(panel)

        addGuide(CapabilityGuide(
            title: title ?? "",
            whatSiriCanDo: "若功能符合系統 schema，優先採用 schema，Siri 比較能對上日常說法。schema 沒有的動作再用自訂 Tool。兩者可以在同一個 UIKit App 並存。",
            boundaries: "Journal schema 預設不讓 Siri 發現，只出現在 Shortcuts。對已支援 Siri 的 schema 再加 `.tool` 會造成建置錯誤。Schema 屬性名稱與型別必須符合文件，不能任意改成自己的模型欄位名。",
            uikitTouchpoints: "Schema Intent 的 perform() 一樣呼叫既有 Store。`.system.open` 負責把系統帶回 UINavigationController 的詳情頁。畫面層繼續用 UIKit。",
            testPhrases: [
                "嘿 Siri，在 HeySiri 建立一則叫市場採買的備忘錄",
                "把牛奶加到市場採買那則",
                "打開週末象山步道",
                "在 HeySiri 寫一篇今天的日記"
            ]
        ))
    }

    private func createNote() {
        Task {
            var intent = CreateNoteSchemaIntent()
            intent.name = AttributedString("市場採買")
            intent.content = AttributedString("青菜、雞蛋、醬油")
            intent.attachments = []
            intent.isPinned = false
            // Folder is resolved inside CreateNoteSchemaIntent when nil.
            // Assigning FolderEntity here from a UIKit file triggered a 27.2
            // compiler diagnostic on the schema intent's folder parameter.
            intent.folder = nil
            do {
                _ = try await intent.perform()
                resultLabel.text = "已透過 `.notes.createNote` 建立「市場採買」。"
            } catch {
                resultLabel.text = "失敗：\(error.localizedDescription)"
            }
        }
    }

    private func showJournals() {
        Task {
            let entries = await JournalStore.shared.allEntries()
            resultLabel.text = entries.map { "• \($0.title)：\($0.message)" }.joined(separator: "\n")
        }
    }
}
