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
    @Published var category: String = "Test1"
    @Published var notes: String = ""
    @Published var date: Date = Date()
    @Published var expensedescription: String = ""

    
    func saveExpense(context: NSManagedObjectContext) {
        let newExpense = ExpenseEntity(context: context)
        newExpense.expenseID = UUID()
        newExpense.amount = amount
        newExpense.category = category
        newExpense.notes = notes
        newExpense.date = date
        newExpense.expensedescription = expensedescription
        print("Expense saved: £\(amount) in category \(category)")

        
        do {
            try context.save()
        } catch {
            print("Failed to save expenses")
            
        }
        
        
        
        
    }
    
}
