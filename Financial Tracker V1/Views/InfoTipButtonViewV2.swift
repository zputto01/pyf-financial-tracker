//
//  InfoTipButtonView.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 16/07/2025.
//

import SwiftUI

//MARK: View that create a helpful alert for the user to understand request or feature of the app
struct InfoTipButtonViewV2: View {
    let topic: HelpTopic

    @State private var showAlert = false

    var body: some View {
        
        //Create 'i' info button, tapping it creates an alert
        Button {
            showAlert = true
        } label: {
            Image(systemName: "info.circle")
                .foregroundColor(.blue)
        }
        //Pulls alert message from Nudge Manager based on the topic passed into the info button
        .alert(NudgeManager.getHelpTip(for: topic).title, isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(NudgeManager.getHelpTip(for: topic).message)
        }
    }
}

struct InfoTipButtonV2_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            Text("Monthly Rent")
                .font(.headline)

            HStack {
                TextField("Enter rent", text: .constant("750"))
                    .keyboardType(.decimalPad)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(8)

                InfoTipButtonViewV2(topic: .rent)
            }
            .padding()

            Spacer()
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}
