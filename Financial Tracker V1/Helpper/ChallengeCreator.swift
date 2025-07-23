//
//  ChallengeCreator.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 04/07/2025.
//

import Foundation
import CoreData

//A creator class that creates new challenge entities based on whether it is a quiz, spending or savings challenge
struct ChallengeCreator {
    
@discardableResult
  static func createQuizChallenge(
    questionCount: Int,
    in context: NSManagedObjectContext,
    for user: UserEntity
  ) -> ChallengeEntity {
    let challenge = ChallengeEntity(context: context)
    challenge.id            = UUID()
    challenge.type       = ChallengeType.quiz.rawValue
    challenge.goalAmount    = Double(questionCount)
    challenge.currentValue  = 0
    challenge.challengeDescription = "Answer \(questionCount) quiz questions"
    challenge.startDate     = Date()
    challenge.endDate       = endOfCurrentMonth()
    challenge.isCompleted   = false
    challenge.rewardUnlock = false
    challenge.user          = user
    
    
    try? context.save()
      print("🎯 Creating quiz challenge with \(questionCount) questions")
    return challenge
  }
    
    @discardableResult
       static func createSpendingChallenge(
           targetAmount: Double,
           category: String,
           durationDays: Int = 7,
           in context: NSManagedObjectContext,
           for user: UserEntity
       ) -> ChallengeEntity {
           let challenge = ChallengeEntity(context: context)
           challenge.id               = UUID()
           challenge.type          = ChallengeType.spending.rawValue
           challenge.goalAmount       = targetAmount
           challenge.currentValue     = 0
           challenge.challengeDescription    = "Spend under £\(Int(targetAmount)) in \(category)"
           challenge.startDate        = startOfCurrentMonth()
           challenge.endDate          = endOfCurrentMonth()
           challenge.isCompleted      = false
           challenge.rewardUnlock   = false
           challenge.user             = user
           challenge.targetCategory   = category
           
           
           try? context.save()
           
           ChallengeCreator.recalculateProgress(for: challenge, in: context)
           return challenge
       }
    
    @discardableResult
       static func createSavingChallenge(
           targetAmount: Double,
           durationDays: Int = 7,
           in context: NSManagedObjectContext,
           for user: UserEntity
       ) -> ChallengeEntity {
           let challenge = ChallengeEntity(context: context)
           challenge.id = UUID()
           challenge.type = ChallengeType.saving.rawValue
           challenge.goalAmount = targetAmount
           challenge.currentValue = 0
           challenge.challengeDescription = "Save £\(Int(targetAmount)) this period"
           challenge.startDate = startOfCurrentMonth()
           challenge.endDate = endOfCurrentMonth()
           challenge.isCompleted = false
           challenge.rewardUnlock = false
           challenge.user = user
           challenge.targetCategory = "Savings"
           
        
           try? context.save()
           
           ChallengeCreator.recalculateProgress(for: challenge, in: context)
           return challenge
       }
    
    //Helper function to allow the date end to be calculated for the spending and savings challenges, these need to be the end of the current month
    private static func endOfCurrentMonth() -> Date {
        let calendar = Calendar.current
        let now = Date()
        let year = calendar.component(.year, from: now)
        let month = calendar.component(.month, from: now)
        
        return calendar.date(from: DateComponents(year: year, month: month + 1, day: 0))!
    }
    //Added new helper - originally it wasnt calcuating existing expenses as date was set to the day the challenge was created, is should have been the start of the month.
    private static func startOfCurrentMonth() -> Date {
        let calendar = Calendar.current
        let now = Date()
        let year = calendar.component(.year, from: now)
        let month = calendar.component(.month, from: now)
        
        return calendar.date(from: DateComponents(year: year, month: month, day: 1))!
    }

    
    
    
    static func recalculateProgress(for challenge: ChallengeEntity, in context: NSManagedObjectContext) {
        guard let start = challenge.startDate, let end = challenge.endDate else { return }

        let req: NSFetchRequest<ExpenseEntity> = ExpenseEntity.fetchRequest()

        switch challenge.typeEnum {
        case .spending:
            req.predicate = NSPredicate(
                format: "category ==[c] %@ AND date >= %@ AND date <= %@",
                challenge.targetCategory ?? "", start as NSDate, end as NSDate
            )

        case .saving:
            req.predicate = NSPredicate(
                format: "category ==[c] %@ AND date >= %@ AND date <= %@",
                "savings", start as NSDate, end as NSDate
            )

        default:
            return
        }

        let total = (try? context.fetch(req))?.reduce(0) { $0 + $1.amount } ?? 0
        challenge.currentValue = total
        try? context.save()
    }
    
    
    
}
