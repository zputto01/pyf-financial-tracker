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
    
    @State private var showMissingBudgetAlert = false
    
    @State private var didLogMessage = false
    
    @Binding var selectedTab: Int

        var body: some View {
            NavigationStack {
                ScrollView {
                    VStack(spacing: 20) {
                        
                        //Updated to pull in reusable avatar message view and uses the avatar Message Manager to return message dependant on screen context and screen information and context.
                        let insights = viewModel.generateAddExpenseInsights()
                        let avatarMessage = AvatarMessageManager.message(for: .addExpense(insights: insights), in: viewContext)

                        AvatarMessageView(message: avatarMessage)
                            .onAppear {
                                if !didLogMessage {
                                    CommsLogger.log(message: avatarMessage, screen: "expense", context: viewContext)
                                    didLogMessage = true
                                }
                            }
                        Text("Log Expense or Saving")
                            .font(.largeTitle)
                            .bold()
                        
                        
                        // MARK: Input fields
                        VStack(alignment: .leading, spacing: 15) {
                            Group {
                                HStack {
                                    Text("Amount (£)")
                                        .foregroundColor(.white)
                                    InfoTipButtonViewV2(topic: .expenseAmount)
                                }
                                TextField("Amount", value: $viewModel.amount, format: .number)
                                    .keyboardType(.decimalPad)
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(10)
                                
                               
                                
                                //Updated wth onChange and using categorySelector, auto-updates the cateory picker
                                HStack {
                                    Text("Description/Company")
                                        .foregroundColor(.white)
                                    InfoTipButtonViewV2(topic: .expenseDescription)
                                }
                                
                                TextField("Description", text: $viewModel.expensedescription)
                                    .autocorrectionDisabled(true)
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(10)
                                    .onChange(of: viewModel.expensedescription) { newValue in
                                            if let suggested = CategorySuggester.suggestCategory(for: newValue, from: viewModel.availableCategories) {
                                                viewModel.selectedCategory = suggested
                                            }
                                        }
//                                
                                
                                HStack{
                                    Text("Category")
                                        .foregroundColor(.white)
                                    InfoTipButtonViewV2(topic: .expenseCategory)
                                }
                                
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
                                
                                HStack{
                                    Text("Date")
                                        .foregroundColor(.white)
                                    InfoTipButtonViewV2(topic: .expenseDate)
                                }
                                
                                DatePicker("", selection: $viewModel.date, displayedComponents: .date)
                                    .labelsHidden()
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(10)
                                
                                HStack{
                                    Text("Notes (optional)")
                                        .foregroundColor(.white)
                                    InfoTipButtonViewV2(topic: .expenseNotes)
                                }
                                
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
                                viewModel.resetFields() // Clear form
                                selectedTab = 0 // Switch to Dashboard tab
                                navigateToList = true
                            } else {
                                validationMessage = viewModel.getValidationMessage()
                                showValidationAlert = true
                            }
                        }) {
                            Text("Submit")
                                .font(.headline)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.white)
                                .foregroundColor(.purple)
                                .cornerRadius(10)
                        }
                        .alert("Invalid Input", isPresented: $showValidationAlert) {
                            Button("OK", role: .cancel) { }
                        } message: {
                            Text(validationMessage)
                        }
                        .alert("No Budget Found", isPresented: $showMissingBudgetAlert) { //NEW
                            Button("OK", role: .cancel) { }
                        } message: {
                            Text("You can't log an expense for this month. Expenses can only be logged for the months after you setup the pyf app.")
                        }
                        .padding(.horizontal)
                        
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
                    print("Expense View Appeared")
                        print("Budget loaded: \(viewModel.budget != nil)")
                        print("Categories: \(viewModel.availableCategories.count)")
                        print("elected category: \(viewModel.selectedCategory?.category ?? "nil")")

                    
                    
                }
                .onReceive(viewModel.$showMissingBudgetAlert) { show in
                    if show {
                        self.showMissingBudgetAlert = true
                        viewModel.showMissingBudgetAlert = false
                    }
                }
                .onDisappear {

                    viewModel.resetFields()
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
            AddExpenseView(selectedTab: .constant(1))
                .environment(\.managedObjectContext, context)
        }
    }
}


    

