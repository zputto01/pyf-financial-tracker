//
//  UserEntityExtension.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 04/07/2025.
//

import Foundation

import CoreData

extension UserEntity {
    /// Creates and returns a new UserEntity in the given context.
    static func create(in context: NSManagedObjectContext,
                       name: String,
                       goal: UserGoal,
                       acceptedTermsAt date: Date) -> UserEntity
    {
        let user = UserEntity(context: context)
        user.id = UUID()
        user.name = name
        user.selectedGoal = goal.rawValue
        user.termsAccepted = true
        user.termsAcceptedAt = date
        user.dateJoined = Date()
        try? context.save()
        return user
    }
}
