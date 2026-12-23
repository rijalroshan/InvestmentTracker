//
//  CompanyDetailsViewController.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 23/12/2026.
//


//import UIKit
//import CoreData
//
//class CompanyDetailViewController: UIViewController {
//    
//    private let context = CoreDataManager.context
//    var company: Company!
//    
//    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
//    
//    private var members: [Member] = []
//    private var transactions: [Transaction] = []
//    private var memberSummaries: [MemberSummary] = []
//    private var totalInvested: Double = 0
//    private var totalReturned: Double = 0
//    private var settlements: [Settlement] = []
//    
//    struct MemberSummary {
//        let member: Member
//        let name: String
//        let invested: Double
//        let returned: Double
//        var net: Double { invested - returned }
//    }
//    
//    struct Settlement {
//        let from: String
//        let to: String
//        let amount: Double
//    }
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        title = company.name
//        view.backgroundColor = .systemBackground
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
//        tableView.register(SummaryCell.self, forCellReuseIdentifier: SummaryCell.reuseID)
//        tableView.register(SettlementCell.self, forCellReuseIdentifier: SettlementCell.reuseID)
//        tableView.register(MemberStatCell.self, forCellReuseIdentifier: MemberStatCell.reuseID)
//        tableView.register(TransactionCell.self, forCellReuseIdentifier: TransactionCell.reuseID)
//        tableView.translatesAutoresizingMaskIntoConstraints = false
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
//    
//    private func reloadData() {
//        members = (company.members as? Set<Member> ?? [])
//            .sorted { ($0.name ?? "") < ($1.name ?? "") }
//        
//        transactions = (company.transactions as? Set<Transaction> ?? [])
//            .sorted { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }
//        
//        memberSummaries = members.map { member in
//            let invested = sumAmount(type: "invest", member: member)
//            let returned = sumAmount(type: "return", member: member)
//            return MemberSummary(member: member,
//                                 name: member.name ?? "-",
//                                 invested: invested,
//                                 returned: returned)
//        }
//        
//        totalInvested = sumAmount(type: "invest", member: nil)
//        totalReturned = sumAmount(type: "return", member: nil)
//        
//        settlements = calculateSettlements(from: memberSummaries)
//        
//        tableView.reloadData()
//    }
//    
//    private func sumAmount(type: String, member: Member?) -> Double {
//        let req = NSFetchRequest<NSDictionary>(entityName: "Transaction")
//        if let member = member {
//            req.predicate = NSPredicate(format: "company == %@ AND member == %@ AND type == %@",
//                                        company, member, type)
//        } else {
//            req.predicate = NSPredicate(format: "company == %@ AND type == %@", company, type)
//        }
//        req.resultType = .dictionaryResultType
//        let exp = NSExpression(forFunction: "sum:", arguments: [NSExpression(forKeyPath: "amount")])
//        let desc = NSExpressionDescription()
//        desc.name = "total"
//        desc.expression = exp
//        desc.expressionResultType = .doubleAttributeType
//        req.propertiesToFetch = [desc]
//        let res = try? context.fetch(req) as? [[String: Double]]
//        return res?.first?["total"] ?? 0
//    }
//    
//    // MARK: - Settlement Calculation
//    
//    /// Each member's target net is the average net of all members.
//    /// A member above the average has over-invested (is owed money);
//    /// a member below the average has under-invested (owes money).
//    private func calculateSettlements(from summaries: [MemberSummary]) -> [Settlement] {
//        guard summaries.count > 1 else { return [] }
//        
//        let totalNet = summaries.reduce(0) { $0 + $1.net }
//        let target = totalNet / Double(summaries.count)
//        
//        // balance > 0 → member is owed (creditor)
//        // balance < 0 → member owes (debtor)
//        var debtors = summaries
//            .map { (name: $0.name, balance: $0.net - target) }
//            .filter { $0.balance < -0.01 }
//            .map { (name: $0.name, amount: -$0.balance) }
//            .sorted { $0.amount > $1.amount }
//        
//        var creditors = summaries
//            .map { (name: $0.name, balance: $0.net - target) }
//            .filter { $0.balance > 0.01 }
//            .sorted { $0.balance > $1.balance }
//        
//        var result: [Settlement] = []
//        var dIndex = 0
//        var cIndex = 0
//        
//        while dIndex < debtors.count && cIndex < creditors.count {
//            let pay = min(debtors[dIndex].amount, creditors[cIndex].balance)
//            if pay > 0.01 {
//                result.append(Settlement(from: debtors[dIndex].name,
//                                         to: creditors[cIndex].name,
//                                         amount: pay))
//            }
//            debtors[dIndex].amount -= pay
//            creditors[cIndex].balance -= pay
//            
//            if debtors[dIndex].amount <= 0.01 { dIndex += 1 }
//            if creditors[cIndex].balance <= 0.01 { cIndex += 1 }
//        }
//        
//        return result
//    }
//    
//    // MARK: - Actions
//    
//    @objc private func addTransactionTapped() {
//        guard !members.isEmpty else {
//            let alert = UIAlertController(
//                title: "No Members",
//                message: "Add at least one member before recording a transaction.",
//                preferredStyle: .alert
//            )
//            alert.addAction(UIAlertAction(title: "OK", style: .default))
//            present(alert, animated: true)
//            return
//        }
//        let addVC = AddTransactionViewController()
//        addVC.company = company
//        addVC.members = members
//        addVC.onSave = { [weak self] in self?.reloadData() }
//        present(UINavigationController(rootViewController: addVC), animated: true)
//    }
//    
//    private func editMember(_ member: Member) {
//        let alert = UIAlertController(title: "Edit Member", message: nil, preferredStyle: .alert)
//        alert.addTextField { tf in
//            tf.text = member.name
//            tf.placeholder = "Member name"
//            tf.autocorrectionType = .no
//        }
//        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
//        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
//            self?.confirmDeleteMember(member)
//        })
//        alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak self] _ in
//            guard let self = self,
//                  let name = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespaces),
//                  !name.isEmpty else { return }
//            member.name = name
//            CoreDataManager.save()
//            self.reloadData()
//        })
//        present(alert, animated: true)
//    }
//    
//    private func confirmDeleteMember(_ member: Member) {
//        let txCount = (member.transactions as? Set<Transaction>)?.count ?? 0
//        let msg = txCount > 0
//        ? "\(member.name ?? "This member") has \(txCount) transaction(s). Deleting will remove them too."
//        : "Delete \(member.name ?? "this member")?"
//        let alert = UIAlertController(title: "Delete Member?", message: msg, preferredStyle: .alert)
//        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
//        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
//            guard let self = self else { return }
//            self.context.delete(member)
//            CoreDataManager.save()
//            self.reloadData()
//        })
//        present(alert, animated: true)
//    }
//    
//    private func editTransaction(_ tx: Transaction) {
//        let addVC = AddTransactionViewController()
//        addVC.company = company
//        addVC.members = members
//        addVC.existingTransaction = tx
//        addVC.onSave = { [weak self] in self?.reloadData() }
//        present(UINavigationController(rootViewController: addVC), animated: true)
//    }
//    
//    private func deleteTransaction(_ tx: Transaction) {
//        let alert = UIAlertController(title: "Delete Transaction?",
//                                      message: "This record will be permanently removed.",
//                                      preferredStyle: .alert)
//        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
//        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
//            guard let self = self else { return }
//            self.context.delete(tx)
//            CoreDataManager.save()
//            self.reloadData()
//        })
//        present(alert, animated: true)
//    }
//}
//
//// MARK: - Table Data Source & Delegate
//
//extension CompanyDetailViewController: UITableViewDataSource, UITableViewDelegate {
//    
//    // Sections: 0 = Totals, 1 = Settlement, 2 = Members, 3 = Transactions
//    func numberOfSections(in tableView: UITableView) -> Int { 4 }
//    
//    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        switch section {
//        case 0: return 1
//        case 1: return settlements.isEmpty ? 1 : settlements.count
//        case 2: return members.isEmpty ? 1 : memberSummaries.count
//        case 3: return transactions.isEmpty ? 1 : transactions.count
//        default: return 0
//        }
//    }
//    
//    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
//        switch section {
//        case 0: return nil
//        case 1: return "Partnership Balance"
//        case 2: return "Members (\(members.count))"
//        case 3: return "Transactions (\(transactions.count))"
//        default: return nil
//        }
//    }
//    
//    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        switch indexPath.section {
//        case 0:
//            let cell = tableView.dequeueReusableCell(withIdentifier: SummaryCell.reuseID, for: indexPath) as! SummaryCell
//            cell.configure(invested: totalInvested, returned: totalReturned)
//            return cell
//            
//        case 1:
//            let cell = tableView.dequeueReusableCell(withIdentifier: SettlementCell.reuseID, for: indexPath) as! SettlementCell
//            if settlements.isEmpty {
//                cell.configureSettled()
//            } else {
//                let s = settlements[indexPath.row]
//                cell.configure(from: s.from, to: s.to, amount: s.amount)
//            }
//            cell.selectionStyle = .none
//            return cell
//            
//        case 2:
//            if members.isEmpty {
//                let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
//                cell.textLabel?.text = "No members yet."
//                cell.textLabel?.textColor = .secondaryLabel
//                cell.selectionStyle = .none
//                return cell
//            }
//            let cell = tableView.dequeueReusableCell(withIdentifier: MemberStatCell.reuseID, for: indexPath) as! MemberStatCell
//            let s = memberSummaries[indexPath.row]
//            cell.configure(name: s.name, invested: s.invested, returned: s.returned)
//            cell.accessoryType = .detailButton
//            return cell
//            
//        case 3:
//            if transactions.isEmpty {
//                let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
//                cell.textLabel?.text = "No transactions recorded yet."
//                cell.textLabel?.textColor = .secondaryLabel
//                cell.selectionStyle = .none
//                return cell
//            }
//            let cell = tableView.dequeueReusableCell(withIdentifier: TransactionCell.reuseID, for: indexPath) as! TransactionCell
//            cell.configure(with: transactions[indexPath.row])
//            cell.accessoryType = .disclosureIndicator
//            return cell
//            
//        default:
//            return UITableViewCell()
//        }
//    }
//    
//    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        tableView.deselectRow(at: indexPath, animated: true)
//        if indexPath.section == 2, !members.isEmpty {
//            editMember(memberSummaries[indexPath.row].member)
//        } else if indexPath.section == 3, !transactions.isEmpty {
//            editTransaction(transactions[indexPath.row])
//        }
//    }
//    
//    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
//        if indexPath.section == 2 { return !members.isEmpty }
//        if indexPath.section == 3 { return !transactions.isEmpty }
//        return false
//    }
//    
//    func tableView(_ tableView: UITableView,
//                   commit editingStyle: UITableViewCell.EditingStyle,
//                   forRowAt indexPath: IndexPath) {
//        guard editingStyle == .delete else { return }
//        if indexPath.section == 2 {
//            confirmDeleteMember(memberSummaries[indexPath.row].member)
//        } else if indexPath.section == 3 {
//            deleteTransaction(transactions[indexPath.row])
//        }
//    }
//}
//
//// MARK: - Settlement Cell
//
//class SettlementCell: UITableViewCell {
//    
//    static let reuseID = "SettlementCell"
//    
//    private let iconLabel = UILabel()
//    private let titleLabel = UILabel()
//    private let amountLabel = UILabel()
//    
//    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
//        super.init(style: style, reuseIdentifier: reuseIdentifier)
//        
//        iconLabel.font = .systemFont(ofSize: 20)
//        iconLabel.text = "⚖️"
//        iconLabel.setContentHuggingPriority(.required, for: .horizontal)
//        
//        titleLabel.font = .preferredFont(forTextStyle: .subheadline)
//        titleLabel.numberOfLines = 0
//        
//        amountLabel.font = .systemFont(ofSize: 16, weight: .bold)
//        amountLabel.textColor = .systemRed
//        amountLabel.setContentHuggingPriority(.required, for: .horizontal)
//        amountLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
//        
//        let row = UIStackView(arrangedSubviews: [iconLabel, titleLabel, amountLabel])
//        row.axis = .horizontal
//        row.spacing = 10
//        row.alignment = .center
//        row.translatesAutoresizingMaskIntoConstraints = false
//        
//        contentView.addSubview(row)
//        NSLayoutConstraint.activate([
//            row.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
//            row.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
//            row.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
//            row.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10)
//        ])
//    }
//    
//    required init?(coder: NSCoder) { fatalError() }
//    
//    func configure(from: String, to: String, amount: Double) {
//        let f = NumberFormatter()
//        f.numberStyle = .decimal
//        f.maximumFractionDigits = 2
//        let amt = f.string(from: NSNumber(value: amount)) ?? "0"
//        
//        let attr = NSMutableAttributedString(string: from,
//                                             attributes: [.font: UIFont.preferredFont(forTextStyle: .headline)])
//        attr.append(NSAttributedString(string: " should give ",
//                                       attributes: [.font: UIFont.preferredFont(forTextStyle: .subheadline),
//                                                    .foregroundColor: UIColor.secondaryLabel]))
//        attr.append(NSAttributedString(string: to,
//                                       attributes: [.font: UIFont.preferredFont(forTextStyle: .headline)]))
//        titleLabel.attributedText = attr
//        titleLabel.textColor = .label
//        
//        amountLabel.text = amt
//        amountLabel.textColor = .systemRed
//        iconLabel.text = "⚖️"
//    }
//    
//    func configureSettled() {
//        iconLabel.text = "✅"
//        titleLabel.text = "All members are settled equally."
//        titleLabel.textColor = .systemGreen
//        amountLabel.text = ""
//    }
//}
//
//// MARK: - Summary, Member, Transaction Cells (unchanged from before)
//
//class SummaryCell: UITableViewCell {
//    static let reuseID = "SummaryCell"
//    private let investedTitle = UILabel()
//    private let investedValue = UILabel()
//    private let returnedTitle = UILabel()
//    private let returnedValue = UILabel()
//    private let netLabel = UILabel()
//    
//    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
//        super.init(style: style, reuseIdentifier: reuseIdentifier)
//        selectionStyle = .none
//        
//        [investedTitle, returnedTitle].forEach {
//            $0.font = .preferredFont(forTextStyle: .caption1)
//            $0.textColor = .secondaryLabel
//        }
//        investedTitle.text = "TOTAL INVESTED"
//        returnedTitle.text = "TOTAL RETURN"
//        [investedValue, returnedValue].forEach { $0.font = .systemFont(ofSize: 20, weight: .bold) }
//        investedValue.textColor = .systemBlue
//        returnedValue.textColor = .systemGreen
//        netLabel.font = .preferredFont(forTextStyle: .subheadline)
//        
//        let leftCol = UIStackView(arrangedSubviews: [investedTitle, investedValue])
//        leftCol.axis = .vertical; leftCol.spacing = 2
//        let rightCol = UIStackView(arrangedSubviews: [returnedTitle, returnedValue])
//        rightCol.axis = .vertical; rightCol.spacing = 2
//        let topRow = UIStackView(arrangedSubviews: [leftCol, rightCol])
//        topRow.axis = .horizontal; topRow.distribution = .fillEqually
//        let main = UIStackView(arrangedSubviews: [topRow, netLabel])
//        main.axis = .vertical; main.spacing = 12
//        main.translatesAutoresizingMaskIntoConstraints = false
//        contentView.addSubview(main)
//        NSLayoutConstraint.activate([
//            main.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
//            main.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
//            main.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
//            main.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
//        ])
//    }
//    required init?(coder: NSCoder) { fatalError() }
//    
//    func configure(invested: Double, returned: Double) {
//        let f = NumberFormatter()
//        f.numberStyle = .decimal; f.maximumFractionDigits = 2
//        investedValue.text = f.string(from: NSNumber(value: invested)) ?? "0"
//        returnedValue.text = f.string(from: NSNumber(value: returned)) ?? "0"
//        let net = invested - returned
//        let sign = net >= 0 ? "+" : ""
//        let netStr = f.string(from: NSNumber(value: net)) ?? "0"
//        netLabel.text = "Net Balance: \(sign)\(netStr)"
//        netLabel.textColor = net >= 0 ? .systemBlue : .systemRed
//    }
//}
//
//class MemberStatCell: UITableViewCell {
//    static let reuseID = "MemberStatCell"
//    private let nameLabel = UILabel()
//    private let detailLabel = UILabel()
//    
//    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
//        super.init(style: style, reuseIdentifier: reuseIdentifier)
//        nameLabel.font = .preferredFont(forTextStyle: .headline)
//        detailLabel.font = .preferredFont(forTextStyle: .subheadline)
//        detailLabel.textColor = .secondaryLabel
//        detailLabel.numberOfLines = 0
//        let stack = UIStackView(arrangedSubviews: [nameLabel, detailLabel])
//        stack.axis = .vertical; stack.spacing = 4
//        stack.translatesAutoresizingMaskIntoConstraints = false
//        contentView.addSubview(stack)
//        NSLayoutConstraint.activate([
//            stack.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
//            stack.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
//            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
//            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10)
//        ])
//    }
//    required init?(coder: NSCoder) { fatalError() }
//    
//    func configure(name: String, invested: Double, returned: Double) {
//        nameLabel.text = name
//        let f = NumberFormatter()
//        f.numberStyle = .decimal; f.maximumFractionDigits = 2
//        let inv = f.string(from: NSNumber(value: invested)) ?? "0"
//        let ret = f.string(from: NSNumber(value: returned)) ?? "0"
//        let net = invested - returned
//        let netStr = f.string(from: NSNumber(value: net)) ?? "0"
//        let sign = net >= 0 ? "+" : ""
//        detailLabel.text = "In: \(inv)  ·  Out: \(ret)  ·  Net: \(sign)\(netStr)"
//    }
//}
//
//class TransactionCell: UITableViewCell {
//    static let reuseID = "TransactionCell"
//    private let titleLabel = UILabel()
//    private let subtitleLabel = UILabel()
//    private let badgeLabel = UILabel()
//    
//    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
//        super.init(style: style, reuseIdentifier: reuseIdentifier)
//        badgeLabel.font = .systemFont(ofSize: 12, weight: .bold)
//        badgeLabel.textAlignment = .center
//        badgeLabel.layer.cornerRadius = 4
//        badgeLabel.layer.masksToBounds = true
//        badgeLabel.setContentHuggingPriority(.required, for: .horizontal)
//        badgeLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
//        titleLabel.font = .preferredFont(forTextStyle: .body)
//        subtitleLabel.font = .preferredFont(forTextStyle: .caption1)
//        subtitleLabel.textColor = .secondaryLabel
//        let textStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
//        textStack.axis = .vertical; textStack.spacing = 2
//        let row = UIStackView(arrangedSubviews: [badgeLabel, textStack])
//        row.axis = .horizontal; row.spacing = 10; row.alignment = .center
//        row.translatesAutoresizingMaskIntoConstraints = false
//        contentView.addSubview(row)
//        NSLayoutConstraint.activate([
//            row.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
//            row.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
//            row.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
//            row.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
//            badgeLabel.widthAnchor.constraint(equalToConstant: 44)
//        ])
//    }
//    required init?(coder: NSCoder) { fatalError() }
//    
//    func configure(with tx: Transaction) {
//        let isInvest = tx.type == "invest"
//        badgeLabel.text = isInvest ? "IN" : "OUT"
//        badgeLabel.backgroundColor = isInvest
//        ? UIColor.systemBlue.withAlphaComponent(0.15)
//        : UIColor.systemGreen.withAlphaComponent(0.15)
//        badgeLabel.textColor = isInvest ? .systemBlue : .systemGreen
//        let f = NumberFormatter()
//        f.numberStyle = .decimal; f.maximumFractionDigits = 2
//        let amt = f.string(from: NSNumber(value: tx.amount)) ?? "0"
//        let memberName = tx.member?.name ?? "Unknown"
//        titleLabel.text = "\(amt)  ·  \(memberName)"
//        let df = DateFormatter(); df.dateStyle = .medium
//        let dateStr = df.string(from: tx.date ?? Date())
//        let desc = tx.itemDescription ?? ""
//        subtitleLabel.text = desc.isEmpty ? dateStr : "\(desc)  ·  \(dateStr)"
//    }
//}

