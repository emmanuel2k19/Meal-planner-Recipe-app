//
//  RecipeDetail.swift
//  Meal planner
//
//  Created by Emmanuel Pena on 10/15/25.
//
import Foundation

import Foundation

// MARK: - Recipe Detail Models
struct RecipeDetail: Codable, Identifiable {
    let id: Int
    let title: String
    let image: String?
    let extendedIngredients: [Ingredient]
}

struct Ingredient: Codable, Identifiable {
    let id: Int
    let name: String
}

// MARK: - ViewModel
@MainActor
class RecipeDetailViewModel: ObservableObject {
    @Published var recipeDetail: RecipeDetail?

    private let apiKey = "50d99727327e466a9ef89156657fe330"

    func fetchRecipeDetails(for id: Int) async {
        guard let url = URL(string: "https://api.spoonacular.com/recipes/\(id)/information?apiKey=\(apiKey)") else { return }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let detail = try JSONDecoder().decode(RecipeDetail.self, from: data)
            self.recipeDetail = detail
            print("✅ Loaded details for recipe ID:", id)
        } catch {
            print("❌ Failed to fetch recipe details:", error)
        }
    }
}
