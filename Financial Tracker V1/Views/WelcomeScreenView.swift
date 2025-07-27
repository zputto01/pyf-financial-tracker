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
                VStack (spacing: 20){
                    
                    
                    // TOP Menu
                    VStack(spacing: 4) {
                        
                            Text("Welcome to pyf")
                            .font(.largeTitle.bold())
                            .foregroundColor(.white)
                        
                    }
                    
                    
                    
                    // TOP
                    VStack(spacing: 12) {
                        Image("appIcon")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 150, height: 100)
                            .clipShape(Circle()) // Optional
                            .shadow(radius: 5)
                        
                        
                        Text("Why pay others when you can Pay Yourself First!?")
                            .font(.title3)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white)
                            .padding(.horizontal)
                        
                        Text("Pyf is your daily budgeting app. Helping you make sure you never go over your budget. With hand hints and tips from your friendly avatar, you'll be on your way to financial freedom! We even give you a chance to learn more about personal finance. ")
                            .font(.body)
                            .foregroundColor(.black)
                            .multilineTextAlignment(.leading)
                            .padding()
                            .background(Color.white.opacity(0.6))
                            .cornerRadius(12)
                            .padding(.horizontal)
                    }
                    
                    //MIDDLE
                    VStack(spacing: 16) {
                        
                        Text("A bit about you!")
                            .font(.largeTitle.bold())
                            .foregroundColor(.black)
                
                        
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
                            .font(.headline)
                            .tint(.purple)
                        
                      
                        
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
                        .bold()
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(name.isEmpty || selectedGoal == .none || !hasAcceptedTerms ? Color.gray :Color.white)
                        .foregroundColor(name.isEmpty || selectedGoal == .none || !hasAcceptedTerms ? .white.opacity(0.7) : .blue)
                            .cornerRadius(10)
                        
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



