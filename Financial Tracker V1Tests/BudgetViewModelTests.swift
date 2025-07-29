//
//  Financial_Tracker_V1Tests.swift
//  Financial Tracker V1Tests
//
//  Created by Zackary Puttock on 18/05/2025.
//

import XCTest
@testable import Financial_Tracker_V1

//Test class to validate the budget model along with the methods in the view model for the correct calculation of the budget elements and to further test validation
final class BudgetViewModelTests: XCTestCase {
    
    var viewModel: BudgetViewModel!
    
    override func setUp() {
        super.setUp()
        viewModel = BudgetViewModel()
    }

    override func tearDown() {
        viewModel = nil
        super.tearDown()
    }

    
    func testSavingsGoalAmountCalculation() {
        viewModel.monthlyIncome = 2000
        viewModel.savingsGoalPercentage = 10
        XCTAssertEqual(viewModel.savingsGoalAmount, 200, accuracy: 0.01)
    }

    func testRemainingAfterSavingsAndRent() {
        viewModel.monthlyIncome = 2000
        viewModel.rentMortgage = 800
        viewModel.savingsGoalPercentage = 10
        XCTAssertEqual(viewModel.remainingAfterSavingsAndRent, 1000, accuracy: 0.01)
    }

    func testCategoryAllocationsSumToRemainder() {
        viewModel.monthlyIncome = 3000
        viewModel.rentMortgage = 1000
        viewModel.savingsGoalPercentage = 20 // Savings = £600
        let remainder = viewModel.remainingAfterSavingsAndRent
        
        let total = viewModel.foodAllocation +
                    viewModel.travelAllocation +
                    viewModel.funAllocation +
                    viewModel.MiscAllocation +
                    viewModel.billsAllocation
        
        XCTAssertEqual(total, remainder, accuracy: 0.01)
    }

    func testValidationThrowsOnInvalidIncome() {
        viewModel.monthlyIncome = 0
        viewModel.rentMortgage = 800
        XCTAssertThrowsError(try viewModel.validate())
    }

    func testValidationThrowsOnNegativeRent() {
        viewModel.monthlyIncome = 2000
        viewModel.rentMortgage = -50
        XCTAssertThrowsError(try viewModel.validate())
    }

    func testValidationThrowsIfRentExceedsIncome() {
        viewModel.monthlyIncome = 1000
        viewModel.rentMortgage = 1200
        XCTAssertThrowsError(try viewModel.validate())
    }
}
