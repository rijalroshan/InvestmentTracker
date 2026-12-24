//
//  AddTransactionViewController.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 23/12/2026.
//

//import UIKit
//import CoreData
//
//class AddCompanyViewController: UIViewController {
//    
//    private let context = CoreDataManager.context
//    var onSave: (() -> Void)?
//    
//    private let scrollView: UIScrollView = {
//        let sv = UIScrollView()
//        sv.alwaysBounceVertical = true
//        sv.keyboardDismissMode = .interactive
//        sv.translatesAutoresizingMaskIntoConstraints = false
//        return sv
//    }()
//    
//    private let contentView: UIView = {
//        let v = UIView()
//        v.translatesAutoresizingMaskIntoConstraints = false
//        return v
//    }()
//    
//    private let nameField: UITextField = {
//        let tf = UITextField()
//        tf.placeholder = "Company name"
//        tf.borderStyle = .roundedRect
//        tf.autocapitalizationType = .words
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
//    private let addMemberButton: UIButton = {
//        let b = UIButton(type: .system)
//        b.setTitle("+ Add Member", for: .normal)
//        b.titleLabel?.font = .preferredFont(forTextStyle: .headline)
//        b.contentHorizontalAlignment = .leading
//        b.translatesAutoresizingMaskIntoConstraints = false
//        return b
//    }()
//    
//    private let membersStack: UIStackView = {
//        let s = UIStackView()
//        s.axis = .vertical
//        s.spacing = 8
//        s.translatesAutoresizingMaskIntoConstraints = false
//        return s
//    }()
//    
//    private let saveButton: UIButton = {
//        var config = UIButton.Configuration.filled()
//        config.title = "Save Company"
//        config.image = UIImage(systemName: "checkmark.circle.fill")
//        config.imagePadding = 8
//        config.cornerStyle = .large
//        config.baseBackgroundColor = .systemBlue
//        config.baseForegroundColor = .white
//        config.contentInsets = NSDirectionalEdgeInsets(top: 14, leading: 24, bottom: 14, trailing: 24)
//        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
//            var out = incoming
//            out.font = .preferredFont(forTextStyle: .headline)
//            return out
//        }
//        
//        let b = UIButton(configuration: config)
//        b.translatesAutoresizingMaskIntoConstraints = false
//        return b
//    }()
//    
//    private var memberNames: [String] = []
//    
//    // MARK: - Lifecycle
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        title = "New Company"
//        view.backgroundColor = .systemBackground
//        
//        navigationItem.leftBarButtonItem = UIBarButtonItem(
//            barButtonSystemItem: .cancel, target: self, action: #selector(cancel))
//        
//        setupLayout()
//        setupKeyboardObservers()
//        setupTapToDismiss()
//        nameField.becomeFirstResponder()
//    }
//    
//    deinit {
//        NotificationCenter.default.removeObserver(self)
//    }
//    
//    // MARK: - Layout
//    
//    private func setupLayout() {
//        view.addSubview(scrollView)
//        scrollView.addSubview(contentView)
//        
//        contentView.addSubview(nameField)
//        contentView.addSubview(datePicker)
//        contentView.addSubview(addMemberButton)
//        contentView.addSubview(membersStack)
//        contentView.addSubview(saveButton)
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
//            nameField.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 24),
//            nameField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
//            nameField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
//            nameField.heightAnchor.constraint(equalToConstant: 44),
//            
//            datePicker.topAnchor.constraint(equalTo: nameField.bottomAnchor, constant: 16),
//            datePicker.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),
//            
//            addMemberButton.topAnchor.constraint(equalTo: datePicker.bottomAnchor, constant: 24),
//            addMemberButton.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),
//            
//            membersStack.topAnchor.constraint(equalTo: addMemberButton.bottomAnchor, constant: 8),
//            membersStack.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),
//            membersStack.trailingAnchor.constraint(equalTo: nameField.trailingAnchor),
//            
//            saveButton.topAnchor.constraint(equalTo: membersStack.bottomAnchor, constant: 32),
//            saveButton.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),
//            saveButton.trailingAnchor.constraint(equalTo: nameField.trailingAnchor),
//            saveButton.heightAnchor.constraint(equalToConstant: 50),
//            saveButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
//        ])
//        
//        addMemberButton.addTarget(self, action: #selector(addMemberTapped), for: .touchUpInside)
//        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
//    }
//    
//    // MARK: - Keyboard & Tap
//    
//    private func setupTapToDismiss() {
//        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
//        tap.cancelsTouchesInView = false
//        scrollView.addGestureRecognizer(tap)
//    }
//    
//    private func setupKeyboardObservers() {
//        NotificationCenter.default.addObserver(
//            self, selector: #selector(keyboardWillShow(_:)),
//            name: UIResponder.keyboardWillShowNotification, object: nil)
//        NotificationCenter.default.addObserver(
//            self, selector: #selector(keyboardWillHide(_:)),
//            name: UIResponder.keyboardWillHideNotification, object: nil)
//    }
//    
//    @objc private func dismissKeyboard() {
//        view.endEditing(true)
//    }
//    
//    @objc private func keyboardWillShow(_ notification: Notification) {
//        guard let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
//        let inset = frame.height - view.safeAreaInsets.bottom
//        scrollView.contentInset.bottom = inset
//        scrollView.verticalScrollIndicatorInsets.bottom = inset
//    }
//    
//    @objc private func keyboardWillHide(_ notification: Notification) {
//        scrollView.contentInset.bottom = 0
//        scrollView.verticalScrollIndicatorInsets.bottom = 0
//    }
//    
//    // MARK: - Actions
//    
//    @objc private func cancel() {
//        dismiss(animated: true)
//    }
//    
//    @objc private func addMemberTapped() {
//        let alert = UIAlertController(title: "Add Member", message: nil, preferredStyle: .alert)
//        alert.addTextField { tf in
//            tf.placeholder = "Member name"
//            tf.autocapitalizationType = .words
//            tf.autocorrectionType = .no
//        }
//        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)
//        cancelAction.setValue(UIColor.systemRed, forKey: "titleTextColor")
//        alert.addAction(cancelAction)
//        alert.addAction(UIAlertAction(title: "Add", style: .default) { [weak self] _ in
//            guard let self = self,
//                  let raw = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespaces),
//                  !raw.isEmpty else { return }
//            let formatted = raw
//                .split(separator: " ")
//                .map { $0.prefix(1).uppercased() + $0.dropFirst() }
//                .joined(separator: " ")
//            self.memberNames.append(formatted)
//            self.rebuildMemberRows()
//        })
//        present(alert, animated: true)
//    }
//    
//    private func rebuildMemberRows() {
//        membersStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
//        
//        for (index, name) in memberNames.enumerated() {
//            let row = UIStackView()
//            row.axis = .horizontal
//            row.alignment = .center
//            row.spacing = 8
//            
//            let label = UILabel()
//            label.text = name
//            label.font = .preferredFont(forTextStyle: .body)
//            
//            let deleteButton = UIButton(type: .system)
//            deleteButton.setTitle("Remove", for: .normal)
//            deleteButton.setTitleColor(.systemRed, for: .normal)
//            deleteButton.tag = index
//            deleteButton.addTarget(self, action: #selector(removeMember(_:)), for: .touchUpInside)
//            
//            row.addArrangedSubview(label)
//            row.addArrangedSubview(deleteButton)
//            membersStack.addArrangedSubview(row)
//        }
//        
//        view.layoutIfNeeded()
//        scrollView.scrollRectToVisible(saveButton.frame, animated: true)
//    }
//    
//    @objc private func removeMember(_ sender: UIButton) {
//        guard sender.tag < memberNames.count else { return }
//        memberNames.remove(at: sender.tag)
//        rebuildMemberRows()
//    }
//    
//    @objc private func saveTapped() {
//        guard let name = nameField.text?.trimmingCharacters(in: .whitespaces), !name.isEmpty else {
//            nameField.layer.borderColor = UIColor.systemRed.cgColor
//            nameField.layer.borderWidth = 1
//            return
//        }
//        nameField.layer.borderWidth = 0
//        
//        let company = Company(context: context)
//        company.name = name
//        company.createdAt = datePicker.date
//        
//        for memberName in memberNames {
//            let member = Member(context: context)
//            member.name = memberName
//            member.company = company
//        }
//        
//        CoreDataManager.save()
//        onSave?()
//        dismiss(animated: true)
//    }
//}

