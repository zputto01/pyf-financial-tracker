//
//  TermsAndConditions.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 19/08/2025.
//

import SwiftUI

struct TermsAndConditionsView: View {
    @Environment(\.dismiss) private var dismiss

        var body: some View {
            NavigationStack {
                ScrollView {
                    Text(termsText)
                        .padding()
                        .textSelection(.enabled)
                    }
                    .navigationTitle("Terms & Conditions")
                    .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Done") { dismiss() }
                        }
                    }
                }
            }
        private var termsText: String {
            """
            Terms and Conditions go here....
            """
        }
}

#Preview {
    TermsAndConditionsView()
}
