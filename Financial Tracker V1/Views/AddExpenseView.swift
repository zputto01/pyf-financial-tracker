//
//  Untitled.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 31/05/2025.
//

import SwiftUI

struct AddExpenseView: View {
    
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var viewModel = ExpenseViewModel()
    
    @State private var navigateToList = false
    @State private var showValidationAlert = false
    @State private var validationMessage = ""

    
    
    let categories = ["Test1", "Test2", "Test3"]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                ZStack {
                    Color.purple
                        .ignoresSafeArea()
                    
                    VStack(spacing: 20) {
                        Text("Log New Expense")
                            .font(.largeTitle)
                            .bold()
                            //.foregroundColor(.white)
                        
                        // Header with title and avatar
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
                                        .bold()
                                        .foregroundColor(.white)
                                    TextField("Add a note...", text: $viewModel.notes)
                                        .padding()
                                        .background(Color.white)
                                        .cornerRadius(8)
                                        .shadow(radius: 2)
                                
                            }
                            .padding(.horizontal)
                            
                            // Save Button
                            Button(action: {
                                //Checks if passes validation
                                if viewModel.isValid() {
                                        viewModel.saveExpense(context: viewContext)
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
                        
                            .background(
                                NavigationLink(destination: ExpenseListView().environment(\.managedObjectContext, viewContext), isActive: $navigateToList) {
                                    EmptyView()
                                }
                            )
                            //Adds alert for validation if expenses does not pass
                            .alert("Invalid Input", isPresented: $showValidationAlert) {
                                Button("OK", role: .cancel) { }
                            } message: {
                                Text(validationMessage)
                            }
                            
                            .padding(.horizontal)
                            
                            Spacer()
                        }
                        .padding(.vertical)
                    }
                }
            }
            
            
        }
        
        //.navigationTitle(Text("Log New Expense"))
        //Didnt add Trailing as this will be the button to save expense.
        .navigationBarItems(leading:
                                NavigationLink("< Back to Expenses", destination: ExpenseListView().environment(\.managedObjectContext, viewContext))) //Change to dashboard once created
        
        
    }
}
    struct AddExpenseView_Previews: PreviewProvider {
        static var previews: some View {
            
            let context = PersistenceController.preview.container.viewContext
            
            NavigationView{
                AddExpenseView().environment(\.managedObjectContext, context)
            }
        }
    }
    