import UIKit
import CoreData

class AddCompanyViewController: UIViewController {
    
    private let context = CoreDataManager.context
    var onSave: (() -> Void)?
    
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.alwaysBounceVertical = true
        sv.keyboardDismissMode = .interactive
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    private let contentView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    
    private let nameField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Company name"
        tf.borderStyle = .none
        tf.font = .rounded(size: 18, weight: .semibold, style: .headline)
        tf.backgroundColor = .secondarySystemGroupedBackground
        tf.layer.cornerRadius = 16
        tf.layer.cornerCurve = .continuous
        tf.autocapitalizationType = .words
        tf.autocorrectionType = .no
        tf.clearButtonMode = .whileEditing
        
        let iconContainer = UIView(frame: CGRect(x: 0, y: 0, width: 56, height: 56))
        let icon = UIImageView(image: UIImage(systemName: "building.2.fill"))
        icon.tintColor = .systemBlue
        icon.contentMode = .scaleAspectFit
        icon.frame = CGRect(x: 16, y: 17, width: 22, height: 22)
        iconContainer.addSubview(icon)
        tf.leftView = iconContainer
        tf.leftViewMode = .always
        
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
    
    private let dateCard = AddCompanyViewController.makeCard()
    private let membersCard = AddCompanyViewController.makeCard()
    
