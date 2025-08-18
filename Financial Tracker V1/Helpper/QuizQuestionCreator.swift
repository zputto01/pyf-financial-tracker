//
//  QuizQuestionCreator.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 13/07/2025.
//

import Foundation

//Struct to create quiz question objects, not stored in core data, coded locally for MVP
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
        ),
        QuizQuestion(
            question: "What does 'Pay Yourself First' mean?",
            options: ["Spend first, save later", "Save a fixed amount before spending", "Pay bills before anything else", "Invest only if there's money left"],
            correctAnswerIndex: 1,
            explanation: "It means saving a fixed amount of your income before spending on anything else."
        ),
        QuizQuestion(
            question: "Which of these is a variable expense?",
            options: ["Car insurance", "Streaming subscription", "Utility bills", "Rent"],
            correctAnswerIndex: 2,
            explanation: "Utility bills vary month to month depending on usage, so they are variable expenses."
        ),
        QuizQuestion(
            question: "Why is an emergency fund important?",
            options: ["To buy gifts", "To pay for spontaneous holidays", "To cover unexpected expenses", "To earn interest"],
            correctAnswerIndex: 2,
            explanation: "An emergency fund helps you cover unexpected costs without going into debt."
        ),
        QuizQuestion(
            question: "What is the 50/30/20 rule?",
            options: ["A workout routine", "A budgeting method", "A savings interest rate", "A tax rate"],
            correctAnswerIndex: 1,
            explanation: "It's a budgeting method: 50% needs, 30% wants, and 20% savings."
        ),
        QuizQuestion(
            question: "Which is a sign of financial stress?",
            options: ["Paying bills early", "Not tracking expenses", "Having an emergency fund", "Using cash for everything"],
            correctAnswerIndex: 1,
            explanation: "Not tracking expenses can lead to overspending and financial difficulties."
        ),
        QuizQuestion(
            question: "What does APR stand for?",
            options: ["Annual Percentage Rate", "All Payments Received", "Adjusted Price Return", "Annual Payout Rate"],
            correctAnswerIndex: 0,
            explanation: "APR means the yearly cost of borrowing money, including interest and fees."
        ),
        QuizQuestion(
            question: "How often should you review your budget?",
            options: ["Once a year", "Every week", "Every month", "Never, just set and forget"],
            correctAnswerIndex: 2,
            explanation: "Monthly reviews help you stay on top of your spending and goals."
        ),
        QuizQuestion(
            question: "Which of these helps build good credit?",
            options: ["Paying bills late", "Only using cash", "Paying credit card on time", "Opening many new accounts"],
            correctAnswerIndex: 2,
            explanation: "Paying credit cards on time improves your credit score over time."
        ),
        QuizQuestion(
            question: "What is a good reason to use a budget app?",
            options: ["To automate shopping", "To track and control spending", "To increase income", "To find job opportunities"],
            correctAnswerIndex: 1,
            explanation: "Budget apps help you track spending and stay in control of your finances."
        ),
        QuizQuestion(
            question: "Which of these is an example of a 'want'?",
            options: ["Groceries", "Water bill", "Concert ticket", "Rent"],
            correctAnswerIndex: 2,
            explanation: "Concerts are entertainment and are considered 'wants', not essentials."
        ),
        QuizQuestion(
            question: "What is compound interest?",
            options: ["Interest on interest", "Interest charged only once", "A fixed monthly interest", "Government tax"],
            correctAnswerIndex: 0,
            explanation: "Compound interest is when you earn interest on both your initial deposit and the interest it earns."
        ),
        QuizQuestion(
            question: "Why is credit card debt risky?",
            options: ["It reduces savings", "It earns interest for you", "It increases your income", "It improves your credit score fast"],
            correctAnswerIndex: 0,
            explanation: "High interest credit card debt can quickly reduce your financial stability."
        ),
        QuizQuestion(
            question: "What does 'living within your means' mean?",
            options: ["Spending less than you earn", "Spending your entire income", "Only using credit", "Borrowing often"],
            correctAnswerIndex: 0,
            explanation: "It means spending less than your income and not relying on debt."
        ),
        QuizQuestion(
            question: "What’s the benefit of setting financial goals?",
            options: ["It helps win the lottery", "Keeps your income steady", "Gives direction and motivation", "Helps you spend more"],
            correctAnswerIndex: 2,
            explanation: "Setting goals gives you a clear reason to save and manage money wisely."
        ),
        QuizQuestion(
            question: "What is an overdraft?",
            options: ["A financial bonus", "Free money from your bank", "Spending more than you have in your account", "An extra paycheck"],
            correctAnswerIndex: 2,
            explanation: "An overdraft occurs when you spend more than your account balance, often with added fees."
        ),
        QuizQuestion(
            question: "How can you avoid impulse spending?",
            options: ["Shop when stressed", "Use a budget", "Carry your credit card always", "Buy on sale"],
            correctAnswerIndex: 1,
            explanation: "Using a budget helps you plan your spending and avoid unnecessary purchases."
        ),
        QuizQuestion(
            question: "Why should you track your expenses?",
            options: ["To remember receipts", "To impress others", "To understand your spending habits", "To increase income"],
            correctAnswerIndex: 2,
            explanation: "Tracking helps you see where your money goes and adjust your budget accordingly."
        )
        // Add more as needed
    ]
    
    //Function to select random questions from above
    static func randomQuestions(count: Int) -> [QuizQuestion] {
            return Array(questions.shuffled().prefix(count))
        }
}
