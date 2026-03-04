//
//  SceneDelegate.swift
//  GCD
//
//  Created by Сергей Вихляев on 25.02.2026.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    static weak var shared: SceneDelegate?

    var window: UIWindow?


    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = makeInitialRootViewController()
        window.makeKeyAndVisible()
        self.window = window
        SceneDelegate.shared = self
    }

    func showMainMenu(animated: Bool) {
        let root = UINavigationController(rootViewController: MainMenuViewController())
        setRoot(root, animated: animated)
    }

    private func makeInitialRootViewController() -> UIViewController {
        if LanguageManager.shared.hasSavedSelection {
            return UINavigationController(rootViewController: MainMenuViewController())
        }
        return UINavigationController(rootViewController: LanguagePickerViewController(isInitialSelection: true))
    }

    private func setRoot(_ rootViewController: UIViewController, animated: Bool) {
        guard let window else { return }
        guard animated else {
            window.rootViewController = rootViewController
            return
        }

        UIView.transition(with: window, duration: 0.25, options: .transitionCrossDissolve) {
            window.rootViewController = rootViewController
        }
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }


}

