//
//  FirestoreSyncEngine.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 25/12/2026.
//

import Foundation
import CoreData
import FirebaseFirestore
import FirebaseAuth

final class FirestoreSyncEngine {
    
    static let shared = FirestoreSyncEngine()
    
    private let db = Firestore.firestore()
    private let context = CoreDataManager.context
    private var listeners: [ListenerRegistration] = []
    private var started = false
    
    private var pendingMembers: [([String: Any], String)] = []
    private var pendingTransactions: [([String: Any], String)] = []
    
    // Track initial snapshot completion so we flush pending after all three fire
    private var initialCompaniesDone = false
    private var initialMembersDone = false
    private var initialTransactionsDone = false
    
    private init() {}
    
    // MARK: - Start / Stop
    
    func start() {
        guard !started else { return }
        guard let uid = Auth.auth().currentUser?.uid else {
            print("SyncEngine: no authenticated user yet")
            return
        }
        started = true
        attachListeners(uid: uid)
        pushPendingChanges()
    }
    
    func stop() {
        listeners.forEach { $0.remove() }
        listeners.removeAll()
        started = false
        initialCompaniesDone = false
        initialMembersDone = false
        initialTransactionsDone = false
        pendingMembers.removeAll()
        pendingTransactions.removeAll()
    }
    
    // MARK: - Push local changes
    
    func pushPendingChanges() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        let companyReq: NSFetchRequest<Company> = Company.fetchRequest()
        companyReq.predicate = NSPredicate(format: "isSynced == NO OR isSynced == nil")
//        if let companies = try? context.fetch(companyReq) {
//            for company in companies {
//                if company.isDeletedByUser { pushDeleteCompany(company) }
//                else { pushCompany(company, ownerUid: uid) }
//            }
//        }
        if let companies = try? context.fetch(companyReq) {
            for company in companies {
                if company.isDeletedByUser {
                    pushDeleteCompany(company)
                } else {
                    pushCompany(company, ownerUid: uid)
                }
            }
        }
        
        let memberReq: NSFetchRequest<Member> = Member.fetchRequest()
        memberReq.predicate = NSPredicate(format: "isSynced == NO OR isSynced == nil")
        if let members = try? context.fetch(memberReq) {
            for member in members {
                if member.isDeletedByUser { pushDeleteMember(member) }
                else { pushMember(member, ownerUid: uid) }
            }
        }
        
