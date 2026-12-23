

//import UIKit
//import CoreData
//
//class AddCompanyViewController: UIViewController {
//    
//    private let context = CoreDataManager.context
//    var onSave: (() -> Void)?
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
//        
//        let b = UIButton(configuration: config)
//        b.titleLabel?.font = .preferredFont(forTextStyle: .headline)
//        b.translatesAutoresizingMaskIntoConstraints = false
//        return b
//    }()
//    
//    private var memberNames: [String] = []
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        title = "New Company"
//        view.backgroundColor = .systemBackground
//        
//        navigationItem.leftBarButtonItem = UIBarButtonItem(
//            barButtonSystemItem: .cancel, target: self, action: #selector(cancel))
//        
//        view.addSubview(nameField)
//        view.addSubview(datePicker)
//        view.addSubview(addMemberButton)
//        view.addSubview(membersStack)
//        view.addSubview(saveButton)
//        
//        NSLayoutConstraint.activate([
//            nameField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
//            nameField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
//            nameField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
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
//            saveButton.heightAnchor.constraint(equalToConstant: 50)
//        ])
//        
//        addMemberButton.addTarget(self, action: #selector(addMemberTapped), for: .touchUpInside)
//        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
//        nameField.becomeFirstResponder()
//    }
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
//        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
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
    
    private let addMemberButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("+ Add Member", for: .normal)
        b.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        b.contentHorizontalAlignment = .leading
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()
    
    private let membersStack: UIStackView = {
        let s = UIStackView()
        s.axis = .vertical
        s.spacing = 8
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()
    
    private let saveButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Save Company"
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
    
    private var memberNames: [String] = []
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "New Company"
        view.backgroundColor = .systemBackground
        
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
        contentView.addSubview(datePicker)
        contentView.addSubview(addMemberButton)
        contentView.addSubview(membersStack)
        contentView.addSubview(saveButton)
        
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
            nameField.heightAnchor.constraint(equalToConstant: 44),
            
            datePicker.topAnchor.constraint(equalTo: nameField.bottomAnchor, constant: 16),
            datePicker.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),
            
            addMemberButton.topAnchor.constraint(equalTo: datePicker.bottomAnchor, constant: 24),
            addMemberButton.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),
            
            membersStack.topAnchor.constraint(equalTo: addMemberButton.bottomAnchor, constant: 8),
            membersStack.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),
            membersStack.trailingAnchor.constraint(equalTo: nameField.trailingAnchor),
            
            saveButton.topAnchor.constraint(equalTo: membersStack.bottomAnchor, constant: 32),
            saveButton.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),
            saveButton.trailingAnchor.constraint(equalTo: nameField.trailingAnchor),
            saveButton.heightAnchor.constraint(equalToConstant: 50),
            saveButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])
        
        addMemberButton.addTarget(self, action: #selector(addMemberTapped), for: .touchUpInside)
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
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
            row.spacing = 8
            
            let label = UILabel()
            label.text = name
            label.font = .preferredFont(forTextStyle: .body)
            
            let deleteButton = UIButton(type: .system)
            deleteButton.setTitle("Remove", for: .normal)
            deleteButton.setTitleColor(.systemRed, for: .normal)
            deleteButton.tag = index
            deleteButton.addTarget(self, action: #selector(removeMember(_:)), for: .touchUpInside)
            
            row.addArrangedSubview(label)
            row.addArrangedSubview(deleteButton)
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
