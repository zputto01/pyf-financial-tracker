//
//  ExpenseViewModel.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 31/05/2025.
//

import Foundation

import CoreData

//MARK: ViewModel for expense related logic
class ExpenseViewModel: ObservableObject {
    @Published var amount: Double = 0.0
    @Published var notes: String = ""
    @Published var date: Date = Date()
    @Published var expensedescription: String = ""
    
    @Published var selectedCategory: CategoryBudgetEntity?
    @Published var availableCategories: [CategoryBudgetEntity] = []
    
    @Published var editingExpense: ExpenseEntity?
    @Published var budget: BudgetEntity?
    
    @Published var showMissingBudgetAlert = false
    
    
    

    //MARK: Function to load the latest busdget, rather than pass a budget into the view model
    func loadLatestBudget(context: NSManagedObjectContext) {
            let fetchRequest: NSFetchRequest<BudgetEntity> = BudgetEntity.fetchRequest()
            fetchRequest.sortDescriptors = [NSSortDescriptor(key: "month", ascending: false)]
            fetchRequest.fetchLimit = 1

            do {
                if let budget = try context.fetch(fetchRequest).first {
                    self.budget = budget
                    self.availableCategories = budget.categoryBudgets?.allObjects as? [CategoryBudgetEntity] ?? []
                    self.selectedCategory = availableCategories.first
                    print("Budget and categories loaded")
                } else {
                    print("No budget found")
                }
            } catch {
                print("Failed to load budget: \(error)")
            }
        }
    
    
    
    //MARK: Method to save expenses
    func saveExpense(context: NSManagedObjectContext) {
        guard let selectedCategory = selectedCategory else {
                    print("No category selected")
                    return
                }
        
        let newExpense = ExpenseEntity(context: context)
        newExpense.expenseID = UUID()
        newExpense.amount = amount
    
        newExpense.notes = notes
        newExpense.date = date
        newExpense.expensedescription = expensedescription
        
        newExpense.category = selectedCategory.category
        let selectedCategoryID = selectedCategory.objectID

        do {
            // Search for month the expense is dated is logged in
            let calendar = Calendar.current
            let startOfExpenseMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: date))!
            let endOfExpenseMonth = calendar.date(byAdding: .month, value: 1, to: startOfExpenseMonth)!

            // Fetch the budget that matches the month of the expense
            let budgetRequest: NSFetchRequest<BudgetEntity> = BudgetEntity.fetchRequest()
            budgetRequest.predicate = NSPredicate(format: "month >= %@ AND month < %@", startOfExpenseMonth as NSDate, endOfExpenseMonth as NSDate)

