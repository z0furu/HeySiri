import UIKit

enum Palette {
    static let background = UIColor.systemGroupedBackground
    static let panel = UIColor.secondarySystemGroupedBackground
    static let accent = UIColor(red: 0.16, green: 0.42, blue: 0.86, alpha: 1)
}

extension UIViewController {
    func presentCopiedToast() {
        let alert = UIAlertController(title: "已複製", message: "測試語句已複製到剪貼簿。", preferredStyle: .alert)
        present(alert, animated: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            alert.dismiss(animated: true)
        }
    }
}

final class InsetLabel: UILabel {
    var insets = UIEdgeInsets(top: 10, left: 12, bottom: 10, right: 12)

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: insets))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(
            width: size.width + insets.left + insets.right,
            height: size.height + insets.top + insets.bottom
        )
    }
}

@MainActor
func makeSectionTitle(_ text: String) -> UILabel {
    let label = UILabel()
    label.text = text
    label.font = .preferredFont(forTextStyle: .headline)
    label.numberOfLines = 0
    return label
}

@MainActor
func makeBodyLabel(_ text: String) -> UILabel {
    let label = UILabel()
    label.text = text
    label.font = .preferredFont(forTextStyle: .body)
    label.textColor = .secondaryLabel
    label.numberOfLines = 0
    return label
}

@MainActor
func makePanel() -> UIView {
    let view = UIView()
    view.backgroundColor = Palette.panel
    view.layer.cornerRadius = 14
    view.layer.cornerCurve = .continuous
    return view
}
