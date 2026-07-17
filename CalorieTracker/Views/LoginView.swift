//
//  LoginView.swift
//  CalorieTracker
//
//  Created by David Emery on 6/30/26.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel

    @State private var email = ""
    @State private var password = ""
    @State private var showingSignUp = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Calorie Tracker")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Log in to continue")
                    .font(.headline)
                    .foregroundColor(.gray)

                TextField("Email", text: $email)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)

                SecureField("Password", text: $password)
                    .textFieldStyle(.roundedBorder)

                if !authViewModel.errorMessage.isEmpty {
                    Text(authViewModel.errorMessage)
                        .foregroundColor(.red)
                        .font(.caption)
                }

                Button {
                    authViewModel.logIn(email: email, password: password)
                } label: {
                    Text("Log In")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }

                Button {
                    showingSignUp = true
                } label: {
                    Text("Don't have an account? Sign Up")
                        .foregroundColor(.blue)
                }

                Spacer()
            }
            .padding()
            .navigationDestination(isPresented: $showingSignUp) {
                SignUpView()
            }
        }
    }
}
