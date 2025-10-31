//
//  ContentView.swift
//  iOS_ProjectAkhirSIB
//
//  Created by Yohanes  Ari on 16/01/25.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @State private var showSplashScreen = true
    @StateObject var cartManager = CartManager()
    
    var body: some View {
        Group {
            if showSplashScreen {
                SplashScreenView()
                    .onAppear {
                        // Simulasi delay splash screen selama 2 detik
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            showSplashScreen = false
                        }
                    }
            } else {
                if let user = viewModel.currentUser {
                    if user.email == "admin@admin.com" {
                        // Menampilkan StaffView jika email user adalah @admin.com
                        StaffView()
                            .environmentObject(cartManager)
                    } else {
                        // Menampilkan HomeView untuk user lain
                        HomeView()
                            .environmentObject(cartManager)
                            .environmentObject(viewModel)
                    }
                } else {
                    // Menampilkan LoginView jika user belum login
                    LoginView()
                }
            }
        }
    }
}
