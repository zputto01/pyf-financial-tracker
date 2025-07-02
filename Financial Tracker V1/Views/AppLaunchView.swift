//
//  AppLaunchView.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 29/06/2025.
//

import SwiftUI

import CoreData

struct AppLaunchView: View {
    
    @AppStorage("hasCompletedBudgetSetup") private var hasCompletedBudgetSetup: Bool = false
    @Environment(\.managedObjectContext) private var viewContext
    
    //Updated so when the app loads it runs the Budget replicator function to check if a new budget needs to be created.
    var body: some View {
        if hasCompletedBudgetSetup {
                    DashboardView()
                .onAppear {
                    BudgetReplicator.copyLastBudgetIfNewMonth(context: viewContext)
                }
                } else {
                    WelcomeScreenView()
                        .onAppear {
                        CategoryCreator.createDefaultCategories(context:viewContext)
                    }
                }
    }
}

#Preview {
    AppLaunchView()
}





