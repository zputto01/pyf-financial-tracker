//
//  CategoryCardView.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 20/06/2025.
//

import SwiftUI

//MARK: Modualar view for category cards
//View has been seperated from dashboard to improve flow in the dashboardview
//and seperate the logic which can then be reused in other views if needed.

struct CategoryCardView: View {
    let summary: CategorySummary

        var body: some View {
            VStack(alignment: .leading, spacing: 10) {
                Text(summary.category)
                    .font(.headline)
                    .foregroundColor(.white)
                
                HStack {
                    Text("Spent:")
                    Spacer()
                    Text("£\(summary.spent, specifier: "%.2f")")
                }

                HStack {
                    Text("Allocated:")
                    Spacer()
                    Text("£\(summary.allocated, specifier: "%.2f")")
                }

                HStack {
                    Text("Remaining:")
                    Spacer()
                    Text("£\(summary.remaining, specifier: "%.2f")")
                }

                
            if summary.allocated > 0 && summary.spent >= 0 {
                ProgressView(value: summary.spent, total: summary.allocated)
                    .tint(summary.spent > summary.allocated ? .red : .green)
                
            } else {
                Text("No budget set.")
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            }
            .padding()
            .frame(width: 250)
            .background(Color.yellow.opacity(0.4))
            .cornerRadius(16)
            .shadow(radius: 4)
        }
}

struct CategoryCardView_Previews: PreviewProvider {
    static var previews: some View {
        let mockSummary = CategorySummary(
            category: "Food",
            allocated: 200.0,
            spent: 120.0,
            remaining: 80.0
        )
        
        CategoryCardView(summary: mockSummary)
            .previewLayout(.sizeThatFits)
            .padding()
            .background(Color.gray.opacity(0.2))
    }
}
