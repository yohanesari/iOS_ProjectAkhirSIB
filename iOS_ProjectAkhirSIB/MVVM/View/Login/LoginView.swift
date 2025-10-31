
//
//  LoginView.swift
//  iOS_Coffee
//
//  Created by Yohanes Ari on 16/10/24.
//

import SwiftUI

struct LoginView: View {
    
    @State private var email = ""
    @State private var password = ""
    @State private var isAdmin = false // State to handle navigation to StaffView
    @EnvironmentObject var viewModel: AuthViewModel
    
    var body: some View {
        NavigationStack {
            if isAdmin {
                StaffView() // Navigate to StaffView for admin users
            } else {
                VStack {
                    // Image
                    Image("logo")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 200, height: 150)
                        .padding(.vertical, 32)
                    
                    // Title
                    Text("Sign In")
                        .font(.title)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading)
                        .padding(.top, 16)
                    
                    // Form fields
                    VStack(spacing: 24) {
                        InputView(text: $email, title: "Email", placeholder: "name@example.com")
                            .autocapitalization(.none)
                        
                        InputView(text: $password, title: "Password", placeholder: "Enter your password", isSecureField: true)
                    }
                    .padding(.horizontal)
                    .padding(.top, 32)
                    
                    // Sign-in button
                    Button {
                        Task {
                            do {
                                try await viewModel.signIn(withEmail: email, password: password)
                                // Check if the user is an admin
                                if email.hasSuffix("admin@admin.com") {
                                    isAdmin = true
                                }
                            } catch {
                                print("DEBUG: Failed to log in with error \(error.localizedDescription)")
                            }
                        }
                    } label: {
                        HStack {
                            Text("SIGN IN")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(width: UIScreen.main.bounds.width - 32, height: 48)
                    }
                    .background(Color.primaryApp)
                    .disabled(!formIsValid)
                    .opacity(formIsValid ? 1.0 : 0.5)
                    .cornerRadius(10)
                    .padding(.top, 24)
                    
                    Spacer()
                    
                    // Sign-up button
                    NavigationLink {
                        RegistrationView()
                            .navigationBarBackButtonHidden(true)
                    } label: {
                        HStack(spacing: 3) {
                            Text("Don't have an account?")
                            Text("Sign up")
                                .fontWeight(.bold)
                        }
                        .font(.system(size: 14))
                        .foregroundStyle(Color.primaryApp)
                    }
                }
            }
        }
    }
}

extension LoginView: AuthenticationFormProtocol {
    var formIsValid: Bool {
        return !email.isEmpty
        && email.contains("@")
        && !password.isEmpty
        && password.count > 5
    }
}

#Preview {
    LoginView()
}
