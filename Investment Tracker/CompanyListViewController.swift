//
//  ViewController.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 23/12/2026.
//

import UIKit
import CoreData

class CompanyListViewController: UIViewController {
    
    private let context = CoreDataManager.context
    private var companies: [Company] = []
    private var filteredCompanies: [Company] = []
    var onOpenSettings: (() -> Void)?
    
    private let searchController = UISearchController(searchResultsController: nil)
    
    private let tableView = UITableView(frame: .zero, style: .plain)
    
    // MARK: - Empty State Views
    
    private let emptyStateView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.isHidden = true
        return v
    }()
    
    private let emptyIconBackgroundView: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.12)
        v.layer.cornerRadius = 60
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    
    private let emptyIconView: UIImageView = {
        let iv = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 48, weight: .medium)
        iv.image = UIImage(systemName: "building.2.fill", withConfiguration: config)
        iv.tintColor = .systemBlue
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let emptyTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "No Companies Yet"
        l.font = .rounded(size: 22, weight: .bold, style: .title2)
        l.adjustsFontForContentSizeCategory = true
        l.textColor = .label
        l.textAlignment = .center
        l.numberOfLines = 0
        return l
    }()
    
    private let emptySubtitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Add your first company to start\ntracking investments and partners."
        l.font = .preferredFont(forTextStyle: .subheadline)
        l.adjustsFontForContentSizeCategory = true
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
        config.cornerStyle = .capsule
        config.baseBackgroundColor = .systemBlue
        config.baseForegroundColor = .white
        config.contentInsets = NSDirectionalEdgeInsets(top: 15, leading: 28, bottom: 15, trailing: 28)
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = UIFont.preferredFont(forTextStyle: .headline)
            return outgoing
        }
        
        let b = UIButton(configuration: config)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()
    
    // MARK: - Lifecycle
    
    func reloadCompanies() {
        fetchCompanies()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        
        title = "Companies"
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .always
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addCompanyTapped)
        )
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "gearshape"),
            style: .plain,
            target: self,
            action: #selector(settingsTapped)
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
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appBecameActive),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(handleSyncUpdate),
                                               name: .syncDidUpdate,
                                               object: nil)
    }
    
    @objc private func handleSyncUpdate() {
        fetchCompanies()
    }
    
    @objc private func appBecameActive() {
        fetchCompanies()
    }
    
    @objc private func settingsTapped() {
        onOpenSettings?()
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
        tableView.estimatedRowHeight = 160
        tableView.backgroundColor = .systemGroupedBackground
        tableView.separatorStyle = .none
        tableView.contentInset = UIEdgeInsets(top: 6, left: 0, bottom: 16, right: 0)
        tableView.keyboardDismissMode = .onDrag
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
        emptyIconBackgroundView.addSubview(emptyIconView)
        
        let stack = UIStackView(arrangedSubviews: [
            emptyIconBackgroundView,
            emptyTitleLabel,
            emptySubtitleLabel,
            emptyAddButton
        ])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 10
        stack.setCustomSpacing(24, after: emptyIconBackgroundView)
        stack.setCustomSpacing(28, after: emptySubtitleLabel)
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
            
            emptyIconBackgroundView.widthAnchor.constraint(equalToConstant: 120),
            emptyIconBackgroundView.heightAnchor.constraint(equalToConstant: 120),
            
            emptyIconView.centerXAnchor.constraint(equalTo: emptyIconBackgroundView.centerXAnchor),
            emptyIconView.centerYAnchor.constraint(equalTo: emptyIconBackgroundView.centerYAnchor),
            emptyIconView.widthAnchor.constraint(equalToConstant: 72),
            emptyIconView.heightAnchor.constraint(equalToConstant: 72),
            
            emptyAddButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 220)
        ])
        
        emptyAddButton.addTarget(self, action: #selector(addCompanyTapped), for: .touchUpInside)
    }
    
    // MARK: - Data

    private func fetchCompanies() {
        let request: NSFetchRequest<Company> = Company.fetchRequest()
        request.predicate = NSPredicate(format: "isDeletedByUser == NO OR isDeletedByUser == nil")
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]
        companies = (try? context.fetch(request)) ?? []
        print("fetchCompanies: found \(companies.count) companies")
        companies.forEach { c in
            let mc = (c.members as? Set<Member>)?.count ?? 0
            print("  company \(c.name ?? "?") members-set=\(mc) deleted=\(c.isDeletedByUser)")
        }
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
            
            // Mark company as deleted + dirty so the sync engine picks it up
            company.isDeletedByUser = true
            company.isSynced = false
            company.updatedAt = Date()
            
            // Also mark children so they don't get re-pushed as live
            if let members = company.members as? Set<Member> {
                members.forEach {
                    $0.isDeletedByUser = true
                    $0.isSynced = false
                    $0.updatedAt = Date()
                }
            }
            if let txs = company.transactions as? Set<Transaction> {
                txs.forEach {
                    $0.isDeletedByUser = true
                    $0.isSynced = false
                    $0.updatedAt = Date()
                }
            }
            
            CoreDataManager.save()
            FirestoreSyncEngine.shared.pushPendingChanges()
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
    
    private let cardView: UIView = {
        let v = UIView()
        v.backgroundColor = .secondarySystemGroupedBackground
        v.layer.cornerRadius = 20
        v.layer.cornerCurve = .continuous
        v.layer.shadowColor = UIColor.black.cgColor
        v.layer.shadowOpacity = 0.06
        v.layer.shadowRadius = 10
        v.layer.shadowOffset = CGSize(width: 0, height: 4)
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    
    private let avatarLabel: UILabel = {
        let l = UILabel()
        l.font = .rounded(size: 18, weight: .bold, style: .headline)
        l.textAlignment = .center
        l.adjustsFontSizeToFitWidth = true
        l.layer.cornerRadius = 14
        l.layer.cornerCurve = .continuous
        l.clipsToBounds = true
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    private let nameLabel: UILabel = {
        let l = UILabel()
        l.font = .rounded(size: 18, weight: .semibold, style: .headline)
        l.adjustsFontForContentSizeCategory = true
        l.textColor = .label
        l.numberOfLines = 2
        return l
    }()
    
    private let memberLabel: UILabel = {
        let l = UILabel()
        l.font = .preferredFont(forTextStyle: .footnote)
        l.adjustsFontForContentSizeCategory = true
        l.textColor = .secondaryLabel
        return l
    }()
    
    private let chevronView: UIImageView = {
        let config = UIImage.SymbolConfiguration(pointSize: 13, weight: .semibold)
        let iv = UIImageView(image: UIImage(systemName: "chevron.right", withConfiguration: config))
        iv.tintColor = .tertiaryLabel
        iv.setContentHuggingPriority(.required, for: .horizontal)
        iv.setContentCompressionResistancePriority(.required, for: .horizontal)
        return iv
    }()
    
    private let separatorView: UIView = {
        let v = UIView()
        v.backgroundColor = .separator
        return v
    }()
    
    private let investedValueLabel = CompanyCell.makeValueLabel()
    private let returnedValueLabel = CompanyCell.makeValueLabel()
    private let netValueLabel = CompanyCell.makeValueLabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        setupViews()
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    private func setupViews() {
        let memberIcon = UIImageView(image: UIImage(
            systemName: "person.2.fill",
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 11, weight: .medium)
        ))
        memberIcon.tintColor = .secondaryLabel
        memberIcon.setContentHuggingPriority(.required, for: .horizontal)
        
        let memberStack = UIStackView(arrangedSubviews: [memberIcon, memberLabel])
        memberStack.spacing = 6
        memberStack.alignment = .center
        
        let titleStack = UIStackView(arrangedSubviews: [nameLabel, memberStack])
        titleStack.axis = .vertical
        titleStack.alignment = .leading
        titleStack.spacing = 4
        
        let headerStack = UIStackView(arrangedSubviews: [avatarLabel, titleStack, chevronView])
        headerStack.spacing = 12
        headerStack.alignment = .center
        
        let statsStack = UIStackView(arrangedSubviews: [
            makeStatColumn(title: "Invested", valueLabel: investedValueLabel),
            makeStatColumn(title: "Returned", valueLabel: returnedValueLabel),
            makeStatColumn(title: "Net", valueLabel: netValueLabel)
        ])
        statsStack.distribution = .fillEqually
        statsStack.alignment = .top
        statsStack.spacing = 8
        
        let mainStack = UIStackView(arrangedSubviews: [headerStack, separatorView, statsStack])
        mainStack.axis = .vertical
        mainStack.spacing = 14
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(cardView)
        cardView.addSubview(mainStack)
        
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            mainStack.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 16),
            mainStack.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -16),
            mainStack.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            mainStack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            
            avatarLabel.widthAnchor.constraint(equalToConstant: 48),
            avatarLabel.heightAnchor.constraint(equalToConstant: 48),
            
            separatorView.heightAnchor.constraint(equalToConstant: 0.5)
        ])
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        contentView.layoutIfNeeded()
        cardView.layer.shadowPath = UIBezierPath(
            roundedRect: cardView.bounds,
            cornerRadius: cardView.layer.cornerRadius
        ).cgPath
    }
    
    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        UIView.animate(withDuration: 0.2, delay: 0, options: [.beginFromCurrentState, .allowUserInteraction]) {
            self.cardView.transform = highlighted ? CGAffineTransform(scaleX: 0.97, y: 0.97) : .identity
        }
    }
    
