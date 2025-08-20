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
    @State private var showTerms = false
    

    
    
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
                        
                        
                        Text("Setup Progress: 1 of 3")
                            .font(.title3)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white)
                            .padding(.horizontal)
                        
                        Text("pyf is your daily budgeting app. With handy hints and tips from your friendly avatar, learn more about personal finance. ")
                            .font(.body)
                            .foregroundColor(.black)
                            .multilineTextAlignment(.leading)
                            .padding()
                            .background(Color.white.opacity(0.6))
                            .cornerRadius(12)
                            .padding(.horizontal)
                    }
                    
                    //MIDDLE
                    VStack(alignment: .leading, spacing: 15) {
                        
                        
                        Group{
                        
                        Text("A bit about you!")
                            .font(.largeTitle.bold())
                            .foregroundColor(.white)
                        
                        
                        HStack {
                            Text("What is your name?")
                                .foregroundColor(.white)
                            
                        }
                        TextField("Type your name...", text: $name)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(10)
                        
                        HStack{
                            
                            Text("What is goal? (Pick one)")
                                .foregroundColor(.white)
                        }
                        //This GoalOptionRowView - extracted into subview which is updated with goals
                        GoalOptionRowView(selectedGoal: $selectedGoal)
                                .frame(maxWidth: .infinity)
                                .background(Color.white.opacity(0.6))
                                .cornerRadius(12)
                                
                        
                                        
                        
                            
                            // Updated terms and conditions, with link to a page that has the T&Cs on.
                        HStack(spacing: 8) {
                            Toggle("", isOn: $hasAcceptedTerms)
                                .labelsHidden()
                                .tint(.green)

                            Button {
                                    showTerms = true
                                    } label: {
                                        Text("I agree to the terms and conditions")
                                                .font(.headline)
                                                .bold()
                                                .underline()
                                                .multilineTextAlignment(.leading)
                                                .fixedSize(horizontal: false, vertical: true)
                                            }
                                            .buttonStyle(.plain)
                                            .foregroundColor(.white)
                                                        
                                            Spacer()
                                                        
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .sheet(isPresented: $showTerms) {
                                                TermsAndConditionsView()
                                            }
                        
                        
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
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(name.isEmpty || selectedGoal == .none || !hasAcceptedTerms ? Color.gray :Color.white)
                        .foregroundColor(name.isEmpty || selectedGoal == .none || !hasAcceptedTerms ? .white.opacity(0.7) : .purple)
                        .cornerRadius(12)
                        
                        //BOTTOM
                        
                        
                    }
                    .padding(.horizontal)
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



