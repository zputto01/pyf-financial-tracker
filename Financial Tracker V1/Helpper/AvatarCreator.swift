//
//  AvatarCreator.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 04/07/2025.
//

import Foundation
import CoreData

//Helper class to to check if avatars crearted, if not populate the model with avatars
struct AvatarCreator {
    static func creator(in context: NSManagedObjectContext) {
        let countReq: NSFetchRequest<AvatarEntity> = AvatarEntity.fetchRequest()
        countReq.includesSubentities = false
        do {
            let count = try context.count(for: countReq)
            guard count == 0 else { return }
        } catch {
            print("Error counting Avatars: \(error)")
            return
        }

        
        let defaults: [(name: String, image: String)] = [
            ("The Saver", "avatar_1"),
            ("The Spender", "avatar_2"),
            ("The Investor", "avatar_3"),
            ("The Student", "avatar_4"),
            ("The Dreamaver", "avatar_5"),
            ("The Debt Slayer", "avatar_6")
        ]
        for def in defaults {
            let avatar = AvatarEntity(context: context)
            avatar.id = UUID()
            avatar.displayName = def.name
            avatar.imageName = def.image
            
        }
        do {
            try context.save()
        } catch {
            print("Failed to seed avatars: \(error)")
        }
    }
}
