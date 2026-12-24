//
//  SettingsViewController.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 24/12/2026.
//

import Foundation
import UIKit

class SettingsViewController: UIViewController {
    
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let lockSwitch = UISwitch()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Settings"
        view.backgroundColor = .systemGroupedBackground
        navigationItem.largeTitleDisplayMode = .never
        
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        
        lockSwitch.isOn = BiometricAuthManager.isLockEnabled
        lockSwitch.isEnabled = BiometricAuthManager.canAuthenticate
        lockSwitch.addTarget(self, action: #selector(lockSwitchChanged), for: .valueChanged)
        
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    @objc private func lockSwitchChanged() {
        if lockSwitch.isOn {
            // Verify they can authenticate before enabling
            BiometricAuthManager.authenticate(reason: "Enable app lock") { [weak self] success, _ in
                guard let self = self else { return }
                if success {
                    BiometricAuthManager.isLockEnabled = true
                } else {
                    self.lockSwitch.setOn(false, animated: true)
                    BiometricAuthManager.isLockEnabled = false
                }
            }
        } else {
            BiometricAuthManager.isLockEnabled = false
        }
    }
}

extension SettingsViewController: UITableViewDataSource, UITableViewDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int { 1 }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 1 }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        "Security"
    }
    
    func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {
        BiometricAuthManager.canAuthenticate
        ? "Require \(BiometricAuthManager.biometryType.title) or passcode to open the app."
        : "Set up Face ID, Touch ID, or a passcode in iOS Settings to enable this."
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        cell.textLabel?.text = "Lock App with \(BiometricAuthManager.biometryType.title)"
        cell.selectionStyle = .none
        cell.accessoryView = lockSwitch
        return cell
    }
}