import UIKit
import CoreData

class CompanyDetailViewController: UIViewController {
    
    private let context = CoreDataManager.context
    var company: Company!
    
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    
    private var members: [Member] = []
    private var transactions: [Transaction] = []
    private var memberSummaries: [MemberSummary] = []
    private var totalInvested: Double = 0
    private var totalReturned: Double = 0
    private var settlements: [Settlement] = []
    
    struct MemberSummary {
        let member: Member
        let name: String
        let invested: Double
        let returned: Double
        var net: Double { invested - returned }
    }
    
    struct Settlement {
        let from: String
        let to: String
        let amount: Double
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = company.name
        view.backgroundColor = .systemGroupedBackground
        navigationItem.largeTitleDisplayMode = .never
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addTransactionTapped)
        )
        
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.register(SummaryCell.self, forCellReuseIdentifier: SummaryCell.reuseID)
        tableView.register(SettlementCell.self, forCellReuseIdentifier: SettlementCell.reuseID)
        tableView.register(MemberStatCell.self, forCellReuseIdentifier: MemberStatCell.reuseID)
        tableView.register(TransactionCell.self, forCellReuseIdentifier: TransactionCell.reuseID)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadData()
    }
    
    // MARK: - Data
    
    private func reloadData() {
        members = (company.members as? Set<Member> ?? [])
            .sorted { ($0.name ?? "") < ($1.name ?? "") }
        
        transactions = (company.transactions as? Set<Transaction> ?? [])
            .sorted { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }
        
        memberSummaries = members.map { member in
            let invested = sumAmount(type: "invest", member: member)
            let returned = sumAmount(type: "return", member: member)
            return MemberSummary(member: member,
                                 name: member.name ?? "-",
                                 invested: invested,
                                 returned: returned)
        }
        
        totalInvested = sumAmount(type: "invest", member: nil)
        totalReturned = sumAmount(type: "return", member: nil)
        
        settlements = calculateSettlements(from: memberSummaries)
        
        tableView.reloadData()
    }
    
    private func sumAmount(type: String, member: Member?) -> Double {
        let req = NSFetchRequest<NSDictionary>(entityName: "Transaction")
        if let member = member {
            req.predicate = NSPredicate(format: "company == %@ AND member == %@ AND type == %@",
                                        company, member, type)
        } else {
            req.predicate = NSPredicate(format: "company == %@ AND type == %@", company, type)
        }
        req.resultType = .dictionaryResultType
        let exp = NSExpression(forFunction: "sum:", arguments: [NSExpression(forKeyPath: "amount")])
        let desc = NSExpressionDescription()
        desc.name = "total"
        desc.expression = exp
        desc.expressionResultType = .doubleAttributeType
        req.propertiesToFetch = [desc]
        let res = try? context.fetch(req) as? [[String: Double]]
        return res?.first?["total"] ?? 0
    }
    
    // MARK: - Settlement Calculation
    
    private func calculateSettlements(from summaries: [MemberSummary]) -> [Settlement] {
        guard summaries.count > 1 else { return [] }
        
        let totalNet = summaries.reduce(0) { $0 + $1.net }
        let target = totalNet / Double(summaries.count)
        
        var debtors = summaries
            .map { (name: $0.name, balance: $0.net - target) }
            .filter { $0.balance < -0.01 }
            .map { (name: $0.name, amount: -$0.balance) }
            .sorted { $0.amount > $1.amount }
        
        var creditors = summaries
            .map { (name: $0.name, balance: $0.net - target) }
            .filter { $0.balance > 0.01 }
            .sorted { $0.balance > $1.balance }
        
        var result: [Settlement] = []
        var dIndex = 0
        var cIndex = 0
        
        while dIndex < debtors.count && cIndex < creditors.count {
            let pay = min(debtors[dIndex].amount, creditors[cIndex].balance)
            if pay > 0.01 {
                result.append(Settlement(from: debtors[dIndex].name,
                                         to: creditors[cIndex].name,
                                         amount: pay))
            }
            debtors[dIndex].amount -= pay
            creditors[cIndex].balance -= pay
            
            if debtors[dIndex].amount <= 0.01 { dIndex += 1 }
            if creditors[cIndex].balance <= 0.01 { cIndex += 1 }
        }
        
        return result
    }
    
    // MARK: - Actions
    
    @objc private func addTransactionTapped() {
        guard !members.isEmpty else {
            let alert = UIAlertController(
                title: "No Members",
                message: "Add at least one member before recording a transaction.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        let addVC = AddTransactionViewController()
        addVC.company = company
        addVC.members = members
        addVC.onSave = { [weak self] in self?.reloadData() }
        present(UINavigationController(rootViewController: addVC), animated: true)
    }
    
    private func editMember(_ member: Member) {
        let alert = UIAlertController(title: "Edit Member", message: nil, preferredStyle: .alert)
        alert.addTextField { tf in
            tf.text = member.name
            tf.placeholder = "Member name"
            tf.autocapitalizationType = .words
        }
        let cancel = UIAlertAction(title: "Cancel", style: .cancel)
        cancel.setValue(UIColor.systemRed, forKey: "titleTextColor")
        alert.addAction(cancel)
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            self?.confirmDeleteMember(member)
        })
        alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak self] _ in
            guard let self = self,
                  let name = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespaces),
                  !name.isEmpty else { return }
            member.name = name
            CoreDataManager.save()
            self.reloadData()
        })
        present(alert, animated: true)
    }
    
    private func confirmDeleteMember(_ member: Member) {
        let txCount = (member.transactions as? Set<Transaction>)?.count ?? 0
        let msg = txCount > 0
        ? "\(member.name ?? "This member") has \(txCount) transaction(s). Deleting will remove them too."
        : "Delete \(member.name ?? "this member")?"
        let alert = UIAlertController(title: "Delete Member?", message: msg, preferredStyle: .alert)
        let cancel = UIAlertAction(title: "Cancel", style: .cancel)
        cancel.setValue(UIColor.systemRed, forKey: "titleTextColor")
        alert.addAction(cancel)
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            guard let self = self else { return }
            self.context.delete(member)
            CoreDataManager.save()
            self.reloadData()
        })
        present(alert, animated: true)
    }
    
    private func openTransactionDetail(_ tx: Transaction) {
        let vc = TransactionDetailViewController()
        vc.transaction = tx
        vc.company = company
        vc.members = members
        vc.onChange = { [weak self] in self?.reloadData() }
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
        })
        present(alert, animated: true)
    }
}

