import AppIntents
import UIKit

final class NoteDetailViewController: UIViewController {
    private let noteID: String
    private let titleLabel = UILabel()
    private let bodyLabel = UILabel()
    private let statusLabel = UILabel()

    init(noteID: String) {
        self.noteID = noteID
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Palette.background
        title = "備忘錄"

        titleLabel.font = .preferredFont(forTextStyle: .title2)
        titleLabel.numberOfLines = 0
        bodyLabel.font = .preferredFont(forTextStyle: .body)
        bodyLabel.numberOfLines = 0
        statusLabel.font = .preferredFont(forTextStyle: .footnote)
        statusLabel.textColor = .secondaryLabel
        statusLabel.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [titleLabel, bodyLabel, statusLabel])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])

        Task { await render() }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        becomeFirstResponder()
    }

    override var canBecomeFirstResponder: Bool { true }

    private func render() async {
        guard let note = await NoteStore.shared.note(id: noteID) else { return }
        titleLabel.text = note.title
        bodyLabel.text = note.body
        exposeToSiri(note: note)
    }

    /// UIKit onscreen awareness touchpoints:
    /// 1. `NSUserActivity.appEntityIdentifier` for a dedicated single-item screen.
    /// 2. `UIView.appEntityIdentifier` so the visible panel itself is annotated.
    private func exposeToSiri(note: NoteRecord) {
        let identifier = EntityIdentifier(for: NoteEntity.self, identifier: note.id)

        let activity = NSUserActivity(activityType: "com.heysiri.HeySiri.viewNote")
        activity.title = note.title
        activity.userInfo = ["noteID": note.id]
        activity.appEntityIdentifier = identifier
        activity.becomeCurrent()
        userActivity = activity

        view.appEntityIdentifier = identifier
        titleLabel.appEntityIdentifier = identifier

        statusLabel.text = """
        已向系統暴露畫面實體：
        NoteEntity / \(note.id)
        NSUserActivity.appEntityIdentifier 與 UIView.appEntityIdentifier 皆已設定。
        """
    }
}
