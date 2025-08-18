//
//  MainTabView.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 02/07/2025.
//

import SwiftUI

//View to create menu tab at bottom of app
struct MainTabView: View {
    
    @State private var selectedTab = 0  // 0 = Dashboard, 1 = Add Expense, etc.
    
    var body: some View {
        
        
        TabView(selection: $selectedTab) {
            
            
                    DashboardView(selectedTab: $selectedTab)
                        .tabItem {
                            Label("Dashboard", systemImage: "chart.pie.fill")
                        }
                        .tag(0)

                    AddExpenseView(selectedTab: $selectedTab)
                        .tabItem {
                            Label("Logging", systemImage: "plus.circle.fill")
                        }
                        .tag(1)
                               
                    ExpenseListViewV2()
                        .tabItem {
                            Label("Spending", systemImage: "list.bullet.rectangle")
                                    }
                        .tag(2)
                    ChallengeListView()
                            .tabItem {
                                Label("Challenges", systemImage: "trophy.fill")
                            }
                            .tag(3)


                }
    }
}

#Preview {
    MainTabView()
}
