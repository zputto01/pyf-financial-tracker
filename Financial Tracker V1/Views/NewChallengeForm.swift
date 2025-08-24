//
//  NewChallengeForm.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 05/07/2025.
//

import SwiftUI
import CoreData


struct NewChallengeParams {
    let intGoal: Int
    let doubleGoal: Double
    let category: String
}

//MARK: A sheet that lets the user configure a new challenge - change the category to spend in and change the number of questions to be answered.
struct NewChallengeForm: View {
    let type: ChallengeType
    let budget: BudgetEntity
    let onCreate: (NewChallengeParams) -> Void

    @Environment(\.dismiss) private var dismiss

   
    @State private var intGoal: Int
    @State private var selectedCategoryIndex: Int = 0

    //Pulls all category budgets
    private var categories: [CategoryBudgetEntity] {
        (budget.categoryBudgets?.allObjects as? [CategoryBudgetEntity]) ?? []
    }

    //Compute target for spending or savings
    private var doubleGoal: Double {
        switch type {
        case .quiz:
            return Double(intGoal)
        case .spending:
            guard categories.indices.contains(selectedCategoryIndex) else { return 0 }
            return categories[selectedCategoryIndex].allocatedAmount
        case .saving:
            return budget.monthlyIncome * (Double(budget.savingsGoalPercentage) / 100)
        }
    }

    //Sets default state when form shows
    init(
        type: ChallengeType,
        budget: BudgetEntity,
        onCreate: @escaping (NewChallengeParams) -> Void
    ) {
        self.type = type
        self.budget = budget
        self.onCreate = onCreate

        // Seed intGoal default (placeholder)
        switch type {
        case .quiz:
            _intGoal = State(initialValue: 5)
        default:
            _intGoal = State(initialValue: 0)
        }
    }

    //MARK: Dynamic pulls the stepper, picker or nothing depending on challenge
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text(type.displayName)) {
                    switch type {
                    case .quiz:
                        Text("Pick up to 10 questions to test your knowledge!")
                            .bold()
                        Stepper("Questions: \(intGoal)", value: $intGoal, in: 1...10)
                        

                    case .spending:
                        // Picker for spending category
                        Text("What category are you going to choose to try and spend less in this month?")
                            .bold()
                        Picker("Category", selection: $selectedCategoryIndex) {
                            ForEach(categories.indices, id: \.self) { idx in
                                Text(categories[idx].category ?? "Unknown")
                            }
                        }
                        HStack {
                            Text("Target:")
                            Spacer()
                            Text("£\(Int(doubleGoal))")
                        }

                    case .saving:
                        Text("Try and save your target savings goal, or more!")
                            .bold()
                        HStack {
                            Text("Target:")
                            Spacer()
                            Text("£\(Int(doubleGoal))")
                        }
                    }
                }
            }
            
            //MARK: On creates passes fully contructed new challenge parameters to challenge list view
            .navigationTitle("New \(type.displayName)")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        let selectedCategory =
                            type == .spending && categories.indices.contains(selectedCategoryIndex)
                                ? categories[selectedCategoryIndex].category ?? ""
                                : ""

                        let params = NewChallengeParams(
                            intGoal: intGoal,
                            doubleGoal: doubleGoal,
                            category: selectedCategory
                        )
                        onCreate(params)
                        dismiss()
                    }
                    .disabled(!formIsValid)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) {
                        dismiss()
                    }
                }
                
            }
            
        }
        
        
    }
        

    //MARK: Validaton logic added
    private var formIsValid: Bool {
        switch type {
        case .quiz:
            return intGoal > 0
        case .spending:
            return !categories.isEmpty
        case .saving:
            return doubleGoal > 0
        }
    }
}



// MARK: - Preview
struct NewChallengeForm_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext

        // Mock budget with categories
        let budget = BudgetEntity(context: context)
        budget.month = Date()
        budget.monthlyIncome = 2000
        budget.savingsGoalPercentage = 10

        let food = CategoryBudgetEntity(context: context)
        food.category = "Food"; food.allocatedAmount = 200; food.budget = budget

        let savings = CategoryBudgetEntity(context: context)
        savings.category = "Savings"; savings.allocatedAmount = 100; savings.budget = budget

        budget.categoryBudgets = NSSet(array: [food, savings])

        return NewChallengeForm(type: .spending, budget: budget) { _ in }
            .environment(\.managedObjectContext, context)
    }
}