//    func configure(with company: Company, context: NSManagedObjectContext) {
//        nameLabel.text = company.name
//        
//        let memberCount = (company.members as? Set<Member>)?.count ?? 0
//        let invested = sumAmount(for: company, type: "invest", context: context)
//        let returned = sumAmount(for: company, type: "return", context: context)
//        let net = invested - returned
//        
//        let invStr = CurrencyFormatter.format(invested, showDecimals: false)
//        let retStr = CurrencyFormatter.format(returned, showDecimals: false)
//        let netStr = CurrencyFormatter.formatSigned(net, showDecimals: false)
//        
//        memberLabel.text = "\(memberCount) \(memberCount == 1 ? "member" : "members")"
//        investedValueLabel.text = invStr
//        returnedValueLabel.text = retStr
//        netValueLabel.text = netStr
//        
//        // Net is invested minus returned, so a positive value is money not yet returned.
//        netValueLabel.textColor = net > 0 ? .systemOrange : (net < 0 ? .systemGreen : .label)
//        
//        configureAvatar(name: company.name ?? "")
//    }
    func configure(with company: Company, context: NSManagedObjectContext) {
        nameLabel.text = company.name
        
        let memberCount = fetchMemberCount(for: company, context: context)
        let invested = sumAmount(for: company, type: "invest", context: context)
        let returned = sumAmount(for: company, type: "return", context: context)
        let net = invested - returned
        
        let invStr = CurrencyFormatter.format(invested, showDecimals: false)
        let retStr = CurrencyFormatter.format(returned, showDecimals: false)
        let netStr = CurrencyFormatter.formatSigned(net, showDecimals: false)
        
        memberLabel.text = "\(memberCount) \(memberCount == 1 ? "member" : "members")"
        investedValueLabel.text = invStr
        returnedValueLabel.text = retStr
        netValueLabel.text = netStr
        
        netValueLabel.textColor = net > 0 ? .systemOrange : (net < 0 ? .systemGreen : .label)
        
        configureAvatar(name: company.name ?? "")
    }
    
    private func fetchMemberCount(for company: Company, context: NSManagedObjectContext) -> Int {
        let req: NSFetchRequest<Member> = Member.fetchRequest()
        req.predicate = NSPredicate(
            format: "company == %@ AND (isDeletedByUser == NO OR isDeletedByUser == nil)",
            company)
        return (try? context.count(for: req)) ?? 0
    }
    
    private func configureAvatar(name: String) {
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
        
        avatarLabel.text = initials.isEmpty ? "?" : initials
        avatarLabel.textColor = color
        avatarLabel.backgroundColor = color.withAlphaComponent(0.14)
    }
    
    private func makeStatColumn(title: String, valueLabel: UILabel) -> UIStackView {
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .preferredFont(forTextStyle: .caption1)
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.textColor = .secondaryLabel
        
        let stack = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        stack.axis = .vertical
        stack.spacing = 4
        return stack
    }
    
    private static func makeValueLabel() -> UILabel {
        let l = UILabel()
        l.font = .rounded(size: 16, weight: .semibold, style: .callout)
        l.adjustsFontForContentSizeCategory = true
        l.textColor = .label
        l.adjustsFontSizeToFitWidth = true
        l.minimumScaleFactor = 0.6
        return l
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

// MARK: - Font Helper

private extension UIFont {
    static func rounded(size: CGFloat, weight: UIFont.Weight, style: UIFont.TextStyle) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: weight)
        let font = base.fontDescriptor.withDesign(.rounded)
            .map { UIFont(descriptor: $0, size: size) } ?? base
        return UIFontMetrics(forTextStyle: style).scaledFont(for: font)
    }
}
