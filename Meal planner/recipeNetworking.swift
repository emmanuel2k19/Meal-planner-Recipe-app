//
//  recipe.swift
//  Meal planner
//
//  Created by Emmanuel Pena on 10/3/25.
//
import SwiftUI

@MainActor
class RecipeViewModel: ObservableObject {
    @Published var recipes: [Recipe] = []
    private let apiKey = "50d99727327e466a9ef89156657fe330"

    
    func fetchRecipes(query: String) async {
        guard !query.isEmpty else { return }
        
        let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        guard let url = URL(string: "https://api.spoonacular.com/recipes/complexSearch?query=\(encodedQuery)&apiKey=\(apiKey)") else {
            print("❌ Invalid URL")
            return
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            
            // Debug raw JSON
            if let jsonString = String(data: data, encoding: .utf8) {
                print("RAW JSON:", jsonString)
            }
            
            let decodedResponse = try JSONDecoder().decode(RecipeResponse.self, from: data)
            self.recipes = decodedResponse.results ?? []
            
        } catch {
            print("❌ Error fetching recipes:", error)
            self.recipes = []
        }
    }
}
