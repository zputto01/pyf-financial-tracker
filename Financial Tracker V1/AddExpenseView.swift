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

    var body: some View {
        NavigationStack {
            ScrollView {
                ZStack {
                    Color.purple
                        .ignoresSafeArea()
                    
                    VStack(spacing: 20) {
                        
                        // Header with title and avatar
                        VStack {
                            HStack {
                                Text("<-")
                                    .font(.headline)
                                    .padding()
                                    .frame(width: 60, height: 40)
                                    .background(Color(red: 75/255, green: 0/255, blue: 130/255))
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                                    .padding(.horizontal)

                                Text("Log Expense")
                                    .bold()
                                    .foregroundColor(.white)
                                
                                Spacer()
                            }
                            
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
                        
                        // Form Section
                        VStack(spacing: 20) {
                            VStack(alignment: .leading) {
                                Text("Amount (£)")
                                    .bold()
                                    .foregroundColor(.white)
                                TextField("Enter amount", value: $viewModel.amount, format: .number)
                                    .keyboardType(.decimalPad)
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(8)
                                    .shadow(radius: 2)
                            }

                            VStack(alignment: .leading) {
                                Text("Category")
                                    .bold()
                                    .foregroundColor(.white)
                                TextField("e.g. Groceries", text: $viewModel.category)
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(8)
                                    .shadow(radius: 2)
                            }

                            VStack(alignment: .leading) {
                                Text("Notes (optional)")
                                    .bold()
                                    .foregroundColor(.white)
                                TextField("Add a note...", text: $viewModel.notes)
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(8)
                                    .shadow(radius: 2)
                            }
                        }
                        .padding(.horizontal)
                        
                        // Save Button
                        Button(action: {
                            viewModel.saveExpense(context: viewContext)
                        }) {
                            Text("Save Expense")
                                .font(.headline)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.pink)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                        .padding(.horizontal)
                        
                        Spacer()
                    }
                    .padding(.vertical)
                }
            }
        }
        
        struct AddExpenseView_Previews: PreviewProvider {
            static var previews: some View {
                AddExpenseView()
                   // .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
            }
        }
    }
}


