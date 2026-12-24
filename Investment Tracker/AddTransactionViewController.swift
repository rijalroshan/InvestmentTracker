//
//  AddTransactionViewController.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 23/12/2026.
//

//import UIKit
//import CoreData
//
//class AddTransactionViewController: UIViewController {
//    
//    private let context = CoreDataManager.context
//    
//    var company: Company!
//    var members: [Member] = []
//    var existingTransaction: Transaction?
//    var preselectedMember: Member?
//    var onSave: (() -> Void)?
//    
//    private var selectedMember: Member?
//    private var selectedImage: UIImage?
//    
//    // MARK: - UI Elements
//    
//    private let memberField: UITextField = {
//        let tf = UITextField()
//        tf.placeholder = "Select member"
//        tf.borderStyle = .roundedRect
//        tf.tintColor = .clear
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
//    private let descTextView: UITextView = {
//        let tv = UITextView()
//        tv.font = .preferredFont(forTextStyle: .body)
//        tv.backgroundColor = .clear
//        tv.layer.cornerRadius = 6
//        tv.layer.borderWidth = 1
//        tv.layer.borderColor = UIColor.systemGray5.cgColor
//        tv.textContainerInset = UIEdgeInsets(top: 10, left: 6, bottom: 10, right: 6)
//        tv.isScrollEnabled = false
//        tv.autocorrectionType = .no
//        tv.translatesAutoresizingMaskIntoConstraints = false
//        return tv
//    }()
//    
//    private let descPlaceholderLabel: UILabel = {
//        let l = UILabel()
//        l.text = "Description (e.g. Rent payment)"
//        l.font = .preferredFont(forTextStyle: .body)
//        l.textColor = .placeholderText
//        l.numberOfLines = 0
//        l.isUserInteractionEnabled = false
//        l.translatesAutoresizingMaskIntoConstraints = false
//        return l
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
//    // Image attachment views
//    private let attachmentContainer: UIStackView = {
//        let s = UIStackView()
//        s.axis = .vertical
//        s.spacing = 8
//        s.alignment = .leading
//        return s
//    }()
//    
//    private let addImageButton: UIButton = {
//        var config = UIButton.Configuration.tinted()
//        config.title = "Attach Receipt"
//        config.image = UIImage(systemName: "photo.badge.plus")
//        config.imagePadding = 8
//        config.cornerStyle = .medium
//        config.baseForegroundColor = .systemBlue
//        config.baseBackgroundColor = .systemBlue
//        config.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16)
//        let b = UIButton(configuration: config)
//        b.translatesAutoresizingMaskIntoConstraints = false
//        return b
//    }()
//    
//    private let imagePreviewContainer = UIView()
//    private let imagePreview = UIImageView()
//    private let removeImageButton = UIButton(type: .system)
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
//        setupDescriptionTextView()
//        setupAttachmentUI()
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
//        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
//        tap.cancelsTouchesInView = false
//        view.addGestureRecognizer(tap)
//    }
//    
//    private func setupDescriptionTextView() {
//        descTextView.delegate = self
//        descTextView.addSubview(descPlaceholderLabel)
//        NSLayoutConstraint.activate([
//            descPlaceholderLabel.topAnchor.constraint(equalTo: descTextView.topAnchor, constant: 10),
//            descPlaceholderLabel.leadingAnchor.constraint(equalTo: descTextView.leadingAnchor, constant: 11),
//            descPlaceholderLabel.trailingAnchor.constraint(equalTo: descTextView.trailingAnchor, constant: -11)
//        ])
//        descTextView.heightAnchor.constraint(greaterThanOrEqualToConstant: 80).isActive = true
//    }
//    
//    private func setupAttachmentUI() {
//        imagePreviewContainer.translatesAutoresizingMaskIntoConstraints = false
//        imagePreviewContainer.layer.cornerRadius = 10
//        imagePreviewContainer.layer.borderWidth = 1
//        imagePreviewContainer.layer.borderColor = UIColor.systemGray5.cgColor
//        imagePreviewContainer.clipsToBounds = true
//        
//        imagePreview.contentMode = .scaleAspectFill
//        imagePreview.clipsToBounds = true
//        imagePreview.translatesAutoresizingMaskIntoConstraints = false
//        
//        removeImageButton.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
//        removeImageButton.tintColor = .white
//        removeImageButton.backgroundColor = UIColor.black.withAlphaComponent(0.5)
//        removeImageButton.layer.cornerRadius = 14
//        removeImageButton.translatesAutoresizingMaskIntoConstraints = false
//        removeImageButton.addTarget(self, action: #selector(removeImageTapped), for: .touchUpInside)
//        
//        imagePreviewContainer.addSubview(imagePreview)
//        imagePreviewContainer.addSubview(removeImageButton)
//        
//        NSLayoutConstraint.activate([
//            imagePreviewContainer.widthAnchor.constraint(equalToConstant: 120),
//            imagePreviewContainer.heightAnchor.constraint(equalToConstant: 120),
//            imagePreview.topAnchor.constraint(equalTo: imagePreviewContainer.topAnchor),
//            imagePreview.leadingAnchor.constraint(equalTo: imagePreviewContainer.leadingAnchor),
//            imagePreview.trailingAnchor.constraint(equalTo: imagePreviewContainer.trailingAnchor),
//            imagePreview.bottomAnchor.constraint(equalTo: imagePreviewContainer.bottomAnchor),
//            
//            removeImageButton.topAnchor.constraint(equalTo: imagePreviewContainer.topAnchor, constant: 4),
//            removeImageButton.trailingAnchor.constraint(equalTo: imagePreviewContainer.trailingAnchor, constant: -4),
//            removeImageButton.widthAnchor.constraint(equalToConstant: 28),
//            removeImageButton.heightAnchor.constraint(equalToConstant: 28)
//        ])
//        
//        imagePreviewContainer.isHidden = true
//        
//        addImageButton.addTarget(self, action: #selector(attachImageTapped), for: .touchUpInside)
//        
//        attachmentContainer.addArrangedSubview(addImageButton)
//        attachmentContainer.addArrangedSubview(imagePreviewContainer)
//    }
//    
//    private func setupLayout() {
//        func group(_ label: String, _ field: UIView) -> UIStackView {
//            let s = UIStackView(arrangedSubviews: [makeLabel(label), field])
//            s.axis = .vertical
//            s.spacing = 4
//            return s
//        }
//        
//        let attachmentGroup = UIStackView(arrangedSubviews: [makeLabel("Receipt Photo"), attachmentContainer])
//        attachmentGroup.axis = .vertical
//        attachmentGroup.spacing = 4
//        
//        let stack = UIStackView(arrangedSubviews: [
//            group("Member", memberField),
//            group("Type", typeControl),
//            group("Amount", amountField),
//            group("Description", descTextView),
//            group("Date", datePicker),
//            attachmentGroup
//        ])
//        stack.axis = .vertical
//        stack.spacing = 16
//        stack.translatesAutoresizingMaskIntoConstraints = false
//        
//        let scrollView = UIScrollView()
//        scrollView.alwaysBounceVertical = true
//        scrollView.keyboardDismissMode = .interactive
//        scrollView.translatesAutoresizingMaskIntoConstraints = false
//        
//        let contentView = UIView()
//        contentView.translatesAutoresizingMaskIntoConstraints = false
//        
//        view.addSubview(scrollView)
//        scrollView.addSubview(contentView)
//        contentView.addSubview(stack)
//        contentView.addSubview(deleteButton)
//        
//        NSLayoutConstraint.activate([
//            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
//            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
//            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
//            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
//            
//            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
//            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
//            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
//            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
//            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
//            
//            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
//            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
//            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
//            
//            memberField.heightAnchor.constraint(equalToConstant: 44),
//            typeControl.heightAnchor.constraint(equalToConstant: 36),
//            amountField.heightAnchor.constraint(equalToConstant: 44),
//            
//            deleteButton.topAnchor.constraint(equalTo: stack.bottomAnchor, constant: 32),
//            deleteButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
//            deleteButton.heightAnchor.constraint(equalToConstant: 44),
//            deleteButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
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
//            descTextView.text = tx.itemDescription ?? ""
//            descPlaceholderLabel.isHidden = !descTextView.text.isEmpty
//            if let date = tx.date {
//                datePicker.date = date
//            }
//            if let data = tx.imageData, let img = UIImage(data: data) {
//                selectedImage = img
//                showImagePreview(img)
//            }
//        } else if let preselected = preselectedMember {
//            selectedMember = preselected
//            memberField.text = preselected.name
//            if let idx = members.firstIndex(of: preselected) {
//                memberPicker.selectRow(idx, inComponent: 0, animated: false)
//            }
//        } else if let first = members.first {
//            selectedMember = first
//            memberField.text = first.name
//        }
//    }
//    
//    private func showImagePreview(_ image: UIImage) {
//        imagePreview.image = image
//        imagePreviewContainer.isHidden = false
//        addImageButton.configuration?.title = "Change Receipt"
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
//    @objc private func attachImageTapped() {
//        let sheet = UIAlertController(title: "Attach Receipt", message: nil, preferredStyle: .actionSheet)
//        
//        if UIImagePickerController.isSourceTypeAvailable(.camera) {
//            sheet.addAction(UIAlertAction(title: "Take Photo", style: .default) { [weak self] _ in
//                self?.presentPicker(sourceType: .camera)
//            })
//        }
//        sheet.addAction(UIAlertAction(title: "Choose from Library", style: .default) { [weak self] _ in
//            self?.presentPicker(sourceType: .photoLibrary)
//        })
//        sheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))
//        present(sheet, animated: true)
//    }
//    
//    private func presentPicker(sourceType: UIImagePickerController.SourceType) {
//        guard UIImagePickerController.isSourceTypeAvailable(sourceType) else { return }
//        let picker = UIImagePickerController()
//        picker.sourceType = sourceType
//        picker.delegate = self
//        picker.allowsEditing = false
//        present(picker, animated: true)
//    }
//    
//    @objc private func removeImageTapped() {
//        selectedImage = nil
//        imagePreview.image = nil
//        imagePreviewContainer.isHidden = true
//        addImageButton.configuration?.title = "Attach Receipt"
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
//        let description = descTextView.text.trimmingCharacters(in: .whitespacesAndNewlines)
//        let imageData = selectedImage?.jpegData(compressionQuality: 0.7)
//        
//        if let tx = existingTransaction {
//            tx.member = member
//            tx.type = type
//            tx.amount = amount
//            tx.itemDescription = description
//            tx.date = datePicker.date
//            tx.imageData = imageData
//        } else {
//            let tx = Transaction(context: context)
//            tx.company = company
//            tx.member = member
//            tx.type = type
//            tx.amount = amount
//            tx.itemDescription = description
//            tx.date = datePicker.date
//            tx.imageData = imageData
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
//        let cancel = UIAlertAction(title: "Cancel", style: .cancel)
//        cancel.setValue(UIColor.systemRed, forKey: "titleTextColor")
//        alert.addAction(cancel)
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
//// MARK: - UITextViewDelegate
//
//extension AddTransactionViewController: UITextViewDelegate {
//    func textViewDidChange(_ textView: UITextView) {
//        descPlaceholderLabel.isHidden = !textView.text.isEmpty
//    }
//}
//
//// MARK: - Member Picker
//
//extension AddTransactionViewController: UIPickerViewDataSource, UIPickerViewDelegate {
//    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }
//    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
//        members.count
//    }
//    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
//        members[row].name
//    }
//    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
//        selectedMember = members[row]
//        memberField.text = members[row].name
//    }
//}
//
//// MARK: - UIImagePickerControllerDelegate
//
//extension AddTransactionViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
//    func imagePickerController(_ picker: UIImagePickerController,
//                               didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
//        if let img = info[.originalImage] as? UIImage {
//            selectedImage = img
//            showImagePreview(img)
//        }
//        picker.dismiss(animated: true)
//    }
//    
//    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
//        picker.dismiss(animated: true)
//    }
//}

