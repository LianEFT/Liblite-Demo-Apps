import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    // MasterPassKit 1.44's bundled SVProgressHUD still reads
    // UIApplication.shared.delegate.window. Keep this legacy bridge even
    // though the app's lifecycle is managed by SceneDelegate.
    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        true
    }

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(
            name: "Default Configuration",
            sessionRole: connectingSceneSession.role
        )
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }
}
