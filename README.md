# pyf – Personal Financial Tracker

An iOS personal-finance application designed to help young adults with lower financial confidence manage their money and build financial literacy.

Originally developed as an MSc project, the application combines practical financial tracking with budgeting tools, savings challenges and behavioural prompts.

## Features

- Track and categorise expenses
- Create and manage budgets
- Monitor spending against category budgets
- Complete savings and financial challenges
- Receive behavioural nudges and financial insights
- Financial-literacy quiz and learning features
- Personalised avatar and reward functionality
- Persistent local data storage

## Technology

- Swift
- SwiftUI
- Core Data
- XCTest
- Xcode

## Architecture

The application separates interface, data and business logic using a view-model-based structure.

Core components include:

- SwiftUI views for the user interface
- View models for application and presentation logic
- Core Data entities for persistent financial data
- Helper and service classes for budgeting, challenges, insights and behavioural nudges

The data model includes entities for users, expenses, budgets, category budgets, challenges, rewards and communications.

## Validation and Business Logic

The project includes validation and business rules around financial data, including:

- positive expense amounts
- required expense categories and descriptions
- prevention of future-dated expenses
- Core Data save and rollback handling
- challenge and reward logic

## Testing

The project includes XCTest coverage for core application logic, including financial challenge behaviour and business rules.

Test targets are included for both unit and UI testing.

## Project Structure

`Financial Tracker V1/`  
Main SwiftUI application, models, views, view models and supporting logic.

`Financial Tracker V1Tests/`  
Unit tests for application and business logic.

`Financial Tracker V1UITests/`  
UI test target.

## Running the App

1. Clone the repository.
2. Open `Financial Tracker V1.xcodeproj` in Xcode 16 or later.
3. Select an appropriate iOS simulator.
4. Press `Cmd + R` to build and run the application.

## Background

The project explored how a personal-finance application could support users who have lower confidence managing money, combining conventional expense and budget tracking with financial education and behavioural features.

It demonstrates end-to-end native iOS development, local persistence, application architecture, validation and automated testing.

## Author

Built by Zackary Puttock.
