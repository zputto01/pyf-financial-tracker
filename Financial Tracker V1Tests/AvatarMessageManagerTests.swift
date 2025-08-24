//
//  AvatarMessageManagerTests.swift
//  Financial Tracker V1Tests
//
//  Created by Zackary Puttock on 20/08/2025.
//

import Foundation

import XCTest
@testable import Financial_Tracker_V1
import CoreData


final class AvatarMessageManagerTests: XCTestCase {
    
    var context: NSManagedObjectContext!
    
    
    override func setUp() {
            super.setUp()
            context = PersistenceController.preview.container.viewContext

            // Wipe any existing UserEntity in the preview container
            let req: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
            if let existing = try? context.fetch(req) {
                existing.forEach { context.delete($0) }
            }

            // Insert a known user so messages include the name
            let u = UserEntity(context: context)
            u.name = "Zack"
            try? context.save()
        }
    
    //MARK: Test Dashboard avatar message context
    
    func testDashboardOverspendingMessage() {
           let insights = DashboardInsights(
               totalAllocated: 100,
               totalSpent: 120,
               savingsProgress: 0.0,
               categoryWarnings: []
           )

           let msg = AvatarMessageManager.message(
               for: .dashboard(insights: insights),
               in: context
           )

           XCTAssertTrue(msg.contains("spent more than your budget"))
           XCTAssertTrue(msg.contains("Zack"))
       }
    
    
    func testDashboardSavingsHitMessage() {
            let insights = DashboardInsights(
                totalAllocated: 500,
                totalSpent: 400,
                savingsProgress: 1.0,
                categoryWarnings: []
            )

            let msg = AvatarMessageManager.message(
                for: .dashboard(insights: insights),
                in: context
            )

            XCTAssertTrue(msg.contains("hit your savings target"))
            XCTAssertTrue(msg.contains("Zack"))
        }
    
    func testDashboardCategoryWarningMessage() {
            let warning = "⚠️ You've overspent in Food."
            let insights = DashboardInsights(
                totalAllocated: 500,
                totalSpent: 200,
                savingsProgress: 0.2,
                categoryWarnings: [warning]
            )

            let msg = AvatarMessageManager.message(
                for: .dashboard(insights: insights),
                in: context
            )

            XCTAssertEqual(msg, warning)
        }
    
    //MARK: Test add expenses or savings avatar message context
    
    // Due to number of variables in ExpenseInsight populate the struct first with template variables and then tweak different variables in the test based on what is being tested
       private func makeInsights(
           amount: Double = 10,
           category: String = "Food",
           allocated: Double = 100,
           spentSoFar: Double = 0,
           budgetLimit: Double = 1000,
           expenseDate: Date = Date()
       ) -> ExpenseInsights {
           ExpenseInsights(
               amount: amount,
               category: category,
               allocated: allocated,
               spentSoFar: spentSoFar,
               budgetLimit: budgetLimit,
               expenseDate: expenseDate
           )
       }
    
    func testAddExpenseFutureDateMessage() {
            let future = Date().addingTimeInterval(60 * 60) // Change the expense date from the template to an hour in the future
            let insights = makeInsights(expenseDate: future)

            let msg = AvatarMessageManager.message(for: .addExpense(insights: insights), in: context)

            XCTAssertTrue(msg.contains("dated in the future"))
            XCTAssertTrue(msg.contains("Zack"))
        }

    func testAddExpenseOverTotalBudgetMessage() {
            let insights = makeInsights(amount: 1200, budgetLimit: 1000)

            let msg = AvatarMessageManager.message(for: .addExpense(insights: insights), in: context)

            XCTAssertTrue(msg.contains("exceeds your total monthly budget"))
        }
    
    func testAddExpenseOverCategoryBudgetMessage() {
            let insights = makeInsights(amount: 150, category: "Travel", allocated: 100, budgetLimit: 1000)

            let msg = AvatarMessageManager.message(for: .addExpense(insights: insights), in: context)

            XCTAssertTrue(msg.contains("more than you allocated for"))
            XCTAssertTrue(msg.contains("Travel"))
        }
    
    func testAddExpenseNearingCategoryLimitMessage() {
            let insights = makeInsights(amount: 5,category: "Bills",allocated: 100,spentSoFar: 80, budgetLimit: 1000)

            let msg = AvatarMessageManager.message(for: .addExpense(insights: insights), in: context)

            XCTAssertTrue(msg.contains("over 80%"))
            XCTAssertTrue(msg.contains("Bills"))
        }
    
