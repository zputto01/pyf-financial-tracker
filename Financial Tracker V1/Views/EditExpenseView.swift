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
       var expense: ExpenseEntity?

       // Initalises the the view model state with the existing instance of expense that is being edited, passing it onto the view model
       init(expense: ExpenseEntity?) {
           _viewModel = StateObject(wrappedValue: ExpenseViewModel(expense: expense))
           self.expense = expense
       }

       let categories = ["Test1", "Test2", "Test3"]

       var body: some View {
           NavigationStack {
               ScrollView {
                   ZStack {
                       Color.purple.ignoresSafeArea()

                       VStack(spacing: 20) {
                           Text("Edit Expense")
                               .font(.largeTitle)
                               .bold()
                               //.foregroundColor(.white)
                           
                           VStack {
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

                                   Text("Description/Company")
                                       .foregroundColor(.white)
                                   TextField("Description", text: $viewModel.expensedescription)
                                       .padding()
                                       .background(Color.white)
                                       .cornerRadius(10)

                                   Text("Category")
                                       .foregroundColor(.white)
                                   Picker("Category", selection: $viewModel.category) {
                                       ForEach(categories, id: \.self) { category in
                                           Text(category).tag(category)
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
                           .padding()
                       }
                   }
               }
           }
       }
}

struct EditExpenseView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        let dummy = ExpenseEntity(context: context)
        dummy.expenseID = UUID()
        dummy.amount = 10.99
        dummy.category = "Test"
        dummy.expensedescription = "Coffee"
        dummy.date = Date()
        dummy.notes = "Preview"

        return EditExpenseView(expense: dummy)
            .environment(\.managedObjectContext, context)
    }
}

