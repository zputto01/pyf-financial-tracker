//
//  Expense+CoreDataProperties.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 06/06/2025.
//
//

import Foundation
import CoreData


extension Expense {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Expense> {
        return NSFetchRequest<Expense>(entityName: "Expense")
    }

    @NSManaged public var amount: Double
    @NSManaged public var category: String?
    @NSManaged public var date: Date?
    @NSManaged public var expensedescription: String?
    @NSManaged public var expenseID: UUID?
    @NSManaged public var notes: String?

}

extension Expense : Identifiable {

}