    func testAddExpenseSavingsCategoryMessage() {
            let insights = makeInsights(amount: 20, category: "Savings", allocated: 200, spentSoFar: 50)

            let msg = AvatarMessageManager.message(for: .addExpense(insights: insights), in: context)

            XCTAssertTrue(msg.contains("Saving money is great"))
            XCTAssertTrue(msg.contains("Zack"))
        }
    
    func testAddExpenseDefaultPositiveMessage() {
           
            let insights = makeInsights()

            let msg = AvatarMessageManager.message(for: .addExpense(insights: insights), in: context)

            XCTAssertTrue(msg.contains("Looks good"))
            XCTAssertTrue(msg.contains("Tracking every penny"))
            XCTAssertTrue(msg.contains("Zack"))
        }
    
    
    //MARK: Test budget setup avatar message context
    
    
    func testStartStateWhenEitherIncomeOrRentZero() {
            
            let insights = BudgetSetupInsights(income: 1000, rent: 0, savings: 0, rentToIncomeRatio: 0)
            
            let msg = AvatarMessageManager.message(for: .budgetSetup(insights: insights), in: context)
        
            XCTAssertTrue(msg.contains("Let's get started"))
            XCTAssertTrue(msg.contains("Zack"))
        }
    
    func testLowIncomeMessage() {
            
            let insights = BudgetSetupInsights(income: 1000, rent: 900, savings: 200, rentToIncomeRatio: 0.9)

            let msg = AvatarMessageManager.message(for: .budgetSetup(insights: insights), in: context)
        
            XCTAssertTrue(msg.contains("income is too low"))
        }
    
    func testRentOver50PercentMessage() {
        
            let insights = BudgetSetupInsights(income: 1000, rent: 600, savings: 0, rentToIncomeRatio: 0.6)

            let msg = AvatarMessageManager.message(for: .budgetSetup(insights: insights), in: context)
        
            XCTAssertTrue(msg.contains("over 50%"))
        }
    
    func testOverSpendingHalfIncomeMessage() {
            
            let insights = BudgetSetupInsights(income: 2000, rent: 600, savings: 500, rentToIncomeRatio: 0.3)

            let msg = AvatarMessageManager.message(for: .budgetSetup(insights: insights), in: context)
        
            XCTAssertTrue(msg.contains("exceed half"))
        }

    func testOnTrackMessage() {
            
            let insights = BudgetSetupInsights(income: 2000, rent: 700, savings: 200, rentToIncomeRatio: 0.35)
            
            let msg = AvatarMessageManager.message(for: .budgetSetup(insights: insights), in: context)
        
            XCTAssertTrue(msg.lowercased().contains("on track"))
        }
    
    //MARK: Test challenge avatar message context
    
    func testNoActiveShowsGetStarted() {
        
            let insights = ChallengeInsights(totalActive: 0, completedCount: 0, nearlyComplete: false)
        
            let msg = AvatarMessageManager.message(for: .challenge(insights: insights), in: context)

            XCTAssertTrue(msg.contains("don’t have any active challenges"))
            XCTAssertTrue(msg.contains("Zack"))
        }
    
    func testNearlyCompleteMessage() {
            let insights = ChallengeInsights(totalActive: 2, completedCount: 0, nearlyComplete: true)
        
            let msg = AvatarMessageManager.message(for: .challenge(insights: insights), in: context)

            XCTAssertTrue(msg.contains("so close to completing"))
            XCTAssertTrue(msg.contains("Zack"))
        }
    
    func testCompletedCountMessage() {
            let insights = ChallengeInsights(totalActive: 1, completedCount: 3, nearlyComplete: false)
        
            let msg = AvatarMessageManager.message(for: .challenge(insights: insights), in: context)

            XCTAssertTrue(msg.contains("already completed"))
            XCTAssertTrue(msg.contains("3"))
            XCTAssertTrue(msg.contains("Zack"))
        }
    
    func testDefaultKeepGoingMessage() {
        
            let insights = ChallengeInsights(totalActive: 2, completedCount: 0, nearlyComplete: false)
        
            let msg = AvatarMessageManager.message(for: .challenge(insights: insights), in: context)

            XCTAssertTrue(msg.contains("Keep going") || msg.contains("You’ve got this"))
            XCTAssertTrue(msg.contains("Zack"))
        }
}
