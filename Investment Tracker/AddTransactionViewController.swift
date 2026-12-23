//
//  AddTransactionViewController.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 23/12/2026.
//

//import Foundation
//import UIKit
//import CoreData
//
//class AddTransactionViewController: UIViewController {
//    
//    private let context = CoreDataManager.context
//    
//    var company: Company!
//    var members: [Member] = []
//    /// Pass an existing transaction to edit it; leave nil to add a new one.
//    var existingTransaction: Transaction?
//    
//    private var selectedMember: Member?
//    
//    var onSave: (() -> Void)?
//    
//    // MARK: - UI Elements
//    
//    private let memberField: UITextField = {
//        let tf = UITextField()
//        tf.placeholder = "Select member"
//        tf.borderStyle = .roundedRect
//        tf.tintColor = .clear // hide blinking cursor since it's a picker
//        tf.translatesAutoresizingMaskIntoConstraints = false
//        return tf
//    }()
//    
//    private let typeControl: UISegmentedControl = {
//        let sc = UISegmentedControl(items: ["Invest", "Return"])
//        sc.selectedSegmentIndex = 0
//        sc.translatesAutoresizingMaskIntoConstraints = false
//        return sc
//    }()
//    
//    private let amountField: UITextField = {
//        let tf = UITextField()
//        tf.placeholder = "Amount"
//        tf.borderStyle = .roundedRect
//        tf.keyboardType = .decimalPad
//        tf.translatesAutoresizingMaskIntoConstraints = false
//        return tf
//    }()
//    
//    private let descField: UITextField = {
//        let tf = UITextField()
//        tf.placeholder = "Description (e.g. Rent payment)"
//        tf.borderStyle = .roundedRect
//        tf.autocorrectionType = .no
//        tf.translatesAutoresizingMaskIntoConstraints = false
//        return tf
//    }()
//    
//    private let datePicker: UIDatePicker = {
//        let dp = UIDatePicker()
//        dp.datePickerMode = .date
//        dp.preferredDatePickerStyle = .compact
//        dp.translatesAutoresizingMaskIntoConstraints = false
//        return dp
//    }()
//    
//    private let deleteButton: UIButton = {
//        let b = UIButton(type: .system)
//        b.setTitle("Delete Transaction", for: .normal)
//        b.setTitleColor(.systemRed, for: .normal)
//        b.titleLabel?.font = .preferredFont(forTextStyle: .body)
//        b.translatesAutoresizingMaskIntoConstraints = false
//        return b
//    }()
//    
//    private let memberPicker = UIPickerView()
//    private let toolbar = UIToolbar()
//    
//    // MARK: - Lifecycle
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        view.backgroundColor = .systemBackground
//        
//        title = existingTransaction == nil ? "Add Transaction" : "Edit Transaction"
//        navigationItem.largeTitleDisplayMode = .never
//        
//        navigationItem.leftBarButtonItem = UIBarButtonItem(
//            barButtonSystemItem: .cancel, target: self, action: #selector(cancelTapped))
//        navigationItem.rightBarButtonItem = UIBarButtonItem(
//            barButtonSystemItem: .save, target: self, action: #selector(saveTapped))
//        
//        setupPicker()
//        setupLayout()
//        prefillIfEditing()
//    }
//    
//    // MARK: - Setup
//    
//    private func setupPicker() {
//        memberPicker.dataSource = self
//        memberPicker.delegate = self
//        memberField.inputView = memberPicker
//        
//        let doneButton = UIBarButtonItem(
//            barButtonSystemItem: .done, target: self, action: #selector(dismissKeyboard))
//        let flex = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
//        toolbar.items = [flex, doneButton]
//        toolbar.sizeToFit()
//        memberField.inputAccessoryView = toolbar
//        
//        // Dismiss keyboard when tapping outside
//        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
//        tap.cancelsTouchesInView = false
//        view.addGestureRecognizer(tap)
//    }
//    
//    private func setupLayout() {
//        let stack = UIStackView(arrangedSubviews: [
//            makeLabel("Member"), memberField,
//            makeLabel("Type"), typeControl,
//            makeLabel("Amount"), amountField,
//            makeLabel("Description"), descField,
//            makeLabel("Date"), datePicker
//        ])
//        stack.axis = .vertical
//        stack.spacing = 12
//        stack.translatesAutoresizingMaskIntoConstraints = false
//        
//        view.addSubview(stack)
//        view.addSubview(deleteButton)
//        
//        NSLayoutConstraint.activate([
//            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
//            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
//            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
//            
//            memberField.heightAnchor.constraint(equalToConstant: 44),
//            typeControl.heightAnchor.constraint(equalToConstant: 36),
//            amountField.heightAnchor.constraint(equalToConstant: 44),
//            descField.heightAnchor.constraint(equalToConstant: 44),
//            
//            deleteButton.topAnchor.constraint(equalTo: stack.bottomAnchor, constant: 32),
//            deleteButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
//            deleteButton.heightAnchor.constraint(equalToConstant: 44)
//        ])
//        
//        deleteButton.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)
//        deleteButton.isHidden = (existingTransaction == nil)
//    }
//    
//    private func makeLabel(_ text: String) -> UILabel {
//        let l = UILabel()
//        l.font = .preferredFont(forTextStyle: .caption1)
//        l.textColor = .secondaryLabel
//        l.text = text.uppercased()
//        return l
//    }
//    
//    private func prefillIfEditing() {
//        if let tx = existingTransaction {
//            selectedMember = tx.member
//            memberField.text = tx.member?.name ?? ""
//            typeControl.selectedSegmentIndex = (tx.type == "return") ? 1 : 0
//            amountField.text = String(format: "%.2f", tx.amount)
//            descField.text = tx.itemDescription ?? ""
//            if let date = tx.date {
//                datePicker.date = date
//            }
//        } else {
//            // Default to first member if available
//            if let first = members.first {
//                selectedMember = first
//                memberField.text = first.name
//            }
//        }
//    }
//    
//    // MARK: - Actions
//    
//    @objc private func dismissKeyboard() {
//        view.endEditing(true)
//    }
//    
//    @objc private func cancelTapped() {
//        dismiss(animated: true)
//    }
//    
//    @objc private func saveTapped() {
//        guard let member = selectedMember else {
//            showValidationError(message: "Please select a member.")
//            return
//        }
//        guard let amountText = amountField.text?.trimmingCharacters(in: .whitespaces),
//              let amount = Double(amountText), amount > 0 else {
//            showValidationError(message: "Please enter a valid amount greater than 0.")
//            return
//        }
//        
//        let type = typeControl.selectedSegmentIndex == 0 ? "invest" : "return"
//        
//        if let tx = existingTransaction {
//            // Edit existing
//            tx.member = member
//            tx.type = type
//            tx.amount = amount
//            tx.itemDescription = descField.text?.trimmingCharacters(in: .whitespaces) ?? ""
//            tx.date = datePicker.date
//        } else {
//            // Create new
//            let tx = Transaction(context: context)
//            tx.company = company
//            tx.member = member
//            tx.type = type
//            tx.amount = amount
//            tx.itemDescription = descField.text?.trimmingCharacters(in: .whitespaces) ?? ""
//            tx.date = datePicker.date
//        }
//        
//        CoreDataManager.save()
//        onSave?()
//        dismiss(animated: true)
//    }
//    
//    @objc private func deleteTapped() {
//        guard let tx = existingTransaction else { return }
//        let alert = UIAlertController(
//            title: "Delete Transaction?",
//            message: "This record will be permanently removed.",
//            preferredStyle: .alert
//        )
//        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
//        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
//            guard let self = self else { return }
//            self.context.delete(tx)
//            CoreDataManager.save()
//            self.onSave?()
//            self.dismiss(animated: true)
//        })
//        present(alert, animated: true)
//    }
//    
//    private func showValidationError(message: String) {
//        let alert = UIAlertController(title: "Invalid Input", message: message, preferredStyle: .alert)
//        alert.addAction(UIAlertAction(title: "OK", style: .default))
//        present(alert, animated: true)
//    }
//}
//
//// MARK: - Member Picker
//
//extension AddTransactionViewController: UIPickerViewDataSource, UIPickerViewDelegate {
//    
//    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }
//    
//    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
//        members.count
//    }
//    
//    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
//        members[row].name
//    }
//    
//    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
//        selectedMember = members[row]
//        memberField.text = members[row].name
//    }
//}

