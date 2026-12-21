import UIKit

final class OnscreenCapabilityViewController: CapabilityScrollViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "04 畫面感知"
        addInteractiveHeader("用 UIKit 打開一則備忘錄，讓 Siri 知道畫面上是什麼")

        let panel = makePanel()
        let hint = makeBodyLabel("點進任一則備忘錄後，詳情頁會設定 NSUserActivity.appEntityIdentifier 與 UIView.appEntityIdentifier。列表則同時使用 cell.appEntityIdentifier 與 UITableViewAppIntentsDataSource。")
        let button = UIButton(type: .system)
        button.setTitle("打開備忘錄列表", for: .normal)
        button.addAction(UIAction { [weak self] _ in
            self?.navigationController?.pushViewController(NoteListViewController(), animated: true)
        }, for: .touchUpInside)

        let inner = UIStackView(arrangedSubviews: [hint, button])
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
            whatSiriCanDo: "畫面感知讓使用者不必講出完整名稱，就能說「這則」、「第三則」、「把它釘選」。iOS 27.3 的 Siri AI 對自訂實體也適用，API 與先前 Apple Intelligence 的 onscreen awareness 相同。",
            boundaries: "系統只能理解你明確標註的實體。沒有標註時，Siri 最多只能讀像素上的文字。標註必須對應畫面上真正顯示的資料，不能掛無關實體。",
            uikitTouchpoints: """
            單一內容頁：設定 view controller 的 userActivity，並寫入 activity.appEntityIdentifier。
            單一 view：設定 UIView.appEntityIdentifier。
            UITableView：指定 tableView.appIntentsDataSource，實作 tableView(_:appEntityIdentifierForRowAt:)。
            UICollectionView：使用 UICollectionViewAppIntentsDataSource。
            自繪 canvas：使用 UIView.appEntityUIElementProvider。
            """,
            testPhrases: [
                "嘿 Siri，這則備忘錄在說什麼？",
                "把這則釘選起來",
                "幫我把畫面上這則加到日記",
                "第三則備忘錄的內容是什麼？"
            ]
        ))
    }
}
