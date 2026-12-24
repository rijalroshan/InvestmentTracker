//
//  ViewController.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 23/12/2026.
//

//import UIKit
//import CoreData
//
//class CompanyListViewController: UIViewController {
//    
//    private let context = CoreDataManager.context
//    private var companies: [Company] = []
//    
//    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
//    
//    // MARK: - Empty State Views
//    
//    private let emptyStateView: UIView = {
//        let v = UIView()
//        v.translatesAutoresizingMaskIntoConstraints = false
//        v.isHidden = true
//        return v
//    }()
//    
//    private let emptyIconView: UIImageView = {
//        let iv = UIImageView()
//        let config = UIImage.SymbolConfiguration(pointSize: 56, weight: .regular)
//        iv.image = UIImage(systemName: "building.2.crop.circle", withConfiguration: config)
//        iv.tintColor = .tertiaryLabel
//        iv.contentMode = .scaleAspectFit
//        iv.translatesAutoresizingMaskIntoConstraints = false
//        return iv
//    }()
//    
//    private let emptyTitleLabel: UILabel = {
//        let l = UILabel()
//        l.text = "No Companies Yet"
//        l.font = .preferredFont(forTextStyle: .title3)
//        l.textColor = .label
//        l.textAlignment = .center
//        return l
//    }()
//    
//    private let emptySubtitleLabel: UILabel = {
//        let l = UILabel()
//        l.text = "Add your first company to start\ntracking investments and partners."
//        l.font = .preferredFont(forTextStyle: .subheadline)
//        l.textColor = .secondaryLabel
//        l.textAlignment = .center
//        l.numberOfLines = 0
//        return l
//    }()
//    
//    private let emptyAddButton: UIButton = {
//        var config = UIButton.Configuration.filled()
//        config.title = "Add Company"
//        config.image = UIImage(systemName: "plus")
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
//    // MARK: - Lifecycle
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        view.backgroundColor = .systemBackground
//        
//        title = "Companies"
//        navigationController?.navigationBar.prefersLargeTitles = true
//        navigationItem.largeTitleDisplayMode = .always
//        
//        navigationItem.rightBarButtonItem = UIBarButtonItem(
//            barButtonSystemItem: .add,
//            target: self,
//            action: #selector(addCompanyTapped)
//        )
//        
//        setupTableView()
//        setupEmptyState()
//    }
//    
//    override func viewWillAppear(_ animated: Bool) {
//        super.viewWillAppear(animated)
//        fetchCompanies()
//    }
//    
//    // MARK: - Setup
//    
//    private func setupTableView() {
//        tableView.dataSource = self
//        tableView.delegate = self
//        tableView.register(CompanyCell.self, forCellReuseIdentifier: CompanyCell.reuseID)
//        tableView.rowHeight = UITableView.automaticDimension
//        tableView.estimatedRowHeight = 70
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
//    private func setupEmptyState() {
//        let stack = UIStackView(arrangedSubviews: [
//            emptyIconView,
//            emptyTitleLabel,
//            emptySubtitleLabel,
//            emptyAddButton
//        ])
//        stack.axis = .vertical
//        stack.alignment = .center
//        stack.spacing = 12
//        stack.setCustomSpacing(24, after: emptySubtitleLabel)
//        stack.translatesAutoresizingMaskIntoConstraints = false
//        
//        emptyStateView.addSubview(stack)
//        view.addSubview(emptyStateView)
//        
//        NSLayoutConstraint.activate([
//            emptyStateView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
//            emptyStateView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -40),
//            emptyStateView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
//            emptyStateView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
//            
//            stack.topAnchor.constraint(equalTo: emptyStateView.topAnchor),
//            stack.bottomAnchor.constraint(equalTo: emptyStateView.bottomAnchor),
//            stack.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
//            stack.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),
//            
//            emptyIconView.widthAnchor.constraint(equalToConstant: 72),
//            emptyIconView.heightAnchor.constraint(equalToConstant: 72),
//            
//            emptyAddButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 200)
//        ])
//        
//        emptyAddButton.addTarget(self, action: #selector(addCompanyTapped), for: .touchUpInside)
//    }
//    
//    // MARK: - Data
//    
//    private func fetchCompanies() {
//        let request: NSFetchRequest<Company> = Company.fetchRequest()
//        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]
//        companies = (try? context.fetch(request)) ?? []
//        tableView.reloadData()
//        updateEmptyState()
//    }
//    
//    private func updateEmptyState() {
//        let isEmpty = companies.isEmpty
//        emptyStateView.isHidden = !isEmpty
//        tableView.isHidden = isEmpty
//    }
//    
//    // MARK: - Actions
//    
//    @objc private func addCompanyTapped() {
//        let addVC = AddCompanyViewController()
//        addVC.onSave = { [weak self] in
//            self?.fetchCompanies()
//        }
//        let nav = UINavigationController(rootViewController: addVC)
//        present(nav, animated: true)
//    }
//    
//    private func confirmDeleteCompany(_ company: Company) {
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
//            self.context.delete(company)
//            CoreDataManager.save()
//            self.fetchCompanies()
//        })
//        present(alert, animated: true)
//    }
//    
//    private func showEditCompanyAlert(_ company: Company) {
//        let alert = UIAlertController(title: "Edit Company", message: nil, preferredStyle: .alert)
//        alert.addTextField { tf in
//            tf.text = company.name
//            tf.placeholder = "Company name"
//            tf.autocapitalizationType = .words
//            tf.autocorrectionType = .no
//        }
//        let cancel = UIAlertAction(title: "Cancel", style: .cancel)
//        cancel.setValue(UIColor.systemRed, forKey: "titleTextColor")
//        alert.addAction(cancel)
//        alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak self] _ in
//            guard let self = self,
//                  let name = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespaces),
//                  !name.isEmpty else { return }
//            company.name = name
//            CoreDataManager.save()
//            self.fetchCompanies()
//        })
//        present(alert, animated: true)
//    }
//}
//
//// MARK: - Table Data Source & Delegate
//
//extension CompanyListViewController: UITableViewDataSource, UITableViewDelegate {
//    
//    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        companies.count
//    }
//    
//    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        let cell = tableView.dequeueReusableCell(
//            withIdentifier: CompanyCell.reuseID,
//            for: indexPath
//        ) as! CompanyCell
//        cell.configure(with: companies[indexPath.row], context: context)
//        return cell
//    }
//    
//    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        tableView.deselectRow(at: indexPath, animated: true)
//        let vc = CompanyDetailViewController()
//        vc.company = companies[indexPath.row]
//        navigationController?.pushViewController(vc, animated: true)
//    }
//    
//    func tableView(_ tableView: UITableView,
//                   commit editingStyle: UITableViewCell.EditingStyle,
//                   forRowAt indexPath: IndexPath) {
//        guard editingStyle == .delete else { return }
//        let company = companies[indexPath.row]
//        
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
//            self.context.delete(company)
//            CoreDataManager.save()
//            self.fetchCompanies()
//        })
//        present(alert, animated: true)
//    }
//    
//    // MARK: - Swipe Actions
//    
//    func tableView(_ tableView: UITableView,
//                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath)
//    -> UISwipeActionsConfiguration? {
//        
//        let company = companies[indexPath.row]
//        
//        // Delete (red)
//        let delete = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, completion in
//            self?.confirmDeleteCompany(company)
//            completion(true)
//        }
////        delete.image = UIImage(systemName: "trash")
//        delete.image = UIImage(systemName: "trash")?.withTintColor(.white, renderingMode: .alwaysOriginal)
//        
//        // Edit (blue)
//        let edit = UIContextualAction(style: .normal, title: "Edit") { [weak self] _, _, completion in
//            self?.showEditCompanyAlert(company)
//            completion(true)
//        }
//        edit.backgroundColor = .systemBlue
////        edit.image = UIImage(systemName: "pencil")
//        edit.image = UIImage(systemName: "pencil")?.withTintColor(.white, renderingMode: .alwaysOriginal)
//        
//        let config = UISwipeActionsConfiguration(actions: [delete, edit])
//        config.performsFirstActionWithFullSwipe = false
//        return config
//    }
//    
//}
//
//// MARK: - Company Cell
//
//class CompanyCell: UITableViewCell {
//    
//    static let reuseID = "CompanyCell"
//    
//    private let nameLabel: UILabel = {
//        let l = UILabel()
//        l.font = .preferredFont(forTextStyle: .headline)
//        l.textColor = .label
//        return l
//    }()
//    
//    private let subtitleLabel: UILabel = {
//        let l = UILabel()
//        l.font = .preferredFont(forTextStyle: .subheadline)
//        l.textColor = .secondaryLabel
//        l.numberOfLines = 2
//        return l
//    }()
//    
//    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
//        super.init(style: style, reuseIdentifier: reuseIdentifier)
//        accessoryType = .disclosureIndicator
//        
//        let stack = UIStackView(arrangedSubviews: [nameLabel, subtitleLabel])
//        stack.axis = .vertical
//        stack.spacing = 4
//        stack.translatesAutoresizingMaskIntoConstraints = false
//        
//        contentView.addSubview(stack)
//        NSLayoutConstraint.activate([
//            stack.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
//            stack.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
//            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
//            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
//        ])
//    }
//    
//    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
//    
//    func configure(with company: Company, context: NSManagedObjectContext) {
//        nameLabel.text = company.name
//        
//        let memberCount = (company.members as? Set<Member>)?.count ?? 0
//        let invested = sumAmount(for: company, type: "invest", context: context)
//        let returned = sumAmount(for: company, type: "return", context: context)
//        let net = invested - returned
//        
//        let f = NumberFormatter()
//        f.numberStyle = .decimal
//        f.maximumFractionDigits = 0
////        let invStr = f.string(from: NSNumber(value: invested)) ?? "0"
////        let retStr = f.string(from: NSNumber(value: returned)) ?? "0"
////        let netStr = f.string(from: NSNumber(value: net)) ?? "0"
//        let invStr = CurrencyFormatter.format(invested)
//        let retStr = CurrencyFormatter.format(returned)
//        let netStr = CurrencyFormatter.formatSigned(net)
//        let sign = net >= 0 ? "+" : ""
//        
////        let line1 = "\(memberCount) \(memberCount == 1 ? "member" : "members")  ·  Net: \(sign)\(netStr)"
////        let line2 = "Invested: \(invStr)  ·  Returned: \(retStr)"
//        let line1 = "\(memberCount) \(memberCount == 1 ? "member" : "members")  ·  Net: \(netStr)"
//        let line2 = "Invested: \(invStr)  ·  Returned: \(retStr)"
//        
//        subtitleLabel.text = "\(line1)\n\(line2)"
//    }
//    
//    private func sumAmount(for company: Company, type: String, context: NSManagedObjectContext) -> Double {
//        let req = NSFetchRequest<NSDictionary>(entityName: "Transaction")
//        req.predicate = NSPredicate(format: "company == %@ AND type == %@", company, type)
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
//}

