//
//  InfoTipButtonView.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 16/07/2025.
//

import SwiftUI

//MARK: Modular view that creates a helpful alert for the user to understand request or feature of the app in an info button labelled 'i'
struct InfoTipButtonViewV2: View {
    let topic: HelpTopic

    @State private var showAlert = false

    var body: some View {
        
        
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
        
        InfoTipButtonViewV2(topic: .rent)
        
    }
}
