//
//  GoalOptionRowView.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 08/06/2025.
//

import SwiftUI



enum UserGoal: String, CaseIterable, Identifiable {
    case none = "none"
    case saveMore = "saveMore"
    case spendLess = "spendLess"
    case boostLiteracy = "boostLiteracy"

    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .none:         return "Select a goal"
        case .saveMore:     return "Save more"
        case .spendLess:    return "Spend less"
        case .boostLiteracy:return "Learn about budgeting"
        }
    }
}

//MARK: Modular view for the goal option on the welcome screen
struct GoalOptionRowView: View {
    
    @Binding var selectedGoal: UserGoal
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
                    ForEach(UserGoal.allCases.filter { $0 != .none }) { goal in
                        Button(action: {
                            selectedGoal = goal
                        }) {
                            HStack {
                                Image(systemName: selectedGoal == goal ? "largecircle.fill.circle" : "circle")
                                    .foregroundColor(selectedGoal == goal ? .green : .gray)
                                Text(goal.displayName)
                                    .foregroundColor(.primary)
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                        .padding(.vertical, 4)
                    }
                }
                .padding(.horizontal)
    }
}

struct GoalOptionRowView_Previews: PreviewProvider {
    
    @State static var goal: UserGoal = .saveMore
    static var previews: some View {
        
            GoalOptionRowView(selectedGoal: $goal)
        
        
    }
}
