//
//  DashboardViewModel.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 16/06/2025.
//

import Foundation
import CoreData

// MARK: - Supporting Models

struct CategorySummary: Identifiable {
    let id = UUID()
    let category: String
    let allocated: Double
    let spent: Double
    let remaining: Double
}

struct DashboardChartData: Identifiable {
    let id = UUID()
    let category: String
    let type: String // "Spent" or "Unspent"
    let amount: Double
}

// MARK: - Dashboard ViewModel - containing all logic relating to the Dashboard
class DashboardViewModel: ObservableObject {
    @Published var recentExpenses: [ExpenseEntity] = []
    @Published var categorySummaries: [CategorySummary] = []
    @Published var chartData: [DashboardChartData] = []
    @Published var totalAllocated: Double = 0.0
    @Published var totalSpent: Double = 0.0

    @Published var savingsAllocated: Double = 0.0
    @Published var savingsSpent: Double = 0.0
    
    @Published var insights: DashboardInsights?
    @Published var currentBudget: BudgetEntity?

    
    //Split previous loadDashboardData function into two functions to allow for historic budget data to be used,
    //rather than just the current month for the dashboard. This function finds the current month and then passes in
    //the logic to split the data into the pie chart and category cards, from a helper function called loadDashboardData.
    func loadDashboardDataForCurrentMonth(context: NSManagedObjectContext) {
        
        let calendar = Calendar.current
      
        //Comparing month in budget with full date in expenses
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: Date()))!
        let endOfMonth = calendar.date(byAdding: DateComponents(month: 1, day: 0), to: startOfMonth)!
        
        //Queries core date for the budget that matches the current month above
        let budgetRequest: NSFetchRequest<BudgetEntity> = BudgetEntity.fetchRequest()
        budgetRequest.predicate = NSPredicate(format: "month >= %@ AND month < %@", startOfMonth as NSDate, endOfMonth as NSDate)

        do {
                if let budget = try context.fetch(budgetRequest).first {
                    loadDashboardData(for: budget, context: context)
                } else {
                    print("No budget found for current month.")
                }
            } catch {
                print("Failed to fetch current month budget: \(error)")
            }
        }
            

    //This function can now be used to find historic budget data rather than just the current budget,
    //so this function can be re-used in the expense list view.
    func loadDashboardData(for budget: BudgetEntity, context: NSManagedObjectContext) {
           
        do{
        //Gets all category budgets for the specified months budget
            let categories = budget.categoryBudgets?.allObjects as? [CategoryBudgetEntity] ?? []

            //Gets all expenses related to that budget
            let expensesRequest: NSFetchRequest<ExpenseEntity> = ExpenseEntity.fetchRequest()
            expensesRequest.predicate = NSPredicate(format: "categoryBudget.budget == %@", budget)
            let expenses = try context.fetch(expensesRequest)
            
            //Gets the savings category and amount saved against it
            let savingsCategory = categories.first { $0.category?.lowercased() == "savings" }
            let savingsAllocated = savingsCategory?.allocatedAmount ?? 0

            //Gets the savings that have been logged
            let savingsSpent = expenses
                .filter { $0.category?.lowercased() == "savings" }
                .reduce(0.0) { $0 + $1.amount }

            self.savingsAllocated = savingsAllocated
            self.savingsSpent = savingsSpent
            

            var chart: [DashboardChartData] = []
            var summaries: [CategorySummary] = []
            var totalAllocated: Double = 0.0
            var totalSpent: Double = 0.0

            //Loop over each category to get the category and budget amount
            for category in categories {
                let categoryName = category.category ?? "Unknown"
                let allocated = category.allocatedAmount

                //Filter category by just their expenses and get total amount
                let spent = expenses
                    .filter { $0.category?.lowercased() == categoryName.lowercased() }
                    .reduce(0.0) { $0 + $1.amount }

                //Calculates what is left from the allocated after spent - but ensure unspent is not negative and stop overspending from falsely inflating the pie chart
                let clampedSpent = min(spent, allocated)
                    let unspent = max(allocated - spent, 0.0)

                // Pie chart slices for spent and unspent
                chart.append(DashboardChartData(category: categoryName, type: "Spent", amount: clampedSpent))
                chart.append(DashboardChartData(category: categoryName, type: "Unspent", amount: unspent))

                // Swipeable card data
                summaries.append(CategorySummary(
                    category: categoryName,
                    allocated: allocated,
                    spent: spent,
                    remaining: unspent
                ))

                totalAllocated += allocated
                totalSpent += spent
            }
            
            //Sort categories for chart in alphabetical order
            let sortedChart = chart.sorted {
                if $0.category == $1.category {
                    return $0.type < $1.type
                }
                return $0.category < $1.category
            }
            
            
            self.chartData = sortedChart
            self.categorySummaries = summaries
            self.totalAllocated = totalAllocated
            self.totalSpent = totalSpent
            self.currentBudget = budget

        } catch {
            print("Failed to load dashboard data: \(error)")
        }
    }
    
    //Function to load the 5 most recent expenses using the expense entity - updated with month search, only current month's expenses pulled through.
    func loadRecentExpenses(context: NSManagedObjectContext) {
        
        let calendar = Calendar.current
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: Date()))!
        let endOfMonth = calendar.date(byAdding: .month, value: 1, to: startOfMonth)!
        
        context.refreshAllObjects()
        let request: NSFetchRequest<ExpenseEntity> = ExpenseEntity.fetchRequest()
        request.predicate = NSPredicate(format: "date >= %@ AND date < %@", startOfMonth as NSDate, endOfMonth as NSDate)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \ExpenseEntity.date, ascending: false)]
        request.fetchLimit = 5
        
        do {
            self.recentExpenses = try context.fetch(request)
        } catch {
            print("Failed to fetch recent expenses: \(error)")
            self.recentExpenses = []
        }
    }
    
    //Function to generate insights into the budget vs actual spend for the Avatar Message View
    func generateInsights() -> DashboardInsights {
        var warnings: [String] = []
        
        for summary in categorySummaries {
            if summary.spent > summary.allocated {
                warnings.append("⚠️ You've overspent in \(summary.category).")
            } else if summary.spent > 0.8 * summary.allocated {
                warnings.append("Heads up — you're nearing the limit for \(summary.category). You have \(summary.remaining) left to spend!")
            }
        }
        
    
        let savingsCategory = categorySummaries.first { $0.category.lowercased() == "savings" }
        let savingsProgress = savingsCategory.map { min($0.spent / $0.allocated, 1.0) } ?? 0.0
        
        return DashboardInsights(
            totalAllocated: totalAllocated,
            totalSpent: totalSpent,
            savingsProgress: savingsProgress,
            categoryWarnings: warnings
        )
    }
    
}