            if let matchingBudget = try context.fetch(budgetRequest).first {
                
            // Find the matching category in that budget
            if let categoryBudgets = matchingBudget.categoryBudgets as? Set<CategoryBudgetEntity>,
            let matchedCategory = categoryBudgets.first(where: { $0.category == selectedCategory.category }) {
                    
            newExpense.categoryBudget = matchedCategory
            newExpense.category = matchedCategory.category
            } else {
                print("Category not found in selected budget.")
                }
            } else {
                print("No budget found for the expense’s date.")
                DispatchQueue.main.async {
                       self.showMissingBudgetAlert = true
                }
                   return
            }
        } catch {
            print("Failed to fetch fresh category from context: \(error)")
        }
        
        
        do {
            try validate()
            print("Saving expense to category: \(selectedCategory.category ?? "nil")")
            print("Context: \(context)")
            print("SelectedCategory Context: \(selectedCategory.managedObjectContext ?? nil)")

            try context.save()
            print("Expense saved: £\(amount) in category \(selectedCategory)")
            
        } catch {
            print("Failed to save expenses")
        }
    }
    
    //MARK: Method to delete expense
    func deleteExpense(_ expense: ExpenseEntity, context: NSManagedObjectContext) {
        context.delete(expense)
        do {
            try context.save()
            print("Expense deleted")
        } catch {
            print("Error deleting expense: \(error.localizedDescription)")
        }
    }
    
    //MARK: One Method to help edit expense


    //Updates the expense that has been loaded and saves over the existing expense
    func updateExpense(context: NSManagedObjectContext) {
        guard let expenseToUpdate = editingExpense,
                  let selectedCategory = selectedCategory else { return }
        expenseToUpdate.amount = amount
        expenseToUpdate.notes = notes
        expenseToUpdate.date = date
        expenseToUpdate.expensedescription = expensedescription
        expenseToUpdate.category = selectedCategory.category
        expenseToUpdate.categoryBudget = selectedCategory
        
        //Update based on saveExpense() to find month of the expense as this may change during update, and save to the updated months budget
           let calendar = Calendar.current
           let startOfExpenseMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: date))!
           let endOfExpenseMonth = calendar.date(byAdding: .month, value: 1, to: startOfExpenseMonth)!

           let budgetRequest: NSFetchRequest<BudgetEntity> = BudgetEntity.fetchRequest()
           budgetRequest.predicate = NSPredicate(format: "month >= %@ AND month < %@", startOfExpenseMonth as NSDate, endOfExpenseMonth as NSDate)

           do {
               if let matchingBudget = try context.fetch(budgetRequest).first {
                   if let categoryBudgets = matchingBudget.categoryBudgets as? Set<CategoryBudgetEntity>,
                      let matchedCategory = categoryBudgets.first(where: { $0.category == selectedCategory.category }) {
                       
                       expenseToUpdate.categoryBudget = matchedCategory
                       expenseToUpdate.category = matchedCategory.category
                   } else {
                       print("Matching category not found in selected month’s budget.")
                   }
               } else {
                   print("No budget found for the new date.")
                   context.rollback()
                   DispatchQueue.main.async {
                          self.showMissingBudgetAlert = true
                   }
                      return
               }

            try validate()
            try context.save()
            print("Expense updated successfully.")
        } catch {
            print("Failed to update expense: \(error.localizedDescription)")
            context.rollback()
        }
    }

    
    
    //MARK: Function to check if input is valid
    func isValid() -> Bool {
        return amount.isFinite && !amount.isNaN && amount > 0 &&
                   selectedCategory != nil &&
                   !expensedescription.trimmingCharacters(in: .whitespaces).isEmpty && date <= Date()
    }

    //MARK: Validate check to throw exception
    func validate() throws {
        if amount <= 0 {
            throw ValidationError.invalidAmount
        }
        if selectedCategory == nil {
            throw ValidationError.missingCategory
        }
        if expensedescription.isEmpty {
            throw ValidationError.missingDescription
        }
        if date > Date() {
            throw ValidationError.invalidDate
        }

    }

    //Switch case - validation message terminal
    //Using enums - seperate logic better, scalable and resuable
    enum ValidationError: Error, LocalizedError {
        case invalidAmount
        case missingCategory
        case missingDescription
        case invalidDate

        var errorDescription: String? {
            switch self {
            case .invalidAmount:
                return "Amount must be greater than zero."
            case .missingCategory:
                return "Please select a category."
            case .missingDescription:
                return "Expense description is required."
            case .invalidDate:
                return "Date cannot be in the future."
            }
        }
    }
   
    //MARK: Validation Message in UI
    func getValidationMessage() -> String {
        if amount <= 0 {
            return "Amount must be greater than zero."
        }
        if selectedCategory == nil {
            return "Please select a category."
        }
        if expensedescription.trimmingCharacters(in: .whitespaces).isEmpty {
            return "Please enter a description or company name."
        }
        if date > Date() {
            return "Date cannot be in the future."
        }
        return "Unknown validation error."
    }

    func loadCategories(for budget: BudgetEntity) {
        self.budget = budget
        self.availableCategories = budget.categoryBudgets?.allObjects as? [CategoryBudgetEntity] ?? []
        self.selectedCategory = availableCategories.first
    }
    
    //Function for Avater Messages for add expense view
    func generateAddExpenseInsights() -> ExpenseInsights {
        guard let category = selectedCategory,
              let budget = budget else {
            return ExpenseInsights(
                amount: amount,
                category: selectedCategory?.category ?? "Unknown",
                allocated: 0,
                spentSoFar: 0,
                budgetLimit: budget?.monthlyIncome ?? 0,
                expenseDate: date
                
            )
        }
        
        // Get total monthly income from budget
        let budgetLimit = budget.monthlyIncome
        
        // Get how much has already been spent in this category
        let expenses = category.expenses as? Set<ExpenseEntity> ?? []
        let spentSoFar = expenses.reduce(0) { $0 + $1.amount }
        
        return ExpenseInsights(
            amount: amount,
            category: category.category ?? "Unknown",
            allocated: category.allocatedAmount,
            spentSoFar: spentSoFar,
            budgetLimit: budgetLimit,
            expenseDate: date,
            
        )
    }
    
    
    //Rests the add expense fields, so when return to page the last added expense values are not present
    func resetFields() {
        amount = 0.0
        notes = ""
        date = Date()
        expensedescription = ""
        selectedCategory = availableCategories.first
        editingExpense = nil
    }
    
}


