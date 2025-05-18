//
//  Financial_Tracker_V1App.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 18/05/2025.
//

import SwiftUI

@main
struct Financial_Tracker_V1App: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            AvatarSelectionScreen()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
            WelcomeScreen()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
