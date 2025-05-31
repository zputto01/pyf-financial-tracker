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
    @Published var note: String = ""
    
    func saveExpense(context: NSManagedObjectContext) {
        let newExpense = Expense(context: context)
        newExpense.expenseID = UUID()
        newExpense.amount = amount
        newExpense.category = category
        newExpense.notes = note
        newExpense.date = Date()
        
        do {
            try context.save()
        } catch {
            print("Failed to save expenses")
            
        }
        
        
        
        
    }
    
}
