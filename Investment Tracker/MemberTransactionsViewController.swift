//
//  MemberTransactionsViewController.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 23/12/2026.
//

//import Foundation
//import UIKit
//import CoreData
//
//class MemberTransactionsViewController: UIViewController {
//    
//    private let context = CoreDataManager.context
//    var member: Member!
//    var company: Company!
//    var members: [Member] = []
//    var onChange: (() -> Void)?
//    
//    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
//    private var transactions: [Transaction] = []
//    private var totalInvested: Double = 0
//    private var totalReturned: Double = 0
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        title = member.name ?? "Member"
//        view.backgroundColor = .systemGroupedBackground
//        navigationItem.largeTitleDisplayMode = .never
//        
//        navigationItem.rightBarButtonItem = UIBarButtonItem(
//            barButtonSystemItem: .add,
//            target: self,
//            action: #selector(addTransactionTapped)
//        )
//        
//        tableView.dataSource = self
//        tableView.delegate = self
//        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
//        tableView.register(MemberSummaryCardCell.self, forCellReuseIdentifier: MemberSummaryCardCell.reuseID)
//        tableView.register(TransactionCell.self, forCellReuseIdentifier: TransactionCell.reuseID)
//        tableView.translatesAutoresizingMaskIntoConstraints = false
//        tableView.sectionHeaderTopPadding = 0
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
//    override func viewWillAppear(_ animated: Bool) {
//        super.viewWillAppear(animated)
//        reloadData()
//    }
//    
//    // MARK: - Data
//    private func reloadData() {
//        // Refetch the member from Core Data so relationship changes are picked up
//        guard let freshMember = try? context.existingObject(with: member.objectID) as? Member else {
//            return
//        }
//        member = freshMember
//        
//        let request: NSFetchRequest<Transaction> = Transaction.fetchRequest()
//        request.predicate = NSPredicate(format: "member == %@", freshMember)
//        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
//        
//        transactions = (try? context.fetch(request)) ?? []
//        
//        totalInvested = transactions
//            .filter { $0.type == "invest" }
//            .reduce(0) { $0 + $1.amount }
//        
//        totalReturned = transactions
//            .filter { $0.type == "return" }
//            .reduce(0) { $0 + $1.amount }
//        
//        tableView.reloadData()
//    }
//    
//    // MARK: - Actions
//    
//    @objc private func addTransactionTapped() {
//        let addVC = AddTransactionViewController()
//        addVC.company = company
//        addVC.members = members
//        addVC.preselectedMember = member          // <-- pre-select this member
//        addVC.onSave = { [weak self] in
//            self?.reloadData()
//            self?.onChange?()
//        }
//        present(UINavigationController(rootViewController: addVC), animated: true)
//    }
//    
//    private func openTransactionDetail(_ tx: Transaction) {
//        let vc = TransactionDetailViewController()
//        vc.transaction = tx
//        vc.company = company
//        vc.members = members
//        vc.onChange = { [weak self] in
//            self?.reloadData()
//            self?.onChange?()
//        }
//        navigationController?.pushViewController(vc, animated: true)
//    }
//    
//    private func deleteTransaction(_ tx: Transaction) {
//        let alert = UIAlertController(title: "Delete Transaction?",
//                                      message: "This record will be permanently removed.",
//                                      preferredStyle: .alert)
//        let cancel = UIAlertAction(title: "Cancel", style: .cancel)
//        cancel.setValue(UIColor.systemRed, forKey: "titleTextColor")
//        alert.addAction(cancel)
//        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
//            guard let self = self else { return }
//            self.context.delete(tx)
//            CoreDataManager.save()
//            self.reloadData()
//            self.onChange?()
//        })
//        present(alert, animated: true)
//    }
//}
//
//// MARK: - Table Data Source & Delegate
//
//extension MemberTransactionsViewController: UITableViewDataSource, UITableViewDelegate {
//    
//    // Sections: 0 = Summary card, 1 = Transactions
//    func numberOfSections(in tableView: UITableView) -> Int { 2 }
//    
//    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        if section == 0 { return 1 }
//        return transactions.isEmpty ? 1 : transactions.count
//    }
//    
//    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
//        return section == 1 ? "Transactions (\(transactions.count))" : nil
//    }
//    
//    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        if indexPath.section == 0 {
//            let cell = tableView.dequeueReusableCell(
//                withIdentifier: MemberSummaryCardCell.reuseID, for: indexPath) as! MemberSummaryCardCell
//            cell.configure(name: member.name ?? "-",
//                           invested: totalInvested,
//                           returned: totalReturned)
//            return cell
//        }
//        
//        if transactions.isEmpty {
//            let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
//            cell.textLabel?.text = "No transactions for \(member.name ?? "this member") yet."
//            cell.textLabel?.textColor = .secondaryLabel
//            cell.textLabel?.numberOfLines = 0
//            cell.selectionStyle = .none
//            return cell
//        }
//        
//        let cell = tableView.dequeueReusableCell(
//            withIdentifier: TransactionCell.reuseID, for: indexPath) as! TransactionCell
//        cell.configure(with: transactions[indexPath.row])
//        cell.accessoryType = .disclosureIndicator
//        return cell
//    }
//    
//    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        tableView.deselectRow(at: indexPath, animated: true)
//        if indexPath.section == 1, !transactions.isEmpty {
//            openTransactionDetail(transactions[indexPath.row])
//        }
//    }
//    
//    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
//        return indexPath.section == 1 && !transactions.isEmpty
//    }
//    
//    func tableView(_ tableView: UITableView,
//                   commit editingStyle: UITableViewCell.EditingStyle,
//                   forRowAt indexPath: IndexPath) {
//        guard editingStyle == .delete, indexPath.section == 1, !transactions.isEmpty else { return }
//        deleteTransaction(transactions[indexPath.row])
//    }
//}
//
//// MARK: - Member Summary Card Cell
//
//class MemberSummaryCardCell: UITableViewCell {
//    
//    static let reuseID = "MemberSummaryCardCell"
//    
//    private let nameLabel = UILabel()
//    private let detailLabel = UILabel()
//    
//    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
//        super.init(style: style, reuseIdentifier: reuseIdentifier)
//        selectionStyle = .none
//        
//        nameLabel.font = .systemFont(ofSize: 22, weight: .bold)
//        nameLabel.textColor = .label
//        
//        detailLabel.font = .preferredFont(forTextStyle: .subheadline)
//        detailLabel.textColor = .secondaryLabel
//        detailLabel.numberOfLines = 0
//        
//        let stack = UIStackView(arrangedSubviews: [nameLabel, detailLabel])
//        stack.axis = .vertical
//        stack.spacing = 8
//        stack.translatesAutoresizingMaskIntoConstraints = false
//        
//        contentView.addSubview(stack)
//        NSLayoutConstraint.activate([
//            stack.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
//            stack.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
//            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 14),
//            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -14)
//        ])
//    }
//    
//    required init?(coder: NSCoder) { fatalError() }
//    
//    func configure(name: String, invested: Double, returned: Double) {
//        nameLabel.text = name
//        
//        let f = NumberFormatter()
//        f.numberStyle = .decimal
//        f.maximumFractionDigits = 2
////        let inv = f.string(from: NSNumber(value: invested)) ?? "0"
////        let ret = f.string(from: NSNumber(value: returned)) ?? "0"
////        let net = invested - returned
////        let netStr = f.string(from: NSNumber(value: net)) ?? "0"
//        let inv = CurrencyFormatter.format(invested, showDecimals: true)
//        let ret = CurrencyFormatter.format(returned, showDecimals: true)
//        let net = invested - returned
//        let netStr = CurrencyFormatter.formatSigned(net, showDecimals: true)
//        let sign = net >= 0 ? "+" : ""
//        
//        let attr = NSMutableAttributedString()
//        attr.append(NSAttributedString(string: "Invested: \(inv)", attributes: [
//            .foregroundColor: UIColor.systemBlue,
//            .font: UIFont.preferredFont(forTextStyle: .subheadline)
//        ]))
//        attr.append(NSAttributedString(string: "   ·   ", attributes: [
//            .foregroundColor: UIColor.tertiaryLabel
//        ]))
//        attr.append(NSAttributedString(string: "Returned: \(ret)", attributes: [
//            .foregroundColor: UIColor.systemGreen,
//            .font: UIFont.preferredFont(forTextStyle: .subheadline)
//        ]))
//        attr.append(NSAttributedString(string: "\nNet: \(sign)\(netStr)", attributes: [
//            .foregroundColor: net >= 0 ? UIColor.systemBlue : UIColor.systemRed,
//            .font: UIFont.preferredFont(forTextStyle: .headline)
//        ]))
//        
//        detailLabel.attributedText = attr
//    }
//}

