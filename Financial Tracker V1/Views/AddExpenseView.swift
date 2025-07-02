//
//  Untitled.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 31/05/2025.
//

import SwiftUI

struct AddExpenseView: View {
    
    //@ObservedObject var viewModel: ExpenseViewModel
    
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var viewModel = ExpenseViewModel()
    
   // var budget: BudgetEntity
    
    @State private var navigateToList = false
    @State private var showValidationAlert = false
    @State private var validationMessage = ""
    
    
    
    //    init(viewModel: ExpenseViewModel) {
    //            _viewModel = StateObject(wrappedValue: viewModel)
    //        }
    
    // START let categories = ["Test1", "Test2", "Test3"]
    
    
        var body: some View {
            NavigationStack {
                ScrollView {
                    VStack(spacing: 20) {
                        Text("Log New Expense")
                            .font(.largeTitle)
                            .bold()
                        
                        // Header with help and avatar
                        HStack {
                            Text("Need help logging your expense?")
                                .foregroundColor(.white)
                            Spacer()
                            Image("avatar1")
                                .resizable()
                                .cornerRadius(10)
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 100, height: 80)
                        }
                        .padding(.horizontal)
                        
                        // MARK: Input fields
                        VStack(alignment: .leading, spacing: 15) {
                            Group {
                                Text("Amount (£)")
                                    .foregroundColor(.white)
                                TextField("Amount", value: $viewModel.amount, format: .number)
                                    .keyboardType(.decimalPad)
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(10)
                                
                                //Updated wth onChange and using categorySelector, auto-updates the cateory picker
                                Text("Description/Company")
                                    .foregroundColor(.white)
                                TextField("Description", text: $viewModel.expensedescription)
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(10)
                                    .onChange(of: viewModel.expensedescription) { newValue in
                                            if let suggested = CategorySuggester.suggestCategory(for: newValue, from: viewModel.availableCategories) {
                                                viewModel.selectedCategory = suggested
                                            }
                                        }
                                Text("We'll suggest a category based on your description. Psst....you can still change it manually.")
                                    .font(.footnote)
                                    .foregroundColor(.white)
                                    .padding(.horizontal)
                                
                                Text("Category")
                                    .foregroundColor(.white)
                                Picker("Category", selection: $viewModel.selectedCategory) {
                                    ForEach(viewModel.availableCategories, id: \.self) { category in
                                        Text(category.category ?? "Unknown")
                                            .tag(category as CategoryBudgetEntity?)
                                    }
                                }
                                .pickerStyle(MenuPickerStyle())
                                .padding()
                                .background(Color.white)
                                .cornerRadius(10)
                                
                                Text("Date")
                                    .foregroundColor(.white)
                                DatePicker("", selection: $viewModel.date, displayedComponents: .date)
                                    .labelsHidden()
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(10)
                                
                                Text("Notes (optional)")
                                    .bold()
                                    .foregroundColor(.white)
                                TextField("Add a note...", text: $viewModel.notes)
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(8)
                                    .shadow(radius: 2)
                            }
                            .padding(.horizontal)
                        }
                        
                        // MARK: Submit button
                        Button(action: {
                            if viewModel.isValid() {
                                viewModel.saveExpense(context: viewContext)
//                                print("Navigating with budget:", budget, " – monthlyIncome:", budget.monthlyIncome)
                                navigateToList = true
                            } else {
                                validationMessage = viewModel.getValidationMessage()
                                showValidationAlert = true
                            }
                        }) {
                            Text("Submit Expense")
                                .font(.headline)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.pink)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                        .alert("Invalid Input", isPresented: $showValidationAlert) {
                            Button("OK", role: .cancel) { }
                        } message: {
                            Text(validationMessage)
                        }
                        .padding(.horizontal)
                        
                         //Hidden NavigationLink to list
                        NavigationLink(destination: DashboardView().environment(\.managedObjectContext, viewContext), isActive: $navigateToList) {
                            EmptyView()
                        }
                        
                        Spacer().frame(height: 100) // Ensures space for keyboard
                    }
                    .padding(.top)
                }
                .background(Color.purple)
                .ignoresSafeArea(.keyboard, edges: .bottom)
                .onTapGesture {
                    hideKeyboard()
                }
                //COULD BE PROBLEMATIC
                .onAppear {
                    viewModel.loadLatestBudget(context: viewContext)
//                    if let budget = viewModel.budget {
//                        viewModel.loadCategories(for: budget)
                    //}
                }
            }
        }
        
    }

    
#if canImport(UIKit)
    extension View {
        func hideKeyboard() {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
#endif

struct AddExpenseView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext

        // Create dummy budget
        let budget = BudgetEntity(context: context)
        budget.month = Calendar.current.date(from: DateComponents(year: 2025, month: 6))!

        // Create dummy category
        let food = CategoryBudgetEntity(context: context)
        food.category = "Food"
        food.allocatedAmount = 300
        food.budget = budget
        budget.addToCategoryBudgets(food)

        return NavigationView {
            AddExpenseView()
                .environment(\.managedObjectContext, context)
        }
    }
}


    

