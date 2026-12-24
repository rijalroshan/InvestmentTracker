//
//  SampleDataLoader.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 24/12/2026.
//

import UIKit
import CoreData

enum SampleDataLoader {
    
    static let sampleCompanyName = "Sample: Car Wash"
    
    static func loadSampleData() {
        let context = CoreDataManager.context
        
        let existingReq: NSFetchRequest<Company> = Company.fetchRequest()
        existingReq.predicate = NSPredicate(format: "name == %@", sampleCompanyName)
        if let existing = try? context.fetch(existingReq), !existing.isEmpty {
            return
        }
        
        let calendar = Calendar.current
        let now = Date()
        
        func date(daysAgo: Int) -> Date {
            calendar.date(byAdding: .day, value: -daysAgo, to: now) ?? now
        }
        
        let company = Company(context: context)
        company.name = sampleCompanyName
        company.createdAt = date(daysAgo: 60)
        
        let ali = Member(context: context)
        ali.name = "Ali"
        ali.company = company
        
        let bilal = Member(context: context)
        bilal.name = "Bilal"
        bilal.company = company
        
        let roshan = Member(context: context)
        roshan.name = "Roshan"
        roshan.company = company
        
        func addTx(member: Member, type: String, amount: Double,
                   description: String, category: String, daysAgo: Int) {
            let tx = Transaction(context: context)
            tx.company = company
            tx.member = member
            tx.type = type
            tx.amount = amount
            tx.date = date(daysAgo: daysAgo)
            tx.itemDescription = description
            tx.category = category
        }
        
        addTx(member: ali, type: "invest", amount: 25000, description: "Initial capital", category: "Misc", daysAgo: 58)
        addTx(member: bilal, type: "invest", amount: 15000, description: "Initial capital", category: "Misc", daysAgo: 57)
        addTx(member: roshan, type: "invest", amount: 10000, description: "Initial capital", category: "Misc", daysAgo: 56)
        
        addTx(member: ali, type: "invest", amount: 12000, description: "Buying motor", category: "Equipment", daysAgo: 40)
        addTx(member: bilal, type: "invest", amount: 8000, description: "Paint & brushes", category: "Materials", daysAgo: 35)
        addTx(member: roshan, type: "invest", amount: 6000, description: "Water pipes", category: "Construction", daysAgo: 30)
        
        addTx(member: ali, type: "invest", amount: 4500, description: "Soap and shampoo stock", category: "Materials", daysAgo: 20)
        addTx(member: bilal, type: "invest", amount: 3000, description: "Helper salary", category: "Salary", daysAgo: 15)
        
        addTx(member: ali, type: "return", amount: 18000, description: "Week 1-2 revenue", category: "Sales", daysAgo: 25)
        addTx(member: bilal, type: "return", amount: 12000, description: "Week 3 revenue", category: "Sales", daysAgo: 12)
        addTx(member: roshan, type: "return", amount: 6500, description: "Week 4 revenue", category: "Sales", daysAgo: 5)
        
        CoreDataManager.save()
    }
    
    @discardableResult
    static func removeSampleData() -> Int {
        let context = CoreDataManager.context
        let req: NSFetchRequest<Company> = Company.fetchRequest()
        // Match any name starting with "Sample:" (case-insensitive) or containing "Sample"
        req.predicate = NSPredicate(format: "name BEGINSWITH[cd] %@", "Sample:")
        guard let results = try? context.fetch(req) else { return 0 }
        
        let count = results.count
        for company in results {
            // Cascade delete: delete members and transactions explicitly in case relationships aren't set to cascade
            if let members = company.members as? Set<Member> {
                members.forEach { context.delete($0) }
            }
            if let txs = company.transactions as? Set<Transaction> {
                txs.forEach { context.delete($0) }
            }
            context.delete(company)
        }
        CoreDataManager.save()
        return count
    }
}

class PaddedTextField: UITextField {
    
    var textInsets = UIEdgeInsets(top: 0, left: 12, bottom: 0, right: 12)
    var leftViewSpacing: CGFloat = 8 // gap between leftView and text
    
    override func textRect(forBounds bounds: CGRect) -> CGRect {
        let base = super.textRect(forBounds: bounds)
        return base.inset(by: adjustedInsets(for: base))
    }
    
    override func editingRect(forBounds bounds: CGRect) -> CGRect {
        let base = super.editingRect(forBounds: bounds)
        return base.inset(by: adjustedInsets(for: base))
    }
    
    override func placeholderRect(forBounds bounds: CGRect) -> CGRect {
        let base = super.placeholderRect(forBounds: bounds)
        return base.inset(by: adjustedInsets(for: base))
    }
    
    override func leftViewRect(forBounds bounds: CGRect) -> CGRect {
        var rect = super.leftViewRect(forBounds: bounds)
        rect.origin.x += textInsets.left - 12 // keep existing leftView origin but honor inset
        return rect
    }
    
    private func adjustedInsets(for rect: CGRect) -> UIEdgeInsets {
        // Left text inset already accounts for the leftView width + spacing
        let leftPadding = (leftView != nil) ? textInsets.left + leftViewSpacing : textInsets.left
        return UIEdgeInsets(top: 0, left: leftPadding, bottom: 0, right: textInsets.right)
    }
}
