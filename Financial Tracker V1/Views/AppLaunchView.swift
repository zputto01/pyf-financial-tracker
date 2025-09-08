//
//  AppLaunchView.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 29/06/2025.
//

import SwiftUI

import CoreData

//MARK: Struct to direct the app on loading to which page it should start from
struct AppLaunchView: View {
    
    @AppStorage("hasCompletedBudgetSetup") private var hasCompletedBudgetSetup: Bool = false
    @Environment(\.managedObjectContext) private var viewContext
    
    //Updated so when the app loads it runs the Budget replicator function to check if a new budget needs to be created. Now calls Main tab view, rather than dashboard. Dashboard still first to load as it is the first in the menu tab.
    var body: some View {
        if hasCompletedBudgetSetup {
            MainTabView()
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





