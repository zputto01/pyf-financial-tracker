//
//  AvatarSelectionScreen.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 18/05/2025.
//

import SwiftUI
import CoreData

struct BudgetSetup: View {
    
    @Environment(\.managedObjectContext) private var viewContext
    
    @State private var monthlyIncome = ""
    @State private var rentMortgage = ""
    @State private var savingsPercent: Double = 10
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    var body: some View {
        NavigationStack {
            ScrollView {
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
                                Text("Monthly Budget Setup")
                                    .bold()
                                
                                Text("Setup Progress: 3/3")
                            }
                            
                            HStack{
                                // HELP message and avatar
                                Text("Message and help messages")
                                
                                Image("avatar1")
                                    .resizable()
                                    .cornerRadius(10)
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 150, height: 100)
                                    .shadow(radius: 5)
                            }
                        }
                        .padding()
                        
                        
                        // TOP Block - income and expenses entry
                        Group {
                            VStack{
                                HStack {
                                    Text("What is your monthly income?")
                                        .bold()
                                    TextField("Type something here...", text: $monthlyIncome)
                                        .padding()
                                        .background(Color.white)
                                        .cornerRadius(8)
                                        .shadow(radius: 2)
                                        .padding(.horizontal)
                                }
                                HStack{
                                    Text("What is your rent/mortgage?")
                                        .bold()
                                    TextField("Type something here...", text: $rentMortgage)
                                        .padding()
                                        .background(Color.white)
                                        .cornerRadius(8)
                                        .shadow(radius: 2)
                                        .padding(.horizontal)
                                }
                                HStack{
                                    Text("What is your savings goal?")
                                        .bold()
                                    TextField("Type something here...", text: $rentMortgage)
                                        .padding()
                                        .background(Color.white)
                                        .cornerRadius(8)
                                        .shadow(radius: 2)
                                        .padding(.horizontal)
                                }
                                HStack{ //**HOW FIND SLIDER?
                                    Text("What is your savings goal?")
                                        .bold()
                                    Slider(value: $savingsPercent, in: 10...50, step: 1)
                                    Text("\(Int(savingsPercent))%")
                                    
                                }
                            }
                        }
                        .padding()
                        
                        
                        //MIDDLE - pie chart place holder
                        VStack {
                            Text("Budget Overview")
                                .bold()
                            Rectangle()
                                .fill(Color.gray.opacity(0.9))
                                .frame(height: 200)
                                .overlay(Text("Pie Chart Placeholder"))
                        }
                        .padding()
                        
                        //BOTTOM - Category breakdown
                        VStack {
                                Text("Category Breakdown")
                                    .bold()
                                Rectangle()
                                    .fill(Color.gray.opacity(0.9))
                                    .frame(height: 200)
                                    .overlay(Text("Section fo Category Breakdown"))
                            }
                        .padding()
                        
                        
                        VStack {
                            HStack{
                                Button(action: {
                                    
                                    print("Button tapped!")//Action goes here
                                    
                                }) {
                                    Text("Random selection")
                                        .font(.headline)
                                        .foregroundColor(.white)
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
                                    
                                }) {NavigationLink(destination: AddExpenseView().environment(\.managedObjectContext, viewContext)) {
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
}

    


struct BudgetSetup_Previews: PreviewProvider {
    static var previews: some View {
        
        let context = PersistenceController.preview.container.viewContext
        
        NavigationView {
            BudgetSetup().environment(\.managedObjectContext, context)
        }
    }
}