import UIKit
import CoreData

class MemberTransactionsViewController: UIViewController {
    
    private let context = CoreDataManager.context
    var member: Member!
    var company: Company!
    var members: [Member] = []
    var onChange: (() -> Void)?
    
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private var transactions: [Transaction] = []
    private var totalInvested: Double = 0
    private var totalReturned: Double = 0
    
    // MARK: - Empty State Views
    
    private let emptyStateView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.isHidden = true
        return v
    }()
    
    private let emptyIconView: UIImageView = {
        let iv = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 56, weight: .regular)
        iv.image = UIImage(systemName: "doc.text.magnifyingglass", withConfiguration: config)
        iv.tintColor = .tertiaryLabel
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let emptyTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "No Transactions Yet"
        l.font = .preferredFont(forTextStyle: .title3)
        l.textColor = .label
        l.textAlignment = .center
        return l
    }()
    
    private let emptySubtitleLabel: UILabel = {
        let l = UILabel()
        l.font = .preferredFont(forTextStyle: .subheadline)
        l.textColor = .secondaryLabel
        l.textAlignment = .center
        l.numberOfLines = 0
        return l
    }()
    
    private let emptyAddButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Add First Transaction"
        config.image = UIImage(systemName: "plus")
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
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = member.name ?? "Member"
        view.backgroundColor = .systemGroupedBackground
        navigationItem.largeTitleDisplayMode = .never
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addTransactionTapped)
        )
        
        setupTableView()
        setupEmptyState()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadData()
    }
    
    // MARK: - Setup
    
    private func setupTableView() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.register(MemberSummaryCardCell.self, forCellReuseIdentifier: MemberSummaryCardCell.reuseID)
        tableView.register(TransactionCell.self, forCellReuseIdentifier: TransactionCell.reuseID)
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 70
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.sectionHeaderTopPadding = 0
        
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func setupEmptyState() {
        let stack = UIStackView(arrangedSubviews: [
            emptyIconView,
            emptyTitleLabel,
            emptySubtitleLabel,
            emptyAddButton
        ])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 12
        stack.setCustomSpacing(24, after: emptySubtitleLabel)
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        emptyStateView.addSubview(stack)
        view.addSubview(emptyStateView)
        
        NSLayoutConstraint.activate([
            emptyStateView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -40),
            emptyStateView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            emptyStateView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
            
            stack.topAnchor.constraint(equalTo: emptyStateView.topAnchor),
            stack.bottomAnchor.constraint(equalTo: emptyStateView.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),
            
            emptyIconView.widthAnchor.constraint(equalToConstant: 72),
            emptyIconView.heightAnchor.constraint(equalToConstant: 72),
            
            emptyAddButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 220)
        ])
        
        emptyAddButton.addTarget(self, action: #selector(addTransactionTapped), for: .touchUpInside)
    }
    
    // MARK: - Data
    
    private func reloadData() {
        guard let freshMember = try? context.existingObject(with: member.objectID) as? Member else {
            return
        }
        member = freshMember
        
        let request: NSFetchRequest<Transaction> = Transaction.fetchRequest()
        request.predicate = NSPredicate(format: "member == %@", freshMember)
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
        
        transactions = (try? context.fetch(request)) ?? []
        
        totalInvested = transactions
            .filter { $0.type == "invest" }
            .reduce(0) { $0 + $1.amount }
        
        totalReturned = transactions
            .filter { $0.type == "return" }
            .reduce(0) { $0 + $1.amount }
        
        updateEmptyState()
        tableView.reloadData()
    }
    
    private func updateEmptyState() {
        let isEmpty = transactions.isEmpty
        emptySubtitleLabel.text = "\(member.name ?? "This member") hasn't recorded\nany investments or returns yet."
        emptyStateView.isHidden = !isEmpty
        tableView.isHidden = isEmpty
    }
    
    // MARK: - Actions
    
    @objc private func addTransactionTapped() {
        let addVC = AddTransactionViewController()
        addVC.company = company
        addVC.members = members
        addVC.preselectedMember = member
        addVC.onSave = { [weak self] in
            self?.reloadData()
            self?.onChange?()
        }
        present(UINavigationController(rootViewController: addVC), animated: true)
    }
    
    private func openTransactionDetail(_ tx: Transaction) {
        let vc = TransactionDetailViewController()
        vc.transaction = tx
        vc.company = company
        vc.members = members
        vc.onChange = { [weak self] in
            self?.reloadData()
            self?.onChange?()
        }
        navigationController?.pushViewController(vc, animated: true)
    }
    
    private func deleteTransaction(_ tx: Transaction) {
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
            self.reloadData()
            self.onChange?()
        })
        present(alert, animated: true)
    }
}