import UIKit
import CoreData

class AddTransactionViewController: UIViewController {
    
    private let context = CoreDataManager.context
    
    var company: Company!
    var members: [Member] = []
    var existingTransaction: Transaction?
    var preselectedMember: Member?
    var onSave: (() -> Void)?
    
    private var selectedMember: Member?
    private var selectedImage: UIImage?
    
    private let categories = ["Equipment", "Construction", "Materials", "Sales", "Salary", "Misc"]
    private var selectedCategory: String = "Misc"
    
    // MARK: - UI Elements
    
    private let memberField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Select member"
        tf.borderStyle = .roundedRect
        tf.tintColor = .clear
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
    
    private let categoryButton: UIButton = {
        var config = UIButton.Configuration.gray()
        config.title = "Misc"
        config.image = UIImage(systemName: "chevron.down")
        config.imagePlacement = .trailing
        config.imagePadding = 8
        config.cornerStyle = .medium
        config.baseForegroundColor = .label
        let b = UIButton(configuration: config)
        b.contentHorizontalAlignment = .fill
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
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
    
    private let attachmentContainer: UIStackView = {
        let s = UIStackView()
        s.axis = .vertical
        s.spacing = 8
        s.alignment = .leading
        return s
    }()
    
    private let addImageButton: UIButton = {
        var config = UIButton.Configuration.tinted()
        config.title = "Attach Receipt"
        config.image = UIImage(systemName: "photo.badge.plus")
        config.imagePadding = 8
        config.cornerStyle = .medium
        config.baseForegroundColor = .systemBlue
        config.baseBackgroundColor = .systemBlue
        config.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16)
        let b = UIButton(configuration: config)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()
    
    private let imagePreviewContainer = UIView()
    private let imagePreview = UIImageView()
    private let removeImageButton = UIButton(type: .system)
    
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
        setupCategoryMenu()
        setupDescriptionTextView()
        setupAttachmentUI()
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
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }
    