import UIKit
import CoreData

class CompanyListViewController: UIViewController {
    
    private let context = CoreDataManager.context
    private var companies: [Company] = []
    private var filteredCompanies: [Company] = []
    
    private let searchController = UISearchController(searchResultsController: nil)
    
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    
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
        iv.image = UIImage(systemName: "building.2.crop.circle", withConfiguration: config)
        iv.tintColor = .tertiaryLabel
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let emptyTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "No Companies Yet"
        l.font = .preferredFont(forTextStyle: .title3)
        l.textColor = .label
        l.textAlignment = .center
        return l
    }()
    
    private let emptySubtitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Add your first company to start\ntracking investments and partners."
        l.font = .preferredFont(forTextStyle: .subheadline)
        l.textColor = .secondaryLabel
        l.textAlignment = .center
        l.numberOfLines = 0
        return l
    }()
    
    private let emptyAddButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Add Company"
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
        view.backgroundColor = .systemBackground
        
        title = "Companies"
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .always
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addCompanyTapped)
        )
        
        // Search controller
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search companies"
        searchController.searchBar.delegate = self
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = true
        definesPresentationContext = true
        
        setupTableView()
        setupEmptyState()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchCompanies()
    }
    
    // MARK: - Setup
    
    private func setupTableView() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(CompanyCell.self, forCellReuseIdentifier: CompanyCell.reuseID)
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 70
        tableView.translatesAutoresizingMaskIntoConstraints = false
        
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
            
            emptyAddButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 200)
        ])
        
        emptyAddButton.addTarget(self, action: #selector(addCompanyTapped), for: .touchUpInside)
    }
    
    // MARK: - Data
    
    private func fetchCompanies() {
        let request: NSFetchRequest<Company> = Company.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]
        companies = (try? context.fetch(request)) ?? []
        applySearch()
        updateEmptyState()
    }
    
    private func applySearch() {
        let query = (searchController.searchBar.text ?? "")
            .trimmingCharacters(in: .whitespaces)
            .lowercased()
        
        if query.isEmpty {
            filteredCompanies = companies
        } else {
            filteredCompanies = companies.filter {
                ($0.name ?? "").lowercased().contains(query)
            }
        }
        tableView.reloadData()
    }
    
    private func updateEmptyState() {
        let hasNoCompanies = companies.isEmpty
        let hasNoSearchResults = !hasNoCompanies && filteredCompanies.isEmpty
        
        emptyStateView.isHidden = !hasNoCompanies
        tableView.isHidden = hasNoCompanies
        
        // If searching with no matches, show a lightweight "no results" label in the table background
        if hasNoSearchResults {
            let label = UILabel()
            label.text = "No companies match “\(searchController.searchBar.text ?? "")”"
            label.font = .preferredFont(forTextStyle: .subheadline)
            label.textColor = .secondaryLabel
            label.textAlignment = .center
            label.numberOfLines = 0
            label.frame = CGRect(x: 0, y: 0, width: tableView.bounds.width, height: 120)
            tableView.backgroundView = label
        } else {
            tableView.backgroundView = nil
        }
    }
    
    // MARK: - Actions
    
    @objc private func addCompanyTapped() {
        let addVC = AddCompanyViewController()
        addVC.onSave = { [weak self] in
            self?.fetchCompanies()
        }
        let nav = UINavigationController(rootViewController: addVC)
        present(nav, animated: true)
    }
    
    private func confirmDeleteCompany(_ company: Company) {
        let alert = UIAlertController(
            title: "Delete \(company.name ?? "Company")?",
            message: "All members and transactions for this company will be removed.",
            preferredStyle: .alert
        )
        let cancel = UIAlertAction(title: "Cancel", style: .cancel)
        cancel.setValue(UIColor.systemRed, forKey: "titleTextColor")
        alert.addAction(cancel)
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            guard let self = self else { return }
            self.context.delete(company)
            CoreDataManager.save()
            self.fetchCompanies()
        })
        present(alert, animated: true)
    }
    
    private func showEditCompanyAlert(_ company: Company) {
        let editVC = EditCompanyViewController()
        editVC.company = company
        editVC.onSave = { [weak self] in self?.fetchCompanies() }
        present(UINavigationController(rootViewController: editVC), animated: true)
    }
}

