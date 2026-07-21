//
//  AddMealView.swift
//  CalorieTracker
//
//  Created by David Emery on 7/21/26.
//

import SwiftUI
import SwiftData
import UIKit

struct AddMealView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @State private var mealName = ""
    @State private var servingSize = ""
    @State private var calories = ""

    @State private var protein = ""
    @State private var carbohydrates = ""
    @State private var fat = ""

    @State private var selectedImage: UIImage?
    @State private var showingCamera = false
    @State private var showingCameraAlert = false

    @State private var recognitionResults: [FoodRecognitionResult] = []
    @State private var isAnalyzing = false
    @State private var recognitionMessage = ""

    private let recognitionService = FoodRecognitionService()

    @State private var nutritionResults: [NutritionResult] = []
    @State private var isSearchingNutrition = false
    @State private var nutritionMessage = ""

    private let nutritionService = NutritionService()

    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            Form {
                photoSection
                recognitionSection
                nutritionSection
                foodInformationSection

                if !errorMessage.isEmpty {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }

                Section {
                    Button {
                        saveMeal()
                    } label: {
                        Text("Save Meal")
                            .frame(maxWidth: .infinity)
                    }
                    .disabled(
                        mealName.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty
                    )
                }
            }
            .navigationTitle("Add Meal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .fullScreenCover(isPresented: $showingCamera) {
                FoodCameraView(
                    selectedImage: $selectedImage
                )
                .ignoresSafeArea()
            }
            .onChange(of: selectedImage) { _, newImage in
                guard newImage != nil else {
                    return
                }

                recognitionResults = []
                recognitionMessage = ""

                nutritionResults = []
                nutritionMessage = ""

                errorMessage = ""
            }
            .alert(
                "Camera Unavailable",
                isPresented: $showingCameraAlert
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(
                    "Run the app on a physical iPhone to use the camera."
                )
            }
        }
    }

    private var photoSection: some View {
        Section("Food Photo") {
            if let selectedImage {
                Image(uiImage: selectedImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 220)
                    .frame(maxWidth: .infinity)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )
                    .clipped()

                Button {
                    analyzePhoto()
                } label: {
                    if isAnalyzing {
                        HStack {
                            ProgressView()
                            Text("Analyzing Photo...")
                        }
                        .frame(maxWidth: .infinity)
                    } else {
                        Label(
                            "Identify Food",
                            systemImage: "sparkles"
                        )
                        .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)
                .disabled(isAnalyzing)

                Button {
                    openCamera()
                } label: {
                    Label(
                        "Retake Photo",
                        systemImage: "camera.rotate"
                    )
                }

                Button(role: .destructive) {
                    removePhoto()
                } label: {
                    Label(
                        "Remove Photo",
                        systemImage: "trash"
                    )
                }
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 42))
                        .foregroundStyle(.green)

                    Text("Take a picture of your food")
                        .font(.headline)

                    Text(
                        "The app can suggest a food name and search for nutrition estimates."
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                    Button {
                        openCamera()
                    } label: {
                        Label(
                            "Take Food Photo",
                            systemImage: "camera"
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical)
            }
        }
    }

    @ViewBuilder
    private var recognitionSection: some View {
        if !recognitionResults.isEmpty {
            Section("Suggested Foods") {
                Text(
                    "Tap the closest match. You can edit the food name afterward."
                )
                .font(.caption)
                .foregroundStyle(.secondary)

                ForEach(recognitionResults) { result in
                    Button {
                        selectRecognitionResult(result)
                    } label: {
                        HStack {
                            VStack(
                                alignment: .leading,
                                spacing: 4
                            ) {
                                Text(result.name)
                                    .foregroundStyle(.primary)

                                Text(
                                    "\(result.confidencePercentage)% confidence"
                                )
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            }

                            Spacer()

                            if mealName == result.name {
                                Image(
                                    systemName: "checkmark.circle.fill"
                                )
                                .foregroundStyle(.green)
                            }
                        }
                    }
                }
            }
        } else if !recognitionMessage.isEmpty {
            Section("Photo Analysis") {
                Text(recognitionMessage)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var nutritionSection: some View {
        Section("Nutrition Estimate") {
            Button {
                searchNutrition()
            } label: {
                if isSearchingNutrition {
                    HStack {
                        ProgressView()
                        Text("Searching Nutrition...")
                    }
                    .frame(maxWidth: .infinity)
                } else {
                    Label(
                        "Estimate Nutrition",
                        systemImage: "magnifyingglass"
                    )
                    .frame(maxWidth: .infinity)
                }
            }
            .disabled(
                mealName.trimmingCharacters(
                    in: .whitespacesAndNewlines
                ).isEmpty ||
                isSearchingNutrition
            )

            if !nutritionResults.isEmpty {
                Text(
                    "Select the closest result and confirm the serving information before saving."
                )
                .font(.caption)
                .foregroundStyle(.secondary)

                ForEach(nutritionResults) { result in
                    Button {
                        selectNutritionResult(result)
                    } label: {
                        VStack(
                            alignment: .leading,
                            spacing: 6
                        ) {
                            Text(result.displayName)
                                .foregroundStyle(.primary)
                                .multilineTextAlignment(.leading)

                            Text(result.servingDescription)
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Text("\(result.calories) calories")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundStyle(.secondary)

                            Text(result.macroDescription)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.leading)
                        }
                        .frame(
                            maxWidth: .infinity,
                            alignment: .leading
                        )
                    }
                }
            }

            if !nutritionMessage.isEmpty {
                Text(nutritionMessage)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var foodInformationSection: some View {
        Section("Food Information") {
            TextField(
                "Food name",
                text: $mealName
            )
            .textInputAutocapitalization(.words)
            .onChange(of: mealName) { oldValue, newValue in
                if oldValue != newValue {
                    nutritionResults = []
                    nutritionMessage = ""
                    errorMessage = ""
                }
            }

            TextField(
                "Serving size, such as 1 cup",
                text: $servingSize
            )
            .onChange(of: servingSize) { _, _ in
                errorMessage = ""
            }

            TextField(
                "Estimated calories",
                text: $calories
            )
            .keyboardType(.numberPad)
            .onChange(of: calories) { _, _ in
                errorMessage = ""
            }

            TextField(
                "Protein in grams",
                text: $protein
            )
            .keyboardType(.decimalPad)

            TextField(
                "Carbohydrates in grams",
                text: $carbohydrates
            )
            .keyboardType(.decimalPad)

            TextField(
                "Fat in grams",
                text: $fat
            )
            .keyboardType(.decimalPad)
        }
    }

    private func openCamera() {
        guard UIImagePickerController
            .isSourceTypeAvailable(.camera) else {
            showingCameraAlert = true
            return
        }

        showingCamera = true
    }

    private func removePhoto() {
        selectedImage = nil

        recognitionResults = []
        recognitionMessage = ""

        nutritionResults = []
        nutritionMessage = ""

        errorMessage = ""
    }

    private func analyzePhoto() {
        guard let selectedImage else {
            recognitionMessage =
                "Take a food photo before analyzing."
            return
        }

        isAnalyzing = true
        recognitionMessage = ""
        recognitionResults = []

        nutritionResults = []
        nutritionMessage = ""

        Task {
            do {
                let results = try await recognitionService
                    .recognizeFood(in: selectedImage)

                await MainActor.run {
                    recognitionResults = results

                    if let firstResult = results.first {
                        mealName = firstResult.name
                    }

                    isAnalyzing = false
                }
            } catch {
                await MainActor.run {
                    recognitionMessage =
                        error.localizedDescription

                    isAnalyzing = false
                }
            }
        }
    }

    private func selectRecognitionResult(
        _ result: FoodRecognitionResult
    ) {
        mealName = result.name

        nutritionResults = []
        nutritionMessage = ""
        errorMessage = ""
    }

    private func searchNutrition() {
        let searchName = mealName.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !searchName.isEmpty else {
            nutritionMessage =
                "Enter or identify a food first."
            return
        }

        isSearchingNutrition = true
        nutritionMessage = ""
        nutritionResults = []

        Task {
            do {
                let results = try await nutritionService
                    .searchFood(named: searchName)

                await MainActor.run {
                    nutritionResults = results
                    isSearchingNutrition = false
                }
            } catch {
                await MainActor.run {
                    nutritionMessage =
                        error.localizedDescription

                    isSearchingNutrition = false
                }
            }
        }
    }

    private func selectNutritionResult(
        _ result: NutritionResult
    ) {
        mealName = result.name
        servingSize = result.servingDescription
        calories = String(result.calories)

        protein = result.protein.formattedOneDecimal
        carbohydrates = result.carbohydrates.formattedOneDecimal
        fat = result.fat.formattedOneDecimal

        nutritionMessage =
            "Nutrition estimate selected. Confirm the serving information before saving."

        errorMessage = ""
    }

    private func saveMeal() {
        errorMessage = ""

        let cleanedName = mealName.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let cleanedServingSize = servingSize.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !cleanedName.isEmpty else {
            errorMessage = "Please enter the food name."
            return
        }

        guard !cleanedServingSize.isEmpty else {
            errorMessage = "Please enter the serving size."
            return
        }

        guard let calorieAmount = Int(calories),
              calorieAmount > 0 else {
            errorMessage =
                "Please enter a valid calorie amount."
            return
        }

        let proteinAmount = Double(protein) ?? 0
        let carbohydrateAmount = Double(carbohydrates) ?? 0
        let fatAmount = Double(fat) ?? 0

        guard proteinAmount >= 0,
              carbohydrateAmount >= 0,
              fatAmount >= 0 else {
            errorMessage =
                "Macro amounts cannot be negative."
            return
        }

        let compressedImageData = selectedImage?
            .jpegData(compressionQuality: 0.7)

        let newMeal = Meal(
            name: cleanedName,
            calories: calorieAmount,
            servingSize: cleanedServingSize,
            imageData: compressedImageData,
            protein: proteinAmount,
            carbohydrates: carbohydrateAmount,
            fat: fatAmount
        )

        modelContext.insert(newMeal)

        do {
            try modelContext.save()
            dismiss()
        } catch {
            errorMessage =
                "The meal could not be saved."

            print("Meal save error: \(error)")
        }
    }
}

