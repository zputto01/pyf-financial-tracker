//
//  AvatarSelectionScreen.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 18/05/2025.
//

import SwiftUI
import CoreData

struct AvatarView: View {
    
    @Environment(\.managedObjectContext) private var viewContext
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    var body: some View {
        ScrollView{
            ZStack {
                Color.purple
                    .ignoresSafeArea() // Make it extend behind status bar and notch
                VStack {
                    // TOP Menu
                    VStack {
                        HStack {
                            Button(action: {
                                
                                print("Button tapped!")//Action goes here
                                
                            }) {
                                Text("<-")
                                    .font(.headline)
                                    .padding()
                                    .frame(width: 60 , height: 40)
                                    .background(Color(red: 75/255, green: 0/255, blue: 130/255)) // Dark purple
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                            }
                            .padding(.horizontal)
                            Text("Pick your Avatar")
                                .bold()
                            
                            Text("Setup Progress: 2/3")
                        }
                    }
                    .padding()
                    // TOP
                    VStack {
                        Text("What does your avatar do?")
                        Text("Your avatar is a representation of your financial goals. Your avatar is a representation of your financial goals.Your avatar is a representation of your financial goals.")
                    }
                    .padding()
                    //MIDDLE
                    VStack {
                        Spacer()
                            .frame(height: 0) // Shorter spacer pushes content up // Push content to vertical center
                        
                        
                        Text("Select your Avatar")
                        LazyVGrid(columns: columns, spacing: 20) {
                            ForEach(1...6, id: \.self) { index in
                                Image("avatar\(index)")
                                    .resizable()
                                    .cornerRadius(10)
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 80, height: 120)
                                    .shadow(radius: 5)
                            }
                        }
                        Spacer()
                            .frame(height: 20)
                        Text("Your Avatar Personality")
                        Text("Personality. Personality. Personality. Personality. Personality. Personality. Personality. Personality. Personality")
                        
                        
                        Spacer() // Push content to vertical center
                    }
                    .padding()
                    VStack {
                        HStack{
                            Button(action: {
                                
                                print("Button tapped!")//Action goes here
                                
                            }) {
                                Text("Random selection")
                                    .font(.headline)
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .background(Color.pink)
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                            }
                            .padding(.horizontal)
                            
                            Button(action: {
                                
                                print("Button tapped!")
                                //Action goes here
                                
                            }) {
                                NavigationLink(destination: BudgetSetupView().environment(\.managedObjectContext, viewContext)) {
                                    Text("Confirm & Continue")
                                        .font(.headline)
                                        .padding()
                                        .frame(maxWidth: .infinity)
                                        .background(Color(red: 75/255, green: 0/255, blue: 130/255)) // Dark purple
                                        .foregroundColor(.white)
                                        .cornerRadius(10)
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                    }
                    .padding()
                }
            }
        }
    }
}
    


struct AvatarView_Previews: PreviewProvider {
    static var previews: some View {
        
        let context = PersistenceController.preview.container.viewContext
        
        
        NavigationView {
            AvatarView().environment(\.managedObjectContext, context)
        }
    }
}