// MARK: - Search

extension CompanyListViewController: UISearchResultsUpdating, UISearchBarDelegate {
    
    func updateSearchResults(for searchController: UISearchController) {
        applySearch()
        updateEmptyState()
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        applySearch()
        updateEmptyState()
    }
}

// MARK: - Table Data Source & Delegate

extension CompanyListViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        filteredCompanies.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: CompanyCell.reuseID,
            for: indexPath
        ) as! CompanyCell
        cell.configure(with: filteredCompanies[indexPath.row], context: context)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let vc = CompanyDetailViewController()
        vc.company = filteredCompanies[indexPath.row]
        navigationController?.pushViewController(vc, animated: true)
    }
    
    // MARK: - Swipe Actions
    
    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath)
    -> UISwipeActionsConfiguration? {
        
        let company = filteredCompanies[indexPath.row]
        
        let delete = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, completion in
            self?.confirmDeleteCompany(company)
            completion(true)
        }
        delete.image = UIImage(systemName: "trash")?.withTintColor(.white, renderingMode: .alwaysOriginal)
        
        let edit = UIContextualAction(style: .normal, title: "Edit") { [weak self] _, _, completion in
            self?.showEditCompanyAlert(company)
            completion(true)
        }
        edit.backgroundColor = .systemBlue
        edit.image = UIImage(systemName: "pencil")?.withTintColor(.white, renderingMode: .alwaysOriginal)
        
        let config = UISwipeActionsConfiguration(actions: [delete, edit])
        config.performsFirstActionWithFullSwipe = false
        return config
    }
}

