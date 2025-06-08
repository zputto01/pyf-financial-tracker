//
//  GoalOptionRowView.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 08/06/2025.
//

import SwiftUI

//This GoalOptionRowView - can be extracted into a subview and then pasted into its own view file to clean the code. SFT - todo V2 - 11m

struct GoalOptionRowView: View {
    
    @State private var isCheckedOption1 = false
    
    var body: some View {
        HStack {
            Button(action: {
                isCheckedOption1.toggle()
            }) {
                Image(systemName: isCheckedOption1 ? "checkmark.square.fill" : "square")
                    .foregroundColor(isCheckedOption1 ? .green : .gray)
            }
            Text("Option 1")
        }
        .padding()
    }
}

struct GoalOptionRowView_Previews: PreviewProvider {
    static var previews: some View {
        
            GoalOptionRowView()
        
        
    }
}
