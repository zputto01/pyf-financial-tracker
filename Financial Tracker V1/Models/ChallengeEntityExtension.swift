//
//  ChallengeEntityExtension.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 04/07/2025.
//

import Foundation
import CoreData


enum ChallengeType: String, CaseIterable, Identifiable {
    case quiz
    case spending
    case saving

    
    var id: String { rawValue }

    
    var displayName: String {
        switch self {
        case .quiz:      return "Quiz"
        case .spending:  return "Spending Challenge"
        case .saving:    return "Savings Challenge"
        }
    }
}

extension ChallengeEntity {
    
    var category: String? {
       get { targetCategory }
       set { targetCategory = newValue }
     }
    
    var typeEnum: ChallengeType {
        get {
            
            ChallengeType(rawValue: self.type ?? "") ?? .quiz
        }
        set {
            self.type = newValue.rawValue
        }
    }
    
    
    // MARK: — Computed progress - can we add this to the challenge extension?
        var progressPercent: Double {
            switch typeEnum {
            case .quiz, .saving:
                return min(currentValue / goalAmount, 1.0)
            case .spending:
                let remaining = max(goalAmount - currentValue, 0)
                return min(currentValue / goalAmount, 1.0)
            }
        }
}

