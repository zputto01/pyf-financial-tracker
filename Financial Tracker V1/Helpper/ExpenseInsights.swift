//
//  AddExpenseInsight.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 16/07/2025.
//

import Foundation


//Data structure to help power Avatar Messages on the add expense screen to give dynamic feedback on the expense vs budget
struct ExpenseInsights {
    let amount: Double
    let category: String
    let allocated: Double
    let spentSoFar: Double
    let budgetLimit: Double
    let expenseDate: Date
    
    
    var isOverTotalBudget: Bool {
        amount > budgetLimit
    }
    
    var isOverCategoryBudget: Bool {
        allocated > 0 && amount > allocated
    }
    
    var isNearingCategoryLimit: Bool {
        allocated > 0 && (spentSoFar + amount) >= (allocated * 0.8)
    }
    
    var isInFuture: Bool {
        expenseDate > Date()
    }
    
    
}
