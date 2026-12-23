import UIKit
import AppIntents

@MainActor
final class AppNavigator {
    static let shared = AppNavigator()

    private weak var navigationController: UINavigationController?

    func attach(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }

    func openNote(id: String) {
        Task {
            guard let note = await NoteStore.shared.note(id: id) else { return }
            let detail = NoteDetailViewController(noteID: note.id)
            navigationController?.pushViewController(detail, animated: true)
        }
    }

    func openWallet() {
        navigationController?.pushViewController(AuthenticationCapabilityViewController(), animated: true)
    }

    func handle(userActivity: NSUserActivity) {
        if userActivity.activityType == "com.heysiri.HeySiri.viewNote",
           let id = userActivity.userInfo?["noteID"] as? String {
            openNote(id: id)
        } else if userActivity.activityType == "com.heysiri.HeySiri.viewWallet" {
            openWallet()
        }
    }
}
