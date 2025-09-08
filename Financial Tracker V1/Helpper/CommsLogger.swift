//
//  CommsLogger.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 29/06/2025.
//

import Foundation

import CoreData

//Class to build comnms log from avatar messages - this would be used for a comms logger view in a future sprint
class CommsLogger {
    static func log(message: String, screen: String, context: NSManagedObjectContext) {
        let entry = CommsEntity(context: context)
        entry.id = UUID()
        entry.timestamp = Date()
        entry.messagetext = message
        entry.screen = screen
        
        do {
            try context.save()
        } catch {
            print("Failed to save comms message: \(error.localizedDescription)")
        }
    }
}
