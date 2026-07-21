//
//  NutritionResult.swift
//  CalorieTracker
//
//  Created by David Emery on 7/21/26.
//

import Foundation

struct NutritionResult: Identifiable {
    let id: Int
    let name: String
    let brandName: String?
    let calories: Int
    let servingDescription: String

    let protein: Double
    let carbohydrates: Double
    let fat: Double

    var displayName: String {
        guard let brandName,
              !brandName.isEmpty else {
            return name
        }

        return "\(name) — \(brandName)"
    }

    var macroDescription: String {
        "Protein \(protein.formattedOneDecimal) g • " +
        "Carbs \(carbohydrates.formattedOneDecimal) g • " +
        "Fat \(fat.formattedOneDecimal) g"
    }
}

extension Double {
    var formattedOneDecimal: String {
        formatted(
            .number.precision(
                .fractionLength(0...1)
            )
        )
    }
}
