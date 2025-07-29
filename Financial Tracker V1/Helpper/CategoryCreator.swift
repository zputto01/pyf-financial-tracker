//
//  CategoryCreator.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 15/06/2025.
//

import Foundation

import CoreData

//Creates categoryBudget objects, when the app is loaded. Once created flag is set to true so these are not created again.

struct CategoryCreator {
    
    static let categories = ["Food", "Travel", "Fun", "Housing", "Savings", "Bills", "Miscellaneous"]
    
    static func createDefaultCategories(context: NSManagedObjectContext) {
        
            //Checks if the categories already created
            let alreadyCreated = UserDefaults.standard.bool(forKey: "didSetupCategories")
            guard !alreadyCreated else { return }

            for name in categories {
                let category = CategoryBudgetEntity(context: context)
                category.category = name
                category.allocatedAmount = 0.0
            }

            do {
                try context.save()
                //Setting a flag to Yes, so that categories are noted to be setup
                UserDefaults.standard.set(true, forKey: "didSetupCategories")
                print("Default categories created")
            } catch {
                print("Error saving categories: \(error)")
            }
        }
    
}
