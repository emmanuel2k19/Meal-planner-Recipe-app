//
//  RecipeDetailsView.swift
//  Meal planner
//
//  Created by Emmanuel Pena on 10/15/25.
//
import SwiftUI

struct RecipeDetailView: View {
    let recipe: Recipe
    @ObservedObject var viewModel: RecipeDetailViewModel
    @ObservedObject private var favoritesManager = FavoritesManager.shared

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                // 🟢 Recommended (local) foods use static content
                if recipe.id < 1000 {
                    Text(recipe.title)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    if let imageUrl = recipe.image, let url = URL(string: imageUrl) {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .empty:
                                ProgressView()
                            case .success(let image):
                                image
                                    .resizable()
                                    .scaledToFit()
                                    .cornerRadius(12)
                                    .padding(.horizontal)
                            case .failure:
                                Image(systemName: "photo")
                                    .resizable()
                                    .scaledToFit()
                                    .foregroundColor(.gray)
                                    .padding(.horizontal)
                            @unknown default:
                                EmptyView()
                            }
                        }
                    }

                    Text("Example Ingredients")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .padding(.horizontal)

                    // Simple custom ingredients per recommended food
                    VStack(alignment: .leading, spacing: 6) {
                        if recipe.title == "Avocado Toast" {
                            Text("• 1 slice whole-grain bread")
                            Text("• ½ ripe avocado, mashed")
                            Text("• Salt, pepper, and chili flakes")
                        } else if recipe.title == "Berry Smoothie" {
                            Text("• 1 cup mixed berries")
                            Text("• ½ cup Greek yogurt")
                            Text("• 1 tbsp honey")
                        } else if recipe.title == "Grilled Salmon" {
                            Text("• 1 salmon fillet")
                            Text("• Olive oil, salt, and pepper")
                            Text("• Lemon slices")
                        } else {
                            Text("• 1 serving of creativity ✨")
                            Text("• Add your own twist!")
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)

                // 🟡 Otherwise, use fetched API details
                } else if let detail = viewModel.recipeDetail {
                    Text(detail.title)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    if let imageUrl = detail.image, let url = URL(string: imageUrl) {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .empty:
                                ProgressView()
                            case .success(let image):
                                image
                                    .resizable()
                                    .scaledToFit()
                                    .cornerRadius(12)
                                    .padding(.horizontal)
                            case .failure:
                                Image(systemName: "photo")
                                    .resizable()
                                    .scaledToFit()
                                    .foregroundColor(.gray)
                                    .padding(.horizontal)
                            @unknown default:
                                EmptyView()
                            }
                        }
                    }

                    Text("Ingredients")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(detail.extendedIngredients) { ingredient in
                            Text("• \(ingredient.name)")
                                .padding(.horizontal)
                        }
                    }
                    .padding(.bottom, 20)

                // 🔴 Fallback for loading state
                } else {
                    ProgressView("Loading recipe...")
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding()
                }

                // ❤️ Add / Remove Favorites button
                Button(action: {
                    if favoritesManager.isFavorite(recipe) {
                        favoritesManager.removeFromFavorites(recipe)
                    } else {
                        favoritesManager.addToFavorites(recipe)
                    }
                }) {
                    Text(favoritesManager.isFavorite(recipe)
                         ? "Remove from Favorites"
                         : "Add to Favorites")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(favoritesManager.isFavorite(recipe) ? Color.red : Color.blue)
                        .cornerRadius(12)
                        .padding(.horizontal)
                }
                .padding(.bottom, 40)
            }
        }
        .task {
            // Only fetch if it's a real recipe from API
            if recipe.id >= 1000 {
                await viewModel.fetchRecipeDetails(for: recipe.id)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
