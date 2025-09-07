//
//  AddExpenseInsight.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 16/07/2025.
//

import Foundation


//Model to allow Avatar Message Manager to populate messages for add expense view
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
