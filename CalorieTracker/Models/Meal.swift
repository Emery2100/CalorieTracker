//
//  Meal.swift
//  CalorieTracker
//
//  Created by David Emery on 7/21/26.
//

import Foundation
import SwiftData

@Model
class Meal {
    var name: String
    var calories: Int
    var servingSize: String
    var date: Date
    var imageData: Data?

    var protein: Double
    var carbohydrates: Double
    var fat: Double

    init(
        name: String,
        calories: Int,
        servingSize: String,
        date: Date = Date(),
        imageData: Data? = nil,
        protein: Double = 0,
        carbohydrates: Double = 0,
        fat: Double = 0
    ) {
        self.name = name
        self.calories = calories
        self.servingSize = servingSize
        self.date = date
        self.imageData = imageData
        self.protein = protein
        self.carbohydrates = carbohydrates
        self.fat = fat
    }
}
