//
//  CategoryBudgetEntity+CoreDataProperties.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 18/06/2025.
//
//

import Foundation
import CoreData


extension CategoryBudgetEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<CategoryBudgetEntity> {
        return NSFetchRequest<CategoryBudgetEntity>(entityName: "CategoryBudgetEntity")
    }

    @NSManaged public var allocatedAmount: Double
    @NSManaged public var category: String?
    @NSManaged public var categoryIcon: String?
    @NSManaged public var progress: Double
    @NSManaged public var budget: BudgetEntity?
    @NSManaged public var expenses: NSSet?

}

// MARK: Generated accessors for expenses
extension CategoryBudgetEntity {

    @objc(addExpensesObject:)
    @NSManaged public func addToExpenses(_ value: ExpenseEntity)

    @objc(removeExpensesObject:)
    @NSManaged public func removeFromExpenses(_ value: ExpenseEntity)

    @objc(addExpenses:)
    @NSManaged public func addToExpenses(_ values: NSSet)

    @objc(removeExpenses:)
    @NSManaged public func removeFromExpenses(_ values: NSSet)

}

extension CategoryBudgetEntity : Identifiable {

}
