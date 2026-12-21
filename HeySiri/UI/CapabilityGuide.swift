import UIKit

struct CapabilityGuide {
    let title: String
    let whatSiriCanDo: String
    let boundaries: String
    let uikitTouchpoints: String
    let testPhrases: [String]
}

@MainActor
enum CapabilityCatalog {
    static let all: [(id: String, title: String, subtitle: String, make: () -> UIViewController)] = [
        ("01", "自訂 Tool Intents", "讓 Siri AI 直接呼叫 App 動作", { ToolIntentsCapabilityViewController() }),
        ("02", "Generable Entities", "用自然語言直接產生實體", { GenerableCapabilityViewController() }),
        ("03", "個人情境與 Spotlight", "把內容捐給語意索引", { SpotlightCapabilityViewController() }),
        ("04", "畫面感知（UIKit）", "讓 Siri 知道目前畫面是哪一筆", { OnscreenCapabilityViewController() }),
        ("05", "自訂視覺卡片", "在 Siri 回應中顯示品牌卡片", { SnippetCapabilityViewController() }),
        ("06", "驗證政策", "敏感資料先驗證再揭露", { AuthenticationCapabilityViewController() }),
        ("07", "App Skills", "用 SKILL.md 串起多步驟流程", { SkillsCapabilityViewController() }),
        ("08", "App Schemas", "系統 schema 與自訂 Tool 的分工", { SchemaCapabilityViewController() })
    ]
}

class CapabilityScrollViewController: UIViewController {
    let scrollView = UIScrollView()
    let stack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Palette.background
        navigationItem.largeTitleDisplayMode = .never

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 16
        stack.isLayoutMarginsRelativeArrangement = true
        stack.layoutMargins = UIEdgeInsets(top: 16, left: 16, bottom: 32, right: 16)

        view.addSubview(scrollView)
        scrollView.addSubview(stack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            stack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            stack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor)
        ])
    }

    func addGuide(_ guide: CapabilityGuide) {
        stack.addArrangedSubview(guideBlock(title: "Siri AI 能做到什麼", body: guide.whatSiriCanDo))
        stack.addArrangedSubview(guideBlock(title: "能力邊界", body: guide.boundaries))
        stack.addArrangedSubview(guideBlock(title: "現有 UIKit 專案如何串接", body: guide.uikitTouchpoints))
        stack.addArrangedSubview(copyablePhrases(guide.testPhrases))
    }

    func guideBlock(title: String, body: String) -> UIView {
        let panel = makePanel()
        let titleLabel = makeSectionTitle(title)
        let bodyLabel = makeBodyLabel(body)
        let inner = UIStackView(arrangedSubviews: [titleLabel, bodyLabel])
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
        return panel
    }

    func copyablePhrases(_ phrases: [String]) -> UIView {
        let panel = makePanel()
        let title = makeSectionTitle("台灣 Siri 測試語句（可複製）")
        let inner = UIStackView(arrangedSubviews: [title])
        inner.axis = .vertical
        inner.spacing = 8
        inner.translatesAutoresizingMaskIntoConstraints = false

        for phrase in phrases {
            let button = UIButton(type: .system)
            button.setTitle(phrase, for: .normal)
            button.contentHorizontalAlignment = .leading
            button.titleLabel?.numberOfLines = 0
            button.titleLabel?.font = .preferredFont(forTextStyle: .body)
            button.addAction(UIAction { [weak self] _ in
                UIPasteboard.general.string = phrase
                self?.presentCopiedToast()
            }, for: .touchUpInside)
            inner.addArrangedSubview(button)
        }

        panel.addSubview(inner)
        NSLayoutConstraint.activate([
            inner.topAnchor.constraint(equalTo: panel.topAnchor, constant: 14),
            inner.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: 14),
            inner.trailingAnchor.constraint(equalTo: panel.trailingAnchor, constant: -14),
            inner.bottomAnchor.constraint(equalTo: panel.bottomAnchor, constant: -14)
        ])
        return panel
    }

    func addInteractiveHeader(_ text: String) {
        let label = makeSectionTitle(text)
        stack.addArrangedSubview(label)
    }
}
