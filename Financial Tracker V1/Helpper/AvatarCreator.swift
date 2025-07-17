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
            ("Test1", "avatar1"),
            ("Test2", "niagarafalls"),
            ("Test3", "avatar3"),
            ("Test4", "avatar4"),
            ("Test5", "avatar5"),
            ("Test6", "avatar6")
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
