//
//  TransactionDetailViewController.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 23/12/2026.
//

//import Foundation
//import UIKit
//import CoreData
//
//class TransactionDetailViewController: UIViewController {
//    
//    private let context = CoreDataManager.context
//    var transaction: Transaction!
//    var company: Company!
//    var members: [Member] = []
//    var onChange: (() -> Void)?
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        title = "Transaction Details"
//        view.backgroundColor = .systemGroupedBackground
//        navigationItem.largeTitleDisplayMode = .never
//        
//        navigationItem.rightBarButtonItem = UIBarButtonItem(
//            barButtonSystemItem: .edit,
//            target: self,
//            action: #selector(editTapped)
//        )
//        
//        buildUI()
//    }
//    
//    private func buildUI() {
//        let isInvest = transaction.type == "invest"
//        
//        // Header amount card
//        let amountCard = UIView()
//        amountCard.backgroundColor = .secondarySystemGroupedBackground
//        amountCard.layer.cornerRadius = 16
//        amountCard.translatesAutoresizingMaskIntoConstraints = false
//        
//        let badge = UILabel()
//        badge.text = isInvest ? "INVEST" : "RETURN"
//        badge.font = .systemFont(ofSize: 12, weight: .bold)
//        badge.textAlignment = .center
//        badge.layer.cornerRadius = 6
//        badge.layer.masksToBounds = true
//        badge.backgroundColor = isInvest
//        ? UIColor.systemBlue.withAlphaComponent(0.15)
//        : UIColor.systemGreen.withAlphaComponent(0.15)
//        badge.textColor = isInvest ? .systemBlue : .systemGreen
//        badge.translatesAutoresizingMaskIntoConstraints = false
//        
//        let amountLabel = UILabel()
//        let f = NumberFormatter()
//        f.numberStyle = .decimal
//        f.maximumFractionDigits = 2
////        let amtStr = f.string(from: NSNumber(value: transaction.amount)) ?? "0"
//        let amtStr = CurrencyFormatter.format(transaction.amount, showDecimals: true)
//        amountLabel.text = amtStr
//        amountLabel.font = .systemFont(ofSize: 34, weight: .bold)
//        amountLabel.textColor = .label
//        amountLabel.translatesAutoresizingMaskIntoConstraints = false
//        
//        amountCard.addSubview(badge)
//        amountCard.addSubview(amountLabel)
//        NSLayoutConstraint.activate([
//            badge.topAnchor.constraint(equalTo: amountCard.topAnchor, constant: 16),
//            badge.centerXAnchor.constraint(equalTo: amountCard.centerXAnchor),
//            badge.widthAnchor.constraint(equalToConstant: 76),
//            badge.heightAnchor.constraint(equalToConstant: 24),
//            
//            amountLabel.topAnchor.constraint(equalTo: badge.bottomAnchor, constant: 8),
//            amountLabel.centerXAnchor.constraint(equalTo: amountCard.centerXAnchor),
//            amountLabel.bottomAnchor.constraint(equalTo: amountCard.bottomAnchor, constant: -16)
//        ])
//        
//        // Details rows
//        let detailsCard = UIView()
//        detailsCard.backgroundColor = .secondarySystemGroupedBackground
//        detailsCard.layer.cornerRadius = 16
//        detailsCard.translatesAutoresizingMaskIntoConstraints = false
//        
//        let memberRow = makeRow(title: "Member",
//                                value: transaction.member?.name ?? "Unknown")
//        let companyRow = makeRow(title: "Company",
//                                 value: company?.name ?? transaction.company?.name ?? "-")
//        let descText = (transaction.itemDescription ?? "").isEmpty
//        ? "No description"
//        : transaction.itemDescription!
//        let descRow = makeRow(title: "Description", value: descText, multiline: true)
//        
//        let df = DateFormatter()
//        df.dateStyle = .long
//        df.timeStyle = .none
//        let dateStr = df.string(from: transaction.date ?? Date())
//        let dateRow = makeRow(title: "Date", value: dateStr)
//        
//        let detailsStack = UIStackView(arrangedSubviews: [memberRow, companyRow, descRow, dateRow])
//        detailsStack.axis = .vertical
//        detailsStack.spacing = 0
//        detailsStack.translatesAutoresizingMaskIntoConstraints = false
//        
//        detailsCard.addSubview(detailsStack)
//        NSLayoutConstraint.activate([
//            detailsStack.topAnchor.constraint(equalTo: detailsCard.topAnchor, constant: 4),
//            detailsStack.leadingAnchor.constraint(equalTo: detailsCard.leadingAnchor, constant: 16),
//            detailsStack.trailingAnchor.constraint(equalTo: detailsCard.trailingAnchor, constant: -16),
//            detailsStack.bottomAnchor.constraint(equalTo: detailsCard.bottomAnchor, constant: -4)
//        ])
//        
//        // Delete button
//        let deleteButton = UIButton(type: .system)
//        deleteButton.setTitle("Delete Transaction", for: .normal)
//        deleteButton.setTitleColor(.systemRed, for: .normal)
//        deleteButton.titleLabel?.font = .preferredFont(forTextStyle: .body)
//        deleteButton.backgroundColor = .secondarySystemGroupedBackground
//        deleteButton.layer.cornerRadius = 12
//        deleteButton.translatesAutoresizingMaskIntoConstraints = false
//        deleteButton.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)
//        
//        view.addSubview(amountCard)
//        view.addSubview(detailsCard)
//        view.addSubview(deleteButton)
//        
//        NSLayoutConstraint.activate([
//            amountCard.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
//            amountCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
//            amountCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
//            
//            detailsCard.topAnchor.constraint(equalTo: amountCard.bottomAnchor, constant: 20),
//            detailsCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
//            detailsCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
//            
//            deleteButton.topAnchor.constraint(equalTo: detailsCard.bottomAnchor, constant: 24),
//            deleteButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
//            deleteButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
//            deleteButton.heightAnchor.constraint(equalToConstant: 50)
//        ])
//    }
//    
//    private func makeRow(title: String, value: String, multiline: Bool = false) -> UIView {
//        let container = UIView()
//        container.translatesAutoresizingMaskIntoConstraints = false
//        
//        let titleLabel = UILabel()
//        titleLabel.text = title
//        titleLabel.font = .preferredFont(forTextStyle: .subheadline)
//        titleLabel.textColor = .secondaryLabel
//        titleLabel.translatesAutoresizingMaskIntoConstraints = false
//        
//        let valueLabel = UILabel()
//        valueLabel.text = value
//        valueLabel.font = .preferredFont(forTextStyle: .body)
//        valueLabel.textColor = .label
//        valueLabel.numberOfLines = multiline ? 0 : 1
//        valueLabel.textAlignment = .right
//        valueLabel.translatesAutoresizingMaskIntoConstraints = false
//        valueLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
//        
//        let sep = UIView()
//        sep.backgroundColor = .separator
//        sep.translatesAutoresizingMaskIntoConstraints = false
//        
//        container.addSubview(titleLabel)
//        container.addSubview(valueLabel)
//        container.addSubview(sep)
//        
//        NSLayoutConstraint.activate([
//            titleLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor),
//            titleLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 14),
//            titleLabel.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -14),
//            titleLabel.widthAnchor.constraint(equalToConstant: 90),
//            
//            valueLabel.leadingAnchor.constraint(equalTo: titleLabel.trailingAnchor, constant: 12),
//            valueLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor),
//            valueLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 14),
//            valueLabel.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -14),
//            
//            sep.leadingAnchor.constraint(equalTo: container.leadingAnchor),
//            sep.trailingAnchor.constraint(equalTo: container.trailingAnchor),
//            sep.bottomAnchor.constraint(equalTo: container.bottomAnchor),
//            sep.heightAnchor.constraint(equalToConstant: 1.0 / UIScreen.main.scale)
//        ])
//        
//        // Remove bottom separator on last visual row is optional; keeping simple
//        return container
//    }
//    
//    // MARK: - Actions
//    
//    @objc private func editTapped() {
//        let editVC = AddTransactionViewController()
//        editVC.company = company
//        editVC.members = members
//        editVC.existingTransaction = transaction
//        editVC.onSave = { [weak self] in
//            self?.onChange?()
//            self?.refreshUI()
//        }
//        present(UINavigationController(rootViewController: editVC), animated: true)
//    }
//    
//    private func refreshUI() {
//        // Rebuild UI with updated transaction values
//        view.subviews.forEach { $0.removeFromSuperview() }
//        buildUI()
//    }
//    
//    @objc private func deleteTapped() {
//        let alert = UIAlertController(title: "Delete Transaction?",
//                                      message: "This record will be permanently removed.",
//                                      preferredStyle: .alert)
//        let cancel = UIAlertAction(title: "Cancel", style: .cancel)
//        cancel.setValue(UIColor.systemRed, forKey: "titleTextColor")
//        alert.addAction(cancel)
//        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
//            guard let self = self else { return }
//            self.context.delete(self.transaction)
//            CoreDataManager.save()
//            self.onChange?()
//            self.navigationController?.popViewController(animated: true)
//        })
//        present(alert, animated: true)
//    }
//}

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
        
        let scroll = UIScrollView()
        scroll.alwaysBounceVertical = true
        scroll.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        let content = UIStackView()
        content.axis = .vertical
        content.spacing = 20
        content.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(content)
        
        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 20),
            content.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor, constant: 20),
            content.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor, constant: -20),
            content.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -20),
            content.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -40)
        ])
        
        // Amount card
        let amountCard = UIView()
        amountCard.backgroundColor = .secondarySystemGroupedBackground
        amountCard.layer.cornerRadius = 16
        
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
        amountLabel.text = CurrencyFormatter.format(transaction.amount, showDecimals: true)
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
        
        content.addArrangedSubview(amountCard)
        
        // Details card
        let detailsCard = UIView()
        detailsCard.backgroundColor = .secondarySystemGroupedBackground
        detailsCard.layer.cornerRadius = 16
        
        let memberRow = makeRow(title: "Member", value: transaction.member?.name ?? "Unknown")
        let companyRow = makeRow(title: "Company", value: company?.name ?? transaction.company?.name ?? "-")
        let descText = (transaction.itemDescription ?? "").isEmpty
        ? "No description"
        : transaction.itemDescription!
        let descRow = makeRow(title: "Description", value: descText, multiline: true)
        
        let df = DateFormatter()
        df.dateStyle = .long
        df.timeStyle = .none
        let dateRow = makeRow(title: "Date", value: df.string(from: transaction.date ?? Date()))
        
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
        
        content.addArrangedSubview(detailsCard)
        
        // Receipt section
        if let data = transaction.imageData, let img = UIImage(data: data) {
            let receiptCard = UIView()
            receiptCard.backgroundColor = .secondarySystemGroupedBackground
            receiptCard.layer.cornerRadius = 16
            
            let titleLabel = UILabel()
            titleLabel.text = "RECEIPT PHOTO"
            titleLabel.font = .preferredFont(forTextStyle: .caption1)
            titleLabel.textColor = .secondaryLabel
            titleLabel.translatesAutoresizingMaskIntoConstraints = false
            
            let imageView = UIImageView(image: img)
            imageView.contentMode = .scaleAspectFill
            imageView.clipsToBounds = true
            imageView.layer.cornerRadius = 12
            imageView.isUserInteractionEnabled = true
            imageView.translatesAutoresizingMaskIntoConstraints = false
            
            let tap = UITapGestureRecognizer(target: self, action: #selector(receiptTapped(_:)))
            imageView.addGestureRecognizer(tap)
            
            let chevron = UIImageView(image: UIImage(systemName: "arrow.up.left.and.arrow.down.right"))
            chevron.tintColor = .secondaryLabel
            chevron.translatesAutoresizingMaskIntoConstraints = false
            
            receiptCard.addSubview(titleLabel)
            receiptCard.addSubview(imageView)
            receiptCard.addSubview(chevron)
            
            NSLayoutConstraint.activate([
                titleLabel.topAnchor.constraint(equalTo: receiptCard.topAnchor, constant: 14),
                titleLabel.leadingAnchor.constraint(equalTo: receiptCard.leadingAnchor, constant: 16),
                titleLabel.trailingAnchor.constraint(equalTo: receiptCard.trailingAnchor, constant: -16),
                
                imageView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 10),
                imageView.leadingAnchor.constraint(equalTo: receiptCard.leadingAnchor, constant: 16),
                imageView.trailingAnchor.constraint(equalTo: receiptCard.trailingAnchor, constant: -16),
                imageView.heightAnchor.constraint(equalToConstant: 220),
                imageView.bottomAnchor.constraint(equalTo: receiptCard.bottomAnchor, constant: -16),
                
                chevron.topAnchor.constraint(equalTo: imageView.topAnchor, constant: 8),
                chevron.trailingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: -8),
                chevron.widthAnchor.constraint(equalToConstant: 24),
                chevron.heightAnchor.constraint(equalToConstant: 24)
            ])
            
            content.addArrangedSubview(receiptCard)
        }
        
        // Delete button
        let deleteButton = UIButton(type: .system)
        deleteButton.setTitle("Delete Transaction", for: .normal)
        deleteButton.setTitleColor(.systemRed, for: .normal)
        deleteButton.titleLabel?.font = .preferredFont(forTextStyle: .body)
        deleteButton.backgroundColor = .secondarySystemGroupedBackground
        deleteButton.layer.cornerRadius = 12
        deleteButton.translatesAutoresizingMaskIntoConstraints = false
        deleteButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        deleteButton.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)
        
        content.addArrangedSubview(deleteButton)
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
        view.subviews.forEach { $0.removeFromSuperview() }
        buildUI()
    }
    
    @objc private func receiptTapped(_ gesture: UITapGestureRecognizer) {
        guard let data = transaction.imageData, let img = UIImage(data: data) else { return }
        let viewer = ImageViewerViewController(image: img)
        let nav = UINavigationController(rootViewController: viewer)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true)
    }
    
    @objc private func deleteTapped() {
        let alert = UIAlertController(
            title: "Delete Transaction?",
            message: "This record will be permanently removed.",
            preferredStyle: .alert
        )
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

// MARK: - Fullscreen Image Viewer

class ImageViewerViewController: UIViewController {
    
    private let image: UIImage
    private let scrollView = UIScrollView()
    private let imageView = UIImageView()
    
    init(image: UIImage) {
        self.image = image
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        
        scrollView.minimumZoomScale = 1.0
        scrollView.maximumZoomScale = 4.0
        scrollView.delegate = self
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        
        imageView.image = image
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(scrollView)
        scrollView.addSubview(imageView)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            imageView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            imageView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            imageView.heightAnchor.constraint(equalTo: scrollView.frameLayoutGuide.heightAnchor)
        ])
        
        let close = UIBarButtonItem(barButtonSystemItem: .close, target: self, action: #selector(closeTapped))
        navigationItem.leftBarButtonItem = close
    }
    
    @objc private func closeTapped() {
        dismiss(animated: true)
    }
}

extension ImageViewerViewController: UIScrollViewDelegate {
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        imageView
    }
}
