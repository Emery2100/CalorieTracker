//
//  AuthViewModel.swift
//  CalorieTracker
//
//  Created by David Emery on 6/30/26.
//

import Foundation
import Combine

class AuthViewModel: ObservableObject {
    @Published var isLoggedIn = false
    @Published var savedEmail = ""
    @Published var savedPassword = ""
    @Published var errorMessage = ""

    func signUp(email: String, password: String) {
        if email.isEmpty || password.isEmpty {
            errorMessage = "Please enter an email and password."
            return
        }

        savedEmail = email
        savedPassword = password
        isLoggedIn = true
        errorMessage = ""
    }

    func logIn(email: String, password: String) {
        if email == savedEmail && password == savedPassword {
            isLoggedIn = true
            errorMessage = ""
        } else {
            errorMessage = "Invalid email or password."
        }
    }

    func logOut() {
        isLoggedIn = false
    }
}
