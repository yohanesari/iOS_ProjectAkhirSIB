//
//  MainTabView.swift
//  NirvanaTour
//
//  Created by Yohanes Ari on 17/10/24.
//

import SwiftUI

//struct MainTabView: View {
//    @EnvironmentObject var viewModel: AuthViewModel
//    @State private var selectedTab = 0 // State to track the selected tab
//
//    var body: some View {
//        if let user = viewModel.currentUser {
//            TabView(selection: $selectedTab) {
//                    HomeView()
//                        .tabItem {
//                            Label("Home", systemImage: selectedTab == 0 ? "house.fill" : "house")
//                        }
//                        .tag(0)
//
//                    OrderView()
//                        .tabItem {
//                            Label("Pesanan", systemImage: selectedTab == 1 ? "book.fill" : "book")
//                        }
//                        .tag(1)
//
//                    ProfileView()
//                        .tabItem {
//                            Label("Akun", systemImage: selectedTab == 2 ? "person.fill" : "person")
//                        }
//                        .tag(2)
//                }
//            .accentColor(Color.orange)
//            }
//            
//            
//        }
//    }
//
//#Preview {
//    MainTabView()
//}
