//
//  BudgetEntity+CoreDataProperties.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 12/06/2025.
//
//

import Foundation
import CoreData


extension BudgetEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<BudgetEntity> {
        return NSFetchRequest<BudgetEntity>(entityName: "BudgetEntity")
    }

    @NSManaged public var budgetID: UUID?
    @NSManaged public var month: Date?
    @NSManaged public var monthlyIncome: Double
    @NSManaged public var rentMortgage: Double
    @NSManaged public var savingsGoalPercentage: Int64
    @NSManaged public var categoryBudgets: NSSet?

}

// MARK: Generated accessors for categoryBudgets
extension BudgetEntity {

    @objc(addCategoryBudgetsObject:)
    @NSManaged public func addToCategoryBudgets(_ value: CategoryBudgetEntity)

    @objc(removeCategoryBudgetsObject:)
    @NSManaged public func removeFromCategoryBudgets(_ value: CategoryBudgetEntity)

    @objc(addCategoryBudgets:)
    @NSManaged public func addToCategoryBudgets(_ values: NSSet)

    @objc(removeCategoryBudgets:)
    @NSManaged public func removeFromCategoryBudgets(_ values: NSSet)

}

extension BudgetEntity : Identifiable {

}
