//
//  ExpenseListView.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 06/06/2025.
//

import SwiftUI
import CoreData

struct ExpenseListView: View {
    
    //Updated view to accept budget entity - so correct categories are pulled through
    @Environment(\.managedObjectContext) private var viewContext
    //START var budget: BudgetEntity

    @State private var allExpenses: [ExpenseEntity] = []
    //private var expenses: FetchedResults<ExpenseEntity>
    

    @State private var selectedCategory: String = "All"
    @State private var selectedDateFilter: String = "All"
    @State private var customStartDate: Date = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
    @State private var customEndDate: Date = Date()
    
    @State private var selectedExpense: ExpenseEntity?
    
    @State private var selectedBudget: BudgetEntity?
    @State private var allBudgets: [BudgetEntity] = []
    
    @State private var isLoaded = false
    
    //Update hardcoded list to a functions that pulls the categories from the category budget entity
    var allCategories: [String] {
        guard let budget = selectedBudget,
              let categoryBudgets = budget.categoryBudgets as? Set<CategoryBudgetEntity> else {
            return ["All"]
        }

        let categories = categoryBudgets
            .compactMap { $0.category?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .removingDuplicates()
            .sorted()

        return ["All"] + categories
    }

    
    
    
    let dateFilters = ["All", "Today", "This Week", "This Month", "Custom"]

    var body: some View {
        NavigationStack {
            
            ZStack {
                Color.purple
                    .ignoresSafeArea()
                if isLoaded {
                    VStack {
                        Text("ExpenseListView loaded with \(allExpenses.count) total expenses")
                            .foregroundColor(.white)
                        //MARK: Filter controls
                        VStack(spacing: 10) {
                            
                            if allBudgets.count > 0 {
                                VStack(alignment: .leading) {
                                    Text("Select Month")
                                        .bold()
                                        .foregroundColor(.white)
                                    
                                    Picker("Month", selection: $selectedBudget) {
                                        ForEach(allBudgets, id: \.self) { budget in
                                            if let month = budget.month {
                                                Text(month.formatted(.dateTime.year().month()))
                                                    .tag(budget as BudgetEntity?)
                                            }
                                        }
                                    }
                                    .pickerStyle(MenuPickerStyle())
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(8)
                                    .shadow(radius: 2)
                                }
                            }
                            
                            Text("Category")
                                .bold()
                                .foregroundColor(.white)
                            Picker("Category", selection: $selectedCategory) {
                                ForEach(allCategories, id: \.self) { category in
                                    Text(category)
                                    
                                }
                            }
                            .pickerStyle(MenuPickerStyle())
                            .padding()
                            .background(Color.white)
                            .cornerRadius(8)
                            .shadow(radius: 2)
                            
                            Picker("Date Filter", selection: $selectedDateFilter) {
                                ForEach(dateFilters, id: \.self) { filter in
                                    Text(filter)
                                }
                            }
                            .pickerStyle(SegmentedPickerStyle())
                            .padding()
                            
                            if selectedDateFilter == "Custom" {
                                DatePicker("Start Date", selection: $customStartDate, displayedComponents: .date)
                                    .padding(.horizontal)
                                DatePicker("End Date", selection: $customEndDate, displayedComponents: .date)
                                    .padding(.horizontal)
                            }
                        }
                        
                        if let month = selectedBudget?.month {
                            Text("Viewing Budget for \(month.formatted(.dateTime.year().month()))")
                                .foregroundColor(.white)
                                .font(.headline)
                                .padding(.top, 10)
                        }
                        if selectedBudget == nil || allCategories.count <= 1 {
                            Text("No budget or categories found for this month.")
                                .foregroundColor(.white)
                        } else {
                        //MARK: Expense List reproduced in a table view
                        List {
                            if filteredExpenses().isEmpty {
                                Text("No expenses in this category for this month.")
                                    .foregroundColor(.white)
                                    .padding()
                            }
                            
                            ForEach(filteredExpenses(), id: \.objectID) { expense in
                                if !expense.isFault, expense.managedObjectContext != nil {
                                    VStack(alignment: .leading, spacing: 6) {
                                        HStack {
                                            Text(expense.category ?? "Unknown")
                                                .foregroundColor((expense.category ?? "").isEmpty ? .red : .primary)
                                            Spacer()
                                            if expense.amount.isFinite && !expense.amount.isNaN {
                                                Text("£\(expense.amount, specifier: "%.2f")")
                                                    .bold()
                                            } else {
                                                Text("£--")
                                                    .foregroundColor(.red)
                                                    .bold()
                                            }
                                        }
                                        if let description = expense.expensedescription, !description.isEmpty {
                                            Text(description)
                                                .font(.subheadline)
                                                .foregroundColor(.primary)
                                        }
                                        HStack {
                                            if let date = expense.date {
                                                Text(date, style: .date)
                                                    .font(.subheadline)
                                                    .foregroundColor(.gray)
                                            }
                                            if let notes = expense.notes, !notes.isEmpty {
                                                Spacer()
                                                Text(notes)
                                                    .font(.subheadline)
                                                    .italic()
                                                    .foregroundColor(.gray)
                                            }
                                        }
                                    }
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(12)
                                    .shadow(radius: 3)
                                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                        Button {
                                            selectedExpense = expense
                                        } label: {
                                            Label("Edit", systemImage: "pencil")
                                        }
                                        .tint(.blue)
                                        Button(role: .destructive) {
                                            delete(expense: expense)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                                } else {
                                    // Optional: Show a placeholder or skip the view
                                    EmptyView()
                                }
                            }
                            
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                        .background(Color.purple)
                    }
                    
                    //MARK: Navigation link for editing an expense
//                    .sheet(item: $selectedExpense) { expense in
//                        
//                        EditExpenseView(expense: expense, budget: expense.categoryBudget?.budget)
//                    } //Updated the navigation to the edit expense, so it is pulling through the budget from the expense view model as well **NEED to update edit expense??**
                }
                } else {
                    ProgressView("Loading Expenses...")
                        .foregroundColor(.white)
                }
            }
            //Add title to top of screen
            .navigationTitle("My Expenses")
            .onAppear {
                loadBudgets()
                loadExpenses()
                isLoaded = true
                print("selectedBudget: \(selectedBudget?.month?.formatted() ?? "None")")
                if let cats = selectedBudget?.categoryBudgets as? Set<CategoryBudgetEntity> {
                    print("Budget has \(cats.count) category budgets")
                    for cat in cats {
                        print("Category: \(cat.category ?? "nil") | \(cat.expenses?.count ?? 0) expenses")
                    }
                } else {
                    print("categoryBudgets not castable to Set")
                }
                
            }
            
        }
    }

    //MARK: Filtering for the expenses
    func filteredExpenses() -> [ExpenseEntity] {
        guard
            let budget = selectedBudget,
            let rawCategoryBudgets = budget.categoryBudgets,
            let categoryBudgets = rawCategoryBudgets as? Set<CategoryBudgetEntity>,
            !categoryBudgets.isEmpty
        else {
            print("No category budgets found or casting failed.")
            return []
        }

        let calendar = Calendar.current
        var filtered: [ExpenseEntity] = []

        for categoryBudget in categoryBudgets {
            guard let expenses = categoryBudget.expenses as? Set<ExpenseEntity> else { continue }

            for expense in expenses {
                guard
                    !expense.isFault,
                    expense.managedObjectContext != nil,
                    expense.amount.isFinite,
                    let date = expense.date
                else { continue }

                let matchesCategory = (selectedCategory == "All" || expense.category == selectedCategory)

                var matchesDate = true
                switch selectedDateFilter {
                case "Today":
                    matchesDate = calendar.isDateInToday(date)
                case "This Week":
                    matchesDate = calendar.isDate(date, equalTo: Date(), toGranularity: .weekOfYear)
                case "This Month":
                    matchesDate = calendar.isDate(date, equalTo: Date(), toGranularity: .month)
                case "Custom":
                    matchesDate = (date >= customStartDate && date <= customEndDate)
                default:
                    break
                }

                if matchesCategory && matchesDate {
                    filtered.append(expense)
                }
            }
        }

        return filtered.sorted(by: { ($0.date ?? Date()) > ($1.date ?? Date()) })
    }
    
    //MARK: Delete expense
    func delete(expense: ExpenseEntity) {
        viewContext.delete(expense)
        do {
            try viewContext.save()
        } catch {
            print("Failed to delete expense: \(error.localizedDescription)")
        }
    }
    
     func loadExpenses() {
        let request: NSFetchRequest<ExpenseEntity> = ExpenseEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]

        do {
            allExpenses = try viewContext.fetch(request)
            print("Loaded \(allExpenses.count) expenses")
        } catch {
            print("Failed to fetch expenses: \(error.localizedDescription)")
        }
    }
    
    func loadBudgets() {
        let request: NSFetchRequest<BudgetEntity> = BudgetEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "month", ascending: false)]

        do {
            allBudgets = try viewContext.fetch(request)
            if selectedBudget == nil {
                selectedBudget = allBudgets.first
                print("Set selectedBudget to: \(selectedBudget?.month?.formatted() ?? "nil")")
            }
            print("Loaded \(allBudgets.count) budgets")
        } catch {
            print("Failed to fetch budgets: \(error)")
        }
    }
    
    
}

extension Array where Element: Hashable {
    func removingDuplicates() -> [Element] {
        var seen = Set<Element>()
        return filter { seen.insert($0).inserted }
    }
    
    
    
}



struct ExpenseListView_Previews: PreviewProvider {
    static var previews: some View {
        
        let context = PersistenceController.preview.container.viewContext
        
        let budget = BudgetEntity(context: context)
        budget.month = Date()

        let cat1 = CategoryBudgetEntity(context: context)
        cat1.category = "Misc"
        cat1.allocatedAmount = 200
        cat1.budget = budget
        
        

                budget.addToCategoryBudgets(cat1)
        
        return NavigationStack{
            ExpenseListView().environment(\.managedObjectContext, context)
        }
        
        
    }
}
