//
//  ChallengeListView.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 04/07/2025.
//

import SwiftUI
import CoreData

//Main challenge view where challenges are displayed that can be selected and edited and where active challenges are listed. Will look to have rewards listed on this page
struct ChallengeListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    //Used to hold message from Avatar
    @State private var challengeMessage: String = ""
    @State private var didLogMessage = false

    // Fetch the current user - just one per app
    @FetchRequest(
        entity: UserEntity.entity(),
        sortDescriptors: [],
    ) private var users: FetchedResults<UserEntity>
    private var user: UserEntity { users.first! }

    // Fetch the most recent budget for default values for spending and savings
    @FetchRequest(
        entity: BudgetEntity.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \BudgetEntity.month, ascending: false)],
    
    )
    private var budgets: FetchedResults<BudgetEntity>
    private var budget: BudgetEntity? { budgets.last }

    // Fetch all available challenges
    @FetchRequest(
        entity: ChallengeEntity.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \ChallengeEntity.startDate, ascending: true)]
    )
    private var allChallenges: FetchedResults<ChallengeEntity>

    // Fetch the users active and incomplete challenges
    private var activeChallenges: [ChallengeEntity] {
        allChallenges.filter { $0.user == user && !$0.isCompleted }
    }
    
    //Fetch current rewards for user that are unlocked
    @FetchRequest(
        entity: RewardEntity.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \RewardEntity.unlockDate, ascending: false)]
    ) private var allRewards: FetchedResults<RewardEntity>

    private var unlockedRewards: [RewardEntity] {
        allRewards.filter { $0.user == user && $0.unlocked }
    }

    // State for selecting a new challenge type and editig the challenge parameters
    @State private var selectedType: ChallengeType? = nil
    @State private var showCreateSheet = false
    
    // State for selectiong a new quiz question
    @State private var selectedQuizChallenge: ChallengeEntity? = nil
    @State private var showQuiz = false

    var body: some View {
        NavigationStack {
            
            ZStack {
                   
                    Color.purple
                        .ignoresSafeArea()
                
               
            
                VStack(spacing: 16) {
                    
                    //Updated to pull in reusable avatar message view and uses the avatar Message Manager to return message dependant on screen context and screen information and context.
                    let insights = generateChallengeInsights()
                    let avatarMessage = AvatarMessageManager.message(for: .challenge(insights: insights), in: viewContext)

                    AvatarMessageView(message: avatarMessage)
                        .onAppear {
                            if !didLogMessage {
                                CommsLogger.log(message: avatarMessage, screen: "challenge", context: viewContext)
                                didLogMessage = true
                            }
                        }
                    
                    HStack {
                        Text("My Challenges")
                            .font(.largeTitle)
                            .bold()
                        Spacer()
                    }
                    .padding(.horizontal)
                        
                    
                    
                    // Horizontal card picker for challenge types, uses challege type card view and new challenge form views
                    if let budget = budget {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                ForEach(ChallengeType.allCases, id: \.self) { type in
                                    ChallengeTypeCardView(
                                        type: type,
                                        defaultValueText: defaultText(for: type),
                                        isSelected: selectedType == type
                                    ) {
                                        selectedType = type
                                        showCreateSheet = true
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                        .frame(height: 140)
                    }
                    ZStack {
                                    Color.purple.opacity(0.1)
                                        .ignoresSafeArea()
                    // Active challenges listed - allows for continue button for quiz to move onto the quiz
                    List {
                        Section(header: Text("Active Challenges").font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.black)) {
                            ForEach(activeChallenges) { challenge in
                                if challenge.typeEnum == .quiz {
                                    ChallengeRowView(challenge: challenge) {
                                        selectedQuizChallenge = challenge
                                        showQuiz = true
                                    }
                                } else {
                                    ChallengeRowView(challenge: challenge)
                                }
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
                .listStyle(.insetGrouped)
                
                
                //Add in unlocked rewards list, showing oall rewards that have been unlocked over all time.
                Section(header: Text("Unlocked Rewards").font(.headline)) {
                    if unlockedRewards.isEmpty {
                        Text("No rewards yet – complete a challenge!").foregroundColor(.secondary)
                    } else {
                        ForEach(unlockedRewards) { reward in
                            HStack(spacing: 12) {
                                Image(systemName: reward.imageName ?? "star.fill")
                                    .foregroundColor(.yellow)
                                    .font(.title2)
                                VStack(alignment: .leading) {
                                    Text(reward.name ?? "Reward")
                                        .font(.headline)
                                    Text(reward.rewardDesc ?? "")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Text(reward.unlockDate?.formatted(date: .abbreviated, time: .omitted) ?? "")
                                    .font(.caption2)
                                    .foregroundColor(.black)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .navigationDestination(isPresented: $showQuiz) {
                if let quizChallenge = selectedQuizChallenge {
                    QuizView(challenge: quizChallenge)
                }
            }
        }
            
            
            //The sheet that is shown when a user selects a new challenge type using the new challenge form view
            .sheet(isPresented: $showCreateSheet) {
                if let type = selectedType, let budget = budget {
                    NewChallengeForm(
                        type: type,
                        budget: budget,
                        onCreate: { params in
                            switch type {
                            case .quiz:
                                ChallengeCreator.createQuizChallenge(
                                    questionCount: params.intGoal,
                                    in: viewContext,
                                    for: user
                                    
                                )
                            case .spending:
                                ChallengeCreator.createSpendingChallenge(
                                    targetAmount: params.doubleGoal,
                                    category: params.category,
                                    in: viewContext,
                                    for: user
                                )
                            case .saving:
                                ChallengeCreator.createSavingChallenge(
                                    targetAmount: budget.monthlyIncome * (Double(budget.savingsGoalPercentage) / 100),
                                    in: viewContext,
                                    for: user
                                )
                            }
                            showCreateSheet = false
                            
                            
                        }
                    )
                    .environment(\.managedObjectContext, viewContext)
                }
            }
            
        
        // Recalcuate challenge amounts when sheet loads
        .onAppear {
            recalcAllChallenges()
            let insights = generateChallengeInsights()
                challengeMessage = AvatarMessageManager.message(for: .challenge(insights: insights), in: viewContext)
            }
        // Recalculate challenge when sheet closes
        .onChange(of: showCreateSheet) { newValue in
            if !newValue {
                recalcAllChallenges()
            }
        }
            
        }
    }
    //MARK: Generates default text for each challenge type card
    private func defaultText(for type: ChallengeType) -> String {
        guard let budget = budget else { return "" }
        switch type {
            case .quiz:
            return "Answer up to 10 questions"
        case .spending:
            return "Pick a category"
        case .saving:
            let categories = (budget.categoryBudgets?.allObjects as? [CategoryBudgetEntity]) ?? []
            let savedAlloc = categories
            .first { $0.category?.lowercased() == "savings" }?
            .allocatedAmount ?? 0
            return "Save £\(Int(savedAlloc))"
        }
    }
    
        //MARK: - Challenges are Recalculated for expenses and savings
        private func recalcAllChallenges() {
            guard let budget = budget else { return }
            for ch in activeChallenges {
                
                // unwrap challenge dates
                guard let start = ch.startDate, let end = ch.endDate else { continue }
                switch ch.typeEnum {
                    
                case .spending:
                    let req: NSFetchRequest<ExpenseEntity> = ExpenseEntity.fetchRequest()
                    guard let start = ch.startDate, let end = ch.endDate else { continue }
                    req.predicate = NSPredicate(
                        format: "category == %@ AND date >= %@ AND date <= %@ AND categoryBudget.budget == %@",
                        ch.targetCategory ?? "", start as NSDate, end as NSDate, budget
                    )
                    let spent = (try? viewContext.fetch(req))?.reduce(0) { $0 + $1.amount } ?? 0
                    ch.currentValue = spent
                    
                    print("SAVED")
                    //Updated for completion of challenge to create reward if challenge comes to end of the challenge date and spending is under or equal to target.
                    // Fail challenge early if overspent
                        if spent > ch.goalAmount {
                            print("FAILED")
                            ch.isCompleted = true
                            // No reward assigned
                        }
                        
                        // Only reward if end date reached and user stayed under budget
                        else if Date() >= end {
                            print("COMPLETED")
                            ch.isCompleted = true
                            RewardEntity.assignReward(to: ch, in: viewContext)
                        }

                case .saving:
                    let req: NSFetchRequest<ExpenseEntity> = ExpenseEntity.fetchRequest()
                    guard let start = ch.startDate, let end = ch.endDate else { continue }
                    req.predicate = NSPredicate(
                      format: "category.lowercaseString == \"savings\" AND categoryBudget.budget == %@ AND date >= %@ AND date <= %@",
                      budget,
                      start as NSDate,
                      end   as NSDate
                    )
                    let saved = (try? viewContext.fetch(req))?.reduce(0) { $0 + $1.amount } ?? 0
                    ch.currentValue = saved
                    
                    
                    // Early reward if saved >= goal
                       if saved >= ch.goalAmount {
                           print("Challenge completed early — savings goal reached.")
                           ch.isCompleted = true
                           RewardEntity.assignReward(to: ch, in: viewContext)
                       }
                    //Updated for completion of challenge to create reward if challenge comes to end of the challenge date and savings is equal or above the target.
                       else if Date() >= end {
                           print("Challenge ended — savings goal NOT reached.")
                           ch.isCompleted = true
                       }

                case .quiz:
                    // quiz progress to be driven seperately
                    break
                }
                
                
            }
            if viewContext.hasChanges {
                try? viewContext.save()
            }
        }
    
    //Function to provide insights for the avatar messages on challenge list view 
    private func generateChallengeInsights() -> ChallengeInsights {
        let total = allChallenges.filter { $0.user == user }.count
        let completed = allChallenges.filter { $0.user == user && $0.isCompleted }.count
        let active = activeChallenges
        
        let nearlyDone = active.contains {
            let goal = $0.goalAmount
            let progress = $0.currentValue
            return goal > 0 && (progress / goal) >= 0.75 && !$0.isCompleted
        }

        return ChallengeInsights(
            totalActive: active.count,
            completedCount: completed,
            nearlyComplete: nearlyDone
        )
    }
}

// MARK: - Preview
struct ChallengeListView_DebugPreviews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext

        // Create mock user
        let user = UserEntity(context: context)
        user.id = UUID()
        user.name = "Test User"

        // Create mock budget
        let budget = BudgetEntity(context: context)
        budget.budgetID = UUID()
        budget.month = Date()
        budget.monthlyIncome = 2000
        budget.savingsGoalPercentage = 10
        

        // Create a mock challenge
        let challenge = ChallengeEntity(context: context)
        challenge.id = UUID()
        challenge.type = ChallengeType.spending.rawValue
        challenge.goalAmount = 100
        challenge.currentValue = 50
        challenge.challengeDescription = "Spend under £100 in Food"
        challenge.startDate = Date()
        challenge.endDate = Calendar.current.date(byAdding: .day, value: 30, to: Date())
        challenge.isCompleted = false
        challenge.user = user
        challenge.targetCategory = "Food"
        
        // Create mock reward
                let reward = RewardEntity(context: context)
                reward.id = UUID()
                reward.name = "Spending Star"
                reward.rewardDesc = "You completed a spending challenge!"
                reward.imageName = "star.fill"
                reward.unlockDate = Date()
                reward.unlocked = true
                reward.challenge = challenge
                reward.user = user

                challenge.reward = reward

                try? context.save()

        return ChallengeListView()
            .environment(\.managedObjectContext, context)
    }
}

