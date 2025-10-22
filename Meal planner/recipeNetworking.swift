//
//  recipe.swift
//  Meal planner
//
//  Created by Emmanuel Pena on 10/3/25.
//
import Foundation

class NetworkManager {
    private let apiKey = "50d99727327e466a9ef89156657fe330"
    
    func fetchRecipes(query: String) async throws -> [Recipe] {
        guard let url = URL(string: "https://api.spoonacular.com/recipes/complexSearch?query=\(query)&apiKey=\(apiKey)&number=10") else {
            return []
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(RecipeResponse.self, from: data)
        return response.results ?? []
    }
}