        let txReq: NSFetchRequest<Transaction> = Transaction.fetchRequest()
        txReq.predicate = NSPredicate(format: "isSynced == NO OR isSynced == nil")
        if let txs = try? context.fetch(txReq) {
            for tx in txs {
                if tx.isDeletedByUser { pushDeleteTransaction(tx) }
                else { pushTransaction(tx, ownerUid: uid) }
            }
        }
    }
    
    private func pushCompany(_ company: Company, ownerUid: String) {
        if company.id == nil { company.id = UUID().uuidString }
        guard let id = company.id else { return }
        
        let data: [String: Any] = [
            "name": company.name ?? "",
            "createdAt": company.createdAt ?? Date(),
            "updatedAt": company.updatedAt ?? Date(),
            "ownerUid": company.ownerUid ?? ownerUid,
            "isDeletedByUser": false
        ]
        db.collection("companies").document(id).setData(data, merge: true) { [weak self] error in
            if let error = error { print("pushCompany error:", error.localizedDescription); return }
            DispatchQueue.main.async {
                company.isSynced = true
                CoreDataManager.save()
            }
        }
    }
    
    private func pushMember(_ member: Member, ownerUid: String) {
        if member.id == nil { member.id = UUID().uuidString }
        guard let id = member.id, let companyId = member.company?.id else { return }
        
        let data: [String: Any] = [
            "name": member.name ?? "",
            "companyId": companyId,
            "updatedAt": member.updatedAt ?? Date(),
            "ownerUid": ownerUid,
            "isDeletedByUser": false
        ]
        db.collection("members").document(id).setData(data, merge: true) { [weak self] error in
            if let error = error { print("pushMember error:", error.localizedDescription); return }
            DispatchQueue.main.async {
                member.isSynced = true
                CoreDataManager.save()
            }
        }
    }
    
    private func pushTransaction(_ tx: Transaction, ownerUid: String) {
        if tx.id == nil { tx.id = UUID().uuidString }
        guard let id = tx.id,
              let companyId = tx.company?.id,
              let memberId = tx.member?.id else { return }
        
        let data: [String: Any] = [
            "date": tx.date ?? Date(),
            "type": tx.type ?? "invest",
            "amount": tx.amount,
            "itemDescription": tx.itemDescription ?? "",
            "category": tx.category ?? "",
            "companyId": companyId,
            "memberId": memberId,
            "updatedAt": tx.updatedAt ?? Date(),
            "ownerUid": ownerUid,
            "isDeletedByUser": false
        ]
        db.collection("transactions").document(id).setData(data, merge: true) { [weak self] error in
            if let error = error { print("pushTransaction error:", error.localizedDescription); return }
            DispatchQueue.main.async {
                tx.isSynced = true
                CoreDataManager.save()
            }
        }
    }
    
    // MARK: - Push deletes
    
    private func pushDeleteCompany(_ company: Company) {
        guard let id = company.id else {
            DispatchQueue.main.async {
                self.context.delete(company)
                CoreDataManager.save()
            }
            return
        }
        db.collection("companies").document(id).delete { [weak self] error in
            if let error = error { print("deleteCompany error:", error.localizedDescription); return }
            guard let self = self else { return }
            self.deleteChildrenInFirestore(companyId: id)
            DispatchQueue.main.async {
                self.context.delete(company)
                CoreDataManager.save()
                NotificationCenter.default.post(name: .syncDidUpdate, object: nil)
            }
        }
    }
    
    private func deleteChildrenInFirestore(companyId: String) {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        db.collection("members")
            .whereField("companyId", isEqualTo: companyId)
            .whereField("ownerUid", isEqualTo: uid)
            .getDocuments { snapshot, error in
                if let error = error { print("deleteChildren members:", error.localizedDescription); return }
                snapshot?.documents.forEach { $0.reference.delete() }
            }
        
        db.collection("transactions")
            .whereField("companyId", isEqualTo: companyId)
            .whereField("ownerUid", isEqualTo: uid)
            .getDocuments { snapshot, error in
                if let error = error { print("deleteChildren txs:", error.localizedDescription); return }
                snapshot?.documents.forEach { $0.reference.delete() }
            }
    }
    
    private func pushDeleteMember(_ member: Member) {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        guard let id = member.id else {
            // Never synced — just delete locally
            DispatchQueue.main.async {
                self.context.delete(member)
                CoreDataManager.save()
                NotificationCenter.default.post(name: .syncDidUpdate, object: nil)
            }
            return
        }
        
        // 1. Delete all transactions in Firestore that belong to this member
        db.collection("transactions")
            .whereField("memberId", isEqualTo: id)
            .whereField("ownerUid", isEqualTo: uid)
            .getDocuments { snapshot, error in
                if let error = error {
                    print("deleteMember children transactions error:", error.localizedDescription)
                    return
                }
                snapshot?.documents.forEach { $0.reference.delete() }
                
                // 2. Then delete the member document itself
                self.db.collection("members").document(id).delete { [weak self] error in
                    if let error = error {
                        print("deleteMember error:", error.localizedDescription)
                        return
                    }
                    DispatchQueue.main.async {
                        self?.context.delete(member)
                        CoreDataManager.save()
                        NotificationCenter.default.post(name: .syncDidUpdate, object: nil)
                    }
                }
            }
    }
    
    private func pushDeleteTransaction(_ tx: Transaction) {
        guard let id = tx.id else {
            DispatchQueue.main.async {
                self.context.delete(tx)
                CoreDataManager.save()
            }
            return
        }
        db.collection("transactions").document(id).delete { [weak self] error in
            if let error = error { print("deleteTransaction error:", error.localizedDescription); return }
            DispatchQueue.main.async {
                self?.context.delete(tx)
                CoreDataManager.save()
                NotificationCenter.default.post(name: .syncDidUpdate, object: nil)
            }
        }
    }
    
    // MARK: - Listeners
    
    private func attachListeners(uid: String) {
        let companyListener = db.collection("companies")
            .whereField("ownerUid", isEqualTo: uid)
            .addSnapshotListener { [weak self] snapshot, error in
                if let error = error { print("company listener error:", error.localizedDescription); return }
                guard let snapshot = snapshot else { return }
                DispatchQueue.main.async {
                    print("COMPANY snapshot docs:", snapshot.documents.count)
                    for change in snapshot.documentChanges {
                        switch change.type {
                        case .added, .modified:
                            self?.applyRemoteCompany(change.document.data(), id: change.document.documentID)
                        case .removed:
                            self?.removeLocalCompany(id: change.document.documentID)
                        }
                    }
                    self?.initialCompaniesDone = true
                    self?.tryFlushAllPending()
                }
            }
        listeners.append(companyListener)
        
        let memberListener = db.collection("members")
            .whereField("ownerUid", isEqualTo: uid)
            .addSnapshotListener { [weak self] snapshot, error in
                if let error = error { print("member listener error:", error.localizedDescription); return }
                guard let snapshot = snapshot else { return }
                DispatchQueue.main.async {
                    print("MEMBER snapshot docs:", snapshot.documents.count)
                    for change in snapshot.documentChanges {
                        switch change.type {
                        case .added, .modified:
                            self?.applyRemoteMember(change.document.data(), id: change.document.documentID)
                        case .removed:
                            self?.removeLocalMember(id: change.document.documentID)
                        }
                    }
                    self?.initialMembersDone = true
                    self?.tryFlushAllPending()
                }
            }
        listeners.append(memberListener)
        
        let txListener = db.collection("transactions")
            .whereField("ownerUid", isEqualTo: uid)
            .addSnapshotListener { [weak self] snapshot, error in
                if let error = error { print("transaction listener error:", error.localizedDescription); return }
                guard let snapshot = snapshot else { return }
                DispatchQueue.main.async {
                    print("TX snapshot docs:", snapshot.documents.count)
                    for change in snapshot.documentChanges {
                        switch change.type {
                        case .added, .modified:
                            self?.applyRemoteTransaction(change.document.data(), id: change.document.documentID)
                        case .removed:
                            self?.removeLocalTransaction(id: change.document.documentID)
                        }
                    }
                    self?.initialTransactionsDone = true
                    self?.tryFlushAllPending()
                }
            }
        listeners.append(txListener)
    }
    
    private func tryFlushAllPending() {
        guard initialCompaniesDone, initialMembersDone, initialTransactionsDone else { return }
        flushPending()
    }
    
    // MARK: - Apply remote changes (main thread)
    
    private func applyRemoteCompany(_ data: [String: Any], id: String) {
        let req: NSFetchRequest<Company> = Company.fetchRequest()
        req.predicate = NSPredicate(format: "id == %@", id)
        let existing = (try? context.fetch(req))?.first
        
        if let existing = existing {
            if let remoteUpdated = data["updatedAt"] as? Timestamp,
               let localUpdated = existing.updatedAt,
               remoteUpdated.dateValue() > localUpdated {
                existing.name = data["name"] as? String
                existing.createdAt = (data["createdAt"] as? Timestamp)?.dateValue() ?? existing.createdAt
                existing.updatedAt = remoteUpdated.dateValue()
                existing.ownerUid = data["ownerUid"] as? String
                existing.isSynced = true
            }
        } else {
            let company = Company(context: context)
            company.id = id
            company.name = data["name"] as? String
            company.createdAt = (data["createdAt"] as? Timestamp)?.dateValue() ?? Date()
            company.updatedAt = (data["updatedAt"] as? Timestamp)?.dateValue() ?? Date()
            company.ownerUid = data["ownerUid"] as? String
            company.isSynced = true
            company.isDeletedByUser = false
        }
        CoreDataManager.save()
        NotificationCenter.default.post(name: .syncDidUpdate, object: nil)
        flushPending()
    }
    
    private func applyRemoteMember(_ data: [String: Any], id: String) {
        let companyId = data["companyId"] as? String ?? ""
        
        let cReq: NSFetchRequest<Company> = Company.fetchRequest()
        cReq.predicate = NSPredicate(format: "id == %@", companyId)
        guard let company = (try? context.fetch(cReq))?.first else {
            pendingMembers.append((data, id))
            return
        }
        
        let req: NSFetchRequest<Member> = Member.fetchRequest()
        req.predicate = NSPredicate(format: "id == %@", id)
        let existing = (try? context.fetch(req))?.first
        
        if let existing = existing {
            if let remoteUpdated = data["updatedAt"] as? Timestamp,
               let localUpdated = existing.updatedAt,
               remoteUpdated.dateValue() > localUpdated {
                existing.name = data["name"] as? String
                existing.updatedAt = remoteUpdated.dateValue()
                existing.company = company
                existing.isSynced = true
                existing.isDeletedByUser = false
            }
        } else {
            let member = Member(context: context)
            member.id = id
            member.name = data["name"] as? String
            member.updatedAt = (data["updatedAt"] as? Timestamp)?.dateValue() ?? Date()
            member.company = company
            member.isSynced = true
            member.isDeletedByUser = false
        }
        print("applyRemoteMember id=\(id) companyId=\(data["companyId"] ?? "nil") pending=\(pendingMembers.count)")
        CoreDataManager.save()
        NotificationCenter.default.post(name: .syncDidUpdate, object: nil)
        flushPending()
    }
    
    private func applyRemoteTransaction(_ data: [String: Any], id: String) {
        let companyId = data["companyId"] as? String ?? ""
        let memberId = data["memberId"] as? String ?? ""
        
        let cReq: NSFetchRequest<Company> = Company.fetchRequest()
        cReq.predicate = NSPredicate(format: "id == %@", companyId)
        guard let company = (try? context.fetch(cReq))?.first else {
            pendingTransactions.append((data, id))
            return
        }
        
        let mReq: NSFetchRequest<Member> = Member.fetchRequest()
        mReq.predicate = NSPredicate(format: "id == %@", memberId)
        guard let member = (try? context.fetch(mReq))?.first else {
            pendingTransactions.append((data, id))
            return
        }
        
        let req: NSFetchRequest<Transaction> = Transaction.fetchRequest()
        req.predicate = NSPredicate(format: "id == %@", id)
        let existing = (try? context.fetch(req))?.first
        
        if let existing = existing {
            if let remoteUpdated = data["updatedAt"] as? Timestamp,
               let localUpdated = existing.updatedAt,
               remoteUpdated.dateValue() > localUpdated {
                existing.date = (data["date"] as? Timestamp)?.dateValue()
                existing.type = data["type"] as? String
                existing.amount = data["amount"] as? Double ?? 0
                existing.itemDescription = data["itemDescription"] as? String
                existing.category = data["category"] as? String
                existing.updatedAt = remoteUpdated.dateValue()
                existing.company = company
                existing.member = member
                existing.isSynced = true
                existing.isDeletedByUser = false
            }
        } else {
            let tx = Transaction(context: context)
            tx.id = id
            tx.date = (data["date"] as? Timestamp)?.dateValue() ?? Date()
            tx.type = data["type"] as? String ?? "invest"
            tx.amount = data["amount"] as? Double ?? 0
            tx.itemDescription = data["itemDescription"] as? String
            tx.category = data["category"] as? String
            tx.updatedAt = (data["updatedAt"] as? Timestamp)?.dateValue() ?? Date()
            tx.company = company
            tx.member = member
            tx.isSynced = true
            tx.isDeletedByUser = false
        }
        print("applyRemoteTransaction id=\(id) companyId=\(data["companyId"] ?? "nil") memberId=\(data["memberId"] ?? "nil") pending=\(pendingTransactions.count)")
        CoreDataManager.save()
        NotificationCenter.default.post(name: .syncDidUpdate, object: nil)
    }
    
    private func flushPending() {
        if pendingMembers.isEmpty && pendingTransactions.isEmpty { return }
        
        let members = pendingMembers
        pendingMembers.removeAll()
        for (data, id) in members { applyRemoteMember(data, id: id) }
        
        let txs = pendingTransactions
        pendingTransactions.removeAll()
        for (data, id) in txs { applyRemoteTransaction(data, id: id) }
        
        if !pendingMembers.isEmpty || !pendingTransactions.isEmpty {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.flushPending()
            }
        }
    }
    
    // MARK: - Remove local on remote delete
    
    private func removeLocalCompany(id: String) {
        let req: NSFetchRequest<Company> = Company.fetchRequest()
        req.predicate = NSPredicate(format: "id == %@", id)
        if let existing = (try? context.fetch(req))?.first {
            context.delete(existing)
            CoreDataManager.save()
            NotificationCenter.default.post(name: .syncDidUpdate, object: nil)
        }
    }
    
    private func removeLocalMember(id: String) {
        let req: NSFetchRequest<Member> = Member.fetchRequest()
        req.predicate = NSPredicate(format: "id == %@", id)
        if let existing = (try? context.fetch(req))?.first {
            context.delete(existing)
            CoreDataManager.save()
            NotificationCenter.default.post(name: .syncDidUpdate, object: nil)
        }
    }
    
    private func removeLocalTransaction(id: String) {
        let req: NSFetchRequest<Transaction> = Transaction.fetchRequest()
        req.predicate = NSPredicate(format: "id == %@", id)
        if let existing = (try? context.fetch(req))?.first {
            context.delete(existing)
            CoreDataManager.save()
            NotificationCenter.default.post(name: .syncDidUpdate, object: nil)
        }
    }
}

extension Notification.Name {
    static let syncDidUpdate = Notification.Name("syncDidUpdate")
}
