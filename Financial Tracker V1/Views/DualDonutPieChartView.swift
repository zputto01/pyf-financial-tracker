//
//  DualDonutPieChartView.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 20/06/2025.
//

import SwiftUI
import Charts

//MARK: Modualar view for donut pie chart
//View has been seperated from dashboard to improve flow in the dashboardview and seperate the logic which can then be reused in other views if needed.

struct DualDonutPieChartView: View {
    
    var budget: BudgetEntity?
    var chartData: [DashboardChartData]
    
    
    
    
    var body: some View {
        ZStack {
               // Light purple background box
               RoundedRectangle(cornerRadius: 20)
                   .fill(Color(red: 0.95, green: 0.90, blue: 1.0))
                   .shadow(radius: 5)
                   .padding()
        //Split the donut pie chart into 2 different sections, by changing the dept of spent and unspent, together in each category this will equal the budgeted amount
        if chartData.contains(where: { $0.amount > 0 }) {
            Chart {
            ForEach(chartData) { entry in
                
                
                SectorMark(
                    angle: .value("Amount", entry.amount),
                    innerRadius: .ratio(entry.type == "Spent" ? 0.3 : 0.75),
                    outerRadius: .ratio(entry.type == "UnSpent" ? 0.8 : 1.0)
                )
                .foregroundStyle(by: .value("Category", entry.category))
                .opacity(entry.amount > 0 ? 1.0 : 0.1)
            }
        }
        
        .chartLegend(.visible)
        .frame(height: 300)
        .padding(32)
        } else {
            Text("No chart data available yet.")
                .foregroundColor(.gray)
                .padding()
        }
            
            
    }
}
}
//Dummy data to display in preview
struct DualDonutChartView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        
        // Create dummy budget
        let budget = BudgetEntity(context: context)
        budget.month = Date()
        
        // Create dummy categories
        let food = CategoryBudgetEntity(context: context)
        food.category = "Food"
        food.allocatedAmount = 300
        food.budget = budget
        
        let transport = CategoryBudgetEntity(context: context)
        transport.category = "Transport"
        transport.allocatedAmount = 200
        transport.budget = budget
        
        let fun = CategoryBudgetEntity(context: context)
        transport.category = "Fun"
        transport.allocatedAmount = 100
        transport.budget = budget
        
        budget.addToCategoryBudgets(food)
        budget.addToCategoryBudgets(transport)
        budget.addToCategoryBudgets(fun)
        
        // Create dummy expenses
        let expense1 = ExpenseEntity(context: context)
        expense1.category = "Food"
        expense1.amount = 250
        expense1.date = Date()
        
        
        let expense2 = ExpenseEntity(context: context)
        expense2.category = "Transport"
        expense2.amount = 90
        expense2.date = Date()
        
        let expense3 = ExpenseEntity(context: context)
        expense1.category = "Fun"
        expense1.amount = 10
        expense1.date = Date()
        
        food.addToExpenses(expense1)
        transport.addToExpenses(expense2)
        fun.addToExpenses(expense3)
        
        
        
        let chartData: [DashboardChartData] = [
                    DashboardChartData(category: "Food", type: "Spent", amount: 300),
                    DashboardChartData(category: "Food", type: "Unspent", amount: 0),
                    DashboardChartData(category: "Transport", type: "Spent", amount: 90),
                    DashboardChartData(category: "Transport", type: "Unspent", amount: 110),
                    DashboardChartData(category: "Fun", type: "Spent", amount: 10),
                    DashboardChartData(category: "Fun", type: "Unspent", amount: 90)
                ]
        
        return DualDonutPieChartView(budget: budget, chartData: chartData)
            .environment(\.managedObjectContext, context)
            .previewLayout(.sizeThatFits)
            .padding()
    }
}
