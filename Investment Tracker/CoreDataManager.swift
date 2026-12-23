//
//  CoreDataManager.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 23/12/2026.
//

import Foundation
import CoreData
import UIKit

enum CoreDataManager {
    static var context: NSManagedObjectContext {
        (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    }
    
    static func save() {
        (UIApplication.shared.delegate as? AppDelegate)?.saveContext()
    }
}
