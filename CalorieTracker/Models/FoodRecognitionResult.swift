//
//  FoodRecognitionResult.swift
//  CalorieTracker
//
//  Created by David Emery on 7/21/26.
//

import Foundation

struct FoodRecognitionResult: Identifiable {
    let id = UUID()
    let name: String
    let confidence: Float

    var confidencePercentage: Int {
        Int(confidence * 100)
    }
}