// MARK: - Table Data Source & Delegate

extension CompanyDetailViewController: UITableViewDataSource, UITableViewDelegate {
    
    // Sections: 0 = Totals, 1 = Settlement, 2 = Members, 3 = Transactions
    func numberOfSections(in tableView: UITableView) -> Int { 4 }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0: return 1
        case 1: return settlements.isEmpty ? 1 : settlements.count
        case 2: return members.isEmpty ? 1 : memberSummaries.count
        case 3: return transactions.isEmpty ? 1 : transactions.count
        default: return 0
        }
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch section {
        case 0: return nil
        case 1: return "Partnership Balance"
        case 2: return "Members (\(members.count))"
        case 3: return "Transactions (\(transactions.count))"
        default: return nil
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch indexPath.section {
        case 0:
            let cell = tableView.dequeueReusableCell(withIdentifier: SummaryCell.reuseID, for: indexPath) as! SummaryCell
            cell.configure(invested: totalInvested, returned: totalReturned)
            return cell
            
        case 1:
            let cell = tableView.dequeueReusableCell(withIdentifier: SettlementCell.reuseID, for: indexPath) as! SettlementCell
            if settlements.isEmpty {
                cell.configureSettled()
            } else {
                let s = settlements[indexPath.row]
                cell.configure(from: s.from, to: s.to, amount: s.amount)
            }
            cell.selectionStyle = .none
            return cell
            
        case 2:
            if members.isEmpty {
                let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
                cell.textLabel?.text = "No members yet."
                cell.textLabel?.textColor = .secondaryLabel
                cell.selectionStyle = .none
                return cell
            }
            let cell = tableView.dequeueReusableCell(withIdentifier: MemberStatCell.reuseID, for: indexPath) as! MemberStatCell
            let s = memberSummaries[indexPath.row]
            cell.configure(name: s.name, invested: s.invested, returned: s.returned)
            cell.accessoryType = .detailButton
            return cell
            
        case 3:
            if transactions.isEmpty {
                let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
                cell.textLabel?.text = "No transactions recorded yet."
                cell.textLabel?.textColor = .secondaryLabel
                cell.selectionStyle = .none
                return cell
            }
            let cell = tableView.dequeueReusableCell(withIdentifier: TransactionCell.reuseID, for: indexPath) as! TransactionCell
            cell.configure(with: transactions[indexPath.row])
            cell.accessoryType = .disclosureIndicator
            return cell
            
        default:
            return UITableViewCell()
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if indexPath.section == 2, !members.isEmpty {
            editMember(memberSummaries[indexPath.row].member)
        } else if indexPath.section == 3, !transactions.isEmpty {
            openTransactionDetail(transactions[indexPath.row])
        }
    }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        if indexPath.section == 2 { return !members.isEmpty }
        if indexPath.section == 3 { return !transactions.isEmpty }
        return false
    }
    
    func tableView(_ tableView: UITableView,
                   commit editingStyle: UITableViewCell.EditingStyle,
                   forRowAt indexPath: IndexPath) {
        guard editingStyle == .delete else { return }
        if indexPath.section == 2 {
            confirmDeleteMember(memberSummaries[indexPath.row].member)
        } else if indexPath.section == 3 {
            deleteTransaction(transactions[indexPath.row])
        }
    }
}

