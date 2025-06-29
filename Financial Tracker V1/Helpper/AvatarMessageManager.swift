//
//  AvatarMessageManager.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 27/06/2025.
//

import Foundation


//Enum predefines a set list of screens that can be used for switch/case
enum ScreenContext {
    case dashboard(insights: DashboardInsights)
    case addExpense(description: String)
    case budgetSetup(monthlyIncome: Double)
    // ...more contexts
}


class AvatarMessageManager {
    
    //Using switch/case the message is tailored to that screen.
    static func message(for context: ScreenContext) -> String {
        switch context {
        case .dashboard(let insights):
                    if insights.hasOverspending {
                        return "You've spent more than your budget this month. Let' see how we can get you back on track next month." //Add quiz question link here
                    } else if insights.savingsProgress >= 1.0 {
                        return "You've hit your savings target. Excellent work!" //Add users name here
                    } else if let firstWarning = insights.categoryWarnings.first {
                        return firstWarning
                    } else {
                        return "You're managing your budget well. Keep going!"
                    }
        case .addExpense(let description):
            return description.isEmpty ? "What did you spend on? Start typing to get a category!" : "Nice! That might go under"
        case .budgetSetup(let income):
            return income < 1000 ? "Consider revisiting essential costs on a low income." : "Great start! Let’s allocate your income wisely."
        }
    }
}
