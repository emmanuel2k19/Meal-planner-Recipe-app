//
//  RecipezViewModel.swift
//  Meal planner
//
//  Created by Emmanuel Pena on 10/16/25.
//
import SwiftUI

import Foundation

@MainActor
class RecipeListViewModel: ObservableObject {
    @Published var recipes: [Recipe] = []
    @Published var favorites: [Recipe] = []
    @Published var recommendedRecipes: [Recipe] = []
    
    private let networkManager = NetworkManager()
    
    // MARK: - Fetch Recipes (search)
    func fetchRecipes(query: String) async {
        guard !query.isEmpty else { return }
        
        do {
            let fetchedRecipes = try await networkManager.fetchRecipes(query: query)
            self.recipes = fetchedRecipes
            print("✅ Fetched \(fetchedRecipes.count) recipes")
        } catch {
            print("❌ Error fetching recipes:", error)
        }
    }
    
    // MARK: - Fetch Recommended Recipes (for bottom section)
    func fetchRecommendedRecipes() async {
        do {
            guard let url = URL(string: "https://api.spoonacular.com/recipes/random?number=3&apiKey=50d99727327e466a9ef89156657fe330") else { return }
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(RandomRecipeResponse.self, from: data)
            self.recommendedRecipes = decoded.recipes
            print("✅ Loaded \(decoded.recipes.count) recommended recipes")
        } catch {
            print("❌ Failed to fetch recommended recipes:", error)
        }
    }
    
    // MARK: - Favorites Logic
    func toggleFavorite(_ recipe: Recipe) {
        if isFavorite(recipe) {
            favorites.removeAll { $0.id == recipe.id }
        } else {
            favorites.append(recipe)
        }
    }
    
    func isFavorite(_ recipe: Recipe) -> Bool {
        favorites.contains(where: { $0.id == recipe.id })
    }
}

// MARK: - Response model for random recipes
struct RandomRecipeResponse: Codable {
    let recipes: [Recipe]
}
