//
//  EditCompanyViewController.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 24/12/2026.
//

import Foundation
import UIKit
import CoreData

class EditCompanyViewController: UIViewController {
    
    private let context = CoreDataManager.context
    var company: Company!
    var onSave: (() -> Void)?
    
    private let nameField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Company name"
        tf.borderStyle = .roundedRect
        tf.autocapitalizationType = .words
        tf.autocorrectionType = .no
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private let datePicker: UIDatePicker = {
        let dp = UIDatePicker()
        dp.datePickerMode = .date
        dp.preferredDatePickerStyle = .compact
        dp.translatesAutoresizingMaskIntoConstraints = false
        return dp
    }()
    
    private let saveButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Save Changes"
        config.image = UIImage(systemName: "checkmark.circle.fill")
        config.imagePadding = 8
        config.cornerStyle = .large
        config.baseBackgroundColor = .systemBlue
        config.baseForegroundColor = .white
        config.contentInsets = NSDirectionalEdgeInsets(top: 14, leading: 24, bottom: 14, trailing: 24)
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var out = incoming
            out.font = .preferredFont(forTextStyle: .headline)
            return out
        }
        
        let b = UIButton(configuration: config)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Edit Company"
        view.backgroundColor = .systemBackground
        navigationItem.largeTitleDisplayMode = .never
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel, target: self, action: #selector(cancel))
        
        view.addSubview(nameField)
        view.addSubview(datePicker)
        view.addSubview(saveButton)
        
        NSLayoutConstraint.activate([
            nameField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            nameField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            nameField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            nameField.heightAnchor.constraint(equalToConstant: 44),
            
            datePicker.topAnchor.constraint(equalTo: nameField.bottomAnchor, constant: 16),
            datePicker.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),
            
            saveButton.topAnchor.constraint(equalTo: datePicker.bottomAnchor, constant: 32),
            saveButton.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),
            saveButton.trailingAnchor.constraint(equalTo: nameField.trailingAnchor),
            saveButton.heightAnchor.constraint(equalToConstant: 50)
        ])
        
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
        
        // Prefill
        nameField.text = company.name
        if let createdAt = company.createdAt {
            datePicker.date = createdAt
        }
    }
    
    @objc private func cancel() {
        dismiss(animated: true)
    }
    
    @objc private func saveTapped() {
        guard let name = nameField.text?.trimmingCharacters(in: .whitespaces), !name.isEmpty else {
            nameField.layer.borderColor = UIColor.systemRed.cgColor
            nameField.layer.borderWidth = 1
            return
        }
        nameField.layer.borderWidth = 0
        
        company.name = name
        company.createdAt = datePicker.date
        
        CoreDataManager.save()
        onSave?()
        dismiss(animated: true)
    }
}
