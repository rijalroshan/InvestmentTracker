////
////  CompanyDetailsViewController.swift
////  Investment Tracker
////
////  Created by Roshan Rijal on 23/12/2026.
////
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
//    private var allTransactions: [Transaction] = []
//    private var filteredTransactions: [Transaction] = []
//    private var memberSummaries: [MemberSummary] = []
//    private var totalInvested: Double = 0
//    private var totalReturned: Double = 0
//    private var settlements: [Settlement] = []
//    
//    // Filter state
//    private let searchController = UISearchController(searchResultsController: nil)
//    private var searchQuery: String = ""
//    private var typeFilter: Int = 0 // 0 = All, 1 = Invest, 2 = Return
//    private var dateFrom: Date?
//    private var dateTo: Date?
//    
//    struct MemberSummary {
//        let member: Member
//        let name: String
//        let invested: Double
//        let returned: Double
//        let settledOut: Double
//        let settledIn: Double
//        var net: Double { invested - returned + settledOut - settledIn }
//    }
//    
//    struct Settlement {
//        let fromMember: Member
//        let toMember: Member
//        let from: String
//        let to: String
//        let amount: Double
//    }
//    
//    private var categorySummaries: [CategorySummary] = []
//    
//    struct CategorySummary {
//        let category: String
//        let invested: Double
//        let returned: Double
//    }
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        title = company.name
//        view.backgroundColor = .systemGroupedBackground
//        navigationItem.largeTitleDisplayMode = .never
//        
//        // + Add Transaction
//        let addButton = UIBarButtonItem(
//            barButtonSystemItem: .add,
//            target: self,
//            action: #selector(addTransactionTapped)
//        )
//        
//        // Share button
//        let shareMenu = UIMenu(children: [
//            UIAction(title: "Export CSV", image: UIImage(systemName: "tablecells")) { [weak self] _ in
//                self?.exportCSV()
//            },
//            UIAction(title: "Export PDF Summary", image: UIImage(systemName: "doc.richtext")) { [weak self] _ in
//                self?.exportPDF()
//            }
//        ])
//        let shareButton = UIBarButtonItem(
//            image: UIImage(systemName: "square.and.arrow.up"),
//            menu: shareMenu
//        )
//        let chartsButton = UIBarButtonItem(
//            image: UIImage(systemName: "chart.bar.xaxis"),
//            style: .plain,
//            target: self,
//            action: #selector(openChartsTapped)
//        )
//        
//        // ⋯ Menu button
//        let menu = UIMenu(children: [
//            UIAction(title: "Edit Company", image: UIImage(systemName: "pencil")) { [weak self] _ in
//                self?.editCompanyTapped()
//            },
//            UIAction(title: "Delete Company", image: UIImage(systemName: "trash"),
//                     attributes: .destructive) { [weak self] _ in
//                         self?.deleteCompanyTapped()
//                     }
//        ])
//        let menuButton = UIBarButtonItem(image: UIImage(systemName: "ellipsis.circle"), menu: menu)
//        
//        navigationItem.rightBarButtonItems = [addButton, shareButton, chartsButton, menuButton]
//        
//        // Search controller
//        searchController.searchResultsUpdater = self
//        searchController.obscuresBackgroundDuringPresentation = false
//        searchController.searchBar.placeholder = "Search description, member, or category"
//        searchController.searchBar.delegate = self
//        navigationItem.searchController = searchController
//        navigationItem.hidesSearchBarWhenScrolling = true
//        definesPresentationContext = true
//        
//        // Table view
//        tableView.dataSource = self
//        tableView.delegate = self
//        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
//        tableView.register(SummaryCell.self, forCellReuseIdentifier: SummaryCell.reuseID)
//        tableView.register(SettlementCell.self, forCellReuseIdentifier: SettlementCell.reuseID)
//        tableView.register(MemberStatCell.self, forCellReuseIdentifier: MemberStatCell.reuseID)
//        tableView.register(TransactionCell.self, forCellReuseIdentifier: TransactionCell.reuseID)
//        tableView.register(EmptyTransactionsCell.self, forCellReuseIdentifier: EmptyTransactionsCell.reuseID)
//        tableView.register(CategoryStatCell.self, forCellReuseIdentifier: CategoryStatCell.reuseID)
//        tableView.rowHeight = UITableView.automaticDimension
//        tableView.estimatedRowHeight = 70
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
//    @objc private func openChartsTapped() {
//        let vc = CompanyChartsViewController()
//        vc.company = company
//        navigationController?.pushViewController(vc, animated: true)
//    }
//    
//    private func exportCSV() {
//        guard let url = CompanyExporter.generateCSV(
//            company: company,
//            transactions: filteredTransactions.isEmpty ? allTransactions : filteredTransactions,
//            on: self
//        ) else { return }
//        
//        let activity = UIActivityViewController(activityItems: [url], applicationActivities: nil)
//        if let popover = activity.popoverPresentationController {
//            popover.barButtonItem = navigationItem.rightBarButtonItems?.first(where: {
//                $0.image == UIImage(systemName: "square.and.arrow.up")
//            })
//        }
//        present(activity, animated: true)
//    }
//    
//    private func exportPDF() {
//        let memberTuples = memberSummaries.map {
//            (name: $0.name, invested: $0.invested, returned: $0.returned)
//        }
//        let settlementTuples = settlements.map {
//            (from: $0.from, to: $0.to, amount: $0.amount)
//        }
//        
//        guard let url = CompanyExporter.generatePDF(
//            company: company,
//            members: memberTuples,
//            settlements: settlementTuples,
//            totalInvested: totalInvested,
//            totalReturned: totalReturned,
//            transactions: allTransactions
//        ) else {
//            let alert = UIAlertController(title: "Export Failed",
//                                          message: "Could not generate PDF.",
//                                          preferredStyle: .alert)
//            alert.addAction(UIAlertAction(title: "OK", style: .default))
//            present(alert, animated: true)
//            return
//        }
//        
//        let activity = UIActivityViewController(activityItems: [url], applicationActivities: nil)
//        if let popover = activity.popoverPresentationController {
//            popover.barButtonItem = navigationItem.rightBarButtonItems?.first(where: {
//                $0.image == UIImage(systemName: "square.and.arrow.up")
//            })
//        }
//        present(activity, animated: true)
//    }
//    
//    override func viewWillAppear(_ animated: Bool) {
//        super.viewWillAppear(animated)
//        reloadData()
//    }
//    
//    @objc private func editCompanyTapped() {
//        let editVC = EditCompanyViewController()
//        editVC.company = company
//        editVC.onSave = { [weak self] in
//            guard let self = self else { return }
//            self.title = self.company.name
//            self.reloadData()
//        }
//        present(UINavigationController(rootViewController: editVC), animated: true)
//    }
//    
//    @objc private func deleteCompanyTapped() {
//        let alert = UIAlertController(
//            title: "Delete \(company.name ?? "Company")?",
//            message: "All members and transactions for this company will be removed.",
//            preferredStyle: .alert
//        )
//        let cancel = UIAlertAction(title: "Cancel", style: .cancel)
//        cancel.setValue(UIColor.systemRed, forKey: "titleTextColor")
//        alert.addAction(cancel)
//        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
//            guard let self = self else { return }
//            self.context.delete(self.company)
//            CoreDataManager.save()
//            self.navigationController?.popViewController(animated: true)
//        })
//        present(alert, animated: true)
//    }
//    
//    // MARK: - Data
//    
//    private func reloadData() {
//        members = (company.members as? Set<Member> ?? [])
//            .sorted { ($0.name ?? "") < ($1.name ?? "") }
//        
//        allTransactions = (company.transactions as? Set<Transaction> ?? [])
//            .sorted { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }
//        
//        memberSummaries = members.map { member in
//            let invested = sumAmount(type: "invest", member: member)
//            let returned = sumAmount(type: "return", member: member)
//            let settledOut = sumSettlementsOut(member: member)
//            let settledIn = sumSettlementsIn(member: member)
//            return MemberSummary(member: member,
//                                 name: member.name ?? "-",
//                                 invested: invested,
//                                 returned: returned,
//                                 settledOut: settledOut,
//                                 settledIn: settledIn)
//        }
//        
//        totalInvested = sumAmount(type: "invest", member: nil)
//        totalReturned = sumAmount(type: "return", member: nil)
//        
//        settlements = calculateSettlements(from: memberSummaries)
//        categorySummaries = calculateCategorySummaries()
//        
//        applyFilters()
//        tableView.reloadData()
//    }
//    
//    private func sumSettlementsOut(member: Member) -> Double {
//        let req = NSFetchRequest<Transaction>(entityName: "Transaction")
//        req.predicate = NSPredicate(format: "company == %@ AND member == %@ AND type == 'settlement'",
//                                    company, member)
//        let res = (try? context.fetch(req)) ?? []
//        return res.reduce(0) { $0 + $1.amount }
//    }
//    
//    private func sumSettlementsIn(member: Member) -> Double {
//        let name = member.name ?? ""
//        let req = NSFetchRequest<Transaction>(entityName: "Transaction")
//        req.predicate = NSPredicate(format: "company == %@ AND type == 'settlement' AND itemDescription CONTAINS %@",
//                                    company, name)
//        let res = ((try? context.fetch(req)) ?? []).filter { $0.member != member }
//        return res.reduce(0) { $0 + $1.amount }
//    }
//    
//    private func calculateCategorySummaries() -> [CategorySummary] {
//        var map: [String: (inv: Double, ret: Double)] = [:]
//        for tx in allTransactions where tx.type != "settlement" {
//            let cat = (tx.category ?? "").trimmingCharacters(in: .whitespaces)
//            let key = cat.isEmpty ? "Uncategorized" : cat
//            var entry = map[key] ?? (0, 0)
//            if tx.type == "invest" { entry.inv += tx.amount } else { entry.ret += tx.amount }
//            map[key] = entry
//        }
//        return map
//            .map { CategorySummary(category: $0.key, invested: $0.value.inv, returned: $0.value.ret) }
//            .sorted { ($0.invested + $0.returned) > ($1.invested + $1.returned) }
//    }
//    
//    private func applyFilters() {
//        let query = searchQuery.trimmingCharacters(in: .whitespaces).lowercased()
//        
//        filteredTransactions = allTransactions.filter { tx in
//            if typeFilter == 1 && tx.type != "invest" { return false }
//            if typeFilter == 2 && tx.type != "return" { return false }
//            
//            if let from = dateFrom, let date = tx.date, date < from { return false }
//            if let to = dateTo, let date = tx.date, date > to { return false }
//            
//            if !query.isEmpty {
//                let desc = (tx.itemDescription ?? "").lowercased()
//                let member = (tx.member?.name ?? "").lowercased()
//                let cat = (tx.category ?? "").lowercased()
//                if !desc.contains(query) && !member.contains(query) && !cat.contains(query) { return false }
//            }
//            return true
//        }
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
//    private func calculateSettlements(from summaries: [MemberSummary]) -> [Settlement] {
//        guard summaries.count > 1 else { return [] }
//        
//        let totalNet = summaries.reduce(0) { $0 + $1.net }
//        let target = totalNet / Double(summaries.count)
//        
//        var debtors = summaries
//            .map { (member: $0.member, name: $0.name, balance: $0.net - target) }
//            .filter { $0.balance < -0.01 }
//            .map { (member: $0.member, name: $0.name, amount: -$0.balance) }
//            .sorted { $0.amount > $1.amount }
//        
//        var creditors = summaries
//            .map { (member: $0.member, name: $0.name, balance: $0.net - target) }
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
//                result.append(Settlement(fromMember: debtors[dIndex].member,
//                                         toMember: creditors[cIndex].member,
//                                         from: debtors[dIndex].name,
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
//    // MARK: - Confirm Settlement
//    
//    private func confirmMarkSettled(_ settlement: Settlement) {
//        let amt = CurrencyFormatter.format(settlement.amount, showDecimals: true)
//        let alert = UIAlertController(
//            title: "Mark as Settled?",
//            message: "\(settlement.from) gives \(amt) to \(settlement.to).\nThis will be recorded in transaction history.",
//            preferredStyle: .alert
//        )
//        let cancel = UIAlertAction(title: "Cancel", style: .cancel)
//        cancel.setValue(UIColor.systemRed, forKey: "titleTextColor")
//        alert.addAction(cancel)
//        alert.addAction(UIAlertAction(title: "Mark Settled", style: .default) { [weak self] _ in
//            guard let self = self else { return }
//            let tx = Transaction(context: self.context)
//            tx.company = self.company
//            tx.member = settlement.fromMember
//            tx.type = "settlement"
//            tx.amount = settlement.amount
//            tx.date = Date()
//            tx.itemDescription = "Settlement → \(settlement.to)"
//            tx.category = "Settlement"
//            CoreDataManager.save()
//            self.reloadData()
//        })
//        present(alert, animated: true)
//    }
//    
//    // MARK: - Actions
//    
//    @objc private func typeFilterChanged(_ sender: UISegmentedControl) {
//        typeFilter = sender.selectedSegmentIndex
//        applyFilters()
//        tableView.reloadSections(IndexSet(integer: 3), with: .automatic)
//    }
//    
//    @objc private func dateFilterTapped() {
//        let sheet = DateFilterViewController()
//        sheet.initialFrom = dateFrom
//        sheet.initialTo = dateTo
//        sheet.onApply = { [weak self] from, to in
//            guard let self = self else { return }
//            self.dateFrom = from
//            self.dateTo = to
//            self.applyFilters()
//            self.tableView.reloadSections(IndexSet(integer: 3), with: .automatic)
//        }
//        let nav = UINavigationController(rootViewController: sheet)
//        if let sheetPresentation = nav.sheetPresentationController {
//            sheetPresentation.detents = [.medium()]
//        }
//        present(nav, animated: true)
//    }
//    
//    @objc private func emptyAddTapped() {
//        if members.isEmpty {
//            addMemberTapped()
//        } else {
//            addTransactionTapped()
//        }
//    }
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
//    @objc private func addMemberTapped() {
//        let alert = UIAlertController(title: "Add Member", message: nil, preferredStyle: .alert)
//        alert.addTextField { tf in
//            tf.placeholder = "Member name"
//            tf.autocapitalizationType = .words
//            tf.autocorrectionType = .no
//        }
//        let cancel = UIAlertAction(title: "Cancel", style: .cancel)
//        cancel.setValue(UIColor.systemRed, forKey: "titleTextColor")
//        alert.addAction(cancel)
//        alert.addAction(UIAlertAction(title: "Add", style: .default) { [weak self] _ in
//            guard let self = self,
//                  let raw = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespaces),
//                  !raw.isEmpty else { return }
//            
//            let formatted = raw
//                .split(separator: " ")
//                .map { $0.prefix(1).uppercased() + $0.dropFirst() }
//                .joined(separator: " ")
//            
//            let member = Member(context: self.context)
//            member.name = formatted
//            member.company = self.company
//            CoreDataManager.save()
//            self.reloadData()
//        })
//        present(alert, animated: true)
//    }
//    
//    private func editMember(_ member: Member) {
//        let alert = UIAlertController(title: "Edit Member", message: nil, preferredStyle: .alert)
//        alert.addTextField { tf in
//            tf.text = member.name
//            tf.placeholder = "Member name"
//            tf.autocapitalizationType = .words
//            tf.autocorrectionType = .no
//        }
//        let cancel = UIAlertAction(title: "Cancel", style: .cancel)
//        cancel.setValue(UIColor.systemRed, forKey: "titleTextColor")
//        alert.addAction(cancel)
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
//        let cancel = UIAlertAction(title: "Cancel", style: .cancel)
//        cancel.setValue(UIColor.systemRed, forKey: "titleTextColor")
//        alert.addAction(cancel)
//        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
//            guard let self = self else { return }
//            self.context.delete(member)
//            CoreDataManager.save()
//            self.reloadData()
//        })
//        present(alert, animated: true)
//    }
//    
//    private func openMemberTransactions(_ member: Member) {
//        let vc = MemberTransactionsViewController()
//        vc.member = member
//        vc.company = company
//        vc.members = members
//        vc.onChange = { [weak self] in self?.reloadData() }
//        navigationController?.pushViewController(vc, animated: true)
//    }
//    
//    private func openTransactionDetail(_ tx: Transaction) {
//        let vc = TransactionDetailViewController()
//        vc.transaction = tx
//        vc.company = company
//        vc.members = members
//        vc.onChange = { [weak self] in self?.reloadData() }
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
//        })
//        present(alert, animated: true)
//    }
//}
//
//// MARK: - Search Controller
//
//extension CompanyDetailViewController: UISearchResultsUpdating, UISearchBarDelegate {
//    
//    func updateSearchResults(for searchController: UISearchController) {
//        searchQuery = searchController.searchBar.text ?? ""
//        applyFilters()
//        tableView.reloadSections(IndexSet(integer: 3), with: .automatic)
//    }
//    
//    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
//        searchQuery = ""
//        applyFilters()
//        tableView.reloadSections(IndexSet(integer: 3), with: .automatic)
//    }
//}
//
//// MARK: - Table Data Source & Delegate
//
//extension CompanyDetailViewController: UITableViewDataSource, UITableViewDelegate {
//    
//    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
//        if section == 2 { return makeMembersHeader() }
//        if section == 3 { return makeTransactionsHeader() }
//        return nil
//    }
//    
//    private func makeMembersHeader() -> UIView {
//        let container = UIView()
//        
//        let label = UILabel()
//        label.text = "Members (\(members.count))"
//        label.font = .preferredFont(forTextStyle: .footnote)
//        label.textColor = .secondaryLabel
//        label.translatesAutoresizingMaskIntoConstraints = false
//        
//        let addButton = UIButton(type: .system)
//        addButton.setImage(UIImage(systemName: "plus.circle.fill"), for: .normal)
//        addButton.tintColor = .systemBlue
//        addButton.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.15)
//        addButton.layer.cornerRadius = 16
//        addButton.setPreferredSymbolConfiguration(
//            UIImage.SymbolConfiguration(pointSize: 16, weight: .semibold),
//            forImageIn: .normal
//        )
//        addButton.translatesAutoresizingMaskIntoConstraints = false
//        addButton.addTarget(self, action: #selector(addMemberTapped), for: .touchUpInside)
//        
//        container.addSubview(label)
//        container.addSubview(addButton)
//        
//        NSLayoutConstraint.activate([
//            container.heightAnchor.constraint(equalToConstant: 44),
//            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
//            label.centerYAnchor.constraint(equalTo: container.centerYAnchor, constant: 4),
//            addButton.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
//            addButton.centerYAnchor.constraint(equalTo: label.centerYAnchor),
//            addButton.widthAnchor.constraint(equalToConstant: 32),
//            addButton.heightAnchor.constraint(equalToConstant: 32)
//        ])
//        
//        return container
//    }
//    
//    private func makeTransactionsHeader() -> UIView {
//        let container = UIView()
//        
//        let topRow = UIView()
//        topRow.translatesAutoresizingMaskIntoConstraints = false
//        
//        let label = UILabel()
//        label.text = "Transactions (\(filteredTransactions.count))"
//        label.font = .preferredFont(forTextStyle: .footnote)
//        label.textColor = .secondaryLabel
//        label.translatesAutoresizingMaskIntoConstraints = false
//        
//        let dateButton = UIButton(type: .system)
//        dateButton.setTitle(dateFilterTitle(), for: .normal)
//        dateButton.titleLabel?.font = .systemFont(ofSize: 13, weight: .medium)
//        dateButton.setImage(UIImage(systemName: "calendar"), for: .normal)
//        dateButton.tintColor = .systemBlue
//        dateButton.semanticContentAttribute = .forceRightToLeft
//        dateButton.translatesAutoresizingMaskIntoConstraints = false
//        dateButton.addTarget(self, action: #selector(dateFilterTapped), for: .touchUpInside)
//        
//        topRow.addSubview(label)
//        topRow.addSubview(dateButton)
//        NSLayoutConstraint.activate([
//            label.leadingAnchor.constraint(equalTo: topRow.leadingAnchor, constant: 20),
//            label.centerYAnchor.constraint(equalTo: topRow.centerYAnchor),
//            dateButton.trailingAnchor.constraint(equalTo: topRow.trailingAnchor, constant: -16),
//            dateButton.centerYAnchor.constraint(equalTo: topRow.centerYAnchor)
//        ])
//        
//        let seg = UISegmentedControl(items: ["All", "Invest", "Return"])
//        seg.selectedSegmentIndex = typeFilter
//        seg.translatesAutoresizingMaskIntoConstraints = false
//        seg.addTarget(self, action: #selector(typeFilterChanged(_:)), for: .valueChanged)
//        
//        container.addSubview(topRow)
//        container.addSubview(seg)
//        
//        NSLayoutConstraint.activate([
//            topRow.topAnchor.constraint(equalTo: container.topAnchor, constant: 4),
//            topRow.leadingAnchor.constraint(equalTo: container.leadingAnchor),
//            topRow.trailingAnchor.constraint(equalTo: container.trailingAnchor),
//            topRow.heightAnchor.constraint(equalToConstant: 32),
//            
//            seg.topAnchor.constraint(equalTo: topRow.bottomAnchor, constant: 8),
//            seg.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
//            seg.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
//            seg.heightAnchor.constraint(equalToConstant: 32),
//            seg.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -8)
//        ])
//        
//        return container
//    }
//    
//    private func dateFilterTitle() -> String {
//        if dateFrom == nil && dateTo == nil { return "All Dates" }
//        let df = DateFormatter()
//        df.dateStyle = .short
//        if let from = dateFrom, let to = dateTo {
//            return "\(df.string(from: from)) – \(df.string(from: to))"
//        } else if let from = dateFrom {
//            return "From \(df.string(from: from))"
//        } else if let to = dateTo {
//            return "Until \(df.string(from: to))"
//        }
//        return "All Dates"
//    }
//    
//    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
//        if section == 2 { return 44 }
//        return UITableView.automaticDimension
//    }
//    
//    // Sections: 0 = Totals, 1 = Settlement, 2 = Members, 3 = Transactions, 4 = Categories
//    func numberOfSections(in tableView: UITableView) -> Int { 5 }
//    
//    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        switch section {
//        case 0: return 1
//        case 1: return settlements.isEmpty ? 1 : settlements.count
//        case 2: return members.isEmpty ? 1 : memberSummaries.count
//        case 3: return filteredTransactions.isEmpty ? 1 : filteredTransactions.count
//        case 4: return categorySummaries.isEmpty ? 1 : categorySummaries.count
//        default: return 0
//        }
//    }
//    
//    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
//        switch section {
//        case 1: return "Partnership Balance"
//        case 4: return "By Category"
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
//                cell.onMarkSettled = { [weak self] in
//                    self?.confirmMarkSettled(s)
//                }
//                cell.showSettleButton(true)
//            }
//            cell.selectionStyle = .none
//            return cell
//            
//        case 2:
//            if members.isEmpty {
//                let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
//                cell.textLabel?.textColor = .secondaryLabel
//                cell.textLabel?.text = "No members yet. Tap here or + above to add one."
//                cell.selectionStyle = .default
//                return cell
//            }
//            let cell = tableView.dequeueReusableCell(withIdentifier: MemberStatCell.reuseID, for: indexPath) as! MemberStatCell
//            let s = memberSummaries[indexPath.row]
//            cell.configure(name: s.name, invested: s.invested, returned: s.returned, net: s.net)
//            cell.accessoryType = .detailButton
//            cell.selectionStyle = .none
//            return cell
//            
//        case 3:
//            if filteredTransactions.isEmpty {
//                let hasFilter = !searchQuery.isEmpty || typeFilter != 0 || dateFrom != nil || dateTo != nil
//                if hasFilter {
//                    let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
//                    cell.textLabel?.text = "No transactions match your filter."
//                    cell.textLabel?.textColor = .secondaryLabel
//                    cell.selectionStyle = .none
//                    return cell
//                }
//                let cell = tableView.dequeueReusableCell(withIdentifier: EmptyTransactionsCell.reuseID, for: indexPath) as! EmptyTransactionsCell
//                cell.configure(
//                    title: "No Transactions Yet",
//                    subtitle: members.isEmpty
//                    ? "Add a member first, then record an\ninvestment or return."
//                    : "Record your first investment or return\nfor this company.",
//                    buttonTitle: members.isEmpty ? "Add Member" : "Add First Transaction",
//                    onTap: { [weak self] in self?.emptyAddTapped() }
//                )
//                return cell
//            }
//            let cell = tableView.dequeueReusableCell(withIdentifier: TransactionCell.reuseID, for: indexPath) as! TransactionCell
//            cell.configure(with: filteredTransactions[indexPath.row])
//            cell.accessoryType = .disclosureIndicator
//            return cell
//            
//        case 4:
//            if categorySummaries.isEmpty {
//                let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
//                cell.textLabel?.text = "No category data yet."
//                cell.textLabel?.textColor = .secondaryLabel
//                cell.selectionStyle = .none
//                return cell
//            }
//            let cell = tableView.dequeueReusableCell(withIdentifier: CategoryStatCell.reuseID, for: indexPath) as! CategoryStatCell
//            let s = categorySummaries[indexPath.row]
//            cell.configure(category: s.category, invested: s.invested, returned: s.returned)
//            cell.selectionStyle = .none
//            return cell
//            
//        default:
//            return UITableViewCell()
//        }
//    }
//    
//    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        if indexPath.section == 2 {
//            if members.isEmpty {
//                addMemberTapped()
//            }
//        } else if indexPath.section == 3, !filteredTransactions.isEmpty {
//            openTransactionDetail(filteredTransactions[indexPath.row])
//        }
//    }
//    
//    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
//        if indexPath.section == 2 { return !members.isEmpty }
//        if indexPath.section == 3 { return !filteredTransactions.isEmpty }
//        return false
//    }
//    
//    func tableView(_ tableView: UITableView,
//                   commit editingStyle: UITableViewCell.EditingStyle,
//                   forRowAt indexPath: IndexPath) {
//        guard editingStyle == .delete else { return }
//        if indexPath.section == 3 {
//            deleteTransaction(filteredTransactions[indexPath.row])
//        }
//    }
//    
//    func tableView(_ tableView: UITableView,
//                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath)
//    -> UISwipeActionsConfiguration? {
//        guard indexPath.section == 2, !members.isEmpty else { return nil }
//        
//        let member = memberSummaries[indexPath.row].member
//        
//        let delete = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, completion in
//            self?.confirmDeleteMember(member)
//            completion(true)
//        }
//        delete.image = UIImage(systemName: "trash")?.withTintColor(.white, renderingMode: .alwaysOriginal)
//        
//        let edit = UIContextualAction(style: .normal, title: "Edit") { [weak self] _, _, completion in
//            self?.editMember(member)
//            completion(true)
//        }
//        edit.backgroundColor = .systemGray
//        edit.image = UIImage(systemName: "pencil")?.withTintColor(.white, renderingMode: .alwaysOriginal)
//        
//        let details = UIContextualAction(style: .normal, title: "Details") { [weak self] _, _, completion in
//            self?.openMemberTransactions(member)
//            completion(true)
//        }
//        details.backgroundColor = .systemBlue
//        details.image = UIImage(systemName: "info.circle")?.withTintColor(.white, renderingMode: .alwaysOriginal)
//        
//        let config = UISwipeActionsConfiguration(actions: [delete, edit, details])
//        config.performsFirstActionWithFullSwipe = false
//        return config
//    }
//}
//
//// MARK: - Empty Transactions Cell
//
//class EmptyTransactionsCell: UITableViewCell {
//    
//    static let reuseID = "EmptyTransactionsCell"
//    
//    private let iconView = UIImageView()
//    private let titleLabel = UILabel()
//    private let subtitleLabel = UILabel()
//    private let addButton = UIButton()
//    private var onTap: (() -> Void)?
//    
//    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
//        super.init(style: style, reuseIdentifier: reuseIdentifier)
//        selectionStyle = .none
//        
//        iconView.image = UIImage(systemName: "tray.and.arrow.down",
//                                 withConfiguration: UIImage.SymbolConfiguration(pointSize: 44, weight: .regular))
//        iconView.tintColor = .tertiaryLabel
//        iconView.contentMode = .scaleAspectFit
//        iconView.translatesAutoresizingMaskIntoConstraints = false
//        
//        titleLabel.font = .preferredFont(forTextStyle: .headline)
//        titleLabel.textColor = .label
//        titleLabel.textAlignment = .center
//        titleLabel.numberOfLines = 0
//        
//        subtitleLabel.font = .preferredFont(forTextStyle: .subheadline)
//        subtitleLabel.textColor = .secondaryLabel
//        subtitleLabel.textAlignment = .center
//        subtitleLabel.numberOfLines = 0
//        
//        var config = UIButton.Configuration.filled()
//        config.image = UIImage(systemName: "plus")
//        config.imagePadding = 8
//        config.cornerStyle = .large
//        config.baseBackgroundColor = .systemBlue
//        config.baseForegroundColor = .white
//        config.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 22, bottom: 12, trailing: 22)
//        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
//            var out = incoming
//            out.font = .preferredFont(forTextStyle: .subheadline)
//            return out
//        }
//        addButton.configuration = config
//        addButton.translatesAutoresizingMaskIntoConstraints = false
//        addButton.addTarget(self, action: #selector(addTapped), for: .touchUpInside)
//        
//        let stack = UIStackView(arrangedSubviews: [iconView, titleLabel, subtitleLabel, addButton])
//        stack.axis = .vertical
//        stack.alignment = .center
//        stack.spacing = 8
//        stack.setCustomSpacing(16, after: subtitleLabel)
//        stack.translatesAutoresizingMaskIntoConstraints = false
//        
//        contentView.addSubview(stack)
//        NSLayoutConstraint.activate([
//            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 28),
//            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -28),
//            stack.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
//            stack.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
//            
//            iconView.widthAnchor.constraint(equalToConstant: 56),
//            iconView.heightAnchor.constraint(equalToConstant: 56),
//            addButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 200)
//        ])
//    }
//    
//    required init?(coder: NSCoder) { fatalError() }
//    
//    func configure(title: String, subtitle: String, buttonTitle: String, onTap: @escaping () -> Void) {
//        titleLabel.text = title
//        subtitleLabel.text = subtitle
//        addButton.configuration?.title = buttonTitle
//        self.onTap = onTap
//    }
//    
//    @objc private func addTapped() {
//        onTap?()
//    }
//}
//
//// MARK: - Date Filter Sheet
//
//class DateFilterViewController: UIViewController {
//    
//    var initialFrom: Date?
//    var initialTo: Date?
//    var onApply: ((Date?, Date?) -> Void)?
//    
//    private let fromPicker = UIDatePicker()
//    private let toPicker = UIDatePicker()
//    private let fromSwitch = UISwitch()
//    private let toSwitch = UISwitch()
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        title = "Date Range"
//        view.backgroundColor = .systemGroupedBackground
//        navigationItem.largeTitleDisplayMode = .never
//        
//        navigationItem.leftBarButtonItem = UIBarButtonItem(
//            barButtonSystemItem: .cancel, target: self, action: #selector(cancel))
//        navigationItem.rightBarButtonItem = UIBarButtonItem(
//            title: "Reset", style: .plain, target: self, action: #selector(reset))
//        
//        [fromPicker, toPicker].forEach {
//            $0.datePickerMode = .date
//            $0.preferredDatePickerStyle = .compact
//        }
//        
//        let now = Date()
//        fromPicker.date = initialFrom ?? Calendar.current.date(byAdding: .month, value: -1, to: now) ?? now
//        toPicker.date = initialTo ?? now
//        fromSwitch.isOn = initialFrom != nil
//        toSwitch.isOn = initialTo != nil
//        
//        let fromRow = makeRow(title: "From", toggle: fromSwitch, picker: fromPicker)
//        let toRow = makeRow(title: "To", toggle: toSwitch, picker: toPicker)
//        
//        var config = UIButton.Configuration.filled()
//        config.title = "Apply Filter"
//        config.cornerStyle = .large
//        config.baseBackgroundColor = .systemBlue
//        config.baseForegroundColor = .white
//        config.contentInsets = NSDirectionalEdgeInsets(top: 14, leading: 24, bottom: 14, trailing: 24)
//        let apply = UIButton(configuration: config)
//        apply.translatesAutoresizingMaskIntoConstraints = false
//        apply.addTarget(self, action: #selector(applyTapped), for: .touchUpInside)
//        
//        let stack = UIStackView(arrangedSubviews: [fromRow, toRow])
//        stack.axis = .vertical
//        stack.spacing = 12
//        stack.translatesAutoresizingMaskIntoConstraints = false
//        
//        view.addSubview(stack)
//        view.addSubview(apply)
//        
//        NSLayoutConstraint.activate([
//            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
//            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
//            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
//            
//            apply.topAnchor.constraint(equalTo: stack.bottomAnchor, constant: 32),
//            apply.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
//            apply.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
//            apply.heightAnchor.constraint(equalToConstant: 50)
//        ])
//    }
//    
//    private func makeRow(title: String, toggle: UISwitch, picker: UIDatePicker) -> UIView {
//        let container = UIView()
//        container.backgroundColor = .secondarySystemGroupedBackground
//        container.layer.cornerRadius = 10
//        
//        let label = UILabel()
//        label.text = title
//        label.font = .preferredFont(forTextStyle: .body)
//        label.translatesAutoresizingMaskIntoConstraints = false
//        
//        toggle.translatesAutoresizingMaskIntoConstraints = false
//        picker.translatesAutoresizingMaskIntoConstraints = false
//        picker.isEnabled = toggle.isOn
//        toggle.addAction(UIAction { _ in picker.isEnabled = toggle.isOn }, for: .valueChanged)
//        
//        container.addSubview(label)
//        container.addSubview(toggle)
//        container.addSubview(picker)
//        
//        NSLayoutConstraint.activate([
//            container.heightAnchor.constraint(equalToConstant: 56),
//            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
//            label.centerYAnchor.constraint(equalTo: container.centerYAnchor),
//            
//            toggle.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
//            toggle.centerYAnchor.constraint(equalTo: container.centerYAnchor),
//            
//            picker.trailingAnchor.constraint(equalTo: toggle.leadingAnchor, constant: -12),
//            picker.centerYAnchor.constraint(equalTo: container.centerYAnchor)
//        ])
//        
//        return container
//    }
//    
//    @objc private func cancel() {
//        dismiss(animated: true)
//    }
//    
//    @objc private func reset() {
//        onApply?(nil, nil)
//        dismiss(animated: true)
//    }
//    
//    @objc private func applyTapped() {
//        let from = fromSwitch.isOn ? fromPicker.date : nil
//        var to = toSwitch.isOn ? toPicker.date : nil
//        if let toDate = to {
//            to = Calendar.current.date(bySettingHour: 23, minute: 59, second: 59, of: toDate)
//        }
//        onApply?(from, to)
//        dismiss(animated: true)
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
//    private let settleButton = UIButton(type: .system)
//    
//    var onMarkSettled: (() -> Void)?
//    
//    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
//        super.init(style: style, reuseIdentifier: reuseIdentifier)
//        
//        // Icon — fixed size, vertically centered, never squished
//        iconLabel.font = .systemFont(ofSize: 22)
//        iconLabel.text = "⚖️"
//        iconLabel.textAlignment = .center
//        iconLabel.translatesAutoresizingMaskIntoConstraints = false
//        iconLabel.widthAnchor.constraint(equalToConstant: 32).isActive = true
//        iconLabel.heightAnchor.constraint(equalToConstant: 32).isActive = true
//        iconLabel.setContentHuggingPriority(.required, for: .horizontal)
//        iconLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
//        
//        // Title — line 1: "Ali should give Bilal"
//        titleLabel.font = .preferredFont(forTextStyle: .subheadline)
//        titleLabel.numberOfLines = 0
//        titleLabel.textColor = .label
//        
//        // Amount — line 2: "Rs. 12,500" in red bold
//        amountLabel.font = .systemFont(ofSize: 16, weight: .bold)
//        amountLabel.textColor = .systemRed
//        amountLabel.numberOfLines = 1
//        
//        let textStack = UIStackView(arrangedSubviews: [titleLabel, amountLabel])
//        textStack.axis = .vertical
//        textStack.spacing = 4
//        textStack.alignment = .leading
//        textStack.translatesAutoresizingMaskIntoConstraints = false
//        
//        // Tick button — right side
//        settleButton.setImage(UIImage(systemName: "checkmark.circle.fill"), for: .normal)
//        settleButton.tintColor = .systemGreen
//        settleButton.translatesAutoresizingMaskIntoConstraints = false
//        settleButton.widthAnchor.constraint(equalToConstant: 30).isActive = true
//        settleButton.heightAnchor.constraint(equalToConstant: 30).isActive = true
//        settleButton.setContentHuggingPriority(.required, for: .horizontal)
//        settleButton.setContentCompressionResistancePriority(.required, for: .horizontal)
//        settleButton.addTarget(self, action: #selector(settleTapped), for: .touchUpInside)
//        settleButton.isHidden = true
//        
//        let row = UIStackView(arrangedSubviews: [iconLabel, textStack, settleButton])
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
//        let attr = NSMutableAttributedString(string: from,
//                                             attributes: [.font: UIFont.preferredFont(forTextStyle: .headline)])
//        attr.append(NSAttributedString(string: " should give ",
//                                       attributes: [.font: UIFont.preferredFont(forTextStyle: .subheadline),
//                                                    .foregroundColor: UIColor.secondaryLabel]))
//        attr.append(NSAttributedString(string: to,
//                                       attributes: [.font: UIFont.preferredFont(forTextStyle: .headline)]))
//        titleLabel.attributedText = attr
//        
//        amountLabel.text = CurrencyFormatter.format(amount, showDecimals: true)
//        amountLabel.textColor = .systemRed
//        
//        iconLabel.text = "⚖️"
//        iconLabel.isHidden = false
//        amountLabel.isHidden = false
//    }
//    
//    func configureSettled() {
//        iconLabel.text = "✅"
//        iconLabel.isHidden = false
//        titleLabel.attributedText = nil
//        titleLabel.text = "All members are settled equally."
//        titleLabel.textColor = .systemGreen
//        amountLabel.text = ""
//        amountLabel.isHidden = true
//        settleButton.isHidden = true
//    }
//    
//    func showSettleButton(_ show: Bool) {
//        settleButton.isHidden = !show
//    }
//    
//    @objc private func settleTapped() {
//        onMarkSettled?()
//    }
//}
//
//// MARK: - Summary Cell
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
//        investedValue.text = CurrencyFormatter.format(invested, showDecimals: true)
//        returnedValue.text = CurrencyFormatter.format(returned, showDecimals: true)
//        let net = invested - returned
//        netLabel.text = "Net Balance: \(CurrencyFormatter.formatSigned(net, showDecimals: true))"
//        netLabel.textColor = net >= 0 ? .systemBlue : .systemRed
//    }
//}
//
//// MARK: - Member Stat Cell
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
//    func configure(name: String, invested: Double, returned: Double, net: Double) {
//        nameLabel.text = name
//        let inv = CurrencyFormatter.format(invested, showDecimals: true)
//        let ret = CurrencyFormatter.format(returned, showDecimals: true)
//        detailLabel.text = "In: \(inv)  ·  Out: \(ret)  ·  Net: \(CurrencyFormatter.formatSigned(net, showDecimals: true))"
//    }
//}
//
//// MARK: - Transaction Cell
//
//class TransactionCell: UITableViewCell {
//    static let reuseID = "TransactionCell"
//    
//    private let titleLabel = UILabel()
//    private let subtitleLabel = UILabel()
//    private let badgeLabel = UILabel()
//    private let dateLabel = UILabel()
//    private let receiptIcon = UIImageView()
//    
//    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
//        super.init(style: style, reuseIdentifier: reuseIdentifier)
//        
//        badgeLabel.font = .systemFont(ofSize: 12, weight: .bold)
//        badgeLabel.textAlignment = .center
//        badgeLabel.layer.cornerRadius = 4
//        badgeLabel.layer.masksToBounds = true
//        badgeLabel.setContentHuggingPriority(.required, for: .horizontal)
//        badgeLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
//        
//        titleLabel.font = .preferredFont(forTextStyle: .body)
//        titleLabel.numberOfLines = 1
//        
//        subtitleLabel.font = .preferredFont(forTextStyle: .caption1)
//        subtitleLabel.textColor = .secondaryLabel
//        subtitleLabel.numberOfLines = 0
//        subtitleLabel.lineBreakMode = .byWordWrapping
//        
//        dateLabel.font = .preferredFont(forTextStyle: .caption1)
//        dateLabel.textColor = .secondaryLabel
//        dateLabel.textAlignment = .right
//        dateLabel.setContentHuggingPriority(.required, for: .horizontal)
//        dateLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
//        dateLabel.translatesAutoresizingMaskIntoConstraints = false
//        
//        receiptIcon.image = UIImage(systemName: "photo")
//        receiptIcon.tintColor = .tertiaryLabel
//        receiptIcon.contentMode = .scaleAspectFit
//        receiptIcon.setContentHuggingPriority(.required, for: .horizontal)
//        receiptIcon.setContentCompressionResistancePriority(.required, for: .horizontal)
//        receiptIcon.isHidden = true
//        
//        let titleRow = UIStackView(arrangedSubviews: [titleLabel, receiptIcon])
//        titleRow.axis = .horizontal
//        titleRow.alignment = .center
//        titleRow.spacing = 6
//        
//        let topRow = UIStackView(arrangedSubviews: [subtitleLabel, dateLabel])
//        topRow.axis = .horizontal
//        topRow.alignment = .top
//        topRow.spacing = 8
//        
//        let textStack = UIStackView(arrangedSubviews: [titleRow, topRow])
//        textStack.axis = .vertical
//        textStack.spacing = 4
//        
//        let row = UIStackView(arrangedSubviews: [badgeLabel, textStack])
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
//            row.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
//            badgeLabel.widthAnchor.constraint(equalToConstant: 52),
//            receiptIcon.widthAnchor.constraint(equalToConstant: 16),
//            receiptIcon.heightAnchor.constraint(equalToConstant: 16)
//        ])
//    }
//    
//    required init?(coder: NSCoder) { fatalError() }
//    
//    func configure(with tx: Transaction) {
//        let isInvest = tx.type == "invest"
//        let isSettlement = tx.type == "settlement"
//        
//        if isSettlement {
//            badgeLabel.text = "SETTLE"
//            badgeLabel.backgroundColor = UIColor.systemOrange.withAlphaComponent(0.18)
//            badgeLabel.textColor = .systemOrange
//        } else {
//            badgeLabel.text = isInvest ? "IN" : "OUT"
//            badgeLabel.backgroundColor = isInvest
//            ? UIColor.systemBlue.withAlphaComponent(0.15)
//            : UIColor.systemGreen.withAlphaComponent(0.15)
//            badgeLabel.textColor = isInvest ? .systemBlue : .systemGreen
//        }
//        
//        let amt = CurrencyFormatter.format(tx.amount, showDecimals: true)
//        let memberName = tx.member?.name ?? "Unknown"
//        titleLabel.text = "\(amt)  ·  \(memberName)"
//        
//        let df = DateFormatter()
//        df.dateStyle = .medium
//        dateLabel.text = df.string(from: tx.date ?? Date())
//        
//        let desc = (tx.itemDescription ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
//        let cat = (tx.category ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
//        
//        var parts: [String] = []
//        if !cat.isEmpty { parts.append("[\(cat)]") }
//        if !desc.isEmpty { parts.append(desc) }
//        
//        if parts.isEmpty {
//            subtitleLabel.text = "No description"
//            subtitleLabel.textColor = .tertiaryLabel
//        } else {
//            subtitleLabel.text = parts.joined(separator: "  ")
//            subtitleLabel.textColor = .secondaryLabel
//        }
//        
//        subtitleLabel.isHidden = false
//        receiptIcon.isHidden = (tx.imageData == nil)
//    }
//}
//
//class CategoryStatCell: UITableViewCell {
//    static let reuseID = "CategoryStatCell"
//    private let nameLabel = UILabel()
//    private let detailLabel = UILabel()
//    
//    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
//        super.init(style: style, reuseIdentifier: reuseIdentifier)
//        nameLabel.font = .preferredFont(forTextStyle: .headline)
//        detailLabel.font = .preferredFont(forTextStyle: .subheadline)
//        detailLabel.textColor = .secondaryLabel
//        let stack = UIStackView(arrangedSubviews: [nameLabel, detailLabel])
//        stack.axis = .vertical
//        stack.spacing = 4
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
//    func configure(category: String, invested: Double, returned: Double) {
//        nameLabel.text = category
//        detailLabel.text = "In: \(CurrencyFormatter.format(invested, showDecimals: true))  ·  Out: \(CurrencyFormatter.format(returned, showDecimals: true))"
//    }
//}

