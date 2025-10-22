//
//  DayPickerView.swift
//  Meal planner
//
//  Created by Emmanuel Pena on 10/21/25.
//
import SwiftUI

struct DayPickerView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var plannerManager: MealPlannerManager
    let recipe: Recipe

    private let days = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]

    var body: some View {
        NavigationView {
            List(days, id: \.self) { day in
                Button(action: {
                    plannerManager.addMeal(recipe, for: day)
                    dismiss()
                }) {
                    HStack {
                        Text(day)
                        Spacer()
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.blue)
                    }
                }
            }
            .navigationTitle("Add to Planner")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

