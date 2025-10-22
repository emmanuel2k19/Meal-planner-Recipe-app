//
//  FavoritesView.swift
//  Meal planner
//
//  Created by Emmanuel Pena on 10/16/25.
//
import SwiftUI

struct FavoritesView: View {
    @ObservedObject private var favoritesManager = FavoritesManager.shared

    var body: some View {
        NavigationView {
            if favoritesManager.favorites.isEmpty {
                VStack {
                    Image(systemName: "heart.slash")
                        .resizable()
                        .frame(width: 80, height: 80)
                        .foregroundColor(.gray)
                        .padding()
                    Text("No favorites yet!")
                        .font(.headline)
                        .foregroundColor(.gray)
                }
                .navigationTitle("Favorites")
            } else {
                List(favoritesManager.favorites) { recipe in
                    NavigationLink(destination: RecipeDetailView(recipe: recipe, viewModel: RecipeDetailViewModel())) {
                        HStack {
                            if let imageUrl = recipe.image, let url = URL(string: imageUrl) {
                                AsyncImage(url: url) { phase in
                                    switch phase {
                                    case .empty:
                                        ProgressView()
                                    case .success(let image):
                                        image.resizable()
                                            .scaledToFill()
                                            .frame(width: 60, height: 60)
                                            .clipped()
                                            .cornerRadius(10)
                                    case .failure(_):
                                        Image(systemName: "photo")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 60, height: 60)
                                            .foregroundColor(.gray)
                                    @unknown default:
                                        EmptyView()
                                    }
                                }
                            }
                            Text(recipe.title)
                                .font(.headline)
                        }
                    }
                }
                .navigationTitle("Favorites")
            }
        }
    }
}

