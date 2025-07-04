//
//  RewardEntity+CoreDataProperties.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 04/07/2025.
//
//

import Foundation
import CoreData


extension RewardEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<RewardEntity> {
        return NSFetchRequest<RewardEntity>(entityName: "RewardEntity")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var rewardDesc: String?
    @NSManaged public var imageName: String?
    @NSManaged public var category: String?
    @NSManaged public var unlocked: Bool
    @NSManaged public var unlockDate: Date?
    @NSManaged public var challenge: ChallengeEntity?
    @NSManaged public var user: UserEntity?

}

extension RewardEntity : Identifiable {

}
