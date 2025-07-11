//
//  ChallengeTypeCardView.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 04/07/2025.
//

import SwiftUI

//MARK: View to represent the challenge cards that can be selected
struct ChallengeTypeCardView: View {
    
    let type: ChallengeType
        let defaultValueText: String
        let isSelected: Bool
        let action: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
                    // Title and icon
                    HStack(spacing: 8) {
                        Image(systemName: iconName)
                            .font(.title2)
                            .foregroundColor(.primary)
                        Text(type.displayName)
                            .font(.headline)
                            .foregroundColor(.primary)
                        Spacer()
                    }

                    // Default value description
                    Text(defaultValueText)
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    // Selection indicator with blud tick in a circle
                    if isSelected {
                        HStack {
                            Spacer()
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.blue)
                        }
                    }
                }
                .padding()
                .frame(width: 250)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.yellow.opacity(0.4))
                )
                .shadow(radius: 4)
                .onTapGesture(perform: action)
            }

            private var iconName: String {
                switch type {
                case .quiz:     return "questionmark.circle"
                case .spending: return "cart"
                case .saving:   return "banknote"
                }
    }
}

struct ChallengeTypeCardView_Previews: PreviewProvider {
    static var previews: some View {
        HStack(spacing: 20) {
            ChallengeTypeCardView(type: .quiz,
                                  defaultValueText: "5 questions",
                                  isSelected: false) {}
            ChallengeTypeCardView(type: .spending,
                                  defaultValueText: "£200",
                                  isSelected: true) {}
            ChallengeTypeCardView(type: .saving,
                                  defaultValueText: "£500",
                                  isSelected: false) {}
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}

