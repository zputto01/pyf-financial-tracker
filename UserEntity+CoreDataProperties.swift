//
//  UserEntity+CoreDataProperties.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 04/07/2025.
//
//

import Foundation
import CoreData


extension UserEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<UserEntity> {
        return NSFetchRequest<UserEntity>(entityName: "UserEntity")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var avatarID: String?
    @NSManaged public var selectedGoal: String?
    @NSManaged public var termsAccepted: Bool
    @NSManaged public var termsAcceptedAt: Date?
    @NSManaged public var dateJoined: Date?
    @NSManaged public var literacyScore: Int64
    @NSManaged public var challenges: NSSet?
    @NSManaged public var rewards: NSSet?
    @NSManaged public var avatar: AvatarEntity?

}

// MARK: Generated accessors for challenges
extension UserEntity {

    @objc(addChallengesObject:)
    @NSManaged public func addToChallenges(_ value: ChallengeEntity)

    @objc(removeChallengesObject:)
    @NSManaged public func removeFromChallenges(_ value: ChallengeEntity)

    @objc(addChallenges:)
    @NSManaged public func addToChallenges(_ values: NSSet)

    @objc(removeChallenges:)
    @NSManaged public func removeFromChallenges(_ values: NSSet)

}

// MARK: Generated accessors for rewards
extension UserEntity {

    @objc(addRewardsObject:)
    @NSManaged public func addToRewards(_ value: RewardEntity)

    @objc(removeRewardsObject:)
    @NSManaged public func removeFromRewards(_ value: RewardEntity)

    @objc(addRewards:)
    @NSManaged public func addToRewards(_ values: NSSet)

    @objc(removeRewards:)
    @NSManaged public func removeFromRewards(_ values: NSSet)

}

extension UserEntity : Identifiable {

}
