//
//  Financial_Tracker_V1App.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 18/05/2025.
//

import SwiftUI

@main
struct Financial_Tracker_V1App: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            //Make sure all view are part of navigation rather than putting them in to individual view
            NavigationView {
                AvatarView()
                    .environment(\.managedObjectContext, persistenceController.container.viewContext)
                WelcomeScreenView()
                    .environment(\.managedObjectContext, persistenceController.container.viewContext)
                AddExpenseView()
                    .environment(\.managedObjectContext, persistenceController.container.viewContext)
                ExpenseListView()
                    .environment(\.managedObjectContext, persistenceController.container.viewContext)
                BudgetSetup()
                    .environment(\.managedObjectContext, persistenceController.container.viewContext)
                
            }
            
        }
    }
}