    private func setupCategoryMenu() {
        let actions = categories.map { cat in
            UIAction(title: cat, state: cat == selectedCategory ? .on : .off) { [weak self] _ in
                self?.selectedCategory = cat
                self?.categoryButton.configuration?.title = cat
                self?.setupCategoryMenu() // refresh checkmarks
            }
        }
        categoryButton.menu = UIMenu(children: actions)
        categoryButton.showsMenuAsPrimaryAction = true
    }
    
    private func setupDescriptionTextView() {
        descTextView.delegate = self
        descTextView.addSubview(descPlaceholderLabel)
        NSLayoutConstraint.activate([
            descPlaceholderLabel.topAnchor.constraint(equalTo: descTextView.topAnchor, constant: 10),
            descPlaceholderLabel.leadingAnchor.constraint(equalTo: descTextView.leadingAnchor, constant: 11),
            descPlaceholderLabel.trailingAnchor.constraint(equalTo: descTextView.trailingAnchor, constant: -11)
        ])
        descTextView.heightAnchor.constraint(greaterThanOrEqualToConstant: 80).isActive = true
    }
    
    private func setupAttachmentUI() {
        imagePreviewContainer.translatesAutoresizingMaskIntoConstraints = false
        imagePreviewContainer.layer.cornerRadius = 10
        imagePreviewContainer.layer.borderWidth = 1
        imagePreviewContainer.layer.borderColor = UIColor.systemGray5.cgColor
        imagePreviewContainer.clipsToBounds = true
        
        imagePreview.contentMode = .scaleAspectFill
        imagePreview.clipsToBounds = true
        imagePreview.translatesAutoresizingMaskIntoConstraints = false
        
        removeImageButton.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
        removeImageButton.tintColor = .white
        removeImageButton.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        removeImageButton.layer.cornerRadius = 14
        removeImageButton.translatesAutoresizingMaskIntoConstraints = false
        removeImageButton.addTarget(self, action: #selector(removeImageTapped), for: .touchUpInside)
        
        imagePreviewContainer.addSubview(imagePreview)
        imagePreviewContainer.addSubview(removeImageButton)
        
        NSLayoutConstraint.activate([
            imagePreviewContainer.widthAnchor.constraint(equalToConstant: 120),
            imagePreviewContainer.heightAnchor.constraint(equalToConstant: 120),
            imagePreview.topAnchor.constraint(equalTo: imagePreviewContainer.topAnchor),
            imagePreview.leadingAnchor.constraint(equalTo: imagePreviewContainer.leadingAnchor),
            imagePreview.trailingAnchor.constraint(equalTo: imagePreviewContainer.trailingAnchor),
            imagePreview.bottomAnchor.constraint(equalTo: imagePreviewContainer.bottomAnchor),
            
            removeImageButton.topAnchor.constraint(equalTo: imagePreviewContainer.topAnchor, constant: 4),
            removeImageButton.trailingAnchor.constraint(equalTo: imagePreviewContainer.trailingAnchor, constant: -4),
            removeImageButton.widthAnchor.constraint(equalToConstant: 28),
            removeImageButton.heightAnchor.constraint(equalToConstant: 28)
        ])
        
        imagePreviewContainer.isHidden = true
        addImageButton.addTarget(self, action: #selector(attachImageTapped), for: .touchUpInside)
        
        attachmentContainer.addArrangedSubview(addImageButton)
        attachmentContainer.addArrangedSubview(imagePreviewContainer)
    }
    
    private func setupLayout() {
        func group(_ label: String, _ field: UIView) -> UIStackView {
            let s = UIStackView(arrangedSubviews: [makeLabel(label), field])
            s.axis = .vertical
            s.spacing = 4
            return s
        }
        
        let attachmentGroup = UIStackView(arrangedSubviews: [makeLabel("Receipt Photo"), attachmentContainer])
        attachmentGroup.axis = .vertical
        attachmentGroup.spacing = 4
        
        let stack = UIStackView(arrangedSubviews: [
            group("Member", memberField),
            group("Type", typeControl),
            group("Amount", amountField),
            group("Category", categoryButton),
            group("Description", descTextView),
            group("Date", datePicker),
            attachmentGroup
        ])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        let scrollView = UIScrollView()
        scrollView.alwaysBounceVertical = true
        scrollView.keyboardDismissMode = .interactive
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        
        let contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(stack)
        contentView.addSubview(deleteButton)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            memberField.heightAnchor.constraint(equalToConstant: 44),
            typeControl.heightAnchor.constraint(equalToConstant: 36),
            amountField.heightAnchor.constraint(equalToConstant: 44),
            categoryButton.heightAnchor.constraint(equalToConstant: 40),
            
            deleteButton.topAnchor.constraint(equalTo: stack.bottomAnchor, constant: 32),
            deleteButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            deleteButton.heightAnchor.constraint(equalToConstant: 44),
            deleteButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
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
            if let date = tx.date { datePicker.date = date }
            if let cat = tx.category, !cat.isEmpty {
                selectedCategory = cat
                categoryButton.configuration?.title = cat
                setupCategoryMenu()
            }
            if let data = tx.imageData, let img = UIImage(data: data) {
                selectedImage = img
                showImagePreview(img)
            }
        } else if let preselected = preselectedMember {
            selectedMember = preselected
            memberField.text = preselected.name
            if let idx = members.firstIndex(of: preselected) {
                memberPicker.selectRow(idx, inComponent: 0, animated: false)
            }
        } else if let first = members.first {
            selectedMember = first
            memberField.text = first.name
        }
    }
    
    private func showImagePreview(_ image: UIImage) {
        imagePreview.image = image
        imagePreviewContainer.isHidden = false
        addImageButton.configuration?.title = "Change Receipt"
    }
    
    // MARK: - Actions
    
    @objc private func dismissKeyboard() { view.endEditing(true) }
    @objc private func cancelTapped() { dismiss(animated: true) }
    
    @objc private func attachImageTapped() {
        let sheet = UIAlertController(title: "Attach Receipt", message: nil, preferredStyle: .actionSheet)
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            sheet.addAction(UIAlertAction(title: "Take Photo", style: .default) { [weak self] _ in
                self?.presentPicker(sourceType: .camera)
            })
        }
        sheet.addAction(UIAlertAction(title: "Choose from Library", style: .default) { [weak self] _ in
            self?.presentPicker(sourceType: .photoLibrary)
        })
        sheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(sheet, animated: true)
    }
    
