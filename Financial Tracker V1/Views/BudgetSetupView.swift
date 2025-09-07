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
    
    @AppStorage("hasCompletedBudgetSetup") private var hasCompletedBudgetSetup: Bool = false

    
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var viewModel = BudgetViewModel()
    
        //@State private var navigateToAddExpenses = false
    @State private var showValidationAlert = false
    @State private var validationMessage = ""
    
    @State private var savedBudget: BudgetEntity? = nil
    @State private var navigateToDashboard = false
    
    @State private var didLogMessage = false
    
    
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    var body: some View {
        NavigationStack {
            ScrollView {
                ZStack {
                    VStack {
                        
                        //Updated to pull in reusable avatar message view and uses the avatar Message Manager to return message dependant on screen context and screen information and context.
                        let insights = viewModel.generateBudgetSetupInsights()
                        let avatarMessage = AvatarMessageManager.message(for: .budgetSetup(insights: insights), in: viewContext)
                        
                        AvatarMessageView(message: avatarMessage)
                            .onAppear {
                                if !didLogMessage {
                                    CommsLogger.log(message: avatarMessage, screen: "budgetSetup", context: viewContext)
                                    didLogMessage = true
                                }
                            }
                        // TOP Menu
                        Text("Monthly Budget Setup")
                            .font(.largeTitle)
                            .bold()
                        
                        Spacer()
                        
                        Text("Setup Progress: 3 of 3")
                            .font(.title3)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white)
                            .padding(.horizontal)
                        
                        Spacer()
                        
                        
                        //MARK: Top block to added information from the user
                        
                        VStack(alignment: .leading, spacing: 15){
                            Group{
                                
                                HStack {
                                    
                                    Text("Income")
                                        .foregroundColor(.white)
                                    //Info tip button for monthly income
                                    InfoTipButtonViewV2(topic: .monthlyIncome)
                                }
                                TextField("Monthly income", value:$viewModel.monthlyIncome, format: .number)
                                    .keyboardType(.decimalPad)
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(10)
                                
                                
                                
                                HStack{
                                    Text("Housing")
                                        .foregroundColor(.white)
                                    //Info tip button for monthly rent/mortgage
                                    InfoTipButtonViewV2(topic: .rent)
                                }
                                TextField("Monthly Rent or mortgage", value:$viewModel.rentMortgage, format: .number)
                                    .keyboardType(.decimalPad)
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(10)
                                
                                
                                HStack{
                                    Text("Savings goal")
                                        .foregroundColor(.white)
                                    //Info tip button for savings
                                    InfoTipButtonViewV2(topic: .savingsGoal)
                                }
                                Slider(value: $viewModel.savingsGoalPercentage, in: 10...50, step: 1)
                                Text("\(Int(viewModel.savingsGoalPercentage))%")
                                    .foregroundColor(.white)
                                
                                
                                
                                
                            }
                            .padding(.horizontal)
                        }
                        
                        
                        //MARK: Middle shows realtime updates of the pie chart
                        //Pie char based on values input by user and rules used in the logic for assigning % of income to different categories
                        VStack {
                            Section(header:
                                        HStack {
                                Text("Budget for \(viewModel.formattedBudgetMonth)")
                                    .font(.headline)
                                // Spacer()
                                InfoTipButtonViewV2(topic: .categoryAllocation)
                            }
                            ) {
                                ZStack {
                                    // Light purple background box
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(Color(red: 0.95, green: 0.90, blue: 1.0))
                                        .shadow(radius: 5)
                                        .padding(16)
                                    
                                if viewModel.totalAllocations > 0 {
                                    
                                    Chart {
                                        
                                        SectorMark(
                                            angle: .value("Amount", viewModel.foodAllocation),
                                            innerRadius: .ratio(0.5)
                                        )
                                        .foregroundStyle(by: .value("Category", "Food"))
                                        
                                        SectorMark(
                                            angle: .value("Amount", viewModel.MiscAllocation),
                                            innerRadius: .ratio(0.5)
                                        )
                                        .foregroundStyle(by: .value("Category", "Miscellaneous"))
                                        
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
                                            angle: .value("Amount", viewModel.rentMortgageAllocation),
                                            innerRadius: .ratio(0.5)
                                        )
                                        .foregroundStyle(by: .value("Category", "Housing"))
                                        
                                        SectorMark(
                                            angle: .value("Amount", viewModel.billsAllocation),
                                            innerRadius: .ratio(0.5)
                                        )
                                        .foregroundStyle(by: .value("Category", "Bills"))
                                        
                                        SectorMark(
                                            angle: .value("Amount", viewModel.savingsGoalAmount),
                                            innerRadius: .ratio(0.5)
                                        )
                                        .foregroundStyle(by: .value("Category", "Savings"))
                                    }
                                    .chartForegroundStyleScale([
                                        "Food": .red,
                                        "Miscellaneous": .gray,
                                        "Travel": .green,
                                        "Fun": .orange,
                                        "Housing": .yellow,
                                        "Bills": .white,
                                        "Savings": .blue,
                                        
                                    ])
                                    .frame(height: 200)
                                    .padding(32)
                                    
                                } else {
                                    Text("Pie chart will appear once you've entered income and housing.")
                                        .foregroundColor(.black)
                                        .padding()
                                }
                                    
                                }
                            }
                        }
                        .padding()
                        
                        //MARK: Bottom section to sho real time update of amount for each category
                        
                        VStack {
                            
                            
                            Section(header: Text("Category Breakdown")
                                .font(.headline)) {
                                    
                                    HStack {
                                        Text("Food")
                                        Spacer()
                                        Text("£\(viewModel.foodAllocation, specifier: "%.2f")")
                                    }
                                    HStack {
                                        Text("Misceallaneous")
                                        Spacer()
                                        Text("£\(viewModel.MiscAllocation, specifier: "%.2f")")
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
                                    HStack {
                                        Text("Housing")
                                        Spacer()
                                        Text("£\(viewModel.rentMortgage, specifier: "%.2f")")
                                    }
                                    HStack {
                                        Text("Bills")
                                        Spacer()
                                        Text("£\(viewModel.billsAllocation, specifier: "%.2f")")
                                    }
                                    HStack {
                                        Text("Savings")
                                        Spacer()
                                        Text("£\(viewModel.savingsGoalAmount, specifier: "%.2f")")
                                    }
                                    
                                }
                        }.padding()
                    
                        
                        
                        //MARK: Save and continue button - checks validation before saving
                        VStack {
                            Button(action: {
                                //Extra validation to stop invalid budget being saved.
                                if !viewModel.isValid() {
                                        validationMessage = viewModel.getValidationMessage()
                                        showValidationAlert = true
                                        return
                                    }
                                //If validation passes executes this block
                                if let saved = viewModel.saveBudget(context: viewContext) {
                                    print("Budget saved: \(saved)")
                                    savedBudget = saved
                                    hasCompletedBudgetSetup = true
                                    navigateToDashboard = true
                                    print("Navigation flag set to TRUE")
                                    }
                            }) {
                                Text("Confirm & Continue")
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
                            
        
                            Spacer()
                                }
                        NavigationLink(
                            destination: destinationView(),isActive: $navigateToDashboard
                        ) {
                            EmptyView()
                        }
                        
                        
                        
                                .padding(.horizontal)
                            
                            
                        }
                        .padding()
                    }
                }
            .background(Color.purple)
            }.onAppear {
                print("📱 BudgetSetupView appeared")
            }
        }
    //Due to conditional destination logic, need to use seperate function and @viewBuilder, to progress to net page
    @ViewBuilder
    private func destinationView() -> some View {
        if let budget = savedBudget {
            DashboardView(selectedTab: .constant(0))
                .environment(\.managedObjectContext, viewContext)
        } else {
            EmptyView()
        }
    }
    
    }





struct BudgetSetupView_Previews: PreviewProvider {
    struct PreviewWrapper: View {
        @StateObject private var viewModel = BudgetViewModel()

        var body: some View {
            // Inject dummy values once when view appears
            BudgetSetupView()
                .onAppear {
                    viewModel.monthlyIncome = 2500
                    viewModel.rentMortgage = 800
                    viewModel.savingsGoalPercentage = 20
                }
        }
    }

    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext

        return NavigationView {
            PreviewWrapper()
                .environment(\.managedObjectContext, context)
        }
    }
}