// MARK: - Table Data Source & Delegate

extension MemberTransactionsViewController: UITableViewDataSource, UITableViewDelegate {
    
    // Sections: 0 = Summary card, 1 = Transactions
    func numberOfSections(in tableView: UITableView) -> Int { 2 }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 { return 1 }
        return transactions.count
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return section == 1 ? "Transactions (\(transactions.count))" : nil
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = tableView.dequeueReusableCell(
                withIdentifier: MemberSummaryCardCell.reuseID, for: indexPath) as! MemberSummaryCardCell
            cell.configure(name: member.name ?? "-",
                           invested: totalInvested,
                           returned: totalReturned)
            return cell
        }
        
        let cell = tableView.dequeueReusableCell(
            withIdentifier: TransactionCell.reuseID, for: indexPath) as! TransactionCell
        cell.configure(with: transactions[indexPath.row])
        cell.accessoryType = .disclosureIndicator
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if indexPath.section == 1 {
            openTransactionDetail(transactions[indexPath.row])
        }
    }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return indexPath.section == 1
    }
    
    func tableView(_ tableView: UITableView,
                   commit editingStyle: UITableViewCell.EditingStyle,
                   forRowAt indexPath: IndexPath) {
        guard editingStyle == .delete, indexPath.section == 1 else { return }
        deleteTransaction(transactions[indexPath.row])
    }
}

