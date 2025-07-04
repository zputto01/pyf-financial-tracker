//
//  AvatarMessageView.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 27/06/2025.
//

import SwiftUI

struct AvatarMessageView: View {
    
    
    @FetchRequest(
      entity: UserEntity.entity(),
      sortDescriptors: [],
      
    ) private var users: FetchedResults<UserEntity>

    private var user: UserEntity { users.first! }

    private var avatarImageName: String {
        user.avatar?.imageName ?? "avatar1"
    }
    var message: String = "Hi there! I'm your friendly budget avater. I'll help you budget for life."
    
    var body: some View {
        HStack(alignment: .top, spacing: 10) {

                    Text(message)
                        .padding()
                        .background(Color.white.opacity(0.9))
                        .cornerRadius(12)
                        .foregroundColor(.black)
                        .font(.body)
                        .shadow(radius: 2)
            
            Image(avatarImageName)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 90, height: 100)
                .clipShape(RoundedRectangle(cornerRadius: 10))

                    Spacer()
                }
                .padding()
                .background(Color.purple.opacity(0.1))
                .cornerRadius(12)
                .padding(.horizontal)
            }
}

struct AvatarMessageView_Previews: PreviewProvider {
    static var previews: some View {
    
        AvatarMessageView()
            .previewLayout(.sizeThatFits)
    }
}
