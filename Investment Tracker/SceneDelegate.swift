//
//  SceneDelegate.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 23/12/2026.
//

import UIKit

//class SceneDelegate: UIResponder, UIWindowSceneDelegate {
//    
//    var window: UIWindow?
//    private var lockVC: BiometricLockViewController?
//    private var mainNav: UINavigationController?
//    private var didUnlockThisSession = false
//    
//    func scene(_ scene: UIScene,
//               willConnectTo session: UISceneSession,
//               options connectionOptions: UIScene.ConnectionOptions) {
//        guard let windowScene = (scene as? UIWindowScene) else { return }
//        let window = UIWindow(windowScene: windowScene)
//        
//        let companyList = CompanyListViewController()
//        companyList.onOpenSettings = { [weak self] in
//            self?.presentSettings()
//        }
//        let nav = UINavigationController(rootViewController: companyList)
//        mainNav = nav
//        
//        if BiometricAuthManager.isLockEnabled && !didUnlockThisSession {
//            let lock = BiometricLockViewController()
//            lock.onUnlock = { [weak self] in
//                guard let self = self else { return }
//                self.didUnlockThisSession = true
//                self.window?.rootViewController = self.mainNav
//                UIView.transition(with: self.window!,
//                                  duration: 0.25,
//                                  options: .transitionCrossDissolve,
//                                  animations: nil)
//            }
//            lockVC = lock
//            window.rootViewController = lock
//        } else {
//            window.rootViewController = nav
//        }
//        
//        self.window = window
//        window.makeKeyAndVisible()
//    }
//    
//    func sceneWillEnterForeground(_ scene: UIScene) {
//        // Optional: re-lock when coming back from background
//        if BiometricAuthManager.isLockEnabled,
//           !didUnlockThisSession,
//           let window = window,
//           !(window.rootViewController is BiometricLockViewController) {
//            let lock = BiometricLockViewController()
//            lock.onUnlock = { [weak self] in
//                guard let self = self else { return }
//                self.didUnlockThisSession = true
//                self.window?.rootViewController = self.mainNav
//            }
//            lockVC = lock
//            window.rootViewController = lock
//        }
//    }
//    
//    func sceneDidEnterBackground(_ scene: UIScene) {
//        // Reset the flag so next foreground re-locks
//        didUnlockThisSession = false
//        CoreDataManager.save()
//    }
//    
//    private func presentSettings() {
//        let settings = SettingsViewController()
//        let nav = UINavigationController(rootViewController: settings)
//        window?.rootViewController?.present(nav, animated: true)
//    }
//}


class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    
    var window: UIWindow?
    private var lockVC: BiometricLockViewController?
    private var mainNav: UINavigationController?
    private var didUnlockThisSession = false
    
    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        let window = UIWindow(windowScene: windowScene)
        
        let companyList = CompanyListViewController()
        companyList.onOpenSettings = { [weak self] in
            self?.presentSettings()
        }
        let nav = UINavigationController(rootViewController: companyList)
        mainNav = nav
        
        let onboardingDone = UserDefaults.standard.bool(forKey: "onboardingCompleted")
        
        if !onboardingDone {
            let onboarding = OnboardingViewController()
            onboarding.onFinish = { [weak self] in
                guard let self = self else { return }
                self.showMainOrLock(in: window)
            }
            window.rootViewController = onboarding
        } else {
            showMainOrLock(in: window)
        }
        
        self.window = window
        window.makeKeyAndVisible()
    }
    
    private func showMainOrLock(in window: UIWindow) {
        if BiometricAuthManager.isLockEnabled && !didUnlockThisSession {
            let lock = BiometricLockViewController()
            lock.onUnlock = { [weak self] in
                guard let self = self else { return }
                self.didUnlockThisSession = true
                self.window?.rootViewController = self.mainNav
                UIView.transition(with: self.window!,
                                  duration: 0.25,
                                  options: .transitionCrossDissolve,
                                  animations: nil)
            }
            lockVC = lock
            window.rootViewController = lock
        } else {
            window.rootViewController = mainNav
        }
    }
    
    func sceneWillEnterForeground(_ scene: UIScene) {
        if BiometricAuthManager.isLockEnabled,
           !didUnlockThisSession,
           let window = window,
           !(window.rootViewController is BiometricLockViewController),
           !(window.rootViewController is OnboardingViewController) {
            let lock = BiometricLockViewController()
            lock.onUnlock = { [weak self] in
                guard let self = self else { return }
                self.didUnlockThisSession = true
                self.window?.rootViewController = self.mainNav
            }
            lockVC = lock
            window.rootViewController = lock
        }
    }
    
    func sceneDidEnterBackground(_ scene: UIScene) {
        didUnlockThisSession = false
        CoreDataManager.save()
    }
    
    private func presentSettings() {
        let settings = SettingsViewController()
        settings.onDataChanged = { [weak self] in
            // Refresh the company list
            if let nav = self?.mainNav,
               let list = nav.viewControllers.first as? CompanyListViewController {
                list.reloadCompanies()
            }
        }
        let nav = UINavigationController(rootViewController: settings)
        window?.rootViewController?.present(nav, animated: true)
    }
}
