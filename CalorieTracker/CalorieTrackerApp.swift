//
//  CalorieTrackerApp.swift
//  CalorieTracker
//
//  Created by David Emery on 6/30/26.
//

import SwiftUI
import SwiftData

@main
struct CalorieTrackerApp: App {
    @StateObject private var authViewModel = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            if authViewModel.isLoggedIn {
                HomeView()
                    .environmentObject(authViewModel)
            } else {
                LoginView()
                    .environmentObject(authViewModel)
            }
        }
        .modelContainer(for: [
            Meal.self,
            UserProfile.self
        ])
    }
}
