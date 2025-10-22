//
//  MealPlannerManager.swift
//  Meal planner
//
//  Created by Emmanuel Pena on 10/21/25.
//
import Foundation
import SwiftUI

class MealPlannerManager: ObservableObject {
    @Published var mealPlan: [String: [Recipe]] = [:]
    
    private let storageKey = "mealPlannerData"
    
    init() {
        loadMealPlan()
    }
    
    func addMeal(_ recipe: Recipe, for day: String) {
        var meals = mealPlan[day] ?? []
        if !meals.contains(where: { $0.id == recipe.id }) {
            meals.append(recipe)
            mealPlan[day] = meals
            saveMealPlan()
        }
    }
    
    func removeMeal(_ recipe: Recipe, for day: String) {
        guard var meals = mealPlan[day] else { return }
        meals.removeAll { $0.id == recipe.id }
        mealPlan[day] = meals
        saveMealPlan()
    }
    
    private func saveMealPlan() {
        if let encoded = try? JSONEncoder().encode(mealPlan) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }
    
    private func loadMealPlan() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([String: [Recipe]].self, from: data) {
            mealPlan = decoded
        }
    }
}

