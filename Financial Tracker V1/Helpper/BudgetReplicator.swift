//
//  BudgetReplicator.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 30/06/2025.
//

import Foundation

import CoreData

struct BudgetReplicator {
    
    //Function that fetches the most recent budget from core data. If the current month is newer than the core data month, it will create a new budget entity with empty categoroies, to start the budgeted period again.
    static func copyLastBudgetIfNewMonth(context: NSManagedObjectContext) {
        
        //Fetches most recent budget entity by limting to 1
        let fetchRequest: NSFetchRequest<BudgetEntity> = BudgetEntity.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "month", ascending: false)]
        fetchRequest.fetchLimit = 1
        
        do {
            if let lastBudget = try context.fetch(fetchRequest).first {
                
                //Takes just month and year from the month comparison no time, to avoid complications
                let calendar = Calendar.current
                let currentMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: Date()))!
                let lastBudgetMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: lastBudget.month ?? Date()))!
                
                // If a newer month has started, create new budget entity
                if currentMonth > lastBudgetMonth {
                    let newBudget = BudgetEntity(context: context)
                    newBudget.budgetID = UUID()
                    newBudget.month = currentMonth
                    newBudget.monthlyIncome = lastBudget.monthlyIncome
                    newBudget.rentMortgage = lastBudget.rentMortgage
                    newBudget.savingsGoalPercentage = lastBudget.savingsGoalPercentage
                    
                    // Copy all category budgets and created new category budget entities and links to the new budget
                    if let categories = lastBudget.categoryBudgets as? Set<CategoryBudgetEntity> {
                        for oldCat in categories {
                            let newCat = CategoryBudgetEntity(context: context)
                            newCat.category = oldCat.category
                            newCat.allocatedAmount = oldCat.allocatedAmount
                            newCat.budget = newBudget
                        }
                    }
                    
                    try context.save()
                    print("New monthly budget created for \(currentMonth).")
                }
            }
        } catch {
            print("Failed to check or create new budget: \(error)")
        }
    }
    
}
