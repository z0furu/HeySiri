import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let home = HomeViewController()
        let navigation = UINavigationController(rootViewController: home)
        navigation.navigationBar.prefersLargeTitles = true

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = navigation
        window.tintColor = UIColor(red: 0.16, green: 0.42, blue: 0.86, alpha: 1)
        window.makeKeyAndVisible()
        self.window = window

        AppNavigator.shared.attach(navigationController: navigation)

        if let activity = connectionOptions.userActivities.first ?? session.stateRestorationActivity {
            AppNavigator.shared.handle(userActivity: activity)
        }
    }

    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
        AppNavigator.shared.handle(userActivity: userActivity)
    }
}