    private func presentPicker(sourceType: UIImagePickerController.SourceType) {
        guard UIImagePickerController.isSourceTypeAvailable(sourceType) else { return }
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = self
        present(picker, animated: true)
    }
    
    @objc private func removeImageTapped() {
        selectedImage = nil
        imagePreview.image = nil
        imagePreviewContainer.isHidden = true
        addImageButton.configuration?.title = "Attach Receipt"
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
        let imageData = selectedImage?.jpegData(compressionQuality: 0.7)
        
        if let tx = existingTransaction {
            tx.member = member
            tx.type = type
            tx.amount = amount
            tx.itemDescription = description
            tx.date = datePicker.date
            tx.imageData = imageData
            tx.category = selectedCategory
        } else {
            let tx = Transaction(context: context)
            tx.company = company
            tx.member = member
            tx.type = type
            tx.amount = amount
            tx.itemDescription = description
            tx.date = datePicker.date
            tx.imageData = imageData
            tx.category = selectedCategory
        }
        
        CoreDataManager.save()
        onSave?()
        dismiss(animated: true)
    }
    
    @objc private func deleteTapped() {
        guard let tx = existingTransaction else { return }
        let alert = UIAlertController(title: "Delete Transaction?",
                                      message: "This record will be permanently removed.",
                                      preferredStyle: .alert)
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

extension AddTransactionViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        descPlaceholderLabel.isHidden = !textView.text.isEmpty
    }
}

extension AddTransactionViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int { members.count }
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        members[row].name
    }
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        selectedMember = members[row]
        memberField.text = members[row].name
    }
}

extension AddTransactionViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController,
                               didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        if let img = info[.originalImage] as? UIImage {
            selectedImage = img
            showImagePreview(img)
        }
        picker.dismiss(animated: true)
    }
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
}
