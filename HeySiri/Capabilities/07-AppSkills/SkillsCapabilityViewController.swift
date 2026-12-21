import UIKit

final class SkillsCapabilityViewController: CapabilityScrollViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "07 App Skills"
        addInteractiveHeader("Skills.skillsbundle 內容")

        let panel = makePanel()
        let body = makeBodyLabel("""
        Skills.skillsbundle/
        └── Skills/
            ├── plan-xiangshan-weekend/
            │   └── SKILL.md
            └── review-wallet-safely/
                └── SKILL.md

        Skill 不是腳本，也不保證逐步執行。它只提供領域知識、偏好哪個 Tool、以及不該做的事。
        """)
        let inner = UIStackView(arrangedSubviews: [body])
        inner.axis = .vertical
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
            whatSiriCanDo: "當一個請求需要多個 Tool（搜尋備忘錄、建立日記、再釘選）時，App Skill 告訴 Siri 這些動作如何搭配、何時該追問、以及哪些副作用要避免。",
            boundaries: "Skill 不能強制確定性流程。Siri 不會機械地依序執行你列出的 Intent。一個 target 只能有一個 `.skillsbundle`。每個 skill 資料夾只能有 SKILL.md。name 必須是小寫、數字、連字號，且與資料夾同名。",
            uikitTouchpoints: "Skill 與 UIKit 無關，它是 App 資源。先把單步驟 Tool 做穩，再寫 SKILL.md。Xcode 27.3 會在編譯期驗證 bundle；請用 Xcode 27.3 的 Skills Bundle 範本或維持本倉庫的資料夾結構。",
            testPhrases: [
                "嘿 Siri，幫我規劃這週六象山行程，並寫進日記",
                "HeySiri，把三杯雞食譜整理成週末計畫",
                "Siri，我想看錢包餘額，但先確認是我本人"
            ]
        ))
    }
}
