//
//  ExpenseListViewV2.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 14/07/2025.
//

import SwiftUI
import CoreData

//START

struct ExpenseListViewV2: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    //ViewModel to pull data for the pie chart and category cards
    @StateObject private var viewModel = DashboardViewModel()

    
    //List of all budgets from core data
    @State private var allBudgets: [BudgetEntity] = []
    
    //Take the selected budget for filtering of data
    @State private var selectedBudget: BudgetEntity?

    //Selected category for filtering including an All option
    @State private var selectedCategory: String = "All"
    
    //Tracking for when an expense will be edited
    @State private var selectedExpense: ExpenseEntity?
    
    //Boolean to track if expese has been edited for list refresh
    @State private var shouldRefresh: Bool = false

    @State private var didLogMessage = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.purple
                    .ignoresSafeArea()
            VStack(spacing: 10) {
                
                //Using avatar messages from dashboard as these produce the most relevant insights.
                let insights = viewModel.generateInsights()
                let avatarMessage = AvatarMessageManager.message(for: .dashboard(insights: insights), in: viewContext)

                AvatarMessageView(message: avatarMessage)
                    .onAppear {
                        if !didLogMessage {
                            CommsLogger.log(message: avatarMessage, screen: "spending", context: viewContext)
                            didLogMessage = true
                        }
                    }
                Text("My Spending")
                    .font(.largeTitle)
                    .bold()
                    
                
                
                // MARK: Budget Picker - to select month of the budget
                Picker("Select Month", selection: $selectedBudget) {
                    ForEach(allBudgets, id: \.self) { budget in
                        Text(budget.month?.formatted(.dateTime.month().year()) ?? "Unknown")
                            .tag(budget as BudgetEntity?)
                    }
                }
                .pickerStyle(MenuPickerStyle())
                .background(Color.white)
                .cornerRadius(8)
                
                
                
            
                
                //MARK: View added for category card results from selected budget
                //Removed the savings category card
                if !viewModel.categorySummaries.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(viewModel.categorySummaries.filter { $0.category.lowercased() != "savings" }, id: \.id) { summary in
                                CategoryCardView(summary: summary)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
                //Savings bar added
                if viewModel.savingsAllocated > 0 {
                    VStack(alignment: .leading, spacing: 8) {

                        SavingsProgressBarView(
                            allocated: viewModel.savingsAllocated,
                            actual: viewModel.savingsSpent
                        )
                        .padding(.horizontal)
                    }
                }
                
                // MARK: Category Picker - to filter expenses in the selected budget
                if let categories = loadCategories(from: selectedBudget), !categories.isEmpty {
                    Picker("Category", selection: $selectedCategory) {
                        Text("All").tag("All")
                        ForEach(categories, id: \.self) { cat in
                            Text(cat).tag(cat)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .background(Color.white)
                    .cornerRadius(10)
                    .shadow(radius: 1)
                }
                
                // MARK: Expenses List
                //Text("Swipe left to edit or delete an expense")
                if let filteredExpenses = filteredExpenses(from: selectedBudget, for: selectedCategory), !filteredExpenses.isEmpty {
                    List {
                        ForEach(filteredExpenses, id: \.objectID) { expense in
                            HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(expense.expensedescription ?? "Unnamed")
                                            .font(.subheadline)
                                            .bold()
                                            .lineLimit(1)

                                        Text(expense.category ?? "Unknown")
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                    }

                                    Spacer()

                                    VStack(alignment: .trailing, spacing: 2) {
                                        Text("£\(expense.amount, specifier: "%.2f")")
                                            .font(.subheadline)
                                            .bold()

                                        if let date = expense.date {
                                            Text(date, style: .date)
                                                .font(.caption2)
                                                .foregroundColor(.gray)
                                        }
                                    }
                                }
                                //.padding(.vertical, 6)
                            
                            //MARK: Swipe actions for editing and deleting expenses
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button {
                                    selectedExpense = expense
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .tint(.blue)
                                
                                //Use if withAnimation allows view model to be fully updated before the UI renders the list after deletion avoiding crashes due to invalid number of items
                                Button(role: .destructive) {
                                    withAnimation {
                                        delete(expense: expense)
                                        shouldRefresh.toggle()
                                    }
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                        .scrollContentBackground(.hidden)
                        .background(Color(.purple))
                        .id(shouldRefresh)
                } else {
                    HStack {
                                    Spacer()
                                    Text("No expenses found for this category.")
                                        .foregroundColor(.gray)
                                    Spacer()
                                }
                                .listRowBackground(Color.clear)
                }
                
                //Spacer()
            }
        }
            .onAppear {
                loadBudgets()
                if let budget = selectedBudget {
                        viewModel.loadDashboardData(for: budget, context: viewContext)
                    }
                shouldRefresh.toggle()
            }
            //.navigationTitle("My Spending")
            
            //MARK: Sheet loads for editing expense - moves onto edit expense view
            .sheet(item: $selectedExpense) { expense in
                EditExpenseView(expense: expense, budget: selectedBudget)
            }
            //If expense edited updates the expense when the list reloads
            .onChange(of: selectedExpense) { newValue in
                if newValue == nil {
                    shouldRefresh.toggle()
                }
            }
            .onChange(of: selectedBudget) { newBudget in
                if let budget = newBudget {
                    viewModel.loadDashboardData(for: budget, context: viewContext)
                }
            }
        }
    }

    // MARK: Load Budgets
    private func loadBudgets() {
        let request: NSFetchRequest<BudgetEntity> = BudgetEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "month", ascending: false)]
        do {
            allBudgets = try viewContext.fetch(request)
            if selectedBudget == nil {
                selectedBudget = allBudgets.first
            }
        } catch {
            print("Failed to fetch budgets: \(error.localizedDescription)")
        }
    }

    // MARK: Load Categories from the selected budgets
    private func loadCategories(from budget: BudgetEntity?) -> [String]? {
        guard
            let raw = budget?.categoryBudgets,
            let categoryBudgets = raw as? Set<CategoryBudgetEntity>
        else {
            return nil
        }

        return categoryBudgets
            .compactMap { $0.category?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .sorted()
    }

    // MARK: Filter Expenses by budget and then the selected category
    private func filteredExpenses(from budget: BudgetEntity?, for category: String) -> [ExpenseEntity]? {
        guard
            let raw = budget?.categoryBudgets,
            let categoryBudgets = raw as? Set<CategoryBudgetEntity>
        else {
            return []
        }

        var collected: [ExpenseEntity] = []

        for cat in categoryBudgets {
            guard let catName = cat.category else { continue }
            if category == "All" || catName == category {
                if let expenses = cat.expenses as? Set<ExpenseEntity> {
                    collected.append(contentsOf: expenses)
                }
            }
        }

        return collected.sorted(by: { ($0.date ?? Date()) > ($1.date ?? Date()) })
    }

    // MARK: Delete expenses
    private func delete(expense: ExpenseEntity) {
        viewContext.delete(expense)
        do {
            try viewContext.save()
            print("Expense deleted.")
        } catch {
            print("Failed to delete expense: \(error.localizedDescription)")
        }
    }
}

struct ExpenseListViewV2_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        
        // Sample Budget for current month
        let budget = BudgetEntity(context: context)
        budget.month = Date()
        budget.monthlyIncome = 3000
        budget.rentMortgage = 1200
        
        // Sample Categories
        let food = CategoryBudgetEntity(context: context)
        food.category = "Food"
        food.allocatedAmount = 300
        food.budget = budget
        
        let misc = CategoryBudgetEntity(context: context)
        misc.category = "Misc"
        misc.allocatedAmount = 200
        misc.budget = budget
        
        // Sample Expenses
        let e1 = ExpenseEntity(context: context)
        e1.amount = 12.99
        e1.expensedescription = "Coffee Shop"
        e1.notes = "Flat white"
        e1.date = Date()
        e1.category = food.category
        e1.categoryBudget = food

        let e2 = ExpenseEntity(context: context)
        e2.amount = 35.00
        e2.expensedescription = "Misc item"
        e2.notes = "Stationery"
        e2.date = Calendar.current.date(byAdding: .day, value: -2, to: Date())
        e2.category = misc.category
        e2.categoryBudget = misc

        return NavigationStack {
            ExpenseListViewV2()
                .environment(\.managedObjectContext, context)
        }
    }
}
