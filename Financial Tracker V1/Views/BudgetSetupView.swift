//
//  AvatarSelectionScreen.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 18/05/2025.
//

import SwiftUI
import CoreData
import Charts

struct BudgetSetupView: View {
    
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var viewModel = BudgetViewModel()
    
    @State private var navigateToDashboard = false
    @State private var showValidationAlert = false
    @State private var validationMessage = ""
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    var body: some View {
        NavigationStack {
            ScrollView {
                ZStack {
                    Color.purple
                        .ignoresSafeArea() // Make it extend behind status bar and notch
                    VStack {
                        // TOP Menu
                        VStack {
                            HStack {
                                Button(action: {
                                    
                                    print("Button tapped!")//Action goes here
                                    
                                }) {
                                    Text("<-")
                                        .font(.headline)
                                        .padding()
                                        .frame(width: 60 , height: 40)
                                        .background(Color(red: 75/255, green: 0/255, blue: 130/255)) // Dark purple
                                        .foregroundColor(.white)
                                        .cornerRadius(10)
                                }
                                .padding(.horizontal)
                                Text("Monthly Budget Setup")
                                    .bold()
                                
                                Text("Setup Progress: 3/3")
                            }
                            
                            HStack{
                                // HELP message and avatar
                                Text("Message and help messages")
                                
                                Image("avatar1")
                                    .resizable()
                                    .cornerRadius(10)
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 150, height: 100)
                                    .shadow(radius: 5)
                            }
                        }
                        .padding()
                        
                        
                        //MARK: Top block to added information from the user
                        Group {
                            VStack{
                                HStack {
                                    Text("What is your monthly income?")
                                        .foregroundColor(.white)
                                    TextField("Monthly income", value:$viewModel.monthlyIncome, format: .number)
                                        .keyboardType(.decimalPad)
                                        .padding()
                                        .background(Color.white)
                                        .cornerRadius(10)
                                }
                                HStack{
                                    Text("What is your rent/mortgage?")
                                        .foregroundColor(.white)
                                    TextField("Rent or mortgage", value:$viewModel.rentMortgage, format: .number)
                                        .keyboardType(.decimalPad)
                                        .padding()
                                        .background(Color.white)
                                        .cornerRadius(10)
                                }
                                HStack{
                                    Text("What is your savings goal?")
                                        .bold()
                                    
                                }
                                HStack{
                                    Text("What is your savings goal?")
                                        .bold()
                                    Slider(value: $viewModel.savingsGoalPercentage, in: 10...50, step: 1)
                                    Text("\(Int(viewModel.savingsGoalPercentage))%")
                                    
                                }
                            }
                        }
                        .padding()
                        
                        
                        //MARK: Middle shows realtime updates of the pie chart
                        //Pie char based on values input by user and rules used in the logic for assigning % of income to different categories
                        VStack {
                            Section(header: Text("Budget for \(viewModel.formattedBudgetMonth)")) {
                                Chart {
                                    SectorMark(
                                        angle: .value("Amount", viewModel.foodAllocation),
                                        innerRadius: .ratio(0.5)
                                    )
                                    .foregroundStyle(by: .value("Category", "Food"))

                                    SectorMark(
                                        angle: .value("Amount", viewModel.travelAllocation),
                                        innerRadius: .ratio(0.5)
                                    )
                                    .foregroundStyle(by: .value("Category", "Travel"))

                                    SectorMark(
                                        angle: .value("Amount", viewModel.funAllocation),
                                        innerRadius: .ratio(0.5)
                                    )
                                    .foregroundStyle(by: .value("Category", "Fun"))
                                    
                                    SectorMark(
                                        angle: .value("Amount", viewModel.rentMortgage),
                                        innerRadius: .ratio(0.5)
                                    )
                                    .foregroundStyle(by: .value("Category", "Rent/Mortgage"))
                                    
                                    SectorMark(
                                        angle: .value("Amount", viewModel.savingsGoalAmount),
                                        innerRadius: .ratio(0.5)
                                    )
                                    .foregroundStyle(by: .value("Category", "Savings"))
                                }
                                .frame(height: 200)
                            }
                        }
                        .padding()
                        
                        //MARK: Bottom section to sho real time update of amount for each category
                        VStack {
                            
                            
                            Section(header: Text("Category Breakdown")) {
                                HStack {
                                    Text("Food")
                                    Spacer()
                                    Text("£\(viewModel.foodAllocation, specifier: "%.2f")")
                                }
                                HStack {
                                    Text("Travel")
                                    Spacer()
                                    Text("£\(viewModel.travelAllocation, specifier: "%.2f")")
                                }
                                HStack {
                                    Text("Fun")
                                    Spacer()
                                    Text("£\(viewModel.funAllocation, specifier: "%.2f")")
                                }
                            }
                        }.padding()
                        
                        
                        //MARK: Save and continue button - checks validation before saving
                        VStack {
                            Button(action: {
                                //Checks if passes validation
                                if viewModel.isValid() {
                                        viewModel.saveBudget(context: viewContext)
                                        navigateToDashboard = true
                                    } else {
                                        validationMessage = viewModel.getValidationMessage()
                                        showValidationAlert = true
                                    }
                            }) {
                                Text("Confirm & Continue")
                                    .font(.headline)
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .background(Color.pink)
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                            }
                        
                            .background(
                                NavigationLink(destination: AddExpenseView().environment(\.managedObjectContext, viewContext), isActive: $navigateToDashboard) {
                                    EmptyView()
                                }
                            ) //Adds alert for validation if budget does not pass
                            .alert("Invalid Input", isPresented: $showValidationAlert) {
                                Button("OK", role: .cancel) { }
                            } message: {
                                Text(validationMessage)
                            }
                            
                            .padding(.horizontal)
                            
                            Spacer()
                                }
                                .padding(.horizontal)
                            
                            
                        }
                        .padding()
                    }
                }
            }
        }
    }


    


struct BudgetSetupView_Previews: PreviewProvider {
    static var previews: some View {
        
        let context = PersistenceController.preview.container.viewContext
        
        NavigationView {
            BudgetSetupView().environment(\.managedObjectContext, context)
        }
    }
}
