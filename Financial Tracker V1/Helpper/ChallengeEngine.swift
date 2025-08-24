//
//  ChallengeEngine.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 22/08/2025.
//

import Foundation
import CoreData


enum ChallengeEngine {
    

    static func evaluate(_ activeChallenges: [ChallengeEntity],
                         for budget: BudgetEntity,
                         in viewContext: NSManagedObjectContext,
                         now: Date = Date()) {
        
        for ch in activeChallenges {
            
            // unwrap challenge dates
            guard let start = ch.startDate, let end = ch.endDate else { continue }
            switch ch.typeEnum {
                
            case .spending:
                let req: NSFetchRequest<ExpenseEntity> = ExpenseEntity.fetchRequest()
                guard let start = ch.startDate, let end = ch.endDate else { continue }
                req.predicate = NSPredicate(
                    format: "category == %@ AND date >= %@ AND date <= %@ AND categoryBudget.budget == %@",
                    ch.targetCategory ?? "", start as NSDate, end as NSDate, budget
                )
                let spent = (try? viewContext.fetch(req))?.reduce(0) { $0 + $1.amount } ?? 0
                ch.currentValue = spent
                
                print("SAVED")
                //Updated for completion of challenge to create reward if challenge comes to end of the challenge date and spending is under or equal to target.
                // Fail challenge early if overspent
                if spent > ch.goalAmount {
                    print("FAILED")
                    ch.isCompleted = true
                    // No reward assigned
                }
                
                // Only reward if end date reached and user stayed under budget
                else if now >= end {
                    print("COMPLETED")
                    ch.isCompleted = true
                    RewardEntity.assignReward(to: ch, in: viewContext)
                }
                
            case .saving:
                let req: NSFetchRequest<ExpenseEntity> = ExpenseEntity.fetchRequest()
                guard let start = ch.startDate, let end = ch.endDate else { continue }
                req.predicate = NSPredicate(
                    format: "category.lowercaseString == \"savings\" AND categoryBudget.budget == %@ AND date >= %@ AND date <= %@",
                    budget,
                    start as NSDate,
                    end   as NSDate
                )
                let saved = (try? viewContext.fetch(req))?.reduce(0) { $0 + $1.amount } ?? 0
                ch.currentValue = saved
                
                
                // Early reward if saved >= goal
                if saved >= ch.goalAmount {
                    print("Challenge completed early — savings goal reached.")
                    ch.isCompleted = true
                    RewardEntity.assignReward(to: ch, in: viewContext)
                }
                //Updated for completion of challenge to create reward if challenge comes to end of the challenge date and savings is equal or above the target.
                else if now >= end {
                    print("Challenge ended — savings goal NOT reached.")
                    ch.isCompleted = true
                }
                
            case .quiz:
                // quiz progress to be driven seperately
                break
            }
            
            
        }
        if viewContext.hasChanges {
            try? viewContext.save()
        }
    }
}
