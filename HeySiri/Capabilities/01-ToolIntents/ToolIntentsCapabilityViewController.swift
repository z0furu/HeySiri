import UIKit

final class ToolIntentsCapabilityViewController: CapabilityScrollViewController {
    private let resultLabel = makeBodyLabel("尚未執行。")

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "01 Tool Intents"
        addInteractiveHeader("種子資料與本機模擬")

        let panel = makePanel()
        let hint = makeBodyLabel("這些按鈕會直接呼叫與 Siri 相同的 App Intent `perform()`，方便在模擬器確認資料流。真正的 Siri AI 呼叫需要 iOS 27.3 實機。")
        let search = UIButton(type: .system)
        search.setTitle("模擬：搜尋「三杯雞」", for: .normal)
        search.addAction(UIAction { [weak self] _ in self?.runSearch() }, for: .touchUpInside)

        let create = UIButton(type: .system)
        create.setTitle("模擬：新增「夜市散步」", for: .normal)
        create.addAction(UIAction { [weak self] _ in self?.runCreate() }, for: .touchUpInside)

        let openList = UIButton(type: .system)
        openList.setTitle("打開備忘錄列表", for: .normal)
        openList.addAction(UIAction { [weak self] _ in
            self?.navigationController?.pushViewController(NoteListViewController(), animated: true)
        }, for: .touchUpInside)

        let inner = UIStackView(arrangedSubviews: [hint, search, create, openList, resultLabel])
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
            whatSiriCanDo: "把既有 App Intent 加上 `@AppIntent(.tool)` 後，Siri AI 就能在使用者提到 App 名稱、App 在前景、或搜尋結果出現相關實體時，直接呼叫這個動作。參數可以是字串、數字，或你的 App Entity。",
            boundaries: "Widget 設定 Intent、沒有 perform() 的 Intent、以及需要使用者明確開始的付款／下單，都不適合做成 Tool。若 Intent 已採用 Siri 支援的 schema（例如 `.notes.createNote`），不要再加 `.tool`。一旦 App 提供任何 Tool Intent，Siri 就不再走 App Shortcuts；但 Shortcuts / 動作按鈕仍需要保留 App Shortcuts。",
            uikitTouchpoints: "UIKit 畫面不用改成 SwiftUI。把商業邏輯留在 Store / Service，Intent 的 `perform()` 只做參數解析與呼叫。畫面更新可用既有 Notification 或 navigator。每個 Tool 都要提供 title、description，以及每個 `@Parameter` 的 title 與 description。",
            testPhrases: [
                "嘿 Siri，在 HeySiri 搜尋三杯雞",
                "HeySiri，幫我新增一則週末採買的備忘錄",
                "Siri，把象山步道那則備忘錄釘選起來",
                "在 HeySiri 找找捷運加值提醒"
            ]
        ))
    }

    private func runSearch() {
        Task {
            var intent = SearchNotesToolIntent()
            intent.query = "三杯雞"
            do {
                let result = try await intent.perform()
                let count = (try? await NoteStore.shared.search("三杯雞").count) ?? 0
                resultLabel.text = "搜尋完成，符合 \(count) 則。Intent 已執行。"
                _ = result
            } catch {
                resultLabel.text = "失敗：\(error.localizedDescription)"
            }
        }
    }

    private func runCreate() {
        Task {
            var intent = CreateQuickNoteToolIntent()
            intent.title = "夜市散步"
            intent.body = "饒河街夜市，先吃胡椒餅再走回松山站。"
            intent.isPinned = false
            do {
                _ = try await intent.perform()
                resultLabel.text = "已新增「夜市散步」。可到備忘錄列表確認。"
            } catch {
                resultLabel.text = "失敗：\(error.localizedDescription)"
            }
        }
    }
}
