//
//  SettingsViewController.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 24/12/2026.
//

import UIKit
import CoreData

class SettingsViewController: UIViewController {
    
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let lockSwitch = UISwitch()
    var onDataChanged: (() -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Settings"
        view.backgroundColor = .systemGroupedBackground
        navigationItem.largeTitleDisplayMode = .never
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .done, target: self, action: #selector(close))
        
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
    
    @objc private func close() {
        onDataChanged?()
        dismiss(animated: true)
    }
    
    @objc private func lockSwitchChanged() {
        if lockSwitch.isOn {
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
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension SettingsViewController: UITableViewDataSource, UITableViewDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int { 2 }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        section == 0 ? 1 : 2
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        section == 0 ? "Security" : "Sample Data"
    }
    
    func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {
        if section == 0 {
            return BiometricAuthManager.canAuthenticate
            ? "Require \(BiometricAuthManager.biometryType.title) or passcode to open the app."
            : "Set up Face ID, Touch ID, or a passcode in iOS Settings to enable this."
        }
        return "Load a demo company to explore the app, or remove it later."
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        if indexPath.section == 0 {
            cell.textLabel?.text = "Lock App with \(BiometricAuthManager.biometryType.title)"
            cell.textLabel?.textColor = .label
            cell.selectionStyle = .none
            cell.accessoryView = lockSwitch
        } else {
            cell.accessoryView = nil
            cell.selectionStyle = .default
            if indexPath.row == 0 {
                cell.textLabel?.text = "Load Sample Data"
                cell.textLabel?.textColor = .systemBlue
            } else {
                cell.textLabel?.text = "Remove Sample Data"
                cell.textLabel?.textColor = .systemRed
            }
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard indexPath.section == 1 else { return }
        
        if indexPath.row == 0 {
            // LOAD
            let alert = UIAlertController(
                title: "Load Sample Data?",
                message: "This will add a demo company named \"Sample: Car Wash\" with partners and transactions.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
            alert.addAction(UIAlertAction(title: "Load", style: .default) { [weak self] _ in
                SampleDataLoader.loadSampleData()
                self?.onDataChanged?()
                self?.showAlert(title: "Sample Data Loaded",
                                message: "Open Companies to see the demo company.")
            })
            present(alert, animated: true)
            
        } else {
            // REMOVE
            let alert = UIAlertController(
                title: "Remove Sample Data?",
                message: "This will delete the demo company and all its members and transactions.",
                preferredStyle: .alert
            )
            let cancel = UIAlertAction(title: "Cancel", style: .cancel)
            cancel.setValue(UIColor.systemRed, forKey: "titleTextColor")
            alert.addAction(cancel)
            alert.addAction(UIAlertAction(title: "Remove", style: .destructive) { [weak self] _ in
                guard let self = self else { return }
                let removed = SampleDataLoader.removeSampleData()
                if removed > 0 {
                    self.tableView.reloadData()
                    self.onDataChanged?()
                    self.showAlert(title: "Sample Data Removed",
                                   message: "Deleted \(removed) sample company(ies) and all related records.")
                } else {
                    self.showAlert(title: "Nothing to Remove",
                                   message: "No sample data was found.")
                }
            })
            present(alert, animated: true)
        }
    }
}
