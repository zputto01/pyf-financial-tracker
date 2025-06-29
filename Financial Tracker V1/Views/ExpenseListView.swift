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
    var budget: BudgetEntity

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \ExpenseEntity.date, ascending: false)],
        animation: .default
    )
    private var expenses: FetchedResults<ExpenseEntity>
    

    @State private var selectedCategory: String = "All"
    @State private var selectedDateFilter: String = "All"
    @State private var customStartDate: Date = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
    @State private var customEndDate: Date = Date()
    
    @State private var selectedExpense: ExpenseEntity?
    
    //Update hardcoded list to a functions that pulls the categories from the category budget entity
    var allCategories: [String] {
        let categories = expenses
            .compactMap { $0.category?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .removingDuplicates()
        return ["All"] + categories
    }

    //For testing
    init(budget: BudgetEntity) {
        self.budget = budget
        print("ExpenseListView.init: budget:", budget, "categories:", budget.categoryBudgets?.count ?? 0)
    }
    
    
    let dateFilters = ["All", "Today", "This Week", "This Month", "Custom"]

    var body: some View {
        NavigationStack {
            
            ZStack {
                Color.purple
                    .ignoresSafeArea()

                VStack {
                    Text("🟣 ExpenseListView loaded with \(expenses.count) total expenses")
                                        .foregroundColor(.white)
                    //MARK: Filter controls
                    VStack(spacing: 10) {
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
                    
                    
                    //MARK: Expense List reproduced in a table view
                    List {
                        ForEach(filteredExpenses()) { expense in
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
                                    Text(expense.date ?? Date(), style: .date)
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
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
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .background(Color.purple)
                    
                    //MARK: Navigation link for editing an expense
                    .sheet(item: $selectedExpense) { expense in
                        
                        EditExpenseView(expense: expense, budget: expense.categoryBudget?.budget)
                    } //Updated the navigation to the edit expense, so it is pulling through the budget from the expense view model as well **NEED to update edit expense??**
                }
            }
            //Add title to top of screen
            .navigationTitle("My Expenses")
            
        }
    }

    //MARK: Filtering for the expenses
    func filteredExpenses() -> [ExpenseEntity] {
        print("🔍 Filtering \(expenses.count) expenses...")
            
            return expenses.filter { expense in
                guard expense.amount.isFinite && !expense.amount.isNaN else {
                    print("❌ Skipped: Invalid amount for \(String(describing: expense.expensedescription))")
                    return false }
                
                if expense.category == nil {
                            print("🚫 Missing category on expense: \(expense)")
                        }

                var matchesCategory = true
                var matchesDate = true

                if selectedCategory != "All" {
                    matchesCategory = expense.category == selectedCategory
                    print("📁 Checking category match: \(expense.category ?? "nil") == \(selectedCategory)")
                }

            // Date filtering
            let calendar = Calendar.current
            if let date = expense.date {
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
            } else {
                print("⚠️ Missing date on expense: \(String(describing: expense.expensedescription))")
                matchesDate = false
            }

            return matchesCategory && matchesDate
        }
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
        cat1.category = "Food"
        cat1.allocatedAmount = 200
        cat1.budget = budget
        
        

                budget.addToCategoryBudgets(cat1)
        
        return NavigationStack{
            ExpenseListView(budget: budget).environment(\.managedObjectContext, context)
        }
        
        
    }
}
