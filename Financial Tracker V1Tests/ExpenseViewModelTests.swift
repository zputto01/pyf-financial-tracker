//
//  ExpenseViewModelTests.swift
//  Financial Tracker V1Tests
//
//  Created by Zackary Puttock on 28/07/2025.
//

import XCTest
@testable import Financial_Tracker_V1
import CoreData

final class ExpenseViewModelTests: XCTestCase {
    
    var viewModel: ExpenseViewModel!
    
    override func setUp() {
        super.setUp()
        viewModel = ExpenseViewModel()
    }
    
    override func tearDown() {
        viewModel = nil
        super.tearDown()
    }
    
    // Valid expense passes validation
    func testValidExpensePassesValidation() {
        viewModel.amount = 20.0
        viewModel.expensedescription = "Groceries"
        viewModel.selectedCategory = MockCategory()
        XCTAssertNoThrow(try viewModel.validate())
    }
    
    // Negative amount should fail
    func testNegativeAmountFailsValidation() {
        viewModel.amount = -5.0
        viewModel.expensedescription = "Test"
        viewModel.selectedCategory = MockCategory()
        XCTAssertThrowsError(try viewModel.validate())
    }
    
    // Missing description should fail
    func testMissingDescriptionFailsValidation() {
        viewModel.amount = 15.0
        viewModel.expensedescription = ""
        viewModel.selectedCategory = MockCategory()
        XCTAssertThrowsError(try viewModel.validate())
    }
    
    // Expense in the future should fail
    func testFutureExpenseFailsValidation() {
        viewModel.amount = 30.0
        viewModel.expensedescription = "Future Purchase"
        viewModel.selectedCategory = MockCategory()
        viewModel.date = Date().addingTimeInterval(60 * 60 * 24) // Add one day
        
        
    }
    
    // Reset fields clears values
    func testResetFieldsClearsValues() {
        viewModel.amount = 100.0
        viewModel.notes = "Some notes"
        viewModel.expensedescription = "Coffee"
        viewModel.selectedCategory = MockCategory()
        viewModel.resetFields()
        
        XCTAssertEqual(viewModel.amount, 0.0)
        XCTAssertEqual(viewModel.notes, "")
        XCTAssertEqual(viewModel.expensedescription, "")
        XCTAssertNil(viewModel.editingExpense)
    }
    
    //MARK: Dummy categories
    class MockCategory: CategoryBudgetEntity {
        var expensesSet: Set<ExpenseEntity> = []
        override var expenses: NSSet? {
            get { return NSSet(set: expensesSet) }
            set { }
        }
    }
    
    class MockBudget: BudgetEntity {
        convenience init(income: Double) {
            self.init(entity: BudgetEntity.entity(), insertInto: nil)
            self.monthlyIncome = income
        }
        
        override init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
            super.init(entity: entity, insertInto: context)
        }
    }
    
    class MockContext: NSManagedObjectContext {
        init() {
            let model = NSManagedObjectModel()
            let coordinator = NSPersistentStoreCoordinator(managedObjectModel: model)
            super.init(concurrencyType: .mainQueueConcurrencyType)
            self.persistentStoreCoordinator = coordinator
        }
        
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }
    }
}