import UIKit
import CoreData

class CompanyDetailViewController: UIViewController {
    
    private let context = CoreDataManager.context
    var company: Company!
    
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    
    private var members: [Member] = []
    private var allTransactions: [Transaction] = []
    private var filteredTransactions: [Transaction] = []
    private var memberSummaries: [MemberSummary] = []
    private var totalInvested: Double = 0
    private var totalReturned: Double = 0
    private var settlements: [Settlement] = []
    
    // Filter state
    private let searchController = UISearchController(searchResultsController: nil)
    private var searchQuery: String = ""
    private var typeFilter: Int = 0 // 0 = All, 1 = Invest, 2 = Return
    private var dateFrom: Date?
    private var dateTo: Date?
    
    struct MemberSummary {
        let member: Member
        let name: String
        let invested: Double
        let returned: Double
        let settledOut: Double
        let settledIn: Double
        var net: Double { invested - returned + settledOut - settledIn }
    }
    
    struct Settlement {
        let fromMember: Member
        let toMember: Member
        let from: String
        let to: String
        let amount: Double
    }
    
    private var categorySummaries: [CategorySummary] = []
    
    struct CategorySummary {
        let category: String
        let invested: Double
        let returned: Double
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = company.name
        view.backgroundColor = .systemGroupedBackground
        navigationItem.largeTitleDisplayMode = .never
        
