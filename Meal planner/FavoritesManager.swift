//
//  FavoritesManager.swift
//  Meal planner
//
//  Created by Emmanuel Pena on 10/16/25.
//
import Foundation

@MainActor
class FavoritesManager: ObservableObject {
    @Published var favorites: [Recipe] = []
    
    static let shared = FavoritesManager()
    private let favoritesKey = "favorite_recipes"
    
    private init() {
        loadFavorites()
    }
    
    func loadFavorites() {
        if let data = UserDefaults.standard.data(forKey: favoritesKey) {
            if let decoded = try? JSONDecoder().decode([Recipe].self, from: data) {
                favorites = decoded
            }
        }
    }
    
    func addToFavorites(_ recipe: Recipe) {
        if !favorites.contains(where: { $0.id == recipe.id }) {
            favorites.append(recipe)
            saveFavorites()
        }
    }
    
    func removeFromFavorites(_ recipe: Recipe) {
        favorites.removeAll { $0.id == recipe.id }
        saveFavorites()
    }
    
    func isFavorite(_ recipe: Recipe) -> Bool {
        favorites.contains(where: { $0.id == recipe.id })
    }
    
    private func saveFavorites() {
        if let encoded = try? JSONEncoder().encode(favorites) {
            UserDefaults.standard.set(encoded, forKey: favoritesKey)
        }
    }
}

