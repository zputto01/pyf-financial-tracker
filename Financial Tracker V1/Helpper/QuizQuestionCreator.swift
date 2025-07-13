//
//  QuizQuestionCreator.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 13/07/2025.
//

import Foundation

//Class to create quiz question objects, not stored in core data, coded locally for MVP
struct QuizQuestion: Identifiable {
    let id = UUID()
    let question: String
    let options: [String]
    let correctAnswerIndex: Int
    let explanation: String
}


struct QuizData {
    static let questions: [QuizQuestion] = [
        QuizQuestion(
            question: "What is a budget?",
            options: ["A spending plan", "A savings goal", "A bank account", "A tax refund"],
            correctAnswerIndex: 0,
            explanation: "A budget is a plan for managing your income and expenses."
        ),
        QuizQuestion(
            question: "Which of these is an example of a fixed expense?",
            options: ["Groceries", "Rent", "Clothing", "Eating out"],
            correctAnswerIndex: 1,
            explanation: "Rent is a fixed expense because it stays the same each month."
        ),
        QuizQuestion(
            question: "What should you do first when managing debt?",
            options: ["Ignore it", "Borrow more", "Track your spending", "Increase your credit limit"],
            correctAnswerIndex: 2,
            explanation: "Tracking your spending helps you understand where your money goes."
        )
        // Add more as needed
    ]
}
