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
    @Published var category: String = ""
    @Published var notes: String = ""
    @Published var date: Date = Date()
    @Published var expensedescription: String = ""
    
    @Published var editingExpense: ExpenseEntity?

    //Loads the instance from edit expense and holds the state, mapping data in and out of core data
    init(expense: ExpenseEntity? = nil) {
            if let expense = expense {
                load(from: expense)
            }
        }

    
    //MARK: Method to save expenses
    func saveExpense(context: NSManagedObjectContext) {
        let newExpense = ExpenseEntity(context: context)
        newExpense.expenseID = UUID()
        newExpense.amount = amount
        newExpense.category = category
        newExpense.notes = notes
        newExpense.date = date
        newExpense.expensedescription = expensedescription
        do {
            try validate()
            try context.save()
            print("Expense saved: £\(amount) in category \(category)")
            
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
        self.category = expense.category ?? ""
        self.notes = expense.notes ?? ""
        self.date = expense.date ?? Date()
        self.expensedescription = expense.expensedescription ?? ""
    }

    //Updates the expense that has been loaded and saves over the existing expense
    func updateExpense(context: NSManagedObjectContext) {
        guard let expenseToUpdate = editingExpense else { return }
        expenseToUpdate.amount = amount
        expenseToUpdate.category = category
        expenseToUpdate.notes = notes
        expenseToUpdate.date = date
        expenseToUpdate.expensedescription = expensedescription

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
        return amount > 0 && !category.isEmpty && !expensedescription.isEmpty
    }

    //MARK: Validate check to throw exception
    func validate() throws {
        if amount <= 0 {
            throw ValidationError.invalidAmount
        }
        if category.isEmpty {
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
        if category.isEmpty {
            return "Please select a category."
        }
        if expensedescription.trimmingCharacters(in: .whitespaces).isEmpty {
            return "Please enter a description or company name."
        }
        return "Unknown validation error."
    }

    
}
