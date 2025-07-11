//
//  ChallengeEntity+CoreDataProperties.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 04/07/2025.
//
//

import Foundation
import CoreData


extension ChallengeEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<ChallengeEntity> {
        return NSFetchRequest<ChallengeEntity>(entityName: "ChallengeEntity")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var type: String?
    @NSManaged public var goalAmount: Double
    @NSManaged public var currentValue: Double
    @NSManaged public var challengeDescription: String?
    @NSManaged public var startDate: Date?
    @NSManaged public var endDate: Date?
    @NSManaged public var isCompleted: Bool
    @NSManaged public var rewardUnlock: Bool
    @NSManaged public var targetCategory: String?
    @NSManaged public var reward: RewardEntity?
    @NSManaged public var user: UserEntity?

}

extension ChallengeEntity : Identifiable {

}