        // + Add Transaction
        let addButton = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addTransactionTapped)
        )
        
        // Share button
        let shareMenu = UIMenu(children: [
            UIAction(title: "Export CSV", image: UIImage(systemName: "tablecells")) { [weak self] _ in
                self?.exportCSV()
            },
            UIAction(title: "Export PDF Summary", image: UIImage(systemName: "doc.richtext")) { [weak self] _ in
                self?.exportPDF()
            }
        ])
        let shareButton = UIBarButtonItem(
            image: UIImage(systemName: "square.and.arrow.up"),
            menu: shareMenu
        )
        let chartsButton = UIBarButtonItem(
            image: UIImage(systemName: "chart.bar.xaxis"),
            style: .plain,
            target: self,
            action: #selector(openChartsTapped)
        )
        
        // ⋯ Menu button
//        let menu = UIMenu(children: [
//            UIAction(title: "Edit Company", image: UIImage(systemName: "pencil")) { [weak self] _ in
//                self?.editCompanyTapped()
//            },
//            UIAction(title: "Delete Company", image: UIImage(systemName: "trash"),
//                     attributes: .destructive) { [weak self] _ in
//                         self?.deleteCompanyTapped()
//                     }
//        ])
//        let menuButton = UIBarButtonItem(image: UIImage(systemName: "ellipsis.circle"), menu: menu)
        
        navigationItem.rightBarButtonItems = [addButton, shareButton, chartsButton]
        
        // Search controller
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search description, member, or category"
        searchController.searchBar.delegate = self
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = true
        definesPresentationContext = true
        
        // Table view
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.register(SummaryCell.self, forCellReuseIdentifier: SummaryCell.reuseID)
        tableView.register(SettlementCell.self, forCellReuseIdentifier: SettlementCell.reuseID)
        tableView.register(MemberStatCell.self, forCellReuseIdentifier: MemberStatCell.reuseID)
        tableView.register(TransactionCell.self, forCellReuseIdentifier: TransactionCell.reuseID)
        tableView.register(EmptyTransactionsCell.self, forCellReuseIdentifier: EmptyTransactionsCell.reuseID)
        tableView.register(CategoryStatCell.self, forCellReuseIdentifier: CategoryStatCell.reuseID)
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 70
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.sectionHeaderTopPadding = 0
        tableView.keyboardDismissMode = .onDrag
        
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    @objc private func openChartsTapped() {
        let vc = CompanyChartsViewController()
        vc.company = company
        navigationController?.pushViewController(vc, animated: true)
    }
    
    private func exportCSV() {
        guard let url = CompanyExporter.generateCSV(
            company: company,
            transactions: filteredTransactions.isEmpty ? allTransactions : filteredTransactions,
            on: self
        ) else { return }
        
        let activity = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        if let popover = activity.popoverPresentationController {
            popover.barButtonItem = navigationItem.rightBarButtonItems?.first(where: {
                $0.image == UIImage(systemName: "square.and.arrow.up")
            })
        }
        present(activity, animated: true)
    }
    
    private func exportPDF() {
        let memberTuples = memberSummaries.map {
            (name: $0.name, invested: $0.invested, returned: $0.returned)
        }
        let settlementTuples = settlements.map {
            (from: $0.from, to: $0.to, amount: $0.amount)
        }
        
        guard let url = CompanyExporter.generatePDF(
            company: company,
            members: memberTuples,
            settlements: settlementTuples,
            totalInvested: totalInvested,
            totalReturned: totalReturned,
            transactions: allTransactions
        ) else {
            let alert = UIAlertController(title: "Export Failed",
                                          message: "Could not generate PDF.",
                                          preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        
        let activity = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        if let popover = activity.popoverPresentationController {
            popover.barButtonItem = navigationItem.rightBarButtonItems?.first(where: {
                $0.image == UIImage(systemName: "square.and.arrow.up")
            })
        }
        present(activity, animated: true)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadData()
    }
    
//    @objc private func editCompanyTapped() {
//        let editVC = EditCompanyViewController()
//        editVC.company = company
//        editVC.onSave = { [weak self] in
//            guard let self = self else { return }
//            self.title = self.company.name
//            self.reloadData()
//        }
//        present(UINavigationController(rootViewController: editVC), animated: true)
//    }
    
//    @objc private func deleteCompanyTapped() {
//        let alert = UIAlertController(
//            title: "Delete \(company.name ?? "Company")?",
//            message: "All members and transactions for this company will be removed.",
//            preferredStyle: .alert
//        )
//        let cancel = UIAlertAction(title: "Cancel", style: .cancel)
//        cancel.setValue(UIColor.systemRed, forKey: "titleTextColor")
//        alert.addAction(cancel)
//        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
//            guard let self = self else { return }
//            self.context.delete(self.company)
//            CoreDataManager.save()
//            self.navigationController?.popViewController(animated: true)
//        })
//        present(alert, animated: true)
//    }
    
    // MARK: - Data
    
    private func reloadData() {
        members = (company.members as? Set<Member> ?? [])
            .sorted { ($0.name ?? "") < ($1.name ?? "") }
        
        allTransactions = (company.transactions as? Set<Transaction> ?? [])
            .sorted { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }
        
        memberSummaries = members.map { member in
            let invested = sumAmount(type: "invest", member: member)
            let returned = sumAmount(type: "return", member: member)
            let settledOut = sumSettlementsOut(member: member)
            let settledIn = sumSettlementsIn(member: member)
            return MemberSummary(member: member,
                                 name: member.name ?? "-",
                                 invested: invested,
                                 returned: returned,
                                 settledOut: settledOut,
                                 settledIn: settledIn)
        }
        
        totalInvested = sumAmount(type: "invest", member: nil)
        totalReturned = sumAmount(type: "return", member: nil)
        
        settlements = calculateSettlements(from: memberSummaries)
        categorySummaries = calculateCategorySummaries()
        
        applyFilters()
        tableView.reloadData()
    }
    
    private func sumSettlementsOut(member: Member) -> Double {
        let req = NSFetchRequest<Transaction>(entityName: "Transaction")
        req.predicate = NSPredicate(format: "company == %@ AND member == %@ AND type == 'settlement'",
                                    company, member)
        let res = (try? context.fetch(req)) ?? []
        return res.reduce(0) { $0 + $1.amount }
    }
    
    private func sumSettlementsIn(member: Member) -> Double {
        let name = member.name ?? ""
        let req = NSFetchRequest<Transaction>(entityName: "Transaction")
        req.predicate = NSPredicate(format: "company == %@ AND type == 'settlement' AND itemDescription CONTAINS %@",
                                    company, name)
        let res = ((try? context.fetch(req)) ?? []).filter { $0.member != member }
        return res.reduce(0) { $0 + $1.amount }
    }
    
    private func calculateCategorySummaries() -> [CategorySummary] {
        var map: [String: (inv: Double, ret: Double)] = [:]
        for tx in allTransactions where tx.type != "settlement" {
            let cat = (tx.category ?? "").trimmingCharacters(in: .whitespaces)
            let key = cat.isEmpty ? "Uncategorized" : cat
            var entry = map[key] ?? (0, 0)
            if tx.type == "invest" { entry.inv += tx.amount } else { entry.ret += tx.amount }
            map[key] = entry
        }
        return map
            .map { CategorySummary(category: $0.key, invested: $0.value.inv, returned: $0.value.ret) }
            .sorted { ($0.invested + $0.returned) > ($1.invested + $1.returned) }
    }
    
    private func applyFilters() {
        let query = searchQuery.trimmingCharacters(in: .whitespaces).lowercased()
        
        filteredTransactions = allTransactions.filter { tx in
            if typeFilter == 1 && tx.type != "invest" { return false }
            if typeFilter == 2 && tx.type != "return" { return false }
            
            if let from = dateFrom, let date = tx.date, date < from { return false }
            if let to = dateTo, let date = tx.date, date > to { return false }
            
            if !query.isEmpty {
                let desc = (tx.itemDescription ?? "").lowercased()
                let member = (tx.member?.name ?? "").lowercased()
                let cat = (tx.category ?? "").lowercased()
                if !desc.contains(query) && !member.contains(query) && !cat.contains(query) { return false }
            }
            return true
        }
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
            .map { (member: $0.member, name: $0.name, balance: $0.net - target) }
            .filter { $0.balance < -0.01 }
            .map { (member: $0.member, name: $0.name, amount: -$0.balance) }
            .sorted { $0.amount > $1.amount }
        
        var creditors = summaries
            .map { (member: $0.member, name: $0.name, balance: $0.net - target) }
            .filter { $0.balance > 0.01 }
            .sorted { $0.balance > $1.balance }
        
        var result: [Settlement] = []
        var dIndex = 0
        var cIndex = 0
        
        while dIndex < debtors.count && cIndex < creditors.count {
            let pay = min(debtors[dIndex].amount, creditors[cIndex].balance)
            if pay > 0.01 {
                result.append(Settlement(fromMember: debtors[dIndex].member,
                                         toMember: creditors[cIndex].member,
                                         from: debtors[dIndex].name,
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
    
    // MARK: - Confirm Settlement
    
    private func confirmMarkSettled(_ settlement: Settlement) {
        let amt = CurrencyFormatter.format(settlement.amount, showDecimals: true)
        let alert = UIAlertController(
            title: "Mark as Settled?",
            message: "\(settlement.from) gives \(amt) to \(settlement.to).\nThis will be recorded in transaction history.",
            preferredStyle: .alert
        )
        let cancel = UIAlertAction(title: "Cancel", style: .cancel)
        cancel.setValue(UIColor.systemRed, forKey: "titleTextColor")
        alert.addAction(cancel)
        alert.addAction(UIAlertAction(title: "Mark Settled", style: .default) { [weak self] _ in
            guard let self = self else { return }
            let tx = Transaction(context: self.context)
            tx.company = self.company
            tx.member = settlement.fromMember
            tx.type = "settlement"
            tx.amount = settlement.amount
            tx.date = Date()
            tx.itemDescription = "Settlement → \(settlement.to)"
            tx.category = "Settlement"
            CoreDataManager.save()
            self.reloadData()
        })
        present(alert, animated: true)
    }
    
    // MARK: - Actions
    
    @objc private func typeFilterChanged(_ sender: UISegmentedControl) {
        typeFilter = sender.selectedSegmentIndex
        applyFilters()
        tableView.reloadSections(IndexSet(integer: 3), with: .automatic)
    }
    
    @objc private func dateFilterTapped() {
        let sheet = DateFilterViewController()
        sheet.initialFrom = dateFrom
        sheet.initialTo = dateTo
        sheet.onApply = { [weak self] from, to in
            guard let self = self else { return }
            self.dateFrom = from
            self.dateTo = to
            self.applyFilters()
            self.tableView.reloadSections(IndexSet(integer: 3), with: .automatic)
        }
        let nav = UINavigationController(rootViewController: sheet)
        if let sheetPresentation = nav.sheetPresentationController {
            sheetPresentation.detents = [.medium()]
        }
        present(nav, animated: true)
    }
    
    @objc private func emptyAddTapped() {
        if members.isEmpty {
            addMemberTapped()
        } else {
            addTransactionTapped()
        }
    }
    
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
    
    @objc private func addMemberTapped() {
        let alert = UIAlertController(title: "Add Member", message: nil, preferredStyle: .alert)
        alert.addTextField { tf in
            tf.placeholder = "Member name"
            tf.autocapitalizationType = .words
            tf.autocorrectionType = .no
        }
        let cancel = UIAlertAction(title: "Cancel", style: .cancel)
        cancel.setValue(UIColor.systemRed, forKey: "titleTextColor")
        alert.addAction(cancel)
        alert.addAction(UIAlertAction(title: "Add", style: .default) { [weak self] _ in
            guard let self = self,
                  let raw = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespaces),
                  !raw.isEmpty else { return }
            
            let formatted = raw
                .split(separator: " ")
                .map { $0.prefix(1).uppercased() + $0.dropFirst() }
                .joined(separator: " ")
            
            let member = Member(context: self.context)
            member.name = formatted
            member.company = self.company
            CoreDataManager.save()
            self.reloadData()
        })
        present(alert, animated: true)
    }
    
    private func editMember(_ member: Member) {
        let alert = UIAlertController(title: "Edit Member", message: nil, preferredStyle: .alert)
        alert.addTextField { tf in
            tf.text = member.name
            tf.placeholder = "Member name"
            tf.autocapitalizationType = .words
            tf.autocorrectionType = .no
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
    
    private func openMemberTransactions(_ member: Member) {
        let vc = MemberTransactionsViewController()
        vc.member = member
        vc.company = company
        vc.members = members
        vc.onChange = { [weak self] in self?.reloadData() }
        navigationController?.pushViewController(vc, animated: true)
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

// MARK: - Search Controller

extension CompanyDetailViewController: UISearchResultsUpdating, UISearchBarDelegate {
    
    func updateSearchResults(for searchController: UISearchController) {
        searchQuery = searchController.searchBar.text ?? ""
        applyFilters()
        tableView.reloadSections(IndexSet(integer: 3), with: .automatic)
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchQuery = ""
        applyFilters()
        tableView.reloadSections(IndexSet(integer: 3), with: .automatic)
    }
}

// MARK: - Table Data Source & Delegate

extension CompanyDetailViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if section == 2 { return makeMembersHeader() }
        if section == 3 { return makeTransactionsHeader() }
        return nil
    }
    
    private func makeMembersHeader() -> UIView {
        let container = UIView()
        
        let label = UILabel()
        label.text = "Members (\(members.count))"
        label.font = .rounded(size: 18, weight: .bold, style: .headline)
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        
        let addButton = UIButton(type: .system)
        addButton.setImage(UIImage(systemName: "plus.circle.fill"), for: .normal)
        addButton.tintColor = .systemBlue
        addButton.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.15)
        addButton.layer.cornerRadius = 16
        addButton.setPreferredSymbolConfiguration(
            UIImage.SymbolConfiguration(pointSize: 16, weight: .semibold),
            forImageIn: .normal
        )
        addButton.translatesAutoresizingMaskIntoConstraints = false
        addButton.addTarget(self, action: #selector(addMemberTapped), for: .touchUpInside)
        
        container.addSubview(label)
        container.addSubview(addButton)
        
        NSLayoutConstraint.activate([
            container.heightAnchor.constraint(equalToConstant: 44),
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            label.centerYAnchor.constraint(equalTo: container.centerYAnchor, constant: 4),
            addButton.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            addButton.centerYAnchor.constraint(equalTo: label.centerYAnchor),
            addButton.widthAnchor.constraint(equalToConstant: 32),
            addButton.heightAnchor.constraint(equalToConstant: 32)
        ])
        
        return container
    }
    
    private func makeTransactionsHeader() -> UIView {
        let container = UIView()
        
        let topRow = UIView()
        topRow.translatesAutoresizingMaskIntoConstraints = false
        
        let label = UILabel()
        label.text = "Transactions (\(filteredTransactions.count))"
        label.font = .rounded(size: 18, weight: .bold, style: .headline)
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        
        let dateButton = UIButton(type: .system)
        var dateConfig = UIButton.Configuration.tinted()
        dateConfig.title = dateFilterTitle()
        dateConfig.image = UIImage(systemName: "calendar",
                                   withConfiguration: UIImage.SymbolConfiguration(pointSize: 12, weight: .semibold))
        dateConfig.imagePlacement = .trailing
        dateConfig.imagePadding = 6
        dateConfig.cornerStyle = .capsule
        dateConfig.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12)
        dateConfig.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var out = incoming
            out.font = .systemFont(ofSize: 13, weight: .semibold)
            return out
        }
        dateButton.configuration = dateConfig
        dateButton.translatesAutoresizingMaskIntoConstraints = false
        dateButton.addTarget(self, action: #selector(dateFilterTapped), for: .touchUpInside)
        
        topRow.addSubview(label)
        topRow.addSubview(dateButton)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: topRow.leadingAnchor, constant: 20),
            label.centerYAnchor.constraint(equalTo: topRow.centerYAnchor),
            dateButton.trailingAnchor.constraint(equalTo: topRow.trailingAnchor, constant: -16),
            dateButton.centerYAnchor.constraint(equalTo: topRow.centerYAnchor)
        ])
        
        let seg = UISegmentedControl(items: ["All", "Invest", "Return"])
        seg.selectedSegmentIndex = typeFilter
        seg.translatesAutoresizingMaskIntoConstraints = false
        seg.addTarget(self, action: #selector(typeFilterChanged(_:)), for: .valueChanged)
        
        container.addSubview(topRow)
        container.addSubview(seg)
        
        NSLayoutConstraint.activate([
            topRow.topAnchor.constraint(equalTo: container.topAnchor, constant: 4),
            topRow.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            topRow.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            topRow.heightAnchor.constraint(equalToConstant: 32),
            
            seg.topAnchor.constraint(equalTo: topRow.bottomAnchor, constant: 8),
            seg.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            seg.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
            seg.heightAnchor.constraint(equalToConstant: 32),
            seg.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -8)
        ])
        
        return container
    }
    
    private func dateFilterTitle() -> String {
        if dateFrom == nil && dateTo == nil { return "All Dates" }
        let df = DateFormatter()
        df.dateStyle = .short
        if let from = dateFrom, let to = dateTo {
            return "\(df.string(from: from)) – \(df.string(from: to))"
        } else if let from = dateFrom {
            return "From \(df.string(from: from))"
        } else if let to = dateTo {
            return "Until \(df.string(from: to))"
        }
        return "All Dates"
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 2 { return 44 }
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int) {
        guard section == 1 || section == 4,
              let header = view as? UITableViewHeaderFooterView else { return }
        var content = UIListContentConfiguration.groupedHeader()
        content.text = self.tableView(tableView, titleForHeaderInSection: section)
        content.textProperties.font = .rounded(size: 18, weight: .bold, style: .headline)
        content.textProperties.color = .label
        content.textProperties.transform = .none
        header.contentConfiguration = content
    }
    
    // Sections: 0 = Totals, 1 = Settlement, 2 = Members, 3 = Transactions, 4 = Categories
    func numberOfSections(in tableView: UITableView) -> Int { 5 }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0: return 1
        case 1: return settlements.isEmpty ? 1 : settlements.count
        case 2: return members.isEmpty ? 1 : memberSummaries.count
        case 3: return filteredTransactions.isEmpty ? 1 : filteredTransactions.count
        case 4: return categorySummaries.isEmpty ? 1 : categorySummaries.count
        default: return 0
        }
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch section {
        case 1: return "Partnership Balance"
        case 4: return "By Category"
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
                cell.onMarkSettled = { [weak self] in
                    self?.confirmMarkSettled(s)
                }
                cell.showSettleButton(true)
            }
            cell.selectionStyle = .none
            return cell
            
        case 2:
            if members.isEmpty {
                let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
                cell.textLabel?.textColor = .secondaryLabel
                cell.textLabel?.text = "No members yet. Tap here or + above to add one."
                cell.selectionStyle = .default
                return cell
            }
            let cell = tableView.dequeueReusableCell(withIdentifier: MemberStatCell.reuseID, for: indexPath) as! MemberStatCell
            let s = memberSummaries[indexPath.row]
            cell.configure(name: s.name, invested: s.invested, returned: s.returned, net: s.net)
            cell.accessoryType = .detailButton
            cell.selectionStyle = .none
            return cell
            
        case 3:
            if filteredTransactions.isEmpty {
                let hasFilter = !searchQuery.isEmpty || typeFilter != 0 || dateFrom != nil || dateTo != nil
                if hasFilter {
                    let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
                    cell.textLabel?.text = "No transactions match your filter."
                    cell.textLabel?.textColor = .secondaryLabel
                    cell.selectionStyle = .none
                    return cell
                }
                let cell = tableView.dequeueReusableCell(withIdentifier: EmptyTransactionsCell.reuseID, for: indexPath) as! EmptyTransactionsCell
                cell.configure(
                    title: "No Transactions Yet",
                    subtitle: members.isEmpty
                    ? "Add a member first, then record an\ninvestment or return."
                    : "Record your first investment or return\nfor this company.",
                    buttonTitle: members.isEmpty ? "Add Member" : "Add First Transaction",
                    onTap: { [weak self] in self?.emptyAddTapped() }
                )
                return cell
            }
            let cell = tableView.dequeueReusableCell(withIdentifier: TransactionCell.reuseID, for: indexPath) as! TransactionCell
            cell.configure(with: filteredTransactions[indexPath.row])
            cell.accessoryType = .disclosureIndicator
            return cell
            
        case 4:
            if categorySummaries.isEmpty {
                let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
                cell.textLabel?.text = "No category data yet."
                cell.textLabel?.textColor = .secondaryLabel
                cell.selectionStyle = .none
                return cell
            }
            let cell = tableView.dequeueReusableCell(withIdentifier: CategoryStatCell.reuseID, for: indexPath) as! CategoryStatCell
            let s = categorySummaries[indexPath.row]
            cell.configure(category: s.category, invested: s.invested, returned: s.returned)
            cell.selectionStyle = .none
            return cell
            
        default:
            return UITableViewCell()
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 2 {
            if members.isEmpty {
                addMemberTapped()
            }
        } else if indexPath.section == 3, !filteredTransactions.isEmpty {
            openTransactionDetail(filteredTransactions[indexPath.row])
        }
    }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        if indexPath.section == 2 { return !members.isEmpty }
        if indexPath.section == 3 { return !filteredTransactions.isEmpty }
        return false
    }
    
    func tableView(_ tableView: UITableView,
                   commit editingStyle: UITableViewCell.EditingStyle,
                   forRowAt indexPath: IndexPath) {
        guard editingStyle == .delete else { return }
        if indexPath.section == 3 {
            deleteTransaction(filteredTransactions[indexPath.row])
        }
    }
    
    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath)
    -> UISwipeActionsConfiguration? {
        guard indexPath.section == 2, !members.isEmpty else { return nil }
        
        let member = memberSummaries[indexPath.row].member
        
        let delete = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, completion in
            self?.confirmDeleteMember(member)
            completion(true)
        }
        delete.image = UIImage(systemName: "trash")?.withTintColor(.white, renderingMode: .alwaysOriginal)
        
        let edit = UIContextualAction(style: .normal, title: "Edit") { [weak self] _, _, completion in
            self?.editMember(member)
            completion(true)
        }
        edit.backgroundColor = .systemGray
        edit.image = UIImage(systemName: "pencil")?.withTintColor(.white, renderingMode: .alwaysOriginal)
        
        let details = UIContextualAction(style: .normal, title: "Details") { [weak self] _, _, completion in
            self?.openMemberTransactions(member)
            completion(true)
        }
        details.backgroundColor = .systemBlue
        details.image = UIImage(systemName: "info.circle")?.withTintColor(.white, renderingMode: .alwaysOriginal)
        
        let config = UISwipeActionsConfiguration(actions: [delete, edit, details])
        config.performsFirstActionWithFullSwipe = false
        return config
    }
}

