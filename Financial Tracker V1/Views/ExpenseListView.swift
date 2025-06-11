//
//  ExpenseListView.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 06/06/2025.
//

import SwiftUI
import CoreData

struct ExpenseListView: View {
    
    @Environment(\.managedObjectContext) private var viewContext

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
    

    let allCategories = ["All", "Test1", "Test2", "Test3"]
    let dateFilters = ["All", "Today", "This Week", "This Month", "Custom"]

    var body: some View {
        NavigationStack {
            ZStack {
                Color.purple
                    .ignoresSafeArea()

                VStack {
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
                                        .font(.headline)
                                    Spacer()
                                    Text("£\(expense.amount, specifier: "%.2f")")
                                        .bold()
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
                        EditExpenseView(expense: expense)
                    }
                }
            }
            //Add title to top of screen
            .navigationTitle("My Expenses")
            
        }
    }

    //MARK: Filtering for the expenses
    func filteredExpenses() -> [ExpenseEntity] {
        expenses.filter { expense in
            var matchesCategory = true
            var matchesDate = true

            // Category filtering
            if selectedCategory != "All" {
                matchesCategory = expense.category == selectedCategory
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

struct ExpenseListView_Previews: PreviewProvider {
    static var previews: some View {
        
        let context = PersistenceController.preview.container.viewContext
        
        NavigationView{
            ExpenseListView().environment(\.managedObjectContext, context)
        }
        
        
    }
}
