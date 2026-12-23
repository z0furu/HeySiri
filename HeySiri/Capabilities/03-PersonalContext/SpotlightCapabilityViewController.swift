import UIKit

final class SpotlightCapabilityViewController: CapabilityScrollViewController {
    private let statusLabel = makeBodyLabel("尚未重新索引。")

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "03 Spotlight"
        addInteractiveHeader("已預載的可索引備忘錄")

        let panel = makePanel()
        let list = makeBodyLabel(SeedData.notes.map { "• \($0.title)：\($0.body)" }.joined(separator: "\n"))
        let button = UIButton(type: .system)
        button.setTitle("重新捐贈到 Spotlight 語意索引", for: .normal)
        button.addAction(UIAction { [weak self] _ in
            Task {
                await SpotlightIndexer.reindexAll()
                self?.statusLabel.text = "已呼叫 CSSearchableIndex(name: \"\(SpotlightIndexer.indexName)\").indexAppEntities。"
            }
        }, for: .touchUpInside)

        let inner = UIStackView(arrangedSubviews: [list, button, statusLabel])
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
            whatSiriCanDo: "讓 NoteEntity 採用 `IndexedEntity`，並用 `CSSearchableIndex.indexAppEntities` 捐贈內容後，Siri AI 就能回答個人情境問題，並在回應中標示資料來自 HeySiri。iOS 27.3 起，自訂實體只要進了 Spotlight 語意索引，不必硬套既有 schema 也能被找到。",
            boundaries: "沒有索引、也沒有 EnumerableEntityQuery 的內容，Siri 找不到。索引不會自動同步，新增／修改／刪除後要再捐贈。敏感欄位即使被索引，仍應搭配驗證政策。",
            uikitTouchpoints: "在資料寫入成功後（通常是既有 repository 層）呼叫 indexer，不要綁在某個 UIViewController。實作 `IndexedEntityQuery` 以便系統要求重建索引。提供 `.system.open` Intent，讓使用者點 Spotlight 結果時能回到 UIKit 詳情頁。",
            testPhrases: [
                "嘿 Siri，我之前在 HeySiri 寫的三杯雞食譜是什麼？",
                "HeySiri 裡有沒有象山步道的筆記？",
                "Siri，找出我釘選的備忘錄",
                "我上週在 HeySiri 記了哪些工作待辦？"
            ]
        ))
    }
}