// MARK: - Settlement Cell

class SettlementCell: UITableViewCell {
    
    static let reuseID = "SettlementCell"
    
    private let iconLabel = UILabel()
    private let titleLabel = UILabel()
    private let amountLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        iconLabel.font = .systemFont(ofSize: 20)
        iconLabel.text = "⚖️"
        iconLabel.setContentHuggingPriority(.required, for: .horizontal)
        
        titleLabel.font = .preferredFont(forTextStyle: .subheadline)
        titleLabel.numberOfLines = 0
        
        amountLabel.font = .systemFont(ofSize: 16, weight: .bold)
        amountLabel.textColor = .systemRed
        amountLabel.setContentHuggingPriority(.required, for: .horizontal)
        amountLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        
        let row = UIStackView(arrangedSubviews: [iconLabel, titleLabel, amountLabel])
        row.axis = .horizontal
        row.spacing = 10
        row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(row)
        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            row.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
            row.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            row.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10)
        ])
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    func configure(from: String, to: String, amount: Double) {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.maximumFractionDigits = 2
        let amt = f.string(from: NSNumber(value: amount)) ?? "0"
        
        let attr = NSMutableAttributedString(string: from,
                                             attributes: [.font: UIFont.preferredFont(forTextStyle: .headline)])
        attr.append(NSAttributedString(string: " should give ",
                                       attributes: [.font: UIFont.preferredFont(forTextStyle: .subheadline),
                                                    .foregroundColor: UIColor.secondaryLabel]))
        attr.append(NSAttributedString(string: to,
                                       attributes: [.font: UIFont.preferredFont(forTextStyle: .headline)]))
        titleLabel.attributedText = attr
        titleLabel.textColor = .label
        
        amountLabel.text = amt
        amountLabel.textColor = .systemRed
        iconLabel.text = "⚖️"
    }
    
    func configureSettled() {
        iconLabel.text = "✅"
        titleLabel.text = "All members are settled equally."
        titleLabel.textColor = .systemGreen
        amountLabel.text = ""
    }
}

