//
//  iOS_ProjectAkhirSIBApp.swift
//  iOS_ProjectAkhirSIB
//
//  Created by Yohanes  Ari on 16/01/25.
//

import SwiftUI
import Firebase

@main
struct iOS_ProjectAkhirSIBApp: App {
    @StateObject var viewModel =  AuthViewModel()
    
    init() {
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
        }
    }
}
