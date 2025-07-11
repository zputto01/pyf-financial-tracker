//
//  Welcome_Screen.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 18/05/2025.
//

import SwiftUI

struct WelcomeScreenView: View {
    
    @Environment(\.managedObjectContext) private var viewContext
    
    //Updated states to save user input to user entity
    @State private var name: String = ""
    @State private var selectedGoal: UserGoal = .none
    @State private var hasAcceptedTerms = false
    @State private var goToAvatar = false
    

    
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.purple
                    .ignoresSafeArea() // Make it extend behind status bar and notch
                VStack {
                    
                    
                    // TOP Menu
                    VStack {
                        
                        HStack {
                            Text("Welcome to pyf")
                                .bold()
                            Text("Setup Progress: 1/3")
                        }
                    }
                    .padding()
                    
                    
                    // TOP
                    VStack {
                        Image("avatar1")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 150, height: 100)
                            .clipShape(Circle()) // Optional
                            .shadow(radius: 5)
                        
                        Spacer() // Pushes content upward
                        Text("pyf strapline?")
                        Spacer() // Pushes content upward
                        Text("What is pyf? What is pyf? What is pyf? What is pyf? What is pyf? What is pyf?What is pyf? What is pyf? What is pyf? ").frame(maxWidth: .infinity, alignment: .leading)
                    }
                    
                    //MIDDLE
                    VStack {
                        Spacer()
                            .frame(height: 20) // Shorter spacer pushes content up // Push content to vertical center\
                        Text("A bit about you!")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Spacer()
                            .frame(height: 20)
                        
                        HStack {
                            Text("What is your name?")
                                .font(.headline)
                            
                            TextField("Type something here...", text: $name)
                                .padding()
                                .background(Color.white)
                                .cornerRadius(8)
                                .shadow(radius: 2)
                                .padding(.horizontal)
                        }
                        Text("What is goal?")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        //This GoalOptionRowView - extracted into subview which is updated with goals
                        GoalOptionRowView(selectedGoal: $selectedGoal)
                        
                        
                        //Changed to toggle instead of check box better for boolean values
                        Toggle("I agree to the terms and conditions", isOn: $hasAcceptedTerms)
                            .padding(.horizontal)
                        
                        Spacer()
                        
                        Button("Confirm & Continue") {
                            // 1) Create user in Core Data
                            UserEntity.create(
                                in: viewContext,
                                name: name,
                                goal: selectedGoal,
                                acceptedTermsAt: Date()
                            )
                            
                            
                            
                            goToAvatar = true
                        }
                        .disabled(name.isEmpty || selectedGoal == .none || !hasAcceptedTerms)
                        .buttonStyle(.borderedProminent)
                        .padding()
                        
                        //BOTTOM
                        
                            
                        }
                    }
                .navigationDestination(isPresented: $goToAvatar) {
            
                    AvatarView()
                        .environment(\.managedObjectContext, viewContext)
                }
                
            }
            
        }
    }
}

struct WelcomeScreenView_Previews: PreviewProvider {
    static var previews: some View {
        
        let context = PersistenceController.preview.container.viewContext
        
        NavigationView {
            WelcomeScreenView().environment(\.managedObjectContext, context)
        }
        
        
    }
}



