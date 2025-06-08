//
//  Welcome_Screen.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 18/05/2025.
//

import SwiftUI

struct WelcomeScreenView: View {
    @State private var isCheckedOption1 = false
    @State private var isCheckedOption2 = false
    @State private var isCheckedOption3 = false
    @State private var isCheckedTermsConditions = false
    @State private var inputText = ""
    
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
                                
                                TextField("Type something here...", text: $inputText)
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(8)
                                    .shadow(radius: 2)
                                    .padding(.horizontal)
                            }
                            Text("What is goal?")
                                .font(.headline)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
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
                            HStack {
                                Button(action: {
                                    isCheckedOption2.toggle()
                                }) {
                                    Image(systemName: isCheckedOption2 ? "checkmark.square.fill" : "square")
                                        .foregroundColor(isCheckedOption2 ? .green : .gray)
                                    
                                }
                                Text("Option 2")
                            }
                            .padding()
                            
                            HStack {
                                Button(action: {
                                    isCheckedOption3.toggle()
                                }) {
                                    Image(systemName: isCheckedOption3 ? "checkmark.square.fill" : "square")
                                        .foregroundColor(isCheckedOption3 ? .green : .gray)
                                }
                                
                                Text("Option 3")
                                
                            }
                            
                            .padding()
                            
                            Text("Terms and Conditions")
                                .font(.headline)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            HStack {
                                Button(action: {
                                    isCheckedTermsConditions.toggle()
                                }) {
                                    Image(systemName: isCheckedTermsConditions ? "checkmark.square.fill" : "square")
                                        .foregroundColor(isCheckedTermsConditions ? .green : .gray)
                                }
                                
                                Text("I agree to the terms and conditions").frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding()
                            Spacer() // Push content to vertical center
                        }
                        
                        //BOTTOM
                        VStack {
                            HStack{
                                //Navigation block to navigate from Welomce page to Avatar selection Screen. **Will need to add in conditions check before allowing this navigation to next screen.
                                NavigationLink(destination: AvatarView()) {
                                    Text("Confirm & Continue")
                                        .font(.headline)
                                        .padding()
                                        .frame(maxWidth: .infinity)
                                        .background(Color(red: 75/255, green: 0/255, blue: 130/255)) // Dark purple
                                        .foregroundColor(.white)
                                        .cornerRadius(10)
                                }
                                .disabled(!isCheckedTermsConditions)
                                .padding(.horizontal)
                            }
                            
                        }
                        
                    }
                }
            }
            
        }
    }

struct WelcomeScreenView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            WelcomeScreenView()
        }
        
        
    }
}
