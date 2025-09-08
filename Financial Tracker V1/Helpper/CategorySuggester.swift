//
//  CategorySuggester.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 25/06/2025.
//

import Foundation

import CoreData

//Struct containing dictionary for the rule based AI for categorisation of expenses
struct CategorySuggester {
    
    static func suggestCategory(for description: String, from categories: [CategoryBudgetEntity]) -> CategoryBudgetEntity? {
        let lowercasedDescription = description.lowercased()
        
        //Keyword matching putting descriptions to categories
        let rules: [String: [String]] = [
            "Food": ["tesco", "asda", "aldi", "sainsbury", "kfc", "burger", "pizza",
                     "food", "meal", "lunch", "dinner", "snack", "grocery", "takeaway",
                     "cafe", "restaurant", "mcdonald", "starbucks", "costacoffee", "deliveroo", "justeat", "ubereats", "subway", "greggs", "pret"],
            "Travel": ["uber", "train", "tfl", "bus", "shell", "bp", "fuel", "petrol", "ticket","tube", "underground", "rail", "transport", "transportation",
                       "fare", "flight", "airport", "taxi", "nationalrail", "heathrow", "gatwick", "avanti", "eurostar", "oyster"],
            "Fun": ["netflix", "spotify", "cinema", "theatre", "movie", "concert", "game",
                    "games", "pub", "bar", "club", "event", "amc", "odeon", "ticketmaster", "nintendo", "playstation", "steam"],
            "Housing": ["rent", "mortgage", "lease", "landlord", "deposit", "room", "housing", "zoopla", "rightmove", "letting", "Housing"],
            "Savings": [
                    "savings", "save", "investment", "isa", "vault", "nest", "goal", "transfer", "chip", "monzo", "revolut", "plum", "moneybox"],
            "Bills": ["electricity", "water", "gas", "mobile", "phone", "tv", "internet", "broadband",
                      "council", "subscription", "o2", "vodafone", "ee", "sky", "bt", "thameswater", "octopus", "britishgas", "virgin", "Bill", "Bills"],
            "Miscellaneous": [
                    "gift", "donation", "misc", "random", "unknown", "other", "amazon", "ebay", "shop", "purchase"]
        ]
        
        //Keyword matching - if the keyword input matches in the above it then matches with the same named category
        for (categoryName, keywords) in rules {
            if keywords.contains(where: { lowercasedDescription.contains($0) }) {
                return categories.first(where: { $0.category?.lowercased() == categoryName.lowercased() })
            }
        }

        // Fallback to "Miscellaneous" if there are no matches
        return categories.first(where: { $0.category?.lowercased() == "miscellaneous" })
    }
}

