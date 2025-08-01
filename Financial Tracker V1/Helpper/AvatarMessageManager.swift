//
//  AvatarMessageManager.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 27/06/2025.
//

import Foundation
import CoreData

//Enum predefines a set list of screens that can be used for switch/case
enum ScreenContext {
    case dashboard(insights: DashboardInsights)
    case addExpense(insights: ExpenseInsights)
    case budgetSetup(insights: BudgetSetupInsights)
    case challenge(insights: ChallengeInsights)
    // ...more contexts
}




class AvatarMessageManager {
    
    
    
    //Func to fetch the user's name for avatar messages
    private static func getUserName(context: NSManagedObjectContext) -> String {
        let request: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
        request.fetchLimit = 1
        do {
            let user = try context.fetch(request).first
            return user?.name ?? "You"
        } catch {
            print("❌ Failed to fetch user name: \(error)")
            return "You"
        }
    }
    
    
    
    //Using switch/case the message is tailored to that screen.
    static func message(for context: ScreenContext, in managedObjectContext: NSManagedObjectContext) -> String {
        
        let name = getUserName(context: managedObjectContext)
        switch context {
        case .dashboard(let insights):
            if insights.hasOverspending {
                return "You've spent more than your budget this month \(name). Let' see how we can get you back on track next month." //Add quiz question link here
            } else if insights.savingsProgress >= 1.0 {
                return "You've hit your savings target \(name). Excellent work!"
            } else if let firstWarning = insights.categoryWarnings.first {
                return firstWarning
            } else{
                let options = [
                "You're managing your budget well \(name). Keep going!",
                "Nice work \(name)! You're staying on track.",
                "You're doing a great job budgeting, \(name) – keep it up!",
                "Things are looking good, \(name). Keep watching those pennies!"
            ]
            return options.randomElement() ?? "You're doing great, \(name)!"
        }
        case .addExpense(let insights):
            if insights.isInFuture {
                return "⛔️ This expense is dated in the future. Please check \(name)."
            } else if insights.category == "Savings" {
                return "💰 Saving money is great! Keep up the good work \(name)."
            }
            else if insights.isOverTotalBudget {
                return "🚫 This expense exceeds your total monthly budget."
            } else if insights.isOverCategoryBudget {
                return "🚫 This expense is more than you allocated for \(insights.category)."
            } else if insights.isNearingCategoryLimit {
                return "⚠️ You’ve used over 80% of your \(insights.category) budget."
            } else {
                return "✅ Looks good \(name). Tracking every penny keeps you in control!"
            }
        case .budgetSetup(let insights):
            if insights.startState {
                return "Great \(name)! Let's get started setting up your budget."
            } else if insights.isLowIncome {
                return "💡 Oh dear! Your income is too low you cant afford your rent, check again that you have put the right income amount in."
            } else if insights.rentToIncomeRatio > 0.5 {
                return "⚠️ Rent takes up over 50% of your income."
            } else if insights.isOverSpending {
                return "⛔️ Your rent and savings exceed half your income. Adjust to avoid not having enough money for essentials."
            } else {
                return "✅ You're on track. Let’s break down your budget next."
            }
        case .challenge(let insights):
            if insights.totalActive == 0 {
                return "\(name), you don’t have any active challenges. Tap a card below to get started!"
            } else if insights.nearlyComplete {
                return "You’re so close to completing a challenge, \(name)! Keep pushing forward!"
            } else if insights.completedCount > 0 {
                return "Awesome work \(name)! You’ve already completed \(insights.completedCount) challenge(s)."
            } else {
                return "Keep going \(name)! You’ve got this 💪"
            }
        }
    }
}
