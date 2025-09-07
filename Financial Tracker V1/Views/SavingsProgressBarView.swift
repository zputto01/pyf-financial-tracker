//
//  SavingsProgressBarView.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 20/06/2025.
//

import SwiftUI

//MARK: Modualar view for savings progress bar chart
//View has been seperated from dashboard to improve flow in the dashboardview and seperate the logic which can then be reused in other views if needed.

struct SavingsProgressBarView: View {
    
        let allocated: Double
        let actual: Double

        var body: some View {
            VStack(alignment: .leading, spacing: 10) {
                Text("💰 Savings Progress")
                    .font(.headline)

                HStack {
                    Text("Saved: £\(actual, specifier: "%.2f")")
                    Spacer()
                    Text("Goal: £\(allocated, specifier: "%.2f")")
                }

                
            if allocated > 0 && actual >= 0{
                ProgressView(value: actual, total: allocated)
                    .accentColor(.green)
                    .scaleEffect(x: 1, y: 2, anchor: .center)
            } else {
                            Text("Savings goal not set or invalid.")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
            .shadow(radius: 3)
        }
    }

//Dummy date to show in preview
struct SavingsProgressBarView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            SavingsProgressBarView(
                allocated: 200.0,
                actual: 120.0
            )
            .padding()
        }
        .previewLayout(.sizeThatFits)
        .background(Color(UIColor.systemGroupedBackground))
    }
}
