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
    
    @State private var didLogMessage = false
    
    

       // Initalises the the view model state with the existing instance of expense that is being edited, along with categorybudget and budget passing it onto the view model. Removed the load function from expenseViewModel and kept this functionaity in this view.
    init(expense: ExpenseEntity, budget: BudgetEntity?) {
        
        
        let viewModel = ExpenseViewModel()
        
        //Pre-populate the view with the expenses being edited
        viewModel.editingExpense = expense
        viewModel.amount = expense.amount
        viewModel.expensedescription = expense.expensedescription ?? ""
        viewModel.date = expense.date ?? Date()
        viewModel.notes = expense.notes ?? ""
        viewModel.selectedCategory = expense.categoryBudget
        
        //Ensure all categories are pulled through so this can be edited
        if let set = budget?.categoryBudgets as? Set<CategoryBudgetEntity> {
            viewModel.availableCategories = Array(set).sorted(by: { ($0.category ?? "") < ($1.category ?? "") })
        } else {
            viewModel.availableCategories = []
        }
        
        //Assigns view model to view state object
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    

    

       var body: some View {
           NavigationStack {
               ScrollView {
                       VStack(spacing: 20) {
                                                     
                           
                           Text("Edit Expense or Savings")
                               .font(.largeTitle)
                               .bold()
                               
                           
                           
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
                                   HStack{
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
                                   HStack{
                                       Text("Description/Company")
                                           .foregroundColor(.white)
                                       InfoTipButtonViewV2(topic: .expenseDescription)
                                   }
                                  
                                   TextField("Description", text: $viewModel.expensedescription)
                                       .padding()
                                       .background(Color.white)
                                       .cornerRadius(10)
                                       .onChange(of: viewModel.expensedescription) { newValue in
                                               if let suggested = CategorySuggester.suggestCategory(for: newValue, from: viewModel.availableCategories) {
                                                   viewModel.selectedCategory = suggested
                                               }
                                           }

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


