//
//  DashboardView.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 16/06/2025.
//

import SwiftUI
import Charts

struct DashboardView: View {
    
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var viewModel = DashboardViewModel()
    
    @State private var didLogMessage = false
    
    //Used to ensure recent expenses are up to date even after an expense is edited.
    @State private var refreshID = UUID()
    
    @Binding var selectedTab: Int
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                   
                    //Pulls in reusable avatar message view and uses the avatar Message Manager to return message dependant on screen context and screen information and context.
                    if let insights = viewModel.insights {
                        let avatarMessage = AvatarMessageManager.message(for: .dashboard(insights: insights), in: viewContext)
                        AvatarMessageView(message: avatarMessage)
                        
                        // Save to comms log
                            .onAppear {
                                        if !didLogMessage {
                                            CommsLogger.log(message: avatarMessage, screen: "dashboard", context: viewContext)
                                            didLogMessage = true
                                        }
                                    }
                    }
                    
                    Text("My Dashboard")
                        .font(.largeTitle)
                        .bold()
                    
                    
                    //displays the month from the budget that is on the dashboard
                    Text("Month: \(formattedMonth(viewModel.currentBudget?.month))")
                        .font(.title3)
                    
                    Divider()
                    
                    Button(action: {
                        selectedTab = 1  // Navigate to 'Logging' tab
                    }) {
                        Text("Log Expense or Savings")
                            .fontWeight(.bold)
                            .foregroundColor(Color.purple)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.white)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.purple, lineWidth: 2)
                            )
                    }
                    .padding(.horizontal)
                    
                    //MARK: Category card section
                    //Implement swipable category cards injecting a category card view - for added modulaisation
                    Text("🧾 Category Cards")
                        .font(.headline)
                        .padding(.top)
                    
                    //Updated view to filter out savings, as this is represented in savings progress bar below
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(viewModel.categorySummaries.filter { $0.category.lowercased() != "savings" }) { summary in
                                CategoryCardView(summary: summary)
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    //MARK: Savings Progress Bard
                    //Implement a bar chart with savings progress
                    
                    SavingsProgressBarView(
                        allocated: viewModel.savingsAllocated,
                        actual: viewModel.savingsSpent
                    )
                    
                    //MARK: Spending Donut Chart
                    //Implement dual donut chart with spending and budget for comparison injecting from Dual Donut Pie chart view - for added modularisation.
                    Text("📉 Spending Chart")
                        .font(.headline)
                        .padding(.top)
                    DualDonutPieChartView(chartData: viewModel.chartData)
                    
                        .frame(height: 300)
                        .padding(.vertical)
                    
                    
                    //MARK: Most recent expenses - (Max 5)
                    //Pull through the most recent expenses - max 5
                    Text("📅 Recent Expenses List")
                        .font(.headline)
                        .padding(.top)
                    ForEach(viewModel.recentExpenses, id: \.self) { expense in
                        VStack(alignment: .leading) {
                            HStack {
                                Text(expense.expensedescription ?? "")
                                    .bold()
                                Spacer()
                                Text("£\(expense.amount, specifier: "%.2f")")
                            }
                            HStack{
                                Text(expense.category ?? "Unknown")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text(expense.date ?? Date(), style: .date)
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(8)
                        .shadow(radius: 1)
                    }
                    
                    Spacer()
                }
                .padding()
            }
            .id(refreshID)
            
            .background(Color.purple)
            
            .onAppear {
                viewModel.loadDashboardDataForCurrentMonth(context: viewContext)
                viewModel.loadRecentExpenses(context: viewContext)
                viewModel.insights = viewModel.generateInsights()
                //Update to refresh most recent expesnes
                refreshID = UUID()
                print("🔄 Dashboard appeared — refreshing expenses")
            }
            
            
            
            
        }
    }
           //Format the date so it is just Month and Year
            private func formattedMonth(_ date: Date?) -> String {
                guard let date = date else { return "Unknown" }
                let formatter = DateFormatter()
                formatter.dateFormat = "MMMM yyyy"
                return formatter.string(from: date)
            }
        
        
        


    }

//Dummy data for the preview 
struct DashboardView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        let sampleBudget = BudgetEntity(context: context)
        sampleBudget.month = Date()
        sampleBudget.monthlyIncome = 3000
        sampleBudget.rentMortgage = 1200
        sampleBudget.savingsGoalPercentage = 20
        
        let food = CategoryBudgetEntity(context: context)
        food.category = "Food"
        food.allocatedAmount = 300
        food.budget = sampleBudget

        let transport = CategoryBudgetEntity(context: context)
        transport.category = "Transport"
        transport.allocatedAmount = 100
        transport.budget = sampleBudget

        let fun = CategoryBudgetEntity(context: context)
        fun.category = "Fun"
        fun.allocatedAmount = 100
        fun.budget = sampleBudget
        
        let savings = CategoryBudgetEntity(context: context)
        savings.category = "Savings"
        savings.allocatedAmount = 120
        savings.budget = sampleBudget
        
        sampleBudget.addToCategoryBudgets(food)
        sampleBudget.addToCategoryBudgets(transport)
        sampleBudget.addToCategoryBudgets(food)
        sampleBudget.addToCategoryBudgets(savings)
        
        
        

        return DashboardView(selectedTab: .constant(1))
            .environment(\.managedObjectContext, context)
    }
}
