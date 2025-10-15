//
//  ContentView.swift
//  Meal planner
//
//  Created by Emmanuel Pena on 9/11/25.
//

import SwiftUI

struct RecipeResponse: Codable {
    let results: [Recipe]?
}

struct Recipe: Identifiable, Codable {
    let id: Int         // <- use Int, not UUID()
    let title: String
    let image: String?  // <- optional in case API has no image
}

// Dummy Data
let sampleRecipes = [
    Recipe(id: 1, title: "Spaghetti Carbonara", image: "https://picsum.photos/200"),
    Recipe(id: 2, title: "Grilled Chicken Salad", image: "https://picsum.photos/201"),
    Recipe(id: 3, title: "Pancakes", image: "https://picsum.photos/202")
]


struct SearchView: View {
    @State private var searchText = ""
    @StateObject private var viewModel = RecipeViewModel()
    
    // Fallback dummy recipes
    let sampleRecipes = [
        Recipe(id: 1, title: "Spaghetti Carbonara", image: "https://picsum.photos/200"),
        Recipe(id: 2, title: "Grilled Chicken Salad", image: "https://picsum.photos/201"),
        Recipe(id: 3, title: "Pancakes", image: "https://picsum.photos/202")
    ]
    
    var displayedRecipes: [Recipe] {
        viewModel.recipes.isEmpty ? sampleRecipes : viewModel.recipes
    }
    
    var body: some View {
        NavigationView {
            VStack {
                // Search Bar
                TextField("Search recipes...", text: $searchText)
                    .padding(10)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .padding(.horizontal)
                    .onSubmit {
                        Task {
                            await viewModel.fetchRecipes(query: searchText)
                        }
                    }
                
                // Recipe List
                List(displayedRecipes) { recipe in
                    HStack {
                        if let imageUrl = recipe.image, let url = URL(string: imageUrl) {
                            AsyncImage(url: url) { phase in
                                switch phase {
                                case .empty:
                                    ProgressView()
                                case .success(let image):
                                    image
                                        .resizable()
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
                        } else {
                            Image(systemName: "photo")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 60, height: 60)
                                .foregroundColor(.gray)
                        }
                        
                        Text(recipe.title)
                            .font(.headline)
                    }
                }
                .listStyle(PlainListStyle())
            }
            .navigationTitle("Find Recipes")
        }
    }
}



// ✅ Preview should be OUTSIDE
struct SearchView_Previews: PreviewProvider {
    static var previews: some View {
        SearchView()
    }
}