// MARK: - Company Cell

class CompanyCell: UITableViewCell {
    
    static let reuseID = "CompanyCell"
    
    private let nameLabel: UILabel = {
        let l = UILabel()
        l.font = .preferredFont(forTextStyle: .headline)
        l.textColor = .label
        return l
    }()
    
    private let subtitleLabel: UILabel = {
        let l = UILabel()
        l.font = .preferredFont(forTextStyle: .subheadline)
        l.textColor = .secondaryLabel
        l.numberOfLines = 2
        return l
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        accessoryType = .disclosureIndicator
        
        let stack = UIStackView(arrangedSubviews: [nameLabel, subtitleLabel])
        stack.axis = .vertical
        stack.spacing = 4
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    func configure(with company: Company, context: NSManagedObjectContext) {
        nameLabel.text = company.name
        
        let memberCount = (company.members as? Set<Member>)?.count ?? 0
        let invested = sumAmount(for: company, type: "invest", context: context)
        let returned = sumAmount(for: company, type: "return", context: context)
        let net = invested - returned
        
        let invStr = CurrencyFormatter.format(invested, showDecimals: false)
        let retStr = CurrencyFormatter.format(returned, showDecimals: false)
        let netStr = CurrencyFormatter.formatSigned(net, showDecimals: false)
        
        let line1 = "\(memberCount) \(memberCount == 1 ? "member" : "members")  ·  Net: \(netStr)"
        let line2 = "Invested: \(invStr)  ·  Returned: \(retStr)"
        
        subtitleLabel.text = "\(line1)\n\(line2)"
    }
    
    private func sumAmount(for company: Company, type: String, context: NSManagedObjectContext) -> Double {
        let req = NSFetchRequest<NSDictionary>(entityName: "Transaction")
        req.predicate = NSPredicate(format: "company == %@ AND type == %@", company, type)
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
}


