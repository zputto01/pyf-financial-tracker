//
//  CommsEntity+CoreDataProperties.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 29/06/2025.
//
//

import Foundation
import CoreData


extension CommsEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<CommsEntity> {
        return NSFetchRequest<CommsEntity>(entityName: "CommsEntity")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var timestamp: Date?
    @NSManaged public var messagetext: String?
    @NSManaged public var screen: String?

}

extension CommsEntity : Identifiable {

}
