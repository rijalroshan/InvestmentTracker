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
        view.backgroundColor = .systemGroupedBackground
        
        let biometry = BiometricAuthManager.biometryType
        
        // Icon inside two soft concentric circles
        let outerCircle = makeCircle(diameter: 168, alpha: 0.07)
        let innerCircle = makeCircle(diameter: 120, alpha: 0.12)
        
        iconView.image = UIImage(systemName: biometry.iconName,
                                 withConfiguration: UIImage.SymbolConfiguration(pointSize: 52, weight: .medium))
        iconView.tintColor = .systemBlue
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false
        
        outerCircle.addSubview(innerCircle)
        outerCircle.addSubview(iconView)
        
        titleLabel.text = "Investment Tracker is Locked"
        titleLabel.font = roundedFont(size: 26, weight: .bold, style: .title2)
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.textColor = .label
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        
        subtitleLabel.text = "Authenticate with \(biometry.title) to view your records."
        subtitleLabel.font = .preferredFont(forTextStyle: .subheadline)
        subtitleLabel.adjustsFontForContentSizeCategory = true
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0
        
        var config = UIButton.Configuration.filled()
        config.title = "Unlock with \(biometry.title)"
        config.image = UIImage(systemName: biometry.iconName)
        config.imagePadding = 10
        config.cornerStyle = .capsule
        config.baseBackgroundColor = .systemBlue
        config.baseForegroundColor = .white
        config.contentInsets = NSDirectionalEdgeInsets(top: 16, leading: 24, bottom: 16, trailing: 24)
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = UIFont.preferredFont(forTextStyle: .headline)
            return outgoing
        }
        unlockButton.configuration = config
        unlockButton.translatesAutoresizingMaskIntoConstraints = false
        unlockButton.addTarget(self, action: #selector(unlockTapped), for: .touchUpInside)
        
        let stack = UIStackView(arrangedSubviews: [outerCircle, titleLabel, subtitleLabel])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 10
        stack.setCustomSpacing(32, after: outerCircle)
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(stack)
        view.addSubview(unlockButton)
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -40),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
            
            innerCircle.centerXAnchor.constraint(equalTo: outerCircle.centerXAnchor),
            innerCircle.centerYAnchor.constraint(equalTo: outerCircle.centerYAnchor),
            iconView.centerXAnchor.constraint(equalTo: outerCircle.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: outerCircle.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 64),
            iconView.heightAnchor.constraint(equalToConstant: 64),
            
            // Button sits at the bottom, within thumb reach
            unlockButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            unlockButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            unlockButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20)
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
    
    // MARK: - Styling Helpers
    
    private func makeCircle(diameter: CGFloat, alpha: CGFloat) -> UIView {
        let circle = UIView()
        circle.backgroundColor = UIColor.systemBlue.withAlphaComponent(alpha)
        circle.layer.cornerRadius = diameter / 2
        circle.translatesAutoresizingMaskIntoConstraints = false
        circle.widthAnchor.constraint(equalToConstant: diameter).isActive = true
        circle.heightAnchor.constraint(equalToConstant: diameter).isActive = true
        return circle
    }
    
    private func roundedFont(size: CGFloat, weight: UIFont.Weight, style: UIFont.TextStyle) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: weight)
        let font = base.fontDescriptor.withDesign(.rounded)
            .map { UIFont(descriptor: $0, size: size) } ?? base
        return UIFontMetrics(forTextStyle: style).scaledFont(for: font)
    }
}
