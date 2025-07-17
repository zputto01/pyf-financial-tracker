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
                    Color.purple
                        .ignoresSafeArea() // Make it extend behind status bar and notch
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
                        Text("Budget setup")
                            .font(.largeTitle)
                            .bold()
                        
                        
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
                                    
                                    //Info tip button for monthly income
                                    InfoTipButtonViewV2(topic: .monthlyIncome)
                                    
                                    
                                }
                                HStack{
                                    Text("What is your rent/mortgage?")
                                        .foregroundColor(.white)
                                    TextField("Rent or mortgage", value:$viewModel.rentMortgage, format: .number)
                                        .keyboardType(.decimalPad)
                                        .padding()
                                        .background(Color.white)
                                        .cornerRadius(10)
                                    
                                    //Info tip button for monthly rent/mortgage
                                    InfoTipButtonViewV2(topic: .rent)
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
                                    
                                    //Info tip button for savings
                                    InfoTipButtonViewV2(topic: .savingsGoal)
                                    
                                }
                            }
                        }
                        .padding()
                        
                        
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
                                .chartForegroundStyleScale([
                                    "Food": .red,
                                    "Travel": .green,
                                    "Fun": .orange,
                                    "Rent/Mortgage": .yellow,
                                    "Savings": .blue
                                ])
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
                                HStack {
                                    Text("Rent/Mortgage")
                                    Spacer()
                                    Text("£\(viewModel.rentMortgage, specifier: "%.2f")")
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
                                //Checks if passes validation
                                if let saved = viewModel.saveBudget(context: viewContext) {
                                    print("Budget saved: \(saved)")
                                    savedBudget = saved
                                    hasCompletedBudgetSetup = true
                                    navigateToDashboard = true
                                    print("Navigation flag set to TRUE")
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
            }.onAppear {
                print("📱 BudgetSetupView appeared")
            }
        }
    //Due to conditional destination logic, need to use seperate function and @viewBuilder, to progress to net page
    @ViewBuilder
    private func destinationView() -> some View {
        if let budget = savedBudget {
            DashboardView()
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