// MARK: - Empty Transactions Cell

class EmptyTransactionsCell: UITableViewCell {
    
    static let reuseID = "EmptyTransactionsCell"
    
    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let addButton = UIButton()
    private var onTap: (() -> Void)?
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        
        iconView.image = UIImage(systemName: "tray.and.arrow.down",
                                 withConfiguration: UIImage.SymbolConfiguration(pointSize: 34, weight: .medium))
        iconView.tintColor = .systemBlue
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false
        
        titleLabel.font = .preferredFont(forTextStyle: .headline)
        titleLabel.textColor = .label
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        
        subtitleLabel.font = .preferredFont(forTextStyle: .subheadline)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0
        
        var config = UIButton.Configuration.filled()
        config.image = UIImage(systemName: "plus")
        config.imagePadding = 8
        config.cornerStyle = .capsule
        config.baseBackgroundColor = .systemBlue
        config.baseForegroundColor = .white
        config.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 22, bottom: 12, trailing: 22)
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var out = incoming
            out.font = .preferredFont(forTextStyle: .subheadline)
            return out
        }
        addButton.configuration = config
        addButton.translatesAutoresizingMaskIntoConstraints = false
        addButton.addTarget(self, action: #selector(addTapped), for: .touchUpInside)
        
        let iconBackground = UIView()
        iconBackground.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.12)
        iconBackground.layer.cornerRadius = 44
        iconBackground.translatesAutoresizingMaskIntoConstraints = false
        iconBackground.addSubview(iconView)
        
        let stack = UIStackView(arrangedSubviews: [iconBackground, titleLabel, subtitleLabel, addButton])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 8
        stack.setCustomSpacing(16, after: iconBackground)
        stack.setCustomSpacing(20, after: subtitleLabel)
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 28),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -28),
            stack.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
            
            iconBackground.widthAnchor.constraint(equalToConstant: 88),
            iconBackground.heightAnchor.constraint(equalToConstant: 88),
            iconView.centerXAnchor.constraint(equalTo: iconBackground.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: iconBackground.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 56),
            iconView.heightAnchor.constraint(equalToConstant: 56),
            addButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 200)
        ])
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    func configure(title: String, subtitle: String, buttonTitle: String, onTap: @escaping () -> Void) {
        titleLabel.text = title
        subtitleLabel.text = subtitle
        addButton.configuration?.title = buttonTitle
        self.onTap = onTap
    }
    
    @objc private func addTapped() {
        onTap?()
    }
}

