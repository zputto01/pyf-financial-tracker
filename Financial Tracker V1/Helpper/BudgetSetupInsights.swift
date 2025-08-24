//
//  BudgetSetupInsights.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 16/07/2025.
//

import Foundation

struct BudgetSetupInsights {
    let income: Double
    let rent: Double
    let savings: Double
    let rentToIncomeRatio: Double
    
    
    var isLowIncome: Bool {
        income < rent + savings
    }
    
    var isOverSpending: Bool {
        (rent + savings) > (income * 0.5)
    }
    
    var startState: Bool {
        income == 0 || rent == 0    }
}
