//
//  QuizView.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 13/07/2025.
//

import SwiftUI

//START

struct QuizView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var challenge: ChallengeEntity
    
    //Tracks question being displayed
    @State private var currentQuestionIndex = 0
    
    //Tracks which answer is tapped
    @State private var selectedAnswerIndex: Int? = nil
    
    //Triggers feedback and explanation
    @State private var showExplanation = false
    
    //Ends quiz and shows final message
    @State private var quizCompleted = false
    
    //Initaliser to get questions from Quiz Question Creator
    init(challenge: ChallengeEntity) {
        self.challenge = challenge
        _questions = State(initialValue: QuizData.randomQuestions(count: Int(challenge.goalAmount)))
    }
    
    //Random questions stored
    @State private var questions: [QuizQuestion]
    
    @Environment(\.presentationMode) var presentationMode
    
    
    private var isLastQuestion: Bool {
        currentQuestionIndex == questions.count - 1
    }
    
    var body: some View {
        VStack(spacing: 20) {
            
            //If quiz completed correctly show one message if not completed correctly show another message
            if quizCompleted {
                VStack(spacing: 12) {
                    if challenge.currentValue >= challenge.goalAmount {
                        Image(systemName: "star.fill")
                            .resizable()
                            .frame(width: 60, height: 60)
                            .foregroundColor(.yellow)
                        Text("Quiz Completed!")
                            .font(.title2)
                        Text("Great job! You earned a reward.")
                    } else {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .resizable()
                            .frame(width: 60, height: 60)
                            .foregroundColor(.orange)
                        Text("Quiz Finished")
                            .font(.title2)
                        Text("You got \(Int(challenge.goalAmount) - Int(challenge.currentValue)) wrong. Try again to earn your reward!")
                    }

                    Button("Back to Challenges") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(10)
                    .shadow(radius: 2)
                }
            } else {
                
                //Shows current question and answers. Shows feedback depending on which question selected. Everytime value is correct increment challenge.currentvalue. If it reaches the goalAmount set the quiz to finish and assigns reward.
                let question = questions[currentQuestionIndex]
                
                Text("Question \(currentQuestionIndex + 1) of \(questions.count)")
                    .font(.headline)
                
                Text(question.question)
                    .font(.title2)
                
                ForEach(question.options.indices, id: \.self) { index in
                    Button(action: {
                        selectedAnswerIndex = index
                        showExplanation = true
                        
                        if index == question.correctAnswerIndex {
                            challenge.currentValue += 1
                            
                            try? viewContext.save()
                        }
                    }) {
                        Text(question.options[index])
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(answerBackgroundColor(for: index))
                            )
                            .foregroundColor(.black)
                    }
                    .disabled(showExplanation)
                    .shadow(radius: selectedAnswerIndex == index ? 2 : 0)
                }
                
                //Shows if answer was correct with explanation. Shows next button for next question.
                if showExplanation {
                    let isCorrect = selectedAnswerIndex == question.correctAnswerIndex
                    Text(isCorrect ? "Correct!" : "Incorrect.")
                        .font(.headline)
                        .foregroundColor(isCorrect ? .green : .red)
                    
                    Text(question.explanation)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(.top, 4)
                    
                    //When it comes to the last question - stops the screen going straight to the completed page, and shows the explanation with a 'Finish' button before going to the completed page.
                    Button(isLastQuestion ? "Finish" : "Next") {
                            selectedAnswerIndex = nil
                            showExplanation = false

                            if !isLastQuestion {
                                currentQuestionIndex += 1
                            } else {
                                challenge.isCompleted = true
                                if challenge.currentValue >= challenge.goalAmount {
                                    RewardEntity.assignReward(to: challenge, in: viewContext)
                                }
                                try? viewContext.save()
                                quizCompleted = true
                            }
                        }
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                
                
            }
        }
        .padding()
        
        
        .navigationTitle("Quiz Challenge")
        
        
        
    }
    
    //Method to show the correct and wrong answer in different colours
    private func answerBackgroundColor(for index: Int) -> Color {
        guard showExplanation else {
            return selectedAnswerIndex == index ? Color.blue.opacity(0.6) : Color.gray.opacity(0.2)
        }

        let question = questions[currentQuestionIndex]

        if index == question.correctAnswerIndex {
            return Color.green.opacity(0.5)
        } else if index == selectedAnswerIndex {
            return Color.red.opacity(0.5)
        } else {
            return Color.gray.opacity(0.2)
        }
    }

    

}



// MARK: - Preview
struct QuizView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        
        // Create a mock user
        let user = UserEntity(context: context)
        user.id = UUID()
        user.name = "Test User"

        // Create a mock quiz challenge
        let challenge = ChallengeEntity(context: context)
        challenge.id = UUID()
        challenge.type = ChallengeType.quiz.rawValue
        challenge.goalAmount = 3
        challenge.currentValue = 0
        challenge.challengeDescription = "Answer 3 questions"
        challenge.startDate = Date()
        challenge.endDate = Calendar.current.date(byAdding: .day, value: 7, to: Date())
        challenge.isCompleted = false
        challenge.user = user
        
        return NavigationView {
            QuizView(challenge: challenge)
                .environment(\.managedObjectContext, context)
        }
    }
}
