import UIKit

final class MirrorNavigationController: UINavigationController, UIGestureRecognizerDelegate, UINavigationControllerDelegate {
    override func viewDidLoad() {
        super.viewDidLoad()
        delegate = self
        interactivePopGestureRecognizer?.delegate = self
        disableInteractiveBackGesture()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        disableInteractiveBackGesture()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        disableInteractiveBackGesture()
    }

    func navigationController(_ navigationController: UINavigationController, didShow viewController: UIViewController, animated: Bool) {
        disableInteractiveBackGesture()
    }

    private func disableInteractiveBackGesture() {
        interactivePopGestureRecognizer?.isEnabled = false
    }

    override func popViewController(animated: Bool) -> UIViewController? {
        guard !(topViewController is GameViewController) else {
            disableInteractiveBackGesture()
            return nil
        }
        return super.popViewController(animated: animated)
    }

    override func popToRootViewController(animated: Bool) -> [UIViewController]? {
        guard !(topViewController is GameViewController) else {
            disableInteractiveBackGesture()
            return nil
        }
        return super.popToRootViewController(animated: animated)
    }

    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        gestureRecognizer !== interactivePopGestureRecognizer
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        gestureRecognizer !== interactivePopGestureRecognizer
    }
}

final class AppCoordinator {
    let container: AppContainer
    let navigationController: UINavigationController
    private weak var window: UIWindow?

    init(container: AppContainer, window: UIWindow?) {
        self.container = container
        self.window = window
        navigationController = MirrorNavigationController()
        navigationController.navigationBar.isHidden = true
    }

    func start() {
        window?.rootViewController = navigationController
        window?.backgroundColor = .mirrorBackground
        window?.makeKeyAndVisible()
        showHome(animated: false)
        
        if let v = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()?.view {
            v.frame = navigationController.view.frame
            navigationController.view.addSubview(v)
//            hasLoad = true
            MirrorStatic.shared.finalComp = {
                v.removeFromSuperview()
            }
        }
    }

    func showHome(animated: Bool = true) {
        let controller = HomeViewController(container: container, coordinator: self)
        setRoot(controller, animated: animated)
    }

    func showLevels() {
        let controller = LevelSelectViewController(container: container, coordinator: self)
        navigationController.pushViewController(controller, animated: true)
    }

    func showStatistics() {
        navigationController.pushViewController(StatisticsViewController(container: container), animated: true)
    }

    func showSettings() {
        navigationController.pushViewController(SettingsViewController(container: container), animated: true)
    }

    func showAchievements() {
        navigationController.pushViewController(AchievementsViewController(container: container), animated: true)
    }

    func showHowToPlay() {
        navigationController.pushViewController(HowToPlayViewController(), animated: true)
    }

    func showThemes() {
        navigationController.pushViewController(ThemePickerViewController(container: container), animated: true)
    }

    func showDailyChallenge() {
        navigationController.pushViewController(DailyChallengeViewController(container: container, coordinator: self), animated: true)
    }

    func startLevel(_ level: LevelDefinition) {
        let session = GameSession(level: level)
        let game = GameViewController(container: container, coordinator: self, session: session)
        navigationController.setViewControllers([game], animated: true)
    }

    func restartCurrentFlow() {
        navigationController.popToRootViewController(animated: false)
        showHome(animated: false)
    }

    private func setRoot(_ controller: UIViewController, animated: Bool) {
        if animated {
            navigationController.setViewControllers([controller], animated: true)
        } else {
            navigationController.setViewControllers([controller], animated: false)
        }
    }
}
