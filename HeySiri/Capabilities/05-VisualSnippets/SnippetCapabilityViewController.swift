import UIKit

final class SnippetCapabilityViewController: CapabilityScrollViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "05 視覺卡片"
        addInteractiveHeader("UIKit 預覽：Siri 卡片會顯示的內容")

        let note = SeedData.notes[1]
        let panel = makePanel()
        panel.backgroundColor = UIColor.systemBackground
        panel.layer.borderWidth = 1
        panel.layer.borderColor = UIColor.separator.cgColor

        let brand = UILabel()
        brand.text = "HeySiri"
        brand.font = .preferredFont(forTextStyle: .caption1)
        brand.textColor = Palette.accent

        let titleLabel = UILabel()
        titleLabel.text = note.title
        titleLabel.font = .preferredFont(forTextStyle: .headline)

        let body = makeBodyLabel(note.body)
        let footnote = makeBodyLabel("此預覽是 UIKit。真正交給 Siri 的卡片必須是 SwiftUI View，並放在 NoteSnippetCard.swift。App 畫面仍然全部使用 UIKit。")

        let inner = UIStackView(arrangedSubviews: [brand, titleLabel, body, footnote])
        inner.axis = .vertical
        inner.spacing = 8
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
            whatSiriCanDo: "讓實體採用 `SnippetRepresentableEntity` 並回傳 `CardSnippet`，Siri 就能用你的品牌卡片顯示內容，而不是系統預設的標題／副標。卡片上也可以放執行 App Intent 的按鈕。點卡片時，若有 `.system.open` Intent，會打開對應內容。",
            boundaries: "系統會預先把 SwiftUI 畫面封存成靜態快照，因此不能依賴 AsyncImage 或 稍後才到的 @State。沒有支援的 family 會退回 DisplayRepresentation。這是整個 App 唯一需要 SwiftUI 的地方。",
            uikitTouchpoints: "不要把 UIKit 畫面改成 SwiftUI。只新增一個隔離的 SwiftUI 卡片檔，從 App Entity 的靜態屬性組出畫面。卡片資料必須在建立 view 前就準備好。",
            testPhrases: [
                "嘿 Siri，顯示三杯雞食譜",
                "HeySiri，打開週末象山步道那則",
                "Siri，給我看釘選的備忘錄卡片"
            ]
        ))
    }
}
