//
//  SettingsViewController.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 24/12/2026.
//

//import UIKit
//import CoreData
//
//class SettingsViewController: UIViewController {
//    
//    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
//    private let lockSwitch = UISwitch()
//    var onDataChanged: (() -> Void)?
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        title = "Settings"
//        view.backgroundColor = .systemGroupedBackground
//        navigationItem.largeTitleDisplayMode = .never
//        
//        navigationItem.rightBarButtonItem = UIBarButtonItem(
//            barButtonSystemItem: .done, target: self, action: #selector(close))
//        
//        tableView.dataSource = self
//        tableView.delegate = self
//        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
//        tableView.translatesAutoresizingMaskIntoConstraints = false
//        
//        lockSwitch.isOn = BiometricAuthManager.isLockEnabled
//        lockSwitch.isEnabled = BiometricAuthManager.canAuthenticate
//        lockSwitch.addTarget(self, action: #selector(lockSwitchChanged), for: .valueChanged)
//        
//        view.addSubview(tableView)
//        NSLayoutConstraint.activate([
//            tableView.topAnchor.constraint(equalTo: view.topAnchor),
//            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
//            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
//            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
//        ])
//    }
//    
//    @objc private func close() {
//        onDataChanged?()
//        dismiss(animated: true)
//    }
//    
//    @objc private func lockSwitchChanged() {
//        if lockSwitch.isOn {
//            BiometricAuthManager.authenticate(reason: "Enable app lock") { [weak self] success, _ in
//                guard let self = self else { return }
//                if success {
//                    BiometricAuthManager.isLockEnabled = true
//                } else {
//                    self.lockSwitch.setOn(false, animated: true)
//                    BiometricAuthManager.isLockEnabled = false
//                }
//            }
//        } else {
//            BiometricAuthManager.isLockEnabled = false
//        }
//    }
//    
//    private func showAlert(title: String, message: String) {
//        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
//        alert.addAction(UIAlertAction(title: "OK", style: .default))
//        present(alert, animated: true)
//    }
//}
//
//extension SettingsViewController: UITableViewDataSource, UITableViewDelegate {
//    
//    func numberOfSections(in tableView: UITableView) -> Int { 2 }
//    
//    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        section == 0 ? 1 : 2
//    }
//    
//    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
//        section == 0 ? "Security" : "Sample Data"
//    }
//    
//    func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {
//        if section == 0 {
//            return BiometricAuthManager.canAuthenticate
//            ? "Require \(BiometricAuthManager.biometryType.title) or passcode to open the app."
//            : "Set up Face ID, Touch ID, or a passcode in iOS Settings to enable this."
//        }
//        return "Load a demo company to explore the app, or remove it later."
//    }
//    
//    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
//        if indexPath.section == 0 {
//            cell.textLabel?.text = "Lock App with \(BiometricAuthManager.biometryType.title)"
//            cell.textLabel?.textColor = .label
//            cell.selectionStyle = .none
//            cell.accessoryView = lockSwitch
//        } else {
//            cell.accessoryView = nil
//            cell.selectionStyle = .default
//            if indexPath.row == 0 {
//                cell.textLabel?.text = "Load Sample Data"
//                cell.textLabel?.textColor = .systemBlue
//            } else {
//                cell.textLabel?.text = "Remove Sample Data"
//                cell.textLabel?.textColor = .systemRed
//            }
//        }
//        return cell
//    }
//    
//    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        tableView.deselectRow(at: indexPath, animated: true)
//        guard indexPath.section == 1 else { return }
//        
//        if indexPath.row == 0 {
//            // LOAD
//            let alert = UIAlertController(
//                title: "Load Sample Data?",
//                message: "This will add a demo company named \"Sample: Car Wash\" with partners and transactions.",
//                preferredStyle: .alert
//            )
//            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
//            alert.addAction(UIAlertAction(title: "Load", style: .default) { [weak self] _ in
//                SampleDataLoader.loadSampleData()
//                self?.onDataChanged?()
//                self?.showAlert(title: "Sample Data Loaded",
//                                message: "Open Companies to see the demo company.")
//            })
//            present(alert, animated: true)
//            
//        } else {
//            // REMOVE
//            let alert = UIAlertController(
//                title: "Remove Sample Data?",
//                message: "This will delete the demo company and all its members and transactions.",
//                preferredStyle: .alert
//            )
//            let cancel = UIAlertAction(title: "Cancel", style: .cancel)
//            cancel.setValue(UIColor.systemRed, forKey: "titleTextColor")
//            alert.addAction(cancel)
//            alert.addAction(UIAlertAction(title: "Remove", style: .destructive) { [weak self] _ in
//                guard let self = self else { return }
//                let removed = SampleDataLoader.removeSampleData()
//                if removed > 0 {
//                    self.tableView.reloadData()
//                    self.onDataChanged?()
//                    self.showAlert(title: "Sample Data Removed",
//                                   message: "Deleted \(removed) sample company(ies) and all related records.")
//                } else {
//                    self.showAlert(title: "Nothing to Remove",
//                                   message: "No sample data was found.")
//                }
//            })
//            present(alert, animated: true)
//        }
//    }
//}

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
            let biometry = BiometricAuthManager.biometryType
            configure(cell,
                      title: "Lock App with \(biometry.title)",
                      titleColor: .label,
                      icon: biometry.iconName,
                      iconColor: .systemBlue)
            cell.selectionStyle = .none
            cell.accessoryView = lockSwitch
        } else {
            cell.accessoryView = nil
            cell.selectionStyle = .default
            if indexPath.row == 0 {
                configure(cell,
                          title: "Load Sample Data",
                          titleColor: .systemBlue,
                          icon: "square.and.arrow.down.fill",
                          iconColor: .systemBlue)
            } else {
                configure(cell,
                          title: "Remove Sample Data",
                          titleColor: .systemRed,
                          icon: "trash.fill",
                          iconColor: .systemRed)
            }
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int) {
        guard let header = view as? UITableViewHeaderFooterView else { return }
        var content = UIListContentConfiguration.groupedHeader()
        content.text = self.tableView(tableView, titleForHeaderInSection: section)
        content.textProperties.font = roundedFont(size: 18, weight: .bold)
        content.textProperties.color = .label
        content.textProperties.transform = .none
        header.contentConfiguration = content
    }
    
    // MARK: - Styling Helpers
    
    private func configure(_ cell: UITableViewCell,
                           title: String,
                           titleColor: UIColor,
                           icon: String,
                           iconColor: UIColor) {
        var content = cell.defaultContentConfiguration()
        content.text = title
        content.textProperties.color = titleColor
        content.textProperties.font = .preferredFont(forTextStyle: .body)
        content.image = iconTile(systemName: icon, color: iconColor)
        content.imageToTextPadding = 14
        content.directionalLayoutMargins.top = 12
        content.directionalLayoutMargins.bottom = 12
        cell.contentConfiguration = content
    }
    
    /// White symbol on a rounded, coloured square
    private func iconTile(systemName: String, color: UIColor) -> UIImage {
        let size = CGSize(width: 34, height: 34)
        let config = UIImage.SymbolConfiguration(pointSize: 16, weight: .semibold)
        let symbol = UIImage(systemName: systemName, withConfiguration: config)?
            .withTintColor(.white, renderingMode: .alwaysOriginal)
        
        return UIGraphicsImageRenderer(size: size).image { _ in
            color.setFill()
            UIBezierPath(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 9).fill()
            if let symbol = symbol {
                symbol.draw(at: CGPoint(x: (size.width - symbol.size.width) / 2,
                                        y: (size.height - symbol.size.height) / 2))
            }
        }
    }
    
    private func roundedFont(size: CGFloat, weight: UIFont.Weight) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: weight)
        let font = base.fontDescriptor.withDesign(.rounded)
            .map { UIFont(descriptor: $0, size: size) } ?? base
        return UIFontMetrics(forTextStyle: .headline).scaledFont(for: font)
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