    private let membersTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Members"
        l.font = .rounded(size: 18, weight: .bold, style: .headline)
        l.textColor = .label
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    private let addMemberButton: UIButton = {
        var config = UIButton.Configuration.plain()
        config.title = "Add Member"
        config.image = UIImage(systemName: "plus.circle.fill")
        config.imagePadding = 12
        config.contentInsets = NSDirectionalEdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var out = incoming
            out.font = .preferredFont(forTextStyle: .headline)
            return out
        }
        
        let b = UIButton(configuration: config)
        b.contentHorizontalAlignment = .leading
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()
    
    private let membersStack: UIStackView = {
        let s = UIStackView()
        s.axis = .vertical
        s.spacing = 0
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()
    
    private let saveButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Save Company"
        config.image = UIImage(systemName: "checkmark.circle.fill")
        config.imagePadding = 8
        config.cornerStyle = .capsule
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
    
    private var memberNames: [String] = []
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "New Company"
        view.backgroundColor = .systemGroupedBackground
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel, target: self, action: #selector(cancel))
        
        setupLayout()
        setupKeyboardObservers()
        setupTapToDismiss()
        nameField.becomeFirstResponder()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Layout
    
    private func setupLayout() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(nameField)
        contentView.addSubview(dateCard)
        contentView.addSubview(membersTitleLabel)
        contentView.addSubview(membersCard)
        contentView.addSubview(saveButton)
        
        let calendarIcon = UIImageView(image: UIImage(systemName: "calendar"))
        calendarIcon.tintColor = .systemBlue
        calendarIcon.contentMode = .center
        calendarIcon.translatesAutoresizingMaskIntoConstraints = false
        
        let dateLabel = UILabel()
        dateLabel.text = "Date"
        dateLabel.font = .preferredFont(forTextStyle: .body)
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        
        dateCard.addSubview(calendarIcon)
        dateCard.addSubview(dateLabel)
        dateCard.addSubview(datePicker)
        membersCard.addSubview(addMemberButton)
        membersCard.addSubview(membersStack)
        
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
            
            nameField.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 24),
            nameField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            nameField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            nameField.heightAnchor.constraint(equalToConstant: 56),
            
