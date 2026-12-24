//
//  BiometricLockViewController.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 24/12/2026.
//

import Foundation
import UIKit
import LocalAuthentication

class BiometricLockViewController: UIViewController {
    
    /// Called when authentication succeeds
    var onUnlock: (() -> Void)?
    
    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let unlockButton = UIButton()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        
        let biometry = BiometricAuthManager.biometryType
        
        iconView.image = UIImage(systemName: biometry.iconName,
                                 withConfiguration: UIImage.SymbolConfiguration(pointSize: 56, weight: .regular))
        iconView.tintColor = .systemBlue
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false
        
        titleLabel.text = "Investment Tracker is Locked"
        titleLabel.font = .preferredFont(forTextStyle: .title2)
        titleLabel.textColor = .label
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        
        subtitleLabel.text = "Authenticate with \(biometry.title) to view your records."
        subtitleLabel.font = .preferredFont(forTextStyle: .subheadline)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0
        
        var config = UIButton.Configuration.filled()
        config.title = "Unlock with \(biometry.title)"
        config.image = UIImage(systemName: biometry.iconName)
        config.imagePadding = 8
        config.cornerStyle = .large
        config.baseBackgroundColor = .systemBlue
        config.baseForegroundColor = .white
        config.contentInsets = NSDirectionalEdgeInsets(top: 14, leading: 24, bottom: 14, trailing: 24)
        unlockButton.configuration = config
        unlockButton.translatesAutoresizingMaskIntoConstraints = false
        unlockButton.addTarget(self, action: #selector(unlockTapped), for: .touchUpInside)
        
        let stack = UIStackView(arrangedSubviews: [iconView, titleLabel, subtitleLabel, unlockButton])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 12
        stack.setCustomSpacing(24, after: subtitleLabel)
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -40),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
            
            iconView.widthAnchor.constraint(equalToConstant: 72),
            iconView.heightAnchor.constraint(equalToConstant: 72),
            unlockButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 220)
        ])
        
        // Auto-prompt on appear
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.authenticate()
        }
    }
    
    @objc private func unlockTapped() {
        authenticate()
    }
    
    private func authenticate() {
        BiometricAuthManager.authenticate(reason: "Unlock Investment Tracker") { [weak self] success, error in
            guard let self = self else { return }
            if success {
                self.onUnlock?()
            } else if let error = error as? LAError, error.code == .userCancel {
                // user tapped Cancel — stay locked, don't nag
            } else {
                // Optional: show small shake or message
                self.subtitleLabel.text = "Authentication failed. Tap Unlock to try again."
            }
        }
    }
}