// MARK: - Date Filter Sheet

class DateFilterViewController: UIViewController {
    
    var initialFrom: Date?
    var initialTo: Date?
    var onApply: ((Date?, Date?) -> Void)?
    
    private let fromPicker = UIDatePicker()
    private let toPicker = UIDatePicker()
    private let fromSwitch = UISwitch()
    private let toSwitch = UISwitch()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Date Range"
        view.backgroundColor = .systemGroupedBackground
        navigationItem.largeTitleDisplayMode = .never
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel, target: self, action: #selector(cancel))
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Reset", style: .plain, target: self, action: #selector(reset))
        
        [fromPicker, toPicker].forEach {
            $0.datePickerMode = .date
            $0.preferredDatePickerStyle = .compact
        }
        
        let now = Date()
        fromPicker.date = initialFrom ?? Calendar.current.date(byAdding: .month, value: -1, to: now) ?? now
        toPicker.date = initialTo ?? now
        fromSwitch.isOn = initialFrom != nil
        toSwitch.isOn = initialTo != nil
        
        let fromRow = makeRow(title: "From", toggle: fromSwitch, picker: fromPicker)
        let toRow = makeRow(title: "To", toggle: toSwitch, picker: toPicker)
        
        var config = UIButton.Configuration.filled()
        config.title = "Apply Filter"
        config.cornerStyle = .capsule
        config.baseBackgroundColor = .systemBlue
        config.baseForegroundColor = .white
        config.contentInsets = NSDirectionalEdgeInsets(top: 14, leading: 24, bottom: 14, trailing: 24)
        let apply = UIButton(configuration: config)
        apply.translatesAutoresizingMaskIntoConstraints = false
        apply.addTarget(self, action: #selector(applyTapped), for: .touchUpInside)
        
        let stack = UIStackView(arrangedSubviews: [fromRow, toRow])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(stack)
        view.addSubview(apply)
        
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            apply.topAnchor.constraint(equalTo: stack.bottomAnchor, constant: 32),
            apply.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            apply.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            apply.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    private func makeRow(title: String, toggle: UISwitch, picker: UIDatePicker) -> UIView {
        let container = UIView()
        container.backgroundColor = .secondarySystemGroupedBackground
        container.layer.cornerRadius = 16
        container.layer.cornerCurve = .continuous
        
        let label = UILabel()
        label.text = title
        label.font = .preferredFont(forTextStyle: .body)
        label.translatesAutoresizingMaskIntoConstraints = false
        
        toggle.translatesAutoresizingMaskIntoConstraints = false
        picker.translatesAutoresizingMaskIntoConstraints = false
        picker.isEnabled = toggle.isOn
        toggle.addAction(UIAction { _ in picker.isEnabled = toggle.isOn }, for: .valueChanged)
        
        container.addSubview(label)
        container.addSubview(toggle)
        container.addSubview(picker)
        
        NSLayoutConstraint.activate([
            container.heightAnchor.constraint(equalToConstant: 56),
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            label.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            
            toggle.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            toggle.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            
            picker.trailingAnchor.constraint(equalTo: toggle.leadingAnchor, constant: -12),
            picker.centerYAnchor.constraint(equalTo: container.centerYAnchor)
        ])
        
        return container
    }
    
    @objc private func cancel() {
        dismiss(animated: true)
    }
    
    @objc private func reset() {
        onApply?(nil, nil)
        dismiss(animated: true)
    }
    
    @objc private func applyTapped() {
        let from = fromSwitch.isOn ? fromPicker.date : nil
        var to = toSwitch.isOn ? toPicker.date : nil
        if let toDate = to {
            to = Calendar.current.date(bySettingHour: 23, minute: 59, second: 59, of: toDate)
        }
        onApply?(from, to)
        dismiss(animated: true)
    }
}

// MARK: - Settlement Cell

class SettlementCell: UITableViewCell {
    
