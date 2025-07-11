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
    challenge.endDate       = Calendar.current.date(byAdding: .day, value: 7, to: Date())!
    challenge.isCompleted   = false
    challenge.rewardUnlock = false
    challenge.user          = user
    
    
    try? context.save()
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
           challenge.startDate        = Date()
           challenge.endDate          = endOfCurrentMonth()
           challenge.isCompleted      = false
           challenge.rewardUnlock   = false
           challenge.user             = user
           challenge.targetCategory   = category
           
           
           try? context.save()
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
           challenge.startDate = Date()
           challenge.endDate = endOfCurrentMonth()
           challenge.isCompleted = false
           challenge.rewardUnlock = false
           challenge.user = user
           challenge.targetCategory = "Savings"
           
        
           try? context.save()
           return challenge
       }
    
    //Helper function to allow the date end to be calculated for the spending and savings challenges, these need to be the end of the
    private static func endOfCurrentMonth() -> Date {
        let calendar = Calendar.current
        let now = Date()
        let year = calendar.component(.year, from: now)
        let month = calendar.component(.month, from: now)
        
        return calendar.date(from: DateComponents(year: year, month: month + 1, day: 0))!
    }
  
}
