//
//  TransactionDetailViewController.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 23/12/2026.
//

import Foundation
import UIKit
import CoreData

class TransactionDetailViewController: UIViewController {
    
    private let context = CoreDataManager.context
    var transaction: Transaction!
    var company: Company!
    var members: [Member] = []
    var onChange: (() -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Transaction Details"
        view.backgroundColor = .systemGroupedBackground
        navigationItem.largeTitleDisplayMode = .never
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .edit,
            target: self,
            action: #selector(editTapped)
        )
        
        buildUI()
    }
    
    private func buildUI() {
        let isInvest = transaction.type == "invest"
        
        // Header amount card
        let amountCard = UIView()
        amountCard.backgroundColor = .secondarySystemGroupedBackground
        amountCard.layer.cornerRadius = 16
        amountCard.translatesAutoresizingMaskIntoConstraints = false
        
        let badge = UILabel()
        badge.text = isInvest ? "INVEST" : "RETURN"
        badge.font = .systemFont(ofSize: 12, weight: .bold)
        badge.textAlignment = .center
        badge.layer.cornerRadius = 6
        badge.layer.masksToBounds = true
        badge.backgroundColor = isInvest
        ? UIColor.systemBlue.withAlphaComponent(0.15)
        : UIColor.systemGreen.withAlphaComponent(0.15)
        badge.textColor = isInvest ? .systemBlue : .systemGreen
        badge.translatesAutoresizingMaskIntoConstraints = false
        
        let amountLabel = UILabel()
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.maximumFractionDigits = 2
//        let amtStr = f.string(from: NSNumber(value: transaction.amount)) ?? "0"
        let amtStr = CurrencyFormatter.format(transaction.amount, showDecimals: true)
        amountLabel.text = amtStr
        amountLabel.font = .systemFont(ofSize: 34, weight: .bold)
        amountLabel.textColor = .label
        amountLabel.translatesAutoresizingMaskIntoConstraints = false
        
        amountCard.addSubview(badge)
        amountCard.addSubview(amountLabel)
        NSLayoutConstraint.activate([
            badge.topAnchor.constraint(equalTo: amountCard.topAnchor, constant: 16),
            badge.centerXAnchor.constraint(equalTo: amountCard.centerXAnchor),
            badge.widthAnchor.constraint(equalToConstant: 76),
            badge.heightAnchor.constraint(equalToConstant: 24),
            
            amountLabel.topAnchor.constraint(equalTo: badge.bottomAnchor, constant: 8),
            amountLabel.centerXAnchor.constraint(equalTo: amountCard.centerXAnchor),
            amountLabel.bottomAnchor.constraint(equalTo: amountCard.bottomAnchor, constant: -16)
        ])
        
        // Details rows
        let detailsCard = UIView()
        detailsCard.backgroundColor = .secondarySystemGroupedBackground
        detailsCard.layer.cornerRadius = 16
        detailsCard.translatesAutoresizingMaskIntoConstraints = false
        
        let memberRow = makeRow(title: "Member",
                                value: transaction.member?.name ?? "Unknown")
        let companyRow = makeRow(title: "Company",
                                 value: company?.name ?? transaction.company?.name ?? "-")
        let descText = (transaction.itemDescription ?? "").isEmpty
        ? "No description"
        : transaction.itemDescription!
        let descRow = makeRow(title: "Description", value: descText, multiline: true)
        
        let df = DateFormatter()
        df.dateStyle = .long
        df.timeStyle = .none
        let dateStr = df.string(from: transaction.date ?? Date())
        let dateRow = makeRow(title: "Date", value: dateStr)
        
        let detailsStack = UIStackView(arrangedSubviews: [memberRow, companyRow, descRow, dateRow])
        detailsStack.axis = .vertical
        detailsStack.spacing = 0
        detailsStack.translatesAutoresizingMaskIntoConstraints = false
        
        detailsCard.addSubview(detailsStack)
        NSLayoutConstraint.activate([
            detailsStack.topAnchor.constraint(equalTo: detailsCard.topAnchor, constant: 4),
            detailsStack.leadingAnchor.constraint(equalTo: detailsCard.leadingAnchor, constant: 16),
            detailsStack.trailingAnchor.constraint(equalTo: detailsCard.trailingAnchor, constant: -16),
            detailsStack.bottomAnchor.constraint(equalTo: detailsCard.bottomAnchor, constant: -4)
        ])
        
        // Delete button
        let deleteButton = UIButton(type: .system)
        deleteButton.setTitle("Delete Transaction", for: .normal)
        deleteButton.setTitleColor(.systemRed, for: .normal)
        deleteButton.titleLabel?.font = .preferredFont(forTextStyle: .body)
        deleteButton.backgroundColor = .secondarySystemGroupedBackground
        deleteButton.layer.cornerRadius = 12
        deleteButton.translatesAutoresizingMaskIntoConstraints = false
        deleteButton.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)
        
        view.addSubview(amountCard)
        view.addSubview(detailsCard)
        view.addSubview(deleteButton)
        
        NSLayoutConstraint.activate([
            amountCard.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            amountCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            amountCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            detailsCard.topAnchor.constraint(equalTo: amountCard.bottomAnchor, constant: 20),
            detailsCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            detailsCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            deleteButton.topAnchor.constraint(equalTo: detailsCard.bottomAnchor, constant: 24),
            deleteButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            deleteButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            deleteButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    private func makeRow(title: String, value: String, multiline: Bool = false) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .preferredFont(forTextStyle: .subheadline)
        titleLabel.textColor = .secondaryLabel
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = .preferredFont(forTextStyle: .body)
        valueLabel.textColor = .label
        valueLabel.numberOfLines = multiline ? 0 : 1
        valueLabel.textAlignment = .right
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        valueLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        
        let sep = UIView()
        sep.backgroundColor = .separator
        sep.translatesAutoresizingMaskIntoConstraints = false
        
        container.addSubview(titleLabel)
        container.addSubview(valueLabel)
        container.addSubview(sep)
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            titleLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 14),
            titleLabel.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -14),
            titleLabel.widthAnchor.constraint(equalToConstant: 90),
            
            valueLabel.leadingAnchor.constraint(equalTo: titleLabel.trailingAnchor, constant: 12),
            valueLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            valueLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 14),
            valueLabel.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -14),
            
            sep.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            sep.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            sep.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            sep.heightAnchor.constraint(equalToConstant: 1.0 / UIScreen.main.scale)
        ])
        
        // Remove bottom separator on last visual row is optional; keeping simple
        return container
    }
    
    // MARK: - Actions
    
    @objc private func editTapped() {
        let editVC = AddTransactionViewController()
        editVC.company = company
        editVC.members = members
        editVC.existingTransaction = transaction
        editVC.onSave = { [weak self] in
            self?.onChange?()
            self?.refreshUI()
        }
        present(UINavigationController(rootViewController: editVC), animated: true)
    }
    
    private func refreshUI() {
        // Rebuild UI with updated transaction values
        view.subviews.forEach { $0.removeFromSuperview() }
        buildUI()
    }
    
    @objc private func deleteTapped() {
        let alert = UIAlertController(title: "Delete Transaction?",
                                      message: "This record will be permanently removed.",
                                      preferredStyle: .alert)
        let cancel = UIAlertAction(title: "Cancel", style: .cancel)
        cancel.setValue(UIColor.systemRed, forKey: "titleTextColor")
        alert.addAction(cancel)
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            guard let self = self else { return }
            self.context.delete(self.transaction)
            CoreDataManager.save()
            self.onChange?()
            self.navigationController?.popViewController(animated: true)
        })
        present(alert, animated: true)
    }
}
