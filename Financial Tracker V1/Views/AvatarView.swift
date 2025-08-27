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
        ZStack {
            Color.purple
                .ignoresSafeArea()
        ScrollView{
             // Make it extend behind status bar and notch
                VStack {
                    // TOP Menu
                    VStack {
                        
                        Text("Avatar Setup")
                        .font(.largeTitle.bold())
                        .foregroundColor(.black)
                        
                        Image("appIcon")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 150, height: 100)
                            .clipShape(Circle()) // Optional
                            .shadow(radius: 5)
                        
                        
                            
                            
                            Text("Setup Progress: 2 of 3")
                            .font(.title3)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white)
                            .padding(.horizontal)
                        
                    }
                    .padding()
                    // TOP
                    VStack {
                        
                        Text("Your avatar is a representation of your financial goals. Choose wisely!")
                            .font(.body)
                            .foregroundColor(.black)
                            .multilineTextAlignment(.leading)
                            .padding()
                            .background(Color.white.opacity(0.6))
                            .cornerRadius(12)
                            .padding(.horizontal)
                    }
                    
                    //MIDDLE - updated scroll view to populate avatars objects, selected avatar object to be highlighted.
                    ScrollView {
                                            LazyVGrid(columns: columns, spacing: 20) {
                                                ForEach(avatars) { avatar in
                                                    VStack {
                                                        Image(avatar.imageName ?? "defaultAvatar")
                                                            .resizable()
                                                            .aspectRatio(contentMode: .fill)
                                                            .frame(width: 110, height: 110)
                                                            .clipShape(RoundedRectangle(cornerRadius: 10))
                                                            .shadow(radius: 5)
                                                            .overlay(
                                                                RoundedRectangle(cornerRadius: 10)
                                                                    .stroke(
                                                                        user.avatar == avatar ? Color.green : Color.clear,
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
                            .bold()
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.pink)
                            .foregroundColor(.white)
                                .cornerRadius(10)
                            }
                            
                            
                            Button("Confirm and Continue"){
                                
                                navigateNext = true
                                
                            }
                            .disabled(user.avatar == nil)
                            .bold()
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .foregroundColor(.purple)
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
        .onAppear {
            AvatarCreator.creator(in: viewContext)
        }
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
        
        let avatar1 = AvatarEntity(context: context)
               avatar1.id = UUID()
               avatar1.displayName = "Owlbert"
               avatar1.imageName = "avatar_1"

               let avatar2 = AvatarEntity(context: context)
               avatar2.id = UUID()
               avatar2.displayName = "Foxina"
               avatar2.imageName = "avatar_2"

               previewUser.avatar = avatar1
               

                try? context.save()
        
        return NavigationView {
            AvatarView().environment(\.managedObjectContext, context)
        }
    }
}
