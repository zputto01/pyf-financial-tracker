//
//  CategoryBudgetEntity+CoreDataProperties.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 12/06/2025.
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

}

extension CategoryBudgetEntity : Identifiable {

}
