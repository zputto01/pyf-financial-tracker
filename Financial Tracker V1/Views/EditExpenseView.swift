//
//  EditExpenseView.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 09/06/2025.
//

import SwiftUI

struct EditExpenseView: View {
    
    @Environment(\.managedObjectContext) private var viewContext
    var expense: ExpenseEntity?
    
    var body: some View {
        Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
    }
}

#Preview {
    EditExpenseView()
}
