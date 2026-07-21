//
//  HomeView.swift
//  CalorieTracker
//
//  Created by David Emery on 6/30/26.
//

import SwiftUI
import SwiftData
import UIKit

struct HomeView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Meal.date, order: .reverse)
    private var meals: [Meal]

    @Query
    private var profiles: [UserProfile]

    @State private var showingAddMeal = false
    @State private var showingProfile = false

    private var currentProfile: UserProfile? {
        profiles.first
    }

    private var calorieGoal: Int {
        currentProfile?.calorieGoal ?? 2000
    }

    private var userName: String {
        currentProfile?.name ?? "User"
    }

    private var todaysMeals: [Meal] {
        meals.filter {
            Calendar.current.isDateInToday($0.date)
        }
    }

    private var caloriesConsumed: Int {
        todaysMeals.reduce(0) { total, meal in
            total + meal.calories
        }
    }

    private var caloriesRemaining: Int {
        max(calorieGoal - caloriesConsumed, 0)
    }

    private var calorieProgress: Double {
        guard calorieGoal > 0 else {
            return 0
        }

        return min(
            Double(caloriesConsumed) / Double(calorieGoal),
            1
        )
    }

    private var todayProtein: Double {
        todaysMeals.reduce(0) { total, meal in
            total + meal.protein
        }
    }

    private var todayCarbohydrates: Double {
        todaysMeals.reduce(0) { total, meal in
            total + meal.carbohydrates
        }
    }

    private var todayFat: Double {
        todaysMeals.reduce(0) { total, meal in
            total + meal.fat
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection

                    calorieSummaryCard

                    macroSummarySection

                    mealsSection

                    addMealButton

                    logOutButton
                }
                .padding()
            }
            .navigationTitle("Calorie Tracker")
            .toolbar {
                ToolbarItem(
                    placement: .topBarTrailing
                ) {
                    Button {
                        showingProfile = true
                    } label: {
                        Image(
                            systemName: "person.crop.circle"
                        )
                    }
                }
            }
            .sheet(isPresented: $showingAddMeal) {
                AddMealView()
            }
            .sheet(isPresented: $showingProfile) {
                if let profile = currentProfile {
                    ProfileView(profile: profile)
                }
            }
            .onAppear {
                createProfileIfNeeded()
            }
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Welcome, \(userName)")
                .font(.title)
                .fontWeight(.bold)

            Text("Here is your progress for today.")
                .foregroundStyle(.secondary)
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
    }

    private var calorieSummaryCard: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .stroke(
                        Color.gray.opacity(0.20),
                        lineWidth: 18
                    )

                Circle()
                    .trim(
                        from: 0,
                        to: calorieProgress
                    )
                    .stroke(
                        progressColor,
                        style: StrokeStyle(
                            lineWidth: 18,
                            lineCap: .round
                        )
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(
                        .easeInOut,
                        value: calorieProgress
                    )

                VStack(spacing: 4) {
                    if caloriesConsumed > calorieGoal {
                        Text(
                            "\(caloriesConsumed - calorieGoal)"
                        )
                        .font(
                            .system(
                                size: 34,
                                weight: .bold
                            )
                        )
                        .foregroundStyle(.red)

                        Text("calories over")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        Text("\(caloriesRemaining)")
                            .font(
                                .system(
                                    size: 34,
                                    weight: .bold
                                )
                            )

                        Text("calories left")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(width: 190, height: 190)

            HStack {
                calorieInformation(
                    title: "Goal",
                    amount: calorieGoal,
                    icon: "target"
                )

                Spacer()

                calorieInformation(
                    title: "Eaten",
                    amount: caloriesConsumed,
                    icon: "fork.knife"
                )

                Spacer()

                calorieInformation(
                    title: "Remaining",
                    amount: caloriesRemaining,
                    icon: "flame.fill"
                )
            }
        }
        .padding()
        .background(Color.gray.opacity(0.10))
        .clipShape(
            RoundedRectangle(cornerRadius: 18)
        )
    }

    private var macroSummarySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today's Macros")
                .font(.title2)
                .fontWeight(.bold)

            HStack(spacing: 10) {
                macroCard(
                    title: "Protein",
                    value: todayProtein,
                    symbol: "P",
                    icon: "figure.strengthtraining.traditional"
                )

                macroCard(
                    title: "Carbs",
                    value: todayCarbohydrates,
                    symbol: "C",
                    icon: "bolt.fill"
                )

                macroCard(
                    title: "Fat",
                    value: todayFat,
                    symbol: "F",
                    icon: "drop.fill"
                )
            }
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
    }

    private func macroCard(
        title: String,
        value: Double,
        symbol: String,
        icon: String
    ) -> some View {
        VStack(spacing: 7) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.green)

            Text(symbol)
                .font(.caption)
                .fontWeight(.bold)
                .foregroundStyle(.green)

            Text("\(formatMacro(value)) g")
                .font(.headline)
                .minimumScaleFactor(0.75)
                .lineLimit(1)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .padding(.horizontal, 4)
        .background(Color.gray.opacity(0.08))
        .clipShape(
            RoundedRectangle(cornerRadius: 12)
        )
    }

    private var mealsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Today's Meals")
                    .font(.title2)
                    .fontWeight(.bold)

                Spacer()

                if !todaysMeals.isEmpty {
                    Text("\(todaysMeals.count)")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.green.opacity(0.15))
                        .foregroundStyle(.green)
                        .clipShape(Capsule())
                }
            }

            if todaysMeals.isEmpty {
                ContentUnavailableView(
                    "No Meals Added",
                    systemImage: "fork.knife",
                    description: Text(
                        "Add your first meal for today."
                    )
                )
            } else {
                ForEach(todaysMeals) { meal in
                    mealRow(meal: meal)
                }
            }
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
    }

    private func mealRow(meal: Meal) -> some View {
        HStack(spacing: 12) {
            mealImage(for: meal)

            VStack(alignment: .leading, spacing: 5) {
                Text(meal.name)
                    .fontWeight(.semibold)
                    .lineLimit(2)

                Text(meal.servingSize)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                Text("\(meal.calories) calories")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.green)

                Text(
                    "P \(formatMacro(meal.protein)) g • " +
                    "C \(formatMacro(meal.carbohydrates)) g • " +
                    "F \(formatMacro(meal.fat)) g"
                )
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            }

            Spacer(minLength: 8)

            Button {
                deleteMeal(meal)
            } label: {
                Image(systemName: "trash")
                    .foregroundStyle(.red)
                    .padding(8)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(
                "Delete \(meal.name)"
            )
        }
        .padding()
        .background(Color.gray.opacity(0.08))
        .clipShape(
            RoundedRectangle(cornerRadius: 12)
        )
    }

    @ViewBuilder
    private func mealImage(for meal: Meal) -> some View {
        if let imageData = meal.imageData,
           let image = UIImage(data: imageData) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 65, height: 65)
                .clipShape(
                    RoundedRectangle(cornerRadius: 10)
                )
                .clipped()
        } else {
            Image(systemName: "fork.knife.circle.fill")
                .font(.system(size: 42))
                .foregroundStyle(.orange)
                .frame(width: 65, height: 65)
        }
    }

    private var addMealButton: some View {
        Button {
            showingAddMeal = true
        } label: {
            Label(
                "Add Meal",
                systemImage: "plus.circle.fill"
            )
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.green)
            .foregroundStyle(.white)
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )
        }
    }

    private var logOutButton: some View {
        Button {
            authViewModel.logOut()
        } label: {
            Text("Log Out")
                .frame(maxWidth: .infinity)
                .padding()
                .foregroundStyle(.red)
                .background(Color.red.opacity(0.10))
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )
        }
    }

    private var progressColor: Color {
        caloriesConsumed > calorieGoal
            ? .red
            : .green
    }

    private func calorieInformation(
        title: String,
        amount: Int,
        icon: String
    ) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.green)

            Text("\(amount)")
                .font(.headline)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func formatMacro(
        _ amount: Double
    ) -> String {
        amount.formatted(
            .number.precision(
                .fractionLength(0...1)
            )
        )
    }

    private func createProfileIfNeeded() {
        guard profiles.isEmpty else {
            return
        }

        let newProfile = UserProfile()
        modelContext.insert(newProfile)

        do {
            try modelContext.save()
        } catch {
            print(
                "Profile could not be created: \(error)"
            )
        }
    }

    private func deleteMeal(
        _ meal: Meal
    ) {
        modelContext.delete(meal)

        do {
            try modelContext.save()
        } catch {
            print(
                "Meal could not be deleted: \(error)"
            )
        }
    }
}
