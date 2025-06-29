//
//  ExpenseViewModel.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 31/05/2025.
//

import Foundation

import CoreData

class ExpenseViewModel: ObservableObject {
    @Published var amount: Double = 0.0
    @Published var notes: String = ""
    @Published var date: Date = Date()
    @Published var expensedescription: String = ""
    
    @Published var selectedCategory: CategoryBudgetEntity?
    @Published var availableCategories: [CategoryBudgetEntity] = []
    
    @Published var editingExpense: ExpenseEntity?
    @Published var budget: BudgetEntity?
    

    //Loads the instance from edit expense and holds the state, mapping data in and out of core data. Updated to pull through category budgets and a budget.
    init(expense: ExpenseEntity?, budget: BudgetEntity?) {
        self.budget = budget
        
        // Load category list from budget first
        self.availableCategories = budget?.categoryBudgets?.allObjects as? [CategoryBudgetEntity] ?? []

        if let expense = expense {
            load(from: expense)
            // This ensures category is in the available list even if budget mismatch
            self.selectedCategory = expense.categoryBudget ?? availableCategories.first
        } else {
            // Fallback if expense is nil
            self.selectedCategory = availableCategories.first
        }
    }
    //Load the budget that has the relevant categories related to it
    init(budget: BudgetEntity) {
            self.budget = budget
            self.availableCategories = budget.categoryBudgets?.allObjects as? [CategoryBudgetEntity] ?? []
            self.selectedCategory = availableCategories.first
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
        //newExpense.category = category
        newExpense.notes = notes
        newExpense.date = date
        newExpense.expensedescription = expensedescription
        
        newExpense.category = selectedCategory.category
        let selectedCategoryID = selectedCategory.objectID

        do {
            let freshCategory = try context.existingObject(with: selectedCategoryID) as? CategoryBudgetEntity
            newExpense.categoryBudget = freshCategory
            newExpense.category = freshCategory?.category
        } catch {
            print("❌ Failed to fetch fresh category from context: \(error)")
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
    
    //MARK: Two Methods to help edit expense
    
    //Loads the correct expense that is being edited
    func load(from expense: ExpenseEntity) {
        self.editingExpense = expense
        self.amount = expense.amount
        self.selectedCategory = expense.categoryBudget
        self.notes = expense.notes ?? ""
        self.date = expense.date ?? Date()
        self.expensedescription = expense.expensedescription ?? ""
    }

    //Updates the expense that has been loaded and saves over the existing expense
    func updateExpense(context: NSManagedObjectContext) {
        guard let expenseToUpdate = editingExpense,
                  let selectedCategory = selectedCategory else { return }
        expenseToUpdate.amount = amount
        //expenseToUpdate.category = category
        expenseToUpdate.notes = notes
        expenseToUpdate.date = date
        expenseToUpdate.expensedescription = expensedescription
        expenseToUpdate.category = selectedCategory.category
        expenseToUpdate.categoryBudget = selectedCategory

        do {
            try validate()
            try context.save()
            print("Expense updated successfully.")
        } catch {
            print("Failed to update expense: \(error.localizedDescription)")
        }
    }

    
    
    //MARK: Function to check if input is valid
    func isValid() -> Bool {
        return amount.isFinite && !amount.isNaN && amount > 0 &&
                   selectedCategory != nil &&
                   !expensedescription.trimmingCharacters(in: .whitespaces).isEmpty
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
    }

    //Switch case - validation message terminal
    //Using enums - seperate logic better, scalable and resuable
    enum ValidationError: Error, LocalizedError {
        case invalidAmount
        case missingCategory
        case missingDescription

        var errorDescription: String? {
            switch self {
            case .invalidAmount:
                return "Amount must be greater than zero."
            case .missingCategory:
                return "Please select a category."
            case .missingDescription:
                return "Expense description is required."
            }
        }
    }
   
    //MARK: Validation Message in UI
    //need to add in cases where 2 or all 3 validation fail could look at enums later on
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
        return "Unknown validation error."
    }

    func loadCategories(for budget: BudgetEntity) {
        self.budget = budget
        self.availableCategories = budget.categoryBudgets?.allObjects as? [CategoryBudgetEntity] ?? []
        self.selectedCategory = availableCategories.first
    }
    
}


