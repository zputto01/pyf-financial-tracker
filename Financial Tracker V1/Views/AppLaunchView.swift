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
    
    var body: some View {
        if hasCompletedBudgetSetup {
                    DashboardView()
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





