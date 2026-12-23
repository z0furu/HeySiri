import UIKit

final class GenerableCapabilityViewController: CapabilityScrollViewController {
    private let resultLabel = makeBodyLabel("尚未產生。")

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "02 Generable"
        addInteractiveHeader("模擬 Siri 從一句話填入 TripSearchEntity")

        let panel = makePanel()
        let hint = makeBodyLabel("Generable Entity 必須是 TransientAppEntity，且每個屬性都是可生成型別（String / Int / Date / AppEnum / 另一個 Generable Entity / 陣列）。Siri 會依 `@Property` 的 title 與 description 填值，不會先跑 EntityQuery。")
        let button = UIButton(type: .system)
        button.setTitle("模擬語句：這週六早上從台北捷運去象山", for: .normal)
        button.titleLabel?.numberOfLines = 0
        button.addAction(UIAction { [weak self] _ in self?.simulate() }, for: .touchUpInside)

        let inner = UIStackView(arrangedSubviews: [hint, button, resultLabel])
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
            whatSiriCanDo: "當 Tool 的參數是「搜尋條件、草稿、篩選器」這類還沒存在於資料庫的結構時，用 `@AppEntity(.generable)` 讓模型直接建立實體並填入屬性，再交給 `perform()`。",
            boundaries: "Generable Entity 不能包含一般 App Entity（例如 NoteEntity），因為那些值必須靠 Query 查出來。屬性若不是可生成型別，編譯器會報錯。它適合當參數，不適合當需要穩定 ID 的資料庫紀錄。",
            uikitTouchpoints: "UIKit 表單仍可繼續用。把「使用者正在填的條件」對應成 TransientAppEntity，Siri 與畫面就能共用同一個模型。畫面本身不必知道 Generable 細節。",
            testPhrases: [
                "嘿 Siri，在 HeySiri 找這週六從台北去象山的行程",
                "HeySiri，幫我查明天從板橋走到華江碼頭的備忘",
                "Siri，搜尋下週搭高鐵從台北到台中的旅行筆記"
            ]
        ))
    }

    private func simulate() {
        Task {
            var intent = SearchTripsToolIntent()
            intent.search = TripSearchEntity(
                origin: "台北",
                destination: "象山",
                dateDescription: "這週六早上",
                cabin: "捷運"
            )
            do {
                _ = try await intent.perform()
                let matches = await NoteStore.shared.search("象山")
                resultLabel.text = """
                已產生 TripSearchEntity：
                出發地：台北
                目的地：象山
                日期：這週六早上
                交通：捷運
                對應備忘錄：\(matches.map(\.title).joined(separator: "、"))
                """
            } catch {
                resultLabel.text = "失敗：\(error.localizedDescription)"
            }
        }
    }
}
