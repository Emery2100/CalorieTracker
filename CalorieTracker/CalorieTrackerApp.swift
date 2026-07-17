//
//  CalorieTrackerApp.swift
//  CalorieTracker
//
//  Created by David Emery on 6/30/26.
//

import SwiftUI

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
    }
}
