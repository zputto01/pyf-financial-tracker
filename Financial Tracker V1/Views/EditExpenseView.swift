//
//  EditExpenseView.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 09/06/2025.
//

import SwiftUI

struct EditExpenseView: View {
    
    @Environment(\.managedObjectContext) private var viewContext
       @Environment(\.dismiss) private var dismiss

       @StateObject private var viewModel: ExpenseViewModel
       //var expense: ExpenseEntity?

       // Initalises the the view model state with the existing instance of expense that is being edited, along with categorybudget and budget passing it onto the view model
    init(expense: ExpenseEntity, budget: BudgetEntity?) {
        let viewModel = ExpenseViewModel(expense: expense, budget: budget)
            _viewModel = StateObject(wrappedValue: viewModel)
    }

       //let categories = ["Test1", "Test2", "Test3"]

       var body: some View {
           NavigationStack {
               ScrollView {
                       VStack(spacing: 20) {
                           Text("Edit Expense")
                               .font(.largeTitle)
                               .bold()
                               //.foregroundColor(.white)
                           
                           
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
                           }
                           .padding(.top)

                          //MARK: Form fileds replicating the code from Add Expense View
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

                                   Text("Category")
                                       .foregroundColor(.white)
                                   //START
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
                                       .foregroundColor(.white)
                                   TextField("Notes", text: $viewModel.notes)
                                       .padding()
                                       .background(Color.white)
                                       .cornerRadius(10)
                               }
                           }
                           .padding(.horizontal)

                           //MARK: Save Button
                           Button(action: {
                               viewModel.updateExpense(context: viewContext)
                               dismiss()
                           }) {
                               Text("Save Changes")
                                   .font(.headline)
                                   .padding()
                                   .frame(maxWidth: .infinity)
                                   .background(Color.green)
                                   .foregroundColor(.white)
                                   .cornerRadius(12)
                           }
                           .padding(.top)
                       }
                       .background(Color.purple)
                       .ignoresSafeArea(.keyboard, edges: .bottom)
                       .onTapGesture {
                           hideKeyboard()
                   }
               
           }
       }
}

struct EditExpenseView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext

        // Dummy budget
        let budget = BudgetEntity(context: context)
        budget.month = Date()
        budget.monthlyIncome = 3000
        budget.rentMortgage = 1000

        // Dummy category
        let category = CategoryBudgetEntity(context: context)
        category.category = "Food"
        category.allocatedAmount = 300
        category.budget = budget

        // Dummy expense
        let expense = ExpenseEntity(context: context)
        expense.expenseID = UUID()
        expense.amount = 10.99
        expense.expensedescription = "Coffee"
        expense.date = Date()
        expense.notes = "Preview"
        expense.categoryBudget = category
        expense.category = category.category

        return EditExpenseView(expense: expense, budget: budget)
            .environment(\.managedObjectContext, context)
    }
}