            dateCard.topAnchor.constraint(equalTo: nameField.bottomAnchor, constant: 12),
            dateCard.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),
            dateCard.trailingAnchor.constraint(equalTo: nameField.trailingAnchor),
            dateCard.heightAnchor.constraint(equalToConstant: 56),
            
            calendarIcon.leadingAnchor.constraint(equalTo: dateCard.leadingAnchor),
            calendarIcon.widthAnchor.constraint(equalToConstant: 52),
            calendarIcon.centerYAnchor.constraint(equalTo: dateCard.centerYAnchor),
            dateLabel.leadingAnchor.constraint(equalTo: calendarIcon.trailingAnchor),
            dateLabel.centerYAnchor.constraint(equalTo: dateCard.centerYAnchor),
            datePicker.trailingAnchor.constraint(equalTo: dateCard.trailingAnchor, constant: -12),
            datePicker.centerYAnchor.constraint(equalTo: dateCard.centerYAnchor),
            
            membersTitleLabel.topAnchor.constraint(equalTo: dateCard.bottomAnchor, constant: 28),
            membersTitleLabel.leadingAnchor.constraint(equalTo: nameField.leadingAnchor, constant: 4),
            
            membersCard.topAnchor.constraint(equalTo: membersTitleLabel.bottomAnchor, constant: 10),
            membersCard.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),
            membersCard.trailingAnchor.constraint(equalTo: nameField.trailingAnchor),
            
            addMemberButton.topAnchor.constraint(equalTo: membersCard.topAnchor),
            addMemberButton.leadingAnchor.constraint(equalTo: membersCard.leadingAnchor),
            addMemberButton.trailingAnchor.constraint(equalTo: membersCard.trailingAnchor),
            
            membersStack.topAnchor.constraint(equalTo: addMemberButton.bottomAnchor),
            membersStack.leadingAnchor.constraint(equalTo: membersCard.leadingAnchor),
            membersStack.trailingAnchor.constraint(equalTo: membersCard.trailingAnchor),
            membersStack.bottomAnchor.constraint(equalTo: membersCard.bottomAnchor),
            
            saveButton.topAnchor.constraint(equalTo: membersCard.bottomAnchor, constant: 32),
            saveButton.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),
            saveButton.trailingAnchor.constraint(equalTo: nameField.trailingAnchor),
            saveButton.heightAnchor.constraint(equalToConstant: 52),
            saveButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])
        
        addMemberButton.addTarget(self, action: #selector(addMemberTapped), for: .touchUpInside)
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
    }
    
    private static func makeCard() -> UIView {
        let v = UIView()
        v.backgroundColor = .secondarySystemGroupedBackground
        v.layer.cornerRadius = 16
        v.layer.cornerCurve = .continuous
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }
    
    private func makeAvatar(name: String) -> UILabel {
        let initials = name
            .split(separator: " ")
            .prefix(2)
            .compactMap { $0.first }
            .map { String($0) }
            .joined()
            .uppercased()
        let palette: [UIColor] = [.systemBlue, .systemIndigo, .systemPurple, .systemTeal, .systemPink, .systemOrange]
        let seed = name.unicodeScalars.reduce(0) { $0 + Int($1.value) }
        let color = palette[seed % palette.count]
        
        let l = UILabel()
        l.text = initials
        l.textColor = color
        l.backgroundColor = color.withAlphaComponent(0.14)
        l.font = .rounded(size: 14, weight: .bold, style: .subheadline)
        l.textAlignment = .center
        l.adjustsFontSizeToFitWidth = true
        l.layer.cornerRadius = 12
        l.layer.cornerCurve = .continuous
        l.clipsToBounds = true
        l.widthAnchor.constraint(equalToConstant: 38).isActive = true
        l.heightAnchor.constraint(equalToConstant: 38).isActive = true
        return l
    }
    
    // MARK: - Keyboard & Tap
    
    private func setupTapToDismiss() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        scrollView.addGestureRecognizer(tap)
    }
    
    private func setupKeyboardObservers() {
        NotificationCenter.default.addObserver(
            self, selector: #selector(keyboardWillShow(_:)),
            name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(
            self, selector: #selector(keyboardWillHide(_:)),
            name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @objc private func keyboardWillShow(_ notification: Notification) {
        guard let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        let inset = frame.height - view.safeAreaInsets.bottom
        scrollView.contentInset.bottom = inset
        scrollView.verticalScrollIndicatorInsets.bottom = inset
    }
    
    @objc private func keyboardWillHide(_ notification: Notification) {
        scrollView.contentInset.bottom = 0
        scrollView.verticalScrollIndicatorInsets.bottom = 0
    }
    
    // MARK: - Actions
    
    @objc private func cancel() {
        dismiss(animated: true)
    }
    
    @objc private func addMemberTapped() {
        let alert = UIAlertController(title: "Add Member", message: nil, preferredStyle: .alert)
        alert.addTextField { tf in
            tf.placeholder = "Member name"
            tf.autocapitalizationType = .words
            tf.autocorrectionType = .no
        }
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)
        cancelAction.setValue(UIColor.systemRed, forKey: "titleTextColor")
        alert.addAction(cancelAction)
        alert.addAction(UIAlertAction(title: "Add", style: .default) { [weak self] _ in
            guard let self = self,
                  let raw = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespaces),
                  !raw.isEmpty else { return }
            let formatted = raw
                .split(separator: " ")
                .map { $0.prefix(1).uppercased() + $0.dropFirst() }
                .joined(separator: " ")
            self.memberNames.append(formatted)
            self.rebuildMemberRows()
        })
        present(alert, animated: true)
    }
    
    private func rebuildMemberRows() {
        membersStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        for (index, name) in memberNames.enumerated() {
            let row = UIStackView()
            row.axis = .horizontal
            row.alignment = .center
            row.spacing = 12
            row.isLayoutMarginsRelativeArrangement = true
            row.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 8)
            
            let avatar = makeAvatar(name: name)
            
            let label = UILabel()
            label.text = name
            label.font = .preferredFont(forTextStyle: .body)
            label.numberOfLines = 0
            
            let deleteButton = UIButton(type: .system)
            deleteButton.setImage(UIImage(systemName: "minus.circle.fill"), for: .normal)
            deleteButton.tintColor = .systemRed
            deleteButton.accessibilityLabel = "Remove \(name)"
            deleteButton.tag = index
            deleteButton.addTarget(self, action: #selector(removeMember(_:)), for: .touchUpInside)
            deleteButton.widthAnchor.constraint(equalToConstant: 44).isActive = true
            deleteButton.heightAnchor.constraint(equalToConstant: 44).isActive = true
            
            row.addArrangedSubview(avatar)
            row.addArrangedSubview(label)
            row.addArrangedSubview(deleteButton)
            
            let separator = UIView()
            separator.backgroundColor = .separator
            separator.translatesAutoresizingMaskIntoConstraints = false
            row.addSubview(separator)
            NSLayoutConstraint.activate([
                separator.topAnchor.constraint(equalTo: row.topAnchor),
                separator.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 16),
                separator.trailingAnchor.constraint(equalTo: row.trailingAnchor),
                separator.heightAnchor.constraint(equalToConstant: 0.5)
            ])
            
            membersStack.addArrangedSubview(row)
        }
        
        view.layoutIfNeeded()
        scrollView.scrollRectToVisible(saveButton.frame, animated: true)
    }
    
    @objc private func removeMember(_ sender: UIButton) {
        guard sender.tag < memberNames.count else { return }
        memberNames.remove(at: sender.tag)
        rebuildMemberRows()
    }
    
    @objc private func saveTapped() {
        guard let name = nameField.text?.trimmingCharacters(in: .whitespaces), !name.isEmpty else {
            nameField.layer.borderColor = UIColor.systemRed.cgColor
            nameField.layer.borderWidth = 1
            return
        }
        nameField.layer.borderWidth = 0
        
        let company = Company(context: context)
        company.name = name
        company.createdAt = datePicker.date
        
        for memberName in memberNames {
            let member = Member(context: context)
            member.name = memberName
            member.company = company
        }
        
        CoreDataManager.save()
        onSave?()
        dismiss(animated: true)
    }
}

// MARK: - Font Helper

private extension UIFont {
    static func rounded(size: CGFloat, weight: UIFont.Weight, style: UIFont.TextStyle) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: weight)
        let font = base.fontDescriptor.withDesign(.rounded)
            .map { UIFont(descriptor: $0, size: size) } ?? base
        return UIFontMetrics(forTextStyle: style).scaledFont(for: font)
    }
}
