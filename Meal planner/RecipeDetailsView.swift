//
//  RecipeDetailsView.swift
//  Meal planner
//
//  Created by Emmanuel Pena on 10/15/25.
//
import SwiftUI

struct RecipeDetailView: View {
    let recipe: Recipe
    @StateObject private var viewModel = RecipeDetailViewModel()
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                
                if let detail = viewModel.recipeDetail {
                    // Title
                    Text(detail.title)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    // Image
                    if let imageUrl = detail.image, let url = URL(string: imageUrl) {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .empty:
                                ProgressView()
                            case .success(let image):
                                image.resizable()
                                    .scaledToFit()
                                    .cornerRadius(12)
                                    .padding(.horizontal)
                            case .failure(_):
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
                    
                    // Ingredients title
                    Text("Ingredients")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .padding(.horizontal)
                    
                    // Ingredient list
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(detail.extendedIngredients) { ingredient in
                            Text("• \(ingredient.name)")
                                .font(.body)
                                .padding(.horizontal)
                        }
                    }
                    .padding(.bottom, 20)
                    
                    // Add to Favorites button
                    Button(action: {
                        print("Added \(detail.title) to favorites ❤️")
                    }) {
                        Text("Add to Favorites")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(12)
                            .padding(.horizontal)
                    }
                    .padding(.bottom, 40)
                    
                } else {
                    ProgressView("Loading recipe...")
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding()
                }
            }
        }
        .task {
            await viewModel.fetchRecipeDetails(for: recipe.id)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

