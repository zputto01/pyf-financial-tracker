//
//  AvatarEntity+CoreDataProperties.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 04/07/2025.
//
//

import Foundation
import CoreData


extension AvatarEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<AvatarEntity> {
        return NSFetchRequest<AvatarEntity>(entityName: "AvatarEntity")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var displayName: String?
    @NSManaged public var imageName: String?
    @NSManaged public var user: UserEntity?

}

extension AvatarEntity : Identifiable {

}
