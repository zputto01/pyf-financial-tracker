//
//  ExpenseEntity+CoreDataProperties.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 18/06/2025.
//
//

import Foundation
import CoreData


extension ExpenseEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<ExpenseEntity> {
        return NSFetchRequest<ExpenseEntity>(entityName: "ExpenseEntity")
    }

    @NSManaged public var amount: Double
    @NSManaged public var category: String?
    @NSManaged public var date: Date?
    @NSManaged public var expensedescription: String?
    @NSManaged public var expenseID: UUID?
    @NSManaged public var notes: String?
    @NSManaged public var categoryBudget: CategoryBudgetEntity?

}

extension ExpenseEntity : Identifiable {

}
