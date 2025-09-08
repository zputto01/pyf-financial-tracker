//
//  ChallengeEngineTests.swift
//  Financial Tracker V1Tests
//
//  Created by Zackary Puttock on 24/08/2025.
//

import Foundation

import XCTest
import CoreData
@testable import Financial_Tracker_V1




final class ChallengeEngineTests: XCTestCase {
    
    var context: NSManagedObjectContext!
    var user: UserEntity!
    var budget: BudgetEntity!
    
    
    override func setUp() {
        super.setUp()
        
        context = PersistenceController.preview.container.viewContext

        user = UserEntity(context: context)
        user.name = "Zack"

        // Create a budget and category
        budget = BudgetEntity(context: context)
        budget.monthlyIncome = 2000
        budget.savingsGoalPercentage = 10
        budget.month = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 1))

        try? context.save()
    }
    
    override func tearDown() {
        context = nil
        super.tearDown()
    }

    
    func testSpendingChallengeOverBudgetShouldFail() {
        // Create category
        let foodCategory = CategoryBudgetEntity(context: context)
        foodCategory.category = "Food"
        foodCategory.allocatedAmount = 100
        foodCategory.budget = budget

        // Add category to budget
        budget.categoryBudgets = [foodCategory]

        // Create expense OVER the challenge goal
        let expense = ExpenseEntity(context: context)
        expense.amount = 150
        expense.category = "Food"
        expense.date = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 15))!
        expense.categoryBudget = foodCategory

            try? context.save()

        // Create the challenge where the spend is OVER budget
        let challenge = ChallengeCreator.createSpendingChallenge(
            targetAmount: foodCategory.allocatedAmount,
            category: foodCategory.category!,
            in: context,
            for: user
        )
        
        challenge.startDate = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 1))
        challenge.endDate = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 20))

        // Evaluate the challenge
        ChallengeEngine.evaluate([challenge], for: budget, in: context)

        
        XCTAssertTrue(challenge.isCompleted, "Challenge should be marked as completed")
        XCTAssertNil(challenge.reward, "Challenge should NOT receive a reward for overspending")
    }
   
    func testSpendingChallengeUnderBudgetShouldSucceed() {
        
        let foodCategory = CategoryBudgetEntity(context: context)
        foodCategory.category = "Food"
        foodCategory.allocatedAmount = 100
        foodCategory.budget = budget

       
        budget.categoryBudgets = [foodCategory]

        // Create expense UNDER the challenge goal
        let expense = ExpenseEntity(context: context)
        expense.amount = 80
        expense.category = "Food"
        expense.date = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 15))!
        expense.categoryBudget = foodCategory

        try? context.save()

        // Create challenge that ends in the past so its eligible for reward
        let challenge = ChallengeCreator.createSpendingChallenge(
            targetAmount: foodCategory.allocatedAmount,
            category: foodCategory.category!,
            in: context,
            for: user
        )
        challenge.startDate = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 1))
        challenge.endDate = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 20))


        // Evaluate challenge with a date AFTER the endDate
        let evaluationDate = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 25))!
        ChallengeEngine.evaluate([challenge], for: budget, in: context, now: evaluationDate)

        
        XCTAssertTrue(challenge.isCompleted, "Challenge should be marked as completed")
        XCTAssertNotNil(challenge.reward, "Challenge should receive a reward for staying under budget")
    }
    
    func testSpendingChallengeExactBudgetShouldSucceed() {
        
        let foodCategory = CategoryBudgetEntity(context: context)
        foodCategory.category = "Food"
        foodCategory.allocatedAmount = 100
        foodCategory.budget = budget

        
        budget.categoryBudgets = [foodCategory]

        // Create expense that matches the challenge goal exactly
        let expense = ExpenseEntity(context: context)
        expense.amount = 100
        expense.category = "Food"
        expense.date = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 15))!
        expense.categoryBudget = foodCategory

        try? context.save()

        // Create challenge that ends in the past so its eligible for reward
        let challenge = ChallengeCreator.createSpendingChallenge(
            targetAmount: foodCategory.allocatedAmount,
            category: foodCategory.category!,
            in: context,
            for: user
        )
        challenge.startDate = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 1))
        challenge.endDate = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 20))

        // Evaluate challenge with a date AFTER the endDate
        let evaluationDate = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 25))!
        ChallengeEngine.evaluate([challenge], for: budget, in: context, now: evaluationDate)

        
        XCTAssertTrue(challenge.isCompleted, "Challenge should be marked as completed")
        XCTAssertNotNil(challenge.reward, "Challenge should receive a reward for matching the budget exactly")
    }


    func testSavingsChallengeUnderTargetShouldFail() {
        
        let savingsCategory = CategoryBudgetEntity(context: context)
        savingsCategory.category = "Savings"
        savingsCategory.allocatedAmount = 300
        savingsCategory.budget = budget

        
        budget.categoryBudgets = [savingsCategory]

        // Create expense UNDER the savings goal
        let expense = ExpenseEntity(context: context)
        expense.amount = 100
        expense.category = "Savings"
        expense.date = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 15))!
        expense.categoryBudget = savingsCategory

        try? context.save()

        // Create savings challenge that ends in the past
        let challenge = ChallengeCreator.createSavingChallenge(
            targetAmount: savingsCategory.allocatedAmount,
            in: context,
            for: user
        )
        challenge.startDate = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 1))
        challenge.endDate = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 20))

        // Evaluate challenge with a date AFTER the endDate
        let evaluationDate = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 25))!
        ChallengeEngine.evaluate([challenge], for: budget, in: context, now: evaluationDate)

        
        XCTAssertTrue(challenge.isCompleted, "Challenge should be marked as completed")
        XCTAssertNil(challenge.reward, "Challenge should NOT receive a reward for saving too little")
    }
    
    func testSavingsChallengeOnTargetShouldSucceedEarly() {
        
        let savingsCategory = CategoryBudgetEntity(context: context)
        savingsCategory.category = "Savings"
        savingsCategory.allocatedAmount = 300
        savingsCategory.budget = budget

       
        budget.categoryBudgets = [savingsCategory]

        // Create a savings expense equal to the goal
        let expense = ExpenseEntity(context: context)
        expense.amount = 300
        expense.category = "Savings"
        expense.date = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 10))!
        expense.categoryBudget = savingsCategory

        try? context.save()

        
        let challenge = ChallengeCreator.createSavingChallenge(
            targetAmount: savingsCategory.allocatedAmount,
            in: context,
            for: user
        )
        
        challenge.startDate = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 1))
        challenge.endDate = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 20))

        // Evaluate challenge BEFORE end date
        let earlyDate = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 15))!
        ChallengeEngine.evaluate([challenge], for: budget, in: context, now: earlyDate)

        
        XCTAssertTrue(challenge.isCompleted, "Challenge should be marked as completed")
        XCTAssertNotNil(challenge.reward, "Challenge should receive a reward for meeting goal early")
    }
    
    func testSavingsChallengeOverTargetEarlyShouldSucceed() {
        
        let savingsCategory = CategoryBudgetEntity(context: context)
        savingsCategory.category = "Savings"
        savingsCategory.allocatedAmount = 300
        savingsCategory.budget = budget

        budget.categoryBudgets = [savingsCategory]

        // Create savings expense BEFORE end date that exceeds the target
        let expense = ExpenseEntity(context: context)
        expense.amount = 350
        expense.category = "Savings"
        expense.date = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 10))!
        expense.categoryBudget = savingsCategory

        try? context.save()

        
        let challenge = ChallengeCreator.createSavingChallenge(
            targetAmount: savingsCategory.allocatedAmount,
            in: context,
            for: user
        )
        challenge.startDate = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 1))
        challenge.endDate = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 20))

        // Evaluate BEFORE end date to simulate early success
        let evaluationDate = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 15))!
        ChallengeEngine.evaluate([challenge], for: budget, in: context, now: evaluationDate)

        // Assertions
        XCTAssertTrue(challenge.isCompleted, "Challenge should be marked as completed early")
        XCTAssertNotNil(challenge.reward, "Challenge should receive a reward for reaching goal early")
    }

}