// MARK: - Member Summary Card Cell

class MemberSummaryCardCell: UITableViewCell {
    
    static let reuseID = "MemberSummaryCardCell"
    
    private let nameLabel = UILabel()
    private let detailLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        
        nameLabel.font = .systemFont(ofSize: 22, weight: .bold)
        nameLabel.textColor = .label
        
        detailLabel.font = .preferredFont(forTextStyle: .subheadline)
        detailLabel.textColor = .secondaryLabel
        detailLabel.numberOfLines = 0
        
        let stack = UIStackView(arrangedSubviews: [nameLabel, detailLabel])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 14),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -14)
        ])
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    func configure(name: String, invested: Double, returned: Double) {
        nameLabel.text = name
        
        let inv = CurrencyFormatter.format(invested, showDecimals: true)
        let ret = CurrencyFormatter.format(returned, showDecimals: true)
        let net = invested - returned
        let netStr = CurrencyFormatter.formatSigned(net, showDecimals: true)
        
        let attr = NSMutableAttributedString()
        attr.append(NSAttributedString(string: "Invested: \(inv)", attributes: [
            .foregroundColor: UIColor.systemBlue,
            .font: UIFont.preferredFont(forTextStyle: .subheadline)
        ]))
        attr.append(NSAttributedString(string: "   ·   ", attributes: [
            .foregroundColor: UIColor.tertiaryLabel
        ]))
        attr.append(NSAttributedString(string: "Returned: \(ret)", attributes: [
            .foregroundColor: UIColor.systemGreen,
            .font: UIFont.preferredFont(forTextStyle: .subheadline)
        ]))
        attr.append(NSAttributedString(string: "\nNet: \(netStr)", attributes: [
            .foregroundColor: net >= 0 ? UIColor.systemBlue : UIColor.systemRed,
            .font: UIFont.preferredFont(forTextStyle: .headline)
        ]))
        
        detailLabel.attributedText = attr
    }
}