    static let reuseID = "SettlementCell"
    
    private let iconView = UIImageView()
    private let iconBackground = UIView()
    private let titleLabel = UILabel()
    private let amountLabel = UILabel()
    private let settleButton = UIButton(type: .system)
    
    var onMarkSettled: (() -> Void)?
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        // Icon in a tinted tile
        iconView.contentMode = .center
        iconView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconBackground.layer.cornerRadius = 12
        iconBackground.layer.cornerCurve = .continuous
        iconBackground.translatesAutoresizingMaskIntoConstraints = false
        iconBackground.addSubview(iconView)
        NSLayoutConstraint.activate([
            iconBackground.widthAnchor.constraint(equalToConstant: 44),
            iconBackground.heightAnchor.constraint(equalToConstant: 44),
            iconView.centerXAnchor.constraint(equalTo: iconBackground.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: iconBackground.centerYAnchor)
        ])
        
        // Title — line 1: "Ali should give Bilal"
        titleLabel.font = .preferredFont(forTextStyle: .subheadline)
        titleLabel.numberOfLines = 0
        titleLabel.textColor = .label
        
        // Amount — line 2: "Rs. 12,500" in red bold
        amountLabel.font = .rounded(size: 18, weight: .bold, style: .headline)
        amountLabel.textColor = .systemRed
        amountLabel.numberOfLines = 1
        
