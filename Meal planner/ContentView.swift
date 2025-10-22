//
//  ContentView.swift
//  Meal planner
//
//  Created by Emmanuel Pena on 9/11/25.
//

import SwiftUI

// MARK: - Models
struct RecipeResponse: Codable {
    let results: [Recipe]?
}

struct Recipe: Identifiable, Codable, Equatable {
    let id: Int
    let title: String
    let image: String?
}

// MARK: - Sample Data
let sampleRecipes = [
    Recipe(id: 1, title: "Spaghetti Carbonara", image: "https://picsum.photos/200"),
    Recipe(id: 2, title: "Grilled Chicken Salad", image: "https://picsum.photos/201"),
    Recipe(id: 3, title: "Pancakes", image: "https://picsum.photos/202")
]




struct ContentView: View {
    @StateObject private var recipeListVM = RecipeListViewModel()
    @StateObject private var plannerManager = MealPlannerManager()

    var body: some View {
        TabView {
            SearchView()
                .environmentObject(recipeListVM)
                .environmentObject(plannerManager)
                .tabItem {
                    Label("Search", systemImage: "magnifyingglass")
                }

            MealPlannerView()
                .environmentObject(plannerManager)
                .tabItem {
                    Label("Planner", systemImage: "calendar")
                }

            FavoritesView()
                .tabItem {
                    Label("Favorites", systemImage: "heart")
                }
        }
    }
}






struct SearchView: View {
    @EnvironmentObject var viewModel: RecipeListViewModel
    @EnvironmentObject var plannerManager: MealPlannerManager

    @State private var searchText = ""
    @State private var showingDayPickerFor: Recipe? = nil
    @FocusState private var isSearchFocused: Bool

    // ✅ Verified working food images (Pexels CDN)
    let recommendedFoods: [Recipe] = [
        Recipe(
            id: 101,
            title: "Avocado Toast",
            image: "https://images.pexels.com/photos/566566/pexels-photo-566566.jpeg?auto=compress&cs=tinysrgb&w=800"
        ),
        Recipe(
            id: 102,
            title: "Berry Smoothie",
            image: "https://images.pexels.com/photos/414262/pexels-photo-414262.jpeg?auto=compress&cs=tinysrgb&w=800"
        ),
        Recipe(
            id: 103,
            title: "Grilled Salmon",
            image: "https://images.pexels.com/photos/3296278/pexels-photo-3296278.jpeg?auto=compress&cs=tinysrgb&w=800"
        )
    ]

    var displayedRecipes: [Recipe] {
        viewModel.recipes.isEmpty ? recommendedFoods : viewModel.recipes
    }

    var body: some View {
        NavigationView {
            VStack {
                // MARK: Search Bar
                HStack {
                    TextField("Search recipes...", text: $searchText)
                        .padding(10)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                        .focused($isSearchFocused)
                        .onChange(of: searchText) { newValue in
                            if newValue.isEmpty {
                                withAnimation { viewModel.recipes.removeAll() }
                            }
                        }
                        .onSubmit {
                            Task { await viewModel.fetchRecipes(query: searchText) }
                        }

                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                            hideKeyboard()
                            withAnimation { viewModel.recipes.removeAll() }
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.secondary)
                        }
                        .buttonStyle(BorderlessButtonStyle())
                    }
                }
                .padding(.horizontal)

                // MARK: Recipe List
                List(displayedRecipes) { recipe in
                    HStack(spacing: 12) {
                        // Navigation link to recipe detail
                        NavigationLink(destination: RecipeDetailView(recipe: recipe, viewModel: RecipeDetailViewModel())) {
                            HStack {
                                if let imageUrl = recipe.image, let url = URL(string: imageUrl) {
                                    AsyncImage(url: url) { phase in
                                        switch phase {
                                        case .empty:
                                            ZStack {
                                                Color(.systemGray5)
                                                ProgressView()
                                            }
                                        case .success(let image):
                                            image.resizable().scaledToFill()
                                        case .failure:
                                            Image(systemName: "photo")
                                                .resizable()
                                                .scaledToFit()
                                                .foregroundColor(.gray)
                                        @unknown default:
                                            EmptyView()
                                        }
                                    }
                                    .frame(width: 60, height: 60)
                                    .cornerRadius(10)
                                    .clipped()
                                    .id(url) // ✅ forces image reload
                                }

                                Text(recipe.title)
                                    .font(.headline)
                                    .foregroundColor(.primary)
                            }
                        }
                        .buttonStyle(PlainButtonStyle())

                        Spacer()

                        // Calendar button stays functional
                        Button {
                            showingDayPickerFor = recipe
                            hideKeyboard()
                        } label: {
                            Image(systemName: "calendar.badge.plus")
                                .foregroundColor(.blue)
                                .imageScale(.large)
                        }
                        .buttonStyle(BorderlessButtonStyle())
                    }
                    .padding(.vertical, 4)
                }
                .listStyle(.plain)
            }
            .navigationTitle("Find Recipes")
            .sheet(item: $showingDayPickerFor) { recipe in
                DayPickerView(recipe: recipe)
                    .environmentObject(plannerManager)
            }
        }
    }

    // MARK: Helper to hide keyboard
    private func hideKeyboard() {
        #if canImport(UIKit)
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        #endif
    }
}



struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
