//
//  ChallengeRowView.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 04/07/2025.
//

import SwiftUI
import CoreData




//MARK: reusable view that presents the active challenges, with progress.
struct ChallengeRowView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @ObservedObject var challenge: ChallengeEntity
    var onContinueQuiz: (() -> Void)? = nil

    // Fetch expenses matching this challenge category
    @FetchRequest private var expenses: FetchedResults<ExpenseEntity>

    
    // Custom initaliser for the challange row. Take the fetch request and config it dynamically
    init(challenge: ChallengeEntity, onContinueQuiz: (() -> Void)? = nil) {
        self.challenge = challenge
        self.onContinueQuiz = onContinueQuiz

        //Checks start and end date of challenge to ensure valid
        if let start = challenge.startDate, let end = challenge.endDate {
            switch challenge.typeEnum {
                
            //Treat spending and savings the same by fetching matching expenses
            case .spending, .saving:
                let targetCategory = challenge.targetCategory ?? "Savings"
                
                //Build a predicate to ensure only matching expenses counted and fall within the date range
                _expenses = FetchRequest(
                    entity: ExpenseEntity.entity(),
                    sortDescriptors: [],
                    predicate: NSPredicate(
                        format: "category ==[c] %@ AND date >= %@ AND date <= %@",
                        targetCategory, start as NSDate, end as NSDate
                    )
                )
            //Dont need expenses for quiz, not pull anything
            case .quiz:
                _expenses = FetchRequest(entity: ExpenseEntity.entity(), sortDescriptors: [])
            }
        } else {
            _expenses = FetchRequest(entity: ExpenseEntity.entity(), sortDescriptors: [])
        }
    }

    var body: some View {
        
        //MARK: Setup the visual for the challenge cards
        HStack(spacing: 16) {
            Image(systemName: iconName)
                .font(.title2)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 8) {
                Text(challenge.challengeDescription ?? "")
                    .font(.headline)

                ProgressView(value: challenge.progressPercent, total: 1.0)
                    .progressViewStyle(LinearProgressViewStyle())
                    .tint(challenge.typeEnum == .spending && challenge.currentValue > challenge.goalAmount ? .red : .green)

                Text(progressText)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            //Quiz challenge to have a continue button if the quiz note yet completed.
            if challenge.typeEnum == .quiz && !challenge.isCompleted {
                Button(action: {
                    onContinueQuiz?()
                }) {
                    Text("Continue")
                        .font(.subheadline)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(RoundedRectangle(cornerRadius: 8).fill(Color.blue))
                        .foregroundColor(.white)
                }
            }

        }
        .padding(.vertical, 8)
        .onAppear {
            updateProgress()
        }
        .onChange(of: expenses.count) { _ in
            updateProgress()
        }
    }

    //MARK: Update all relevant expenses for a challenge
    private func updateProgress() {
        // Only recalculate for saving - not quizzes or spending
        guard challenge.typeEnum != .quiz else { return }
        guard challenge.typeEnum != .spending else { return }
        
        let total = expenses.reduce(0.0) { $0 + $1.amount }
        challenge.currentValue = total
        print(" Savings challenge found \(expenses.count) expenses totaling £\(total)")


        if total >= challenge.goalAmount {
            challenge.isCompleted = true
            RewardEntity.assignReward(to: challenge, in: viewContext)
        }

        if viewContext.hasChanges {
            try? viewContext.save()
        }
    }

    private var iconName: String {
        switch challenge.typeEnum {
        case .quiz: return "questionmark.circle"
        case .spending: return "cart"
        case .saving: return "banknote"
        }
    }

    private var progressText: String {
        let current = Int(challenge.currentValue)
        let goal = Int(challenge.goalAmount)
        switch challenge.typeEnum {
        case .quiz:
            return "\(current) of \(goal) answered"
        case .spending:
            return "£\(current) of £\(goal) spent"
        case .saving:
            return "£\(current) of £\(goal) saved"
        }
    }
}
// MARK: - Preview
struct ChallengeRowView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        // Mock a challenge
        let challenge = ChallengeEntity(context: context)
        challenge.id = UUID()
        challenge.type = ChallengeType.quiz.rawValue
        challenge.goalAmount = 5
        challenge.currentValue = 2
        challenge.challengeDescription = "Answer 5 quiz questions"
        challenge.isCompleted = false

        return List {
            Section(header: Text("Active Challenges")) {
                ChallengeRowView(challenge: challenge) {
                    print("Continue quiz tapped")
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}