        let textStack = UIStackView(arrangedSubviews: [titleLabel, amountLabel])
        textStack.axis = .vertical
        textStack.spacing = 4
        textStack.alignment = .leading
        textStack.translatesAutoresizingMaskIntoConstraints = false
        
        // Settle button on the right
        var settleConfig = UIButton.Configuration.tinted()
        settleConfig.title = "Settle"
        settleConfig.cornerStyle = .capsule
        settleConfig.baseBackgroundColor = .systemGreen
        settleConfig.baseForegroundColor = .systemGreen
        settleConfig.contentInsets = NSDirectionalEdgeInsets(top: 7, leading: 14, bottom: 7, trailing: 14)
        settleButton.configuration = settleConfig
        settleButton.translatesAutoresizingMaskIntoConstraints = false
        settleButton.setContentHuggingPriority(.required, for: .horizontal)
        settleButton.setContentCompressionResistancePriority(.required, for: .horizontal)
        settleButton.addTarget(self, action: #selector(settleTapped), for: .touchUpInside)
        settleButton.isHidden = true
        
        let row = UIStackView(arrangedSubviews: [iconBackground, textStack, settleButton])
        row.axis = .horizontal
        row.spacing = 12
        row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(row)
        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            row.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
            row.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 14),
            row.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -14)
        ])
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    private func setIcon(_ name: String, color: UIColor) {
        iconView.image = UIImage(systemName: name)
        iconView.tintColor = color
        iconBackground.backgroundColor = color.withAlphaComponent(0.14)
    }
    
    func configure(from: String, to: String, amount: Double) {
        let attr = NSMutableAttributedString(string: from,
                                             attributes: [.font: UIFont.preferredFont(forTextStyle: .headline)])
        attr.append(NSAttributedString(string: " should give ",
                                       attributes: [.font: UIFont.preferredFont(forTextStyle: .subheadline),
                                                    .foregroundColor: UIColor.secondaryLabel]))
        attr.append(NSAttributedString(string: to,
                                       attributes: [.font: UIFont.preferredFont(forTextStyle: .headline)]))
        titleLabel.textColor = .label
        titleLabel.attributedText = attr
        
        amountLabel.text = CurrencyFormatter.format(amount, showDecimals: true)
        amountLabel.textColor = .systemRed
        
        setIcon("arrow.left.arrow.right", color: .systemOrange)
        amountLabel.isHidden = false
    }
    
    func configureSettled() {
        setIcon("checkmark.seal.fill", color: .systemGreen)
        titleLabel.attributedText = nil
        titleLabel.text = "All members are settled equally."
        titleLabel.textColor = .systemGreen
        amountLabel.text = ""
        amountLabel.isHidden = true
        settleButton.isHidden = true
    }
    
    func showSettleButton(_ show: Bool) {
        settleButton.isHidden = !show
    }
    
    @objc private func settleTapped() {
        onMarkSettled?()
    }
}

// MARK: - Summary Cell

class SummaryCell: UITableViewCell {
    static let reuseID = "SummaryCell"
    private let netTitle = UILabel()
    private let netLabel = UILabel()
    private let investedValue = UILabel()
    private let returnedValue = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        
        netTitle.text = "NET BALANCE"
        netTitle.font = .preferredFont(forTextStyle: .caption1)
        netTitle.textColor = .secondaryLabel
        netTitle.textAlignment = .center
        
