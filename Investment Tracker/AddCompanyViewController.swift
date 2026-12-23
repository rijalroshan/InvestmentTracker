

import UIKit
import CoreData

class AddCompanyViewController: UIViewController {
    
    private let context = CoreDataManager.context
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
        
        let b = UIButton(configuration: config)
        b.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()
    
    private var memberNames: [String] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "New Company"
        view.backgroundColor = .systemBackground
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel, target: self, action: #selector(cancel))
        
        view.addSubview(nameField)
        view.addSubview(datePicker)
        view.addSubview(addMemberButton)
        view.addSubview(membersStack)
        view.addSubview(saveButton)
        
        NSLayoutConstraint.activate([
            nameField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            nameField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            nameField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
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
            saveButton.heightAnchor.constraint(equalToConstant: 50)
        ])
        
        addMemberButton.addTarget(self, action: #selector(addMemberTapped), for: .touchUpInside)
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
        nameField.becomeFirstResponder()
    }
    
    @objc private func cancel() {
        dismiss(animated: true)
    }
    
//    @objc private func addMemberTapped() {
//        let alert = UIAlertController(title: "Add Member", message: nil, preferredStyle: .alert)
//        alert.addTextField { $0.placeholder = "Member name" }
//        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
//        alert.addAction(UIAlertAction(title: "Add", style: .default) { [weak self] _ in
//            guard let self = self,
//                  let raw = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespaces),
//                  !raw.isEmpty else { return }
//            self.memberNames.append(raw)
//            self.rebuildMemberRows()
//        })
//        present(alert, animated: true)
//    }
    @objc private func addMemberTapped() {
        let alert = UIAlertController(title: "Add Member", message: nil, preferredStyle: .alert)
        alert.addTextField { tf in
            tf.placeholder = "Member name"
            tf.autocapitalizationType = .words
            tf.autocorrectionType = .no
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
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
