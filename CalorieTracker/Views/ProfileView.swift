//
//  ProfileView.swift
//  CalorieTracker
//
//  Created by David Emery on 7/21/26.
//

import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let profile: UserProfile

    @State private var name: String
    @State private var calorieGoal: String
    @State private var age: String
    @State private var height: String
    @State private var weight: String

    @State private var errorMessage = ""

    init(profile: UserProfile) {
        self.profile = profile

        _name = State(initialValue: profile.name)
        _calorieGoal = State(
            initialValue: String(profile.calorieGoal)
        )
        _age = State(initialValue: String(profile.age))
        _height = State(
            initialValue: String(profile.height)
        )
        _weight = State(
            initialValue: String(profile.weight)
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Profile") {
                    TextField("Name", text: $name)

                    TextField("Age", text: $age)
                        .keyboardType(.numberPad)
                }

                Section("Daily Goal") {
                    TextField(
                        "Daily calorie goal",
                        text: $calorieGoal
                    )
                    .keyboardType(.numberPad)

                    Text(
                        "Your calorie goal is used to calculate your daily progress."
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }

                Section("Body Information") {
                    TextField(
                        "Height in inches",
                        text: $height
                    )
                    .keyboardType(.decimalPad)

                    TextField(
                        "Weight in pounds",
                        text: $weight
                    )
                    .keyboardType(.decimalPad)
                }

                if !errorMessage.isEmpty {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }

                Section {
                    Button("Save Profile") {
                        saveProfile()
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(
                    placement: .cancellationAction
                ) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func saveProfile() {
        let cleanedName = name.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !cleanedName.isEmpty else {
            errorMessage = "Please enter your name."
            return
        }

        guard let goal = Int(calorieGoal),
              goal > 0 else {
            errorMessage = "Enter a valid calorie goal."
            return
        }

        guard let userAge = Int(age),
              userAge > 0 else {
            errorMessage = "Enter a valid age."
            return
        }

        guard let userHeight = Double(height),
              userHeight > 0 else {
            errorMessage = "Enter a valid height."
            return
        }

        guard let userWeight = Double(weight),
              userWeight > 0 else {
            errorMessage = "Enter a valid weight."
            return
        }

        profile.name = cleanedName
        profile.calorieGoal = goal
        profile.age = userAge
        profile.height = userHeight
        profile.weight = userWeight

        do {
            try modelContext.save()
            dismiss()
        } catch {
            errorMessage = "Your profile could not be saved."
        }
    }
}