        netLabel.font = .rounded(size: 34, weight: .bold, style: .largeTitle)
        netLabel.textAlignment = .center
        netLabel.adjustsFontSizeToFitWidth = true
        netLabel.minimumScaleFactor = 0.5
        
        let tiles = UIStackView(arrangedSubviews: [
            makeTile(title: "Total Invested", icon: "arrow.up.right", color: .systemBlue, valueLabel: investedValue),
            makeTile(title: "Total Return", icon: "arrow.down.left", color: .systemGreen, valueLabel: returnedValue)
        ])
        tiles.distribution = .fillEqually
        tiles.spacing = 10
        
        let main = UIStackView(arrangedSubviews: [netTitle, netLabel, tiles])
        main.axis = .vertical
        main.spacing = 4
        main.setCustomSpacing(18, after: netLabel)
        main.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(main)
        NSLayoutConstraint.activate([
            main.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),
            main.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -14),
            main.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 18),
            main.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -14)
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
    
    private func makeTile(title: String, icon: String, color: UIColor, valueLabel: UILabel) -> UIView {
        let iconView = UIImageView(image: UIImage(
            systemName: icon,
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 11, weight: .bold)
        ))
        iconView.tintColor = color
        iconView.setContentHuggingPriority(.required, for: .horizontal)
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .preferredFont(forTextStyle: .caption1)
        titleLabel.textColor = .secondaryLabel
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.7
        
        let titleRow = UIStackView(arrangedSubviews: [iconView, titleLabel])
        titleRow.spacing = 5
        titleRow.alignment = .center
        
        valueLabel.font = .rounded(size: 18, weight: .bold, style: .headline)
        valueLabel.textColor = color
        valueLabel.adjustsFontSizeToFitWidth = true
        valueLabel.minimumScaleFactor = 0.5
        
        let stack = UIStackView(arrangedSubviews: [titleRow, valueLabel])
        stack.axis = .vertical
        stack.spacing = 6
        stack.isLayoutMarginsRelativeArrangement = true
        stack.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 12)
        stack.backgroundColor = color.withAlphaComponent(0.10)
        stack.layer.cornerRadius = 14
        stack.layer.cornerCurve = .continuous
        return stack
    }
    
    func configure(invested: Double, returned: Double) {
        investedValue.text = CurrencyFormatter.format(invested, showDecimals: true)
        returnedValue.text = CurrencyFormatter.format(returned, showDecimals: true)
        let net = invested - returned
        netLabel.text = CurrencyFormatter.formatSigned(net, showDecimals: true)
        netLabel.textColor = net >= 0 ? .systemBlue : .systemRed
    }
}

// MARK: - Member Stat Cell

class MemberStatCell: UITableViewCell {
    static let reuseID = "MemberStatCell"
    private let avatar = DetailAvatarLabel()
    private let nameLabel = UILabel()
    private let inValue = UILabel()
    private let outValue = UILabel()
    private let netValue = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        nameLabel.font = .rounded(size: 17, weight: .semibold, style: .headline)
        nameLabel.numberOfLines = 2
        
        let header = UIStackView(arrangedSubviews: [avatar, nameLabel])
        header.spacing = 12
        header.alignment = .center
        
        let stats = UIStackView(arrangedSubviews: [
            makeColumn(title: "In", valueLabel: inValue),
            makeColumn(title: "Out", valueLabel: outValue),
            makeColumn(title: "Net", valueLabel: netValue)
        ])
        stats.distribution = .fillEqually
        stats.spacing = 8
        
        let stack = UIStackView(arrangedSubviews: [header, stats])
        stack.axis = .vertical
        stack.spacing = 12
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
    
    private func makeColumn(title: String, valueLabel: UILabel) -> UIStackView {
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .preferredFont(forTextStyle: .caption1)
        titleLabel.textColor = .secondaryLabel
        
        valueLabel.font = .rounded(size: 15, weight: .semibold, style: .subheadline)
        valueLabel.adjustsFontSizeToFitWidth = true
        valueLabel.minimumScaleFactor = 0.5
        
        let stack = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        stack.axis = .vertical
        stack.spacing = 3
        return stack
    }
    
    func configure(name: String, invested: Double, returned: Double, net: Double) {
        nameLabel.text = name
        avatar.configure(name: name)
        inValue.text = CurrencyFormatter.format(invested, showDecimals: true)
        outValue.text = CurrencyFormatter.format(returned, showDecimals: true)
        netValue.text = CurrencyFormatter.formatSigned(net, showDecimals: true)
    }
}

// MARK: - Transaction Cell

class TransactionCell: UITableViewCell {
    static let reuseID = "TransactionCell"
    
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let amountLabel = UILabel()
    private let badgeLabel = UILabel()
    private let dateLabel = UILabel()
    private let receiptIcon = UIImageView()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        badgeLabel.font = .rounded(size: 11, weight: .bold, style: .caption2)
        badgeLabel.textAlignment = .center
        badgeLabel.adjustsFontSizeToFitWidth = true
        badgeLabel.layer.cornerRadius = 12
        badgeLabel.layer.cornerCurve = .continuous
        badgeLabel.layer.masksToBounds = true
        
        titleLabel.font = .rounded(size: 16, weight: .semibold, style: .body)
        titleLabel.numberOfLines = 1
        
        amountLabel.font = .rounded(size: 16, weight: .bold, style: .body)
        amountLabel.textAlignment = .right
        amountLabel.setContentHuggingPriority(.required, for: .horizontal)
        amountLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        
        subtitleLabel.font = .preferredFont(forTextStyle: .caption1)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.numberOfLines = 0
        subtitleLabel.lineBreakMode = .byWordWrapping
        
        dateLabel.font = .preferredFont(forTextStyle: .caption2)
        dateLabel.textColor = .tertiaryLabel
        dateLabel.textAlignment = .right
        dateLabel.setContentHuggingPriority(.required, for: .horizontal)
        dateLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        
        receiptIcon.image = UIImage(systemName: "photo")
        receiptIcon.tintColor = .tertiaryLabel
        receiptIcon.contentMode = .scaleAspectFit
        receiptIcon.isHidden = true
        
        // Spacer keeps the receipt icon next to the name
        let spacer = UIView()
        spacer.setContentHuggingPriority(UILayoutPriority(1), for: .horizontal)
        
        let titleRow = UIStackView(arrangedSubviews: [titleLabel, receiptIcon, spacer, amountLabel])
        titleRow.alignment = .center
        titleRow.spacing = 6
        
        let bottomRow = UIStackView(arrangedSubviews: [subtitleLabel, dateLabel])
        bottomRow.alignment = .top
        bottomRow.spacing = 8
        
        let textStack = UIStackView(arrangedSubviews: [titleRow, bottomRow])
        textStack.axis = .vertical
        textStack.spacing = 4
        
        let row = UIStackView(arrangedSubviews: [badgeLabel, textStack])
        row.spacing = 12
        row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(row)
        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            row.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
            row.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            row.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),
            badgeLabel.widthAnchor.constraint(equalToConstant: 48),
            badgeLabel.heightAnchor.constraint(equalToConstant: 40),
            receiptIcon.widthAnchor.constraint(equalToConstant: 16),
            receiptIcon.heightAnchor.constraint(equalToConstant: 16)
        ])
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    func configure(with tx: Transaction) {
        let isInvest = tx.type == "invest"
        let isSettlement = tx.type == "settlement"
        let color: UIColor = isSettlement ? .systemOrange : (isInvest ? .systemBlue : .systemGreen)
        
        badgeLabel.text = isSettlement ? "SETTLE" : (isInvest ? "IN" : "OUT")
        badgeLabel.backgroundColor = color.withAlphaComponent(0.15)
        badgeLabel.textColor = color
        
        amountLabel.text = CurrencyFormatter.format(tx.amount, showDecimals: true)
        amountLabel.textColor = color
        titleLabel.text = tx.member?.name ?? "Unknown"
        
        let df = DateFormatter()
        df.dateStyle = .medium
        dateLabel.text = df.string(from: tx.date ?? Date())
        
        let desc = (tx.itemDescription ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let cat = (tx.category ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        
        var parts: [String] = []
        if !cat.isEmpty { parts.append("[\(cat)]") }
        if !desc.isEmpty { parts.append(desc) }
        
        if parts.isEmpty {
            subtitleLabel.text = "No description"
            subtitleLabel.textColor = .tertiaryLabel
        } else {
            subtitleLabel.text = parts.joined(separator: "  ")
            subtitleLabel.textColor = .secondaryLabel
        }
        
        subtitleLabel.isHidden = false
        receiptIcon.isHidden = (tx.imageData == nil)
    }
}

// MARK: - Category Cell

class CategoryStatCell: UITableViewCell {
    static let reuseID = "CategoryStatCell"
    private let nameLabel = UILabel()
    private let detailLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        nameLabel.font = .rounded(size: 16, weight: .semibold, style: .headline)
        detailLabel.font = .preferredFont(forTextStyle: .subheadline)
        detailLabel.numberOfLines = 0
        
        let iconView = UIImageView(image: UIImage(
            systemName: "tag.fill",
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 15, weight: .semibold)
        ))
        iconView.tintColor = .systemIndigo
        iconView.contentMode = .center
        iconView.backgroundColor = UIColor.systemIndigo.withAlphaComponent(0.14)
        iconView.layer.cornerRadius = 12
        iconView.layer.cornerCurve = .continuous
        
        let textStack = UIStackView(arrangedSubviews: [nameLabel, detailLabel])
        textStack.axis = .vertical
        textStack.spacing = 4
        
        let row = UIStackView(arrangedSubviews: [iconView, textStack])
        row.spacing = 12
        row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(row)
        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            row.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
            row.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            row.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),
            iconView.widthAnchor.constraint(equalToConstant: 40),
            iconView.heightAnchor.constraint(equalToConstant: 40)
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
    
    func configure(category: String, invested: Double, returned: Double) {
        nameLabel.text = category
        let text = NSMutableAttributedString(
            string: "In: \(CurrencyFormatter.format(invested, showDecimals: true))",
            attributes: [.foregroundColor: UIColor.systemBlue])
        text.append(NSAttributedString(string: "  ·  ",
                                       attributes: [.foregroundColor: UIColor.tertiaryLabel]))
        text.append(NSAttributedString(
            string: "Out: \(CurrencyFormatter.format(returned, showDecimals: true))",
            attributes: [.foregroundColor: UIColor.systemGreen]))
        detailLabel.attributedText = text
    }
}

// MARK: - Private Helpers

private final class DetailAvatarLabel: UILabel {
    override init(frame: CGRect) {
        super.init(frame: frame)
        font = .rounded(size: 15, weight: .bold, style: .subheadline)
        textAlignment = .center
        adjustsFontSizeToFitWidth = true
        layer.cornerRadius = 12
        layer.cornerCurve = .continuous
        clipsToBounds = true
        translatesAutoresizingMaskIntoConstraints = false
        widthAnchor.constraint(equalToConstant: 40).isActive = true
        heightAnchor.constraint(equalToConstant: 40).isActive = true
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    func configure(name: String) {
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
        text = initials.isEmpty ? "?" : initials
        textColor = color
        backgroundColor = color.withAlphaComponent(0.14)
    }
}

private extension UIFont {
    static func rounded(size: CGFloat, weight: UIFont.Weight, style: UIFont.TextStyle) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: weight)
        let font = base.fontDescriptor.withDesign(.rounded)
            .map { UIFont(descriptor: $0, size: size) } ?? base
        return UIFontMetrics(forTextStyle: style).scaledFont(for: font)
    }
}