import UIKit
import CoreData

class AddTransactionViewController: UIViewController {
    
    private let context = CoreDataManager.context
    
    var company: Company!
    var members: [Member] = []
    /// Pass an existing transaction to edit it; leave nil to add a new one.
    var existingTransaction: Transaction?
    
    private var selectedMember: Member?
    
    var onSave: (() -> Void)?
    
    // MARK: - UI Elements
    
    private let memberField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Select member"
        tf.borderStyle = .roundedRect
        tf.tintColor = .clear // hide blinking cursor since it's a picker
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private let typeControl: UISegmentedControl = {
        let sc = UISegmentedControl(items: ["Invest", "Return"])
        sc.selectedSegmentIndex = 0
        sc.translatesAutoresizingMaskIntoConstraints = false
        return sc
    }()
    
    private let amountField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Amount"
        tf.borderStyle = .roundedRect
        tf.keyboardType = .decimalPad
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private let descTextView: UITextView = {
        let tv = UITextView()
        tv.font = .preferredFont(forTextStyle: .body)
        tv.backgroundColor = .clear
        tv.layer.cornerRadius = 6
        tv.layer.borderWidth = 1
        tv.layer.borderColor = UIColor.systemGray5.cgColor
        tv.textContainerInset = UIEdgeInsets(top: 10, left: 6, bottom: 10, right: 6)
        tv.isScrollEnabled = false
        tv.autocorrectionType = .no
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    private let descPlaceholderLabel: UILabel = {
        let l = UILabel()
        l.text = "Description (e.g. Rent payment)"
        l.font = .preferredFont(forTextStyle: .body)
        l.textColor = .placeholderText
        l.numberOfLines = 0
        l.isUserInteractionEnabled = false
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    private let datePicker: UIDatePicker = {
        let dp = UIDatePicker()
        dp.datePickerMode = .date
        dp.preferredDatePickerStyle = .compact
        dp.translatesAutoresizingMaskIntoConstraints = false
        return dp
    }()
    
    private let deleteButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Delete Transaction", for: .normal)
        b.setTitleColor(.systemRed, for: .normal)
        b.titleLabel?.font = .preferredFont(forTextStyle: .body)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()
    
    private let memberPicker = UIPickerView()
    private let toolbar = UIToolbar()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        
        title = existingTransaction == nil ? "Add Transaction" : "Edit Transaction"
        navigationItem.largeTitleDisplayMode = .never
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel, target: self, action: #selector(cancelTapped))
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .save, target: self, action: #selector(saveTapped))
        
        setupPicker()
        setupDescriptionTextView()
        setupLayout()
        prefillIfEditing()
    }
    
    // MARK: - Setup
    
    private func setupPicker() {
        memberPicker.dataSource = self
        memberPicker.delegate = self
        memberField.inputView = memberPicker
        
        let doneButton = UIBarButtonItem(
            barButtonSystemItem: .done, target: self, action: #selector(dismissKeyboard))
        let flex = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        toolbar.items = [flex, doneButton]
        toolbar.sizeToFit()
        memberField.inputAccessoryView = toolbar
        
        // Dismiss keyboard when tapping outside
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }
    
    private func setupDescriptionTextView() {
        descTextView.delegate = self
        
        descTextView.addSubview(descPlaceholderLabel)
        NSLayoutConstraint.activate([
            descPlaceholderLabel.topAnchor.constraint(equalTo: descTextView.topAnchor, constant: 10),
            descPlaceholderLabel.leadingAnchor.constraint(equalTo: descTextView.leadingAnchor, constant: 11),
            descPlaceholderLabel.trailingAnchor.constraint(equalTo: descTextView.trailingAnchor, constant: -11)
        ])
        
        // Minimum height for the text view
        descTextView.heightAnchor.constraint(greaterThanOrEqualToConstant: 80).isActive = true
    }
    
    private func setupLayout() {
        func group(_ label: String, _ field: UIView) -> UIStackView {
            let s = UIStackView(arrangedSubviews: [makeLabel(label), field])
            s.axis = .vertical
            s.spacing = 4
            return s
        }
        
        let stack = UIStackView(arrangedSubviews: [
            group("Member", memberField),
            group("Type", typeControl),
            group("Amount", amountField),
            group("Description", descTextView),
            group("Date", datePicker)
        ])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(stack)
        view.addSubview(deleteButton)
        
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            memberField.heightAnchor.constraint(equalToConstant: 44),
            typeControl.heightAnchor.constraint(equalToConstant: 36),
            amountField.heightAnchor.constraint(equalToConstant: 44),
            
            deleteButton.topAnchor.constraint(equalTo: stack.bottomAnchor, constant: 32),
            deleteButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            deleteButton.heightAnchor.constraint(equalToConstant: 44)
        ])
        
        deleteButton.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)
        deleteButton.isHidden = (existingTransaction == nil)
    }
    
    private func makeLabel(_ text: String) -> UILabel {
        let l = UILabel()
        l.font = .preferredFont(forTextStyle: .caption1)
        l.textColor = .secondaryLabel
        l.text = text.uppercased()
        return l
    }
    
    private func prefillIfEditing() {
        if let tx = existingTransaction {
            selectedMember = tx.member
            memberField.text = tx.member?.name ?? ""
            typeControl.selectedSegmentIndex = (tx.type == "return") ? 1 : 0
            amountField.text = String(format: "%.2f", tx.amount)
            descTextView.text = tx.itemDescription ?? ""
            descPlaceholderLabel.isHidden = !descTextView.text.isEmpty
            if let date = tx.date {
                datePicker.date = date
            }
        } else {
            // Default to first member if available
            if let first = members.first {
                selectedMember = first
                memberField.text = first.name
            }
        }
    }
    
    // MARK: - Actions
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @objc private func cancelTapped() {
        dismiss(animated: true)
    }
    
    @objc private func saveTapped() {
        guard let member = selectedMember else {
            showValidationError(message: "Please select a member.")
            return
        }
        guard let amountText = amountField.text?.trimmingCharacters(in: .whitespaces),
              let amount = Double(amountText), amount > 0 else {
            showValidationError(message: "Please enter a valid amount greater than 0.")
            return
        }
        
        let type = typeControl.selectedSegmentIndex == 0 ? "invest" : "return"
        let description = descTextView.text.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if let tx = existingTransaction {
            // Edit existing
            tx.member = member
            tx.type = type
            tx.amount = amount
            tx.itemDescription = description
            tx.date = datePicker.date
        } else {
            // Create new
            let tx = Transaction(context: context)
            tx.company = company
            tx.member = member
            tx.type = type
            tx.amount = amount
            tx.itemDescription = description
            tx.date = datePicker.date
        }
        
        CoreDataManager.save()
        onSave?()
        dismiss(animated: true)
    }
    
    @objc private func deleteTapped() {
        guard let tx = existingTransaction else { return }
        let alert = UIAlertController(
            title: "Delete Transaction?",
            message: "This record will be permanently removed.",
            preferredStyle: .alert
        )
        let cancel = UIAlertAction(title: "Cancel", style: .cancel)
        cancel.setValue(UIColor.systemRed, forKey: "titleTextColor")
        alert.addAction(cancel)
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            guard let self = self else { return }
            self.context.delete(tx)
            CoreDataManager.save()
            self.onSave?()
            self.dismiss(animated: true)
        })
        present(alert, animated: true)
    }
    
    private func showValidationError(message: String) {
        let alert = UIAlertController(title: "Invalid Input", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UITextViewDelegate

extension AddTransactionViewController: UITextViewDelegate {
    
    func textViewDidChange(_ textView: UITextView) {
        descPlaceholderLabel.isHidden = !textView.text.isEmpty
    }
}

// MARK: - Member Picker

extension AddTransactionViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        members.count
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        members[row].name
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        selectedMember = members[row]
        memberField.text = members[row].name
    }
}
