//
//  PlannerView.swift
//  Meal planner
//
//  Created by Emmanuel Pena on 10/21/25.
//
import SwiftUI

struct MealPlannerView: View {
    @State private var selectedDay = "Monday"
    @ObservedObject private var plannerManager = MealPlannerManager()
    @ObservedObject private var favoritesManager = FavoritesManager.shared
    
    let days = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
    
    var body: some View {
        NavigationView {
            VStack {
                Picker("Select Day", selection: $selectedDay) {
                    ForEach(days, id: \.self) { day in
                        Text(day).tag(day)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)
                
                if let meals = plannerManager.mealPlan[selectedDay], !meals.isEmpty {
                    List {
                        ForEach(meals) { meal in
                            HStack {
                                if let url = URL(string: meal.image ?? "") {
                                    AsyncImage(url: url) { image in
                                        image.resizable().scaledToFill()
                                    } placeholder: {
                                        ProgressView()
                                    }
                                    .frame(width: 60, height: 60)
                                    .cornerRadius(8)
                                }
                                
                                Text(meal.title)
                                    .font(.headline)
                            }
                        }
                        .onDelete { indexSet in
                            indexSet.forEach { index in
                                if let meal = plannerManager.mealPlan[selectedDay]?[index] {
                                    plannerManager.removeMeal(meal, for: selectedDay)
                                }
                            }
                        }
                    }
                } else {
                    VStack(spacing: 12) {
                        Image(systemName: "calendar.badge.plus")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("No meals planned for \(selectedDay)")
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 80)
                }
                
                Spacer()
                
                // Add from favorites
                Menu {
                    ForEach(favoritesManager.favorites) { recipe in
                        Button(action: {
                            plannerManager.addMeal(recipe, for: selectedDay)
                        }) {
                            Label(recipe.title, systemImage: "plus.circle")
                        }
                    }
                } label: {
                    Text("Add from Favorites")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                        .padding(.horizontal)
                }
                .padding(.bottom, 20)
            }
            .navigationTitle("Meal Planner")
        }
    }
}
