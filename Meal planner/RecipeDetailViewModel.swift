//
//  RecipeDetail.swift
//  Meal planner
//
//  Created by Emmanuel Pena on 10/15/25.
//
import Foundation

struct RecipeDetailResponse: Codable {
    let title: String
    let image: String?
    let extendedIngredients: [Ingredient]
}

struct Ingredient: Codable, Identifiable {
    var id: Int { name.hashValue }
    let name: String
}

@MainActor
class RecipeDetailViewModel: ObservableObject {
    @Published var recipeDetail: RecipeDetailResponse?
    private let apiKey = "50d99727327e466a9ef89156657fe330" // your key
    
    func fetchRecipeDetails(for id: Int) async {
        guard let url = URL(string: "https://api.spoonacular.com/recipes/\(id)/information?apiKey=\(apiKey)") else {
            print("❌ Invalid URL")
            return
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decodedData = try JSONDecoder().decode(RecipeDetailResponse.self, from: data)
            self.recipeDetail = decodedData
        } catch {
            print("❌ Error fetching recipe details:", error)
        }
    }
}

