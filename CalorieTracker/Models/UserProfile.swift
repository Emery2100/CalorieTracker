//
//  UserProfile.swift
//  CalorieTracker
//
//  Created by David Emery on 7/21/26.
//

import Foundation
import SwiftData

@Model
class UserProfile {
    var name: String
    var calorieGoal: Int
    var age: Int
    var height: Double
    var weight: Double

    init(
        name: String = "User",
        calorieGoal: Int = 2000,
        age: Int = 18,
        height: Double = 68,
        weight: Double = 170
    ) {
        self.name = name
        self.calorieGoal = calorieGoal
        self.age = age
        self.height = height
        self.weight = weight
    }
}
