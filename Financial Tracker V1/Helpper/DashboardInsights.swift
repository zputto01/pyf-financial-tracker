//
//  DashboardInsights.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 29/06/2025.
//

import Foundation


//Data structure to help power Avatar Messages on the
//dashboard to give dynamic feedback on the spend vs budget
struct DashboardInsights {
    let totalAllocated: Double
    let totalSpent: Double
    let savingsProgress: Double
    let categoryWarnings: [String] 
    
    // Optional helper for future use
    var hasOverspending: Bool {
        totalSpent > totalAllocated
    }
}
