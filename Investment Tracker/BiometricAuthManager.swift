//
//  BiometricAuthManager.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 24/12/2026.
//

import Foundation
import LocalAuthentication

enum BiometricAuthManager {
    
    enum BiometryType {
        case faceID
        case touchID
        case none
        
        var title: String {
            switch self {
            case .faceID: return "Face ID"
            case .touchID: return "Touch ID"
            case .none: return "Passcode"
            }
        }
        
        var iconName: String {
            switch self {
            case .faceID: return "faceid"
            case .touchID: return "touchid"
            case .none: return "lock.fill"
            }
        }
    }
    
    /// True if the user has enabled the lock in Settings
    static var isLockEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: "biometricLockEnabled") }
        set { UserDefaults.standard.set(newValue, forKey: "biometricLockEnabled") }
    }
    
    /// What biometry the device supports
    static var biometryType: BiometryType {
        let ctx = LAContext()
        var error: NSError?
        guard ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return .none
        }
        switch ctx.biometryType {
        case .faceID: return .faceID
        case .touchID: return .touchID
        default: return .none
        }
    }
    
    /// Whether any authentication (biometric or passcode) is available
    static var canAuthenticate: Bool {
        let ctx = LAContext()
        var error: NSError?
        return ctx.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
    }
    
    /// Prompt for Face ID / Touch ID, falling back to passcode.
    /// `completion` is called on the main thread with `true` on success.
    static func authenticate(reason: String,
                             completion: @escaping (Bool, Error?) -> Void) {
        let ctx = LAContext()
        ctx.localizedFallbackTitle = "Use Passcode"
        
        var error: NSError?
        guard ctx.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            DispatchQueue.main.async { completion(false, error) }
            return
        }
        
        ctx.evaluatePolicy(.deviceOwnerAuthentication,
                           localizedReason: reason) { success, evalError in
            DispatchQueue.main.async {
                completion(success, evalError)
            }
        }
    }
}
