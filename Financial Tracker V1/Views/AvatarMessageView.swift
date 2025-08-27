//
//  AvatarMessageView.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 27/06/2025.
//

import SwiftUI


// MARK: - Custom Speech Bubble Shape
struct SpeechBubbleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()

        // Rounded rectangl bubble
        path.addRoundedRect(in: CGRect(x: 0, y: 0, width: rect.width - 12, height: rect.height), cornerSize: CGSize(width: 16, height: 16))

        // Bubble tail using a triangle
        path.move(to: CGPoint(x: rect.width - 12, y: rect.midY - 10))
        path.addLine(to: CGPoint(x: rect.width, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.width - 12, y: rect.midY + 10))
        path.closeSubpath()

        return path
    }
}

struct AvatarMessageView: View {
    
    //Fetch the users avatar from onboarding and display the correct image
    @FetchRequest(
      entity: UserEntity.entity(),
      sortDescriptors: [],
      
    ) private var users: FetchedResults<UserEntity>

    private var user: UserEntity? { users.first }

    private var avatarImageName: String {
        user?.avatar?.imageName ?? "avatar_1"
    }
    
    
    var message: String = "Hi there! I'm your friendly budget avater. I'll help you budget for life."
    
    var body: some View {
        HStack(alignment: .top, spacing: 10) {

            // Speech bubble with tail
                        Text(message)
                            .font(.subheadline)
                            .foregroundColor(.black)
                            .padding()
                            .background(
                                SpeechBubbleShape()
                                    .fill(Color.white.opacity(0.95))
                            )
                            .overlay(
                                SpeechBubbleShape()
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .lineLimit(6)
                            .minimumScaleFactor(0.75)
                            .multilineTextAlignment(.leading)
                            .shadow(radius: 2)

                        // Rounded avatar
                        Image(avatarImageName)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 70, height: 70)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.white, lineWidth: 2))
                            .shadow(radius: 3)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .background(Color.purple.opacity(0.1))
                    .cornerRadius(16)
                    .padding(.horizontal)
            }
}

struct AvatarMessageView_Previews: PreviewProvider {
    static var previews: some View {
    
        AvatarMessageView(message: "🚫 Your rent and savings exceed half your income. Adjust them to stay financially stable.")
                    .previewLayout(.sizeThatFits)
                    .padding()
    }
}
