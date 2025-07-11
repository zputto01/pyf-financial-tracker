//
//  MainTabView.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 02/07/2025.
//

import SwiftUI

//View to create menu tab at bottom of app
struct MainTabView: View {
    var body: some View {
        TabView {
            
            
                    DashboardView()
                        .tabItem {
                            Label("Dashboard", systemImage: "chart.pie.fill")
                        }

                    AddExpenseView()
                        .tabItem {
                            Label("Add Expense", systemImage: "plus.circle.fill")
                        }
                               
                    ExpenseListView()
                        .tabItem {
                                        Label("Spending", systemImage: "list.bullet.rectangle")
                                    }
                    ChallengeListView()
                            .tabItem {
                                Label("Challenges", systemImage: "trophy.fill")
                            }


                }
    }
}

#Preview {
    MainTabView()
}
