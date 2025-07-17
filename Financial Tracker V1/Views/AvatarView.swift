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
    
    // Fetch the single user that was created on last page
       @FetchRequest(
         entity: UserEntity.entity(),
         sortDescriptors: [],
       ) private var users: FetchedResults<UserEntity>

       // Unwrapped user
       private var user: UserEntity { users.first! }
    
    // Fetch all AvatarEntity records alphabetically
    @FetchRequest(
            entity: AvatarEntity.entity(),
            sortDescriptors: [NSSortDescriptor(keyPath: \AvatarEntity.displayName, ascending: true)]
        ) private var avatars: FetchedResults<AvatarEntity>
    
    @State private var navigateNext = false
    
    private let columns = [GridItem(.adaptive(minimum: 80))]
    
    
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
                    //MIDDLE - updated scroll view to populate avatars objects, selected avatar object to be highlighted.
                    ScrollView {
                                            LazyVGrid(columns: columns, spacing: 20) {
                                                ForEach(avatars) { avatar in
                                                    VStack {
                                                        Image(avatar.imageName ?? "defaultAvatar")
                                                            .resizable()
                                                            .aspectRatio(contentMode: .fill)
                                                            .frame(width: 80, height: 120)
                                                            .clipShape(RoundedRectangle(cornerRadius: 10))
                                                            .shadow(radius: 5)
                                                            .overlay(
                                                                RoundedRectangle(cornerRadius: 10)
                                                                    .stroke(
                                                                        user.avatar == avatar ? Color.blue : Color.clear,
                                                                        lineWidth: 3
                                                                    )
                                                            )
                                                        Text(avatar.displayName ?? "")
                                                            .font(.caption)
                                                            .foregroundColor(.white)
                                                    }
                                                    .onTapGesture {
                                                        user.avatar = avatar
                                                        saveContext()
                                                    }
                                                }
                                            }
                                            .padding(.horizontal)
                                        }
                    .padding()
                    VStack {
                        HStack{
                            Button("Random Selection") {
                                //Updated buttons to take into count new avatar entities
                                if let random = avatars.randomElement() {
                                    user.avatar = random
                                    saveContext()}
                            }
                                    .font(.headline)
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .background(Color.pink)
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                            }
                            .padding(.horizontal)
                            
                            Button("Confirm and Continue"){
                                
                                navigateNext = true
                                
                            }
                            .disabled(user.avatar == nil)
                                        .font(.headline)
                                        .padding()
                                        .frame(maxWidth: .infinity)
                                        .background(Color(red: 75/255, green: 0/255, blue: 130/255)) // Dark purple
                                        .foregroundColor(.white)
                                        .cornerRadius(10)
                                
                            }
                            .padding(.horizontal)
                    NavigationLink(
                                            destination: BudgetSetupView()
                                                .environment(\.managedObjectContext, viewContext),
                                            isActive: $navigateNext
                                        ) {
                                            EmptyView()
                                        }
                                        .hidden()
                        }
                        
                    }
                    
                }
                    .onAppear {
                    AvatarCreator.creator(in: viewContext)
            }
        }
    private func saveContext() {
            do { try viewContext.save() }
            catch { print("Error saving avatar selection: \(error)") }
        }
    
    }

    


struct AvatarView_Previews: PreviewProvider {
    static var previews: some View {
        
        let context = PersistenceController.preview.container.viewContext
        let previewUser = UserEntity(context: context)
                previewUser.id = UUID()
                previewUser.name = "Preview User"
                previewUser.selectedGoal = UserGoal.saveMore.rawValue
                previewUser.termsAccepted = true
                previewUser.termsAcceptedAt = Date()
                try? context.save()
        
        return NavigationView {
            AvatarView().environment(\.managedObjectContext, context)
        }
    }
}
