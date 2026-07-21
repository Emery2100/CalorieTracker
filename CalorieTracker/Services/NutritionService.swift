//
//  NutritionService.swift
//  CalorieTracker
//
//  Created by David Emery on 7/21/26.
//

import Foundation

final class NutritionService {
    private let apiKey = "DEMO_KEY"

    enum NutritionError: LocalizedError {
        case invalidURL
        case invalidResponse
        case noResults
        case requestFailed

        var errorDescription: String? {
            switch self {
            case .invalidURL:
                return "The nutrition search could not be created."

            case .invalidResponse:
                return "The nutrition service returned an invalid response."

            case .noResults:
                return "No nutrition results were found."

            case .requestFailed:
                return "The nutrition search failed. Check your internet connection."
            }
        }
    }

    func searchFood(
        named foodName: String
    ) async throws -> [NutritionResult] {
        var components = URLComponents(
            string: "https://api.nal.usda.gov/fdc/v1/foods/search"
        )

        components?.queryItems = [
            URLQueryItem(
                name: "api_key",
                value: apiKey
            ),
            URLQueryItem(
                name: "query",
                value: foodName
            ),
            URLQueryItem(
                name: "pageSize",
                value: "10"
            )
        ]

        guard let url = components?.url else {
            throw NutritionError.invalidURL
        }

        do {
            let (data, response) = try await URLSession.shared.data(
                from: url
            )

            guard let httpResponse = response as? HTTPURLResponse,
                  200...299 ~= httpResponse.statusCode else {
                throw NutritionError.invalidResponse
            }

            let searchResponse = try JSONDecoder().decode(
                FoodSearchResponse.self,
                from: data
            )

            let results = searchResponse.foods.compactMap {
                food -> NutritionResult? in

                guard let calories = nutrientValue(
                    names: ["energy"],
                    units: ["KCAL", "CAL"],
                    nutrients: food.foodNutrients
                ) else {
                    return nil
                }

                let protein = nutrientValue(
                    names: ["protein"],
                    units: ["G"],
                    nutrients: food.foodNutrients
                ) ?? 0

                let carbohydrates = nutrientValue(
                    names: [
                        "carbohydrate, by difference",
                        "carbohydrate"
                    ],
                    units: ["G"],
                    nutrients: food.foodNutrients
                ) ?? 0

                let fat = nutrientValue(
                    names: [
                        "total lipid (fat)",
                        "fat"
                    ],
                    units: ["G"],
                    nutrients: food.foodNutrients
                ) ?? 0

                return NutritionResult(
                    id: food.fdcId,
                    name: cleanName(food.description),
                    brandName: food.brandName,
                    calories: Int(calories.rounded()),
                    servingDescription: makeServingDescription(
                        for: food
                    ),
                    protein: protein,
                    carbohydrates: carbohydrates,
                    fat: fat
                )
            }

            guard !results.isEmpty else {
                throw NutritionError.noResults
            }

            return results
        } catch let error as NutritionError {
            throw error
        } catch {
            print("Nutrition search error: \(error)")
            throw NutritionError.requestFailed
        }
    }

    private func nutrientValue(
        names: [String],
        units: [String],
        nutrients: [FoodNutrient]
    ) -> Double? {
        let acceptedNames = names.map {
            $0.lowercased()
        }

        let acceptedUnits = units.map {
            $0.uppercased()
        }

        return nutrients.first { nutrient in
            acceptedNames.contains(
                nutrient.nutrientName.lowercased()
            ) &&
            acceptedUnits.contains(
                nutrient.unitName.uppercased()
            )
        }?.value
    }

    private func makeServingDescription(
        for food: FoodSearchItem
    ) -> String {
        if let householdServing = food.householdServingFullText,
           !householdServing.isEmpty {
            return householdServing
        }

        if let servingSize = food.servingSize,
           let servingUnit = food.servingSizeUnit {
            return "\(formatNumber(servingSize)) \(servingUnit)"
        }

        return "100 g reference serving"
    }

    private func formatNumber(
        _ number: Double
    ) -> String {
        number.formatted(
            .number.precision(
                .fractionLength(0...1)
            )
        )
    }

    private func cleanName(
        _ name: String
    ) -> String {
        name
            .lowercased()
            .capitalized
    }
}

// MARK: - USDA Response Models

private struct FoodSearchResponse: Decodable {
    let foods: [FoodSearchItem]
}

private struct FoodSearchItem: Decodable {
    let fdcId: Int
    let description: String
    let brandName: String?
    let servingSize: Double?
    let servingSizeUnit: String?
    let householdServingFullText: String?
    let foodNutrients: [FoodNutrient]
}

private struct FoodNutrient: Decodable {
    let nutrientName: String
    let unitName: String
    let value: Double
}
