//
//  BudgetViewModel.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 12/06/2025.
//

import Foundation

import CoreData




//MARK: ViewModel for the logic related to budget specifically setting up of the budget
class BudgetViewModel: ObservableObject {
    @Published var monthlyIncome: Double = 0.0
    @Published var rentMortgage: Double = 0.0
    @Published var savingsGoalPercentage: Double = 10
    @Published var month: Date = Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: Date())) ?? Date() //Only uses month and year from current date and sets it to the 1st of the month. This is so only one budget per month and avoid duplicates as all budgets start on 1st.
    
    
    
    //MARK: Realtime display of category amounts - before saving budget. % Figures now based on 50/30/20 rule.
    var savingsGoalAmount: Double {
        return monthlyIncome * (savingsGoalPercentage / 100)
    }
    
    var remainingAfterSavingsAndRent: Double {
        return monthlyIncome - rentMortgage - savingsGoalAmount
    }

    var foodAllocation: Double {
        return remainingAfterSavingsAndRent * 0.31
    }
    
    var billsAllocation: Double {
        return remainingAfterSavingsAndRent * 0.26
    }

    var travelAllocation: Double {
        return remainingAfterSavingsAndRent * 0.13
    }

    var funAllocation: Double {
        return remainingAfterSavingsAndRent * 0.2
    }
    
    var MiscAllocation: Double {
        return remainingAfterSavingsAndRent * 0.1
    }
    
    var rentMortgageAllocation: Double {
        return rentMortgage
    }
    
    var formattedBudgetMonth: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "LLLL yyyy"
        return formatter.string(from: month)
    }
    
    
    //MARK: Method to save budget
    func saveBudget(context: NSManagedObjectContext) -> BudgetEntity? {
        let newBudget = BudgetEntity(context: context)
        newBudget.budgetID = UUID()
        newBudget.monthlyIncome = monthlyIncome
        newBudget.rentMortgage = rentMortgage
        newBudget.savingsGoalPercentage = Int64(savingsGoalPercentage)
        newBudget.month = month
        
        
        //Fetching the predefined CategoryBudget entities
        let request: NSFetchRequest<CategoryBudgetEntity> = CategoryBudgetEntity.fetchRequest()
        
        do {
            let categories = try context.fetch(request)
            
            //Loop through each category and assign an amount - using switch/case - good for extensibility
            for category in categories {
                        guard let name = category.category?.lowercased() else { continue }
                    
                    switch name {
                        case "food":
                        category.allocatedAmount = foodAllocation
                        case "fun":
                        category.allocatedAmount = funAllocation
                        case "travel":
                        category.allocatedAmount = travelAllocation
                        case "housing":
                        category.allocatedAmount = rentMortgageAllocation
                        case "savings":
                        category.allocatedAmount = savingsGoalAmount
                        case "bills":
                        category.allocatedAmount = billsAllocation
                        case "miscellaneous":
                        category.allocatedAmount = MiscAllocation
                        default:
                            category.allocatedAmount = 0.0
                        }

                        category.budget = newBudget
                    }
            
            try validate()
            try context.save()
            print("Budget saved: Monthly income £\(monthlyIncome) with rent or mortgage £\(rentMortgage)")
            return newBudget
            
        } catch {
            print("Failed to save budget")
            return nil
        }
    }
    
    
    //MARK: Function to check if input is valid
    func isValid() -> Bool {
        return monthlyIncome > 0 && rentMortgage >= 0 && (rentMortgage < monthlyIncome)
    }
    
    //MARK: Validate check to throw exception
    func validate() throws {
        if monthlyIncome <= 0 {
            throw ValidationError.invalidAmount
        }
        if rentMortgage < 0 {
            throw ValidationError.invalidAmount
        }
        if  !(rentMortgage < monthlyIncome) {
            throw ValidationError.rentLowerThanIncome
        }
    }

    //Switch case - validation message terminal - Using enums - seperate logic better, scalable and resuable
    enum ValidationError: Error, LocalizedError {
        case invalidAmount
        case rentLowerThanIncome


        var errorDescription: String? {
            switch self {
            case .invalidAmount:
                return "Amount must be greater than zero."
            case .rentLowerThanIncome:
                return "Please input a rent or mortgage amount that is lower than income amount"
            }
        }
    }
   
    //MARK: Validation Message in UI
    func getValidationMessage() -> String {
        if monthlyIncome <= 0 {
            return "Monthly income must be more than 0"
        }
        if rentMortgage < 0 {
            return "Rent or mortgage must be equal or more than 0"
        }
        if !(rentMortgage < monthlyIncome) {
            return "Please enter a rent or mortgage amount that is lower than your income"
        }
        return "Unknown validation error."
    }

    

    //Function for avatar messages for the budget setup screen
    func generateBudgetSetupInsights() -> BudgetSetupInsights {
        let ratio = rentMortgage / max(monthlyIncome, 1)

        return BudgetSetupInsights(
            income: monthlyIncome,
            rent: rentMortgage,
            savings: savingsGoalAmount,
            rentToIncomeRatio: ratio
            
        )
    }
    
    //Variable to guard the pie chart in the budget setup page to no 0 or NaN values can be rendered 
    var totalAllocations: Double {
        foodAllocation + MiscAllocation + travelAllocation + funAllocation +
        rentMortgageAllocation + billsAllocation + savingsGoalAmount
    }

}
