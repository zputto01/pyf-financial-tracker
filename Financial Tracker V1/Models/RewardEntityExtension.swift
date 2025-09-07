//
//  RewardEntityExtension.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 12/07/2025.
//

import Foundation

import CoreData

//Attaches a reward to a completed challenge. Assigns reward automatically when the challenge has been completed.
extension RewardEntity {
    static func assignReward(to challenge: ChallengeEntity, in context: NSManagedObjectContext) {
        let reward = RewardEntity(context: context)
        reward.id = UUID()
        reward.name = "🏆 \(challenge.typeEnum.displayName) Master"
        reward.rewardDesc = "You completed a \(challenge.typeEnum.displayName)"
        reward.imageName = "star.fill"
        reward.unlockDate = Date()
        reward.unlocked = true
        reward.challenge = challenge //Links the reward to challenge
        reward.user = challenge.user //Links the reward to user

        challenge.reward = reward
        challenge.rewardUnlock = true

                if context.hasChanges {
                    do {
                        try context.save()
                        print("✅ Reward created and saved for challenge: \(challenge.challengeDescription ?? "Unknown")")
                    } catch {
                        print("❌ Failed to save reward: \(error.localizedDescription)")
                    }
                } else {
                    print("⚠️ No changes to save in context.")
                }
            }
        }

// Allows SwiftUI Lists to iterate over RewardEntity
extension RewardEntity: Identifiable {}