// MARK: - Summary Cell

class SummaryCell: UITableViewCell {
    static let reuseID = "SummaryCell"
    private let investedTitle = UILabel()
    private let investedValue = UILabel()
    private let returnedTitle = UILabel()
    private let returnedValue = UILabel()
    private let netLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        
        [investedTitle, returnedTitle].forEach {
            $0.font = .preferredFont(forTextStyle: .caption1)
            $0.textColor = .secondaryLabel
        }
        investedTitle.text = "TOTAL INVESTED"
        returnedTitle.text = "TOTAL RETURN"
        [investedValue, returnedValue].forEach { $0.font = .systemFont(ofSize: 20, weight: .bold) }
        investedValue.textColor = .systemBlue
        returnedValue.textColor = .systemGreen
        netLabel.font = .preferredFont(forTextStyle: .subheadline)
        
        let leftCol = UIStackView(arrangedSubviews: [investedTitle, investedValue])
        leftCol.axis = .vertical; leftCol.spacing = 2
        let rightCol = UIStackView(arrangedSubviews: [returnedTitle, returnedValue])
        rightCol.axis = .vertical; rightCol.spacing = 2
        let topRow = UIStackView(arrangedSubviews: [leftCol, rightCol])
        topRow.axis = .horizontal; topRow.distribution = .fillEqually
        let main = UIStackView(arrangedSubviews: [topRow, netLabel])
        main.axis = .vertical; main.spacing = 12
        main.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(main)
        NSLayoutConstraint.activate([
            main.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            main.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
            main.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            main.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
    
    func configure(invested: Double, returned: Double) {
        let f = NumberFormatter()
        f.numberStyle = .decimal; f.maximumFractionDigits = 2
        investedValue.text = f.string(from: NSNumber(value: invested)) ?? "0"
        returnedValue.text = f.string(from: NSNumber(value: returned)) ?? "0"
        let net = invested - returned
        let sign = net >= 0 ? "+" : ""
        let netStr = f.string(from: NSNumber(value: net)) ?? "0"
        netLabel.text = "Net Balance: \(sign)\(netStr)"
        netLabel.textColor = net >= 0 ? .systemBlue : .systemRed
    }
}

// MARK: - Member Stat Cell

class MemberStatCell: UITableViewCell {
    static let reuseID = "MemberStatCell"
    private let nameLabel = UILabel()
    private let detailLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        nameLabel.font = .preferredFont(forTextStyle: .headline)
        detailLabel.font = .preferredFont(forTextStyle: .subheadline)
        detailLabel.textColor = .secondaryLabel
        detailLabel.numberOfLines = 0
        let stack = UIStackView(arrangedSubviews: [nameLabel, detailLabel])
        stack.axis = .vertical; stack.spacing = 4
        stack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10)
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
    
    func configure(name: String, invested: Double, returned: Double) {
        nameLabel.text = name
        let f = NumberFormatter()
        f.numberStyle = .decimal; f.maximumFractionDigits = 2
        let inv = f.string(from: NSNumber(value: invested)) ?? "0"
        let ret = f.string(from: NSNumber(value: returned)) ?? "0"
        let net = invested - returned
        let netStr = f.string(from: NSNumber(value: net)) ?? "0"
        let sign = net >= 0 ? "+" : ""
        detailLabel.text = "In: \(inv)  ·  Out: \(ret)  ·  Net: \(sign)\(netStr)"
    }
}

// MARK: - Transaction Cell

class TransactionCell: UITableViewCell {
    static let reuseID = "TransactionCell"
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let badgeLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        badgeLabel.font = .systemFont(ofSize: 12, weight: .bold)
        badgeLabel.textAlignment = .center
        badgeLabel.layer.cornerRadius = 4
        badgeLabel.layer.masksToBounds = true
        badgeLabel.setContentHuggingPriority(.required, for: .horizontal)
        badgeLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        titleLabel.font = .preferredFont(forTextStyle: .body)
        subtitleLabel.font = .preferredFont(forTextStyle: .caption1)
        subtitleLabel.textColor = .secondaryLabel
        let textStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        textStack.axis = .vertical; textStack.spacing = 2
        let row = UIStackView(arrangedSubviews: [badgeLabel, textStack])
        row.axis = .horizontal; row.spacing = 10; row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(row)
        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            row.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
            row.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            row.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
            badgeLabel.widthAnchor.constraint(equalToConstant: 44)
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
    
    func configure(with tx: Transaction) {
        let isInvest = tx.type == "invest"
        badgeLabel.text = isInvest ? "IN" : "OUT"
        badgeLabel.backgroundColor = isInvest
        ? UIColor.systemBlue.withAlphaComponent(0.15)
        : UIColor.systemGreen.withAlphaComponent(0.15)
        badgeLabel.textColor = isInvest ? .systemBlue : .systemGreen
        let f = NumberFormatter()
        f.numberStyle = .decimal; f.maximumFractionDigits = 2
        let amt = f.string(from: NSNumber(value: tx.amount)) ?? "0"
        let memberName = tx.member?.name ?? "Unknown"
        titleLabel.text = "\(amt)  ·  \(memberName)"
        let df = DateFormatter(); df.dateStyle = .medium
        let dateStr = df.string(from: tx.date ?? Date())
        let desc = tx.itemDescription ?? ""
        subtitleLabel.text = desc.isEmpty ? dateStr : "\(desc)  ·  \(dateStr)"
    }
}
