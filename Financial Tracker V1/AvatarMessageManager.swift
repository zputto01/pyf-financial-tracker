//
//  AvatarMessageManager.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 27/06/2025.
//

import Foundation


//Enum predefines a set list of screens that can be used for switch/case
enum ScreenContext {
    case dashboard(budget: BudgetEntity)
    case addExpense(description: String)
    case budgetSetup(monthlyIncome: Double)
    // ...more contexts
}


class AvatarMessageManager {
    //Using switch/case the message is tailored to that screen.
    static func message(for context: ScreenContext) -> String {
        switch context {
        case .dashboard(let budget):
            return "Looks like you’ve got £\(budget.monthlyIncome - budget.rentMortgage) left to play with!"
        case .addExpense(let description):
            return description.isEmpty ? "What did you spend on? Start typing to get a category!" : "Nice! That might go under"
        case .budgetSetup(let income):
            return income < 1000 ? "Consider revisiting essential costs on a low income." : "Great start! Let’s allocate your income wisely."
        }
    }
}
