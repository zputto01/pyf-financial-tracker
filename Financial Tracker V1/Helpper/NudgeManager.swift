//
//  NudgeManager.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 13/07/2025.
//

import Foundation

enum HelpTopic {
    case rent
    case monthlyIncome
    case savingsGoal
    case categoryAllocation
    case expenseAmount
    case expenseDescription
    case expenseCategory
    case expenseDate
    case expenseNotes

    var key: String {
        switch self {
        case .rent: return "rent_info"
        case .monthlyIncome: return "monthly_income_info"
        case .savingsGoal: return "savings_goal_info"
        case .categoryAllocation: return "category_allocation_info"
        case .expenseAmount: return "expenses_amount_info"
        case .expenseDescription: return "expenses_description_info"
        case .expenseCategory: return "expenses_category_info"
        case .expenseDate: return "expenses_date_info"
        case .expenseNotes: return "expenses_notes_info"
        }
    }
}

struct HelpTip {
    let title: String
    let message: String
}

//Class to hold the text for the information buttons
class NudgeManager {
    static func getHelpTip(for topic: HelpTopic) -> HelpTip {
            switch topic {
        case .rent:
            return HelpTip(
                title: "Housing",
                                message: "This is your rent or mortgage, it is one of your biggest fixed expenses. We use it to determine your essential cost-of-living baseline."
                            )
        
            case .monthlyIncome:
                return HelpTip(
                    title: "Monthly Income",
                                    message: "Your monthly income helps us determine what budget you have to work with over the month, don't forget to put in all your income sources! (Pssst...make sure it includes your side hustle! And after all your taxes!) 🐵"
                                )
            case .savingsGoal:
                return HelpTip(
                    title: "Pay Yourself First",
                                    message: "Its time to become an investor and invest in you! 🫵 This is a budgeting strategy that involves allocating a portion of your income towards saving and investing before covering other essential expenses. It's a powerful way to build wealth and achieve your financial goals! We have set it at 10% of your income to start you off gently, but you can always increase it if you're feeling generous and want to become a millionaire! 💸"
                                )
            case .categoryAllocation:
                return HelpTip(
                    title: "Your budget",
                                    message: "We prepopulated your budget based on your income and expenses. This is based on a 50/30/20 budget rule, which is a simple guideline that suggests allocating 50% of your income to necessities, 30% to wants, and 20% to savings and debt repayment. You can always adjust these percentages to suit your own needs and preferences! 💰"
                                )
            case .expenseAmount:
                return HelpTip(
                    title: "Expense",
                                    message: "What did you spend your money on 💰? Enter the total amount for your purchase and lets see how that affects your budget"
                                )
            case .expenseDescription:
                return HelpTip(
                    title: "Description",
                                    message: "Go on...tell us what you spent your money on, the company or the product desciption is fine, either will help us better understand your spending. And even better we are going to automatically categorise this expense for you! Magic right!? 😎"
                                )
            case .expenseCategory:
                return HelpTip(
                    title: "Category",
                                    message: "How did we do? We have automatically categorised your expense. If not correct, no worries, just tap on the category and select the one that best fits your purchase."
                                )
            case .expenseDate:
                return HelpTip(
                    title: "When did you spend?",
                                    message: "We set the date as today for you, but if you want to change it, just tap on the date picker and select the date you spent your money."
                                )
            case .expenseNotes:
                return HelpTip(
                    title: "Anything else?",
                                    message: "Totally optional but if you want to add any extra notes about your expense, just tap here and add them."
                                )
                
        }
    }
}
