//
//  CategorySuggester.swift
//  Financial Tracker V1
//
//  Created by Zackary Puttock on 25/06/2025.
//

import Foundation

import CoreData

struct CategorySuggester {
    
    static func suggestCategory(for description: String, from categories: [CategoryBudgetEntity]) -> CategoryBudgetEntity? {
        let lowercasedDescription = description.lowercased()
        
        //Keyword matching putting descriptions to categories
        let rules: [String: [String]] = [
            "Food": ["tesco", "asda", "aldi", "sainsbury", "kfc", "burger", "pizza"],
            "Travel": ["uber", "train", "tfl", "bus", "shell", "bp"],
            "Fun": ["netflix", "spotify", "cinema", "theatre"],
            "Bills": ["electricity", "water", "gas", "mobile"]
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

