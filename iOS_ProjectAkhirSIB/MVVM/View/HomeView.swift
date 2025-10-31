//
//  HomeView.swift
//  iOS_Coffee
//
//  Created by Yohanes Ari on 15/11/24.
//

import SwiftUI
import SDWebImageSwiftUI

struct HomeView: View {
    @StateObject private var homeViewModel = HomeViewModel()
    @EnvironmentObject var viewModel: AuthViewModel
    @EnvironmentObject var cartManager: CartManager
    
    @State private var categories: [String] = []  // Ini duplikat dengan categories di HomeViewModel
    @State private var selectedCategory: String = "All" // Ini tidak sesuai dengan logic filtering
    @State private var showNotificationView = false
    @State private var showCartView = false
    @State private var isInfoPopupPresented = false
    @State private var search: String = ""
    
    @State private var currentIndex = 0
    @State private var showTopGradientOverlay = false // State untuk mengontrol visibilitas overlay
    @State private var isLoading = true
    
    var body: some View {
        if isLoading {
            ProgressView("Loading menus...")
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        isLoading = false
                    }
                }
        } else {
            if let user = viewModel.currentUser {
                NavigationStack {
                    ScrollViewReader { scrollProxy in
                        ZStack(alignment: .top) {
                            // Background Gradient
                            LinearGradient(
                                gradient: Gradient(colors: [Color.primaryApp.opacity(0.7), Color.white]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                            .edgesIgnoringSafeArea(.all)
                            
                            // Content
                            ScrollView {
                                VStack(alignment: .leading) {
                                    GeometryReader { geometry in
                                        Color.clear
                                            .onChange(of: geometry.frame(in: .global).minY) { value in
                                                withAnimation {
                                                    showTopGradientOverlay = value < -10
                                                }
                                            }
                                    }
                                    .frame(height: 1) // GeometryReader untuk mendeteksi posisi scroll
                                    
                                    userWelcomeSection(user: user)
                                    pointSection
                                    searchBar
                                    
                                    if homeViewModel.menus.isEmpty {
                                        Text("Loading categories...")
                                            .font(.headline)
                                            .foregroundColor(.gray)
                                            .padding(.vertical)
                                    } else {
                                        categoriesSection(scrollProxy: scrollProxy)
                                        menuListSection(scrollProxy: scrollProxy)
                                    }
                                    
                                    Spacer()
                                }
                                .padding()
                            }
                            
                            // Top Gradient Overlay
                            if showTopGradientOverlay {
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.white.opacity(0.9), Color.white.opacity(0.9)]),
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                                .frame(height: 55) // Sesuaikan tinggi gradient overlay
                                .edgesIgnoringSafeArea(.top)
                                .transition(.opacity) // Animasi muncul/hilang
                            }
                        }
                        .onAppear {
                            homeViewModel.loadMenus() // Load menus first
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                loadCategories() // Load categories after menus are loaded
                            }
                        }
                    }
                }
            } else {
                LoginView()
            }
        }
    }

    // MARK: - User Welcome Section
    private func userWelcomeSection(user: User) -> some View {
        Section {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Order your favorite food and drinks")
                        .fontWeight(.semibold)
                        .frame(width: 200)
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                }
                Spacer()
                HStack {
                    NavigationLink(destination: CartView()) {
                        ZStack {
                            Image(systemName: "cart")
                                .font(.title3)
                                .foregroundColor(.white)
                            
                            if cartManager.cartItems.count > 0 { // Check if there are items in the cart
                                Text("\(cartManager.cartItems.count)") // Display the item count
                                    .font(.system(size: 12))
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .padding(5)
                                    .background(Circle().fill(Color.red))
                                    .offset(x: 12, y: -12) // Position the badge
                            }
                        }
                    }
                    
                    Button(action: {
                        showNotificationView = true
                    }) {
                        Image(systemName: "person.circle")
                            .font(.title3)
                            .foregroundColor(.white)
                    }
                    .sheet(isPresented: $showNotificationView) {
                        ProfileView()
                    }
                }
            }
        }
    }

    
    // MARK: - Point Section
        private var pointSection: some View {
            Section {
                VStack(alignment: .leading) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Your Point")
                                .font(.system(size: 14))
                                .fontWeight(.semibold)
                                .foregroundColor(Color.black)

                            HStack(spacing: 16) {
                                Image("coin")
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 25, height: 25)
                                    .clipShape(Circle())
                                HStack(spacing: 4) {
                                    Text("\(cartManager.points)") // Contoh total poin
                                        .font(.system(size: 16))
                                        .fontWeight(.semibold)
                                        .foregroundColor(Color.black)
                                    Text("Point")
                                        .font(.system(size: 14))
                                        .fontWeight(.semibold)
                                        .foregroundColor(Color.black)
                                }
                            }
                        }
                    }
                    Divider()
                    HStack {
                        Text("Your point expired on 31/12/2025") 
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                        Spacer()
                        Image(systemName: "info.circle")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 16, height: 16)
                            .foregroundColor(.gray)
                            .onTapGesture {
                                isInfoPopupPresented = true // Menampilkan pop-up saat ikon di-tap
                            }
                    }
                }
                .padding()
            }
            .background(
                Image("bg-card") // Ganti dengan nama gambar yang sesuai
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: .infinity) // Mengisi background sepenuhnya
                    .clipped()
            )
            .cornerRadius(15)
            .shadow(radius: 3)
            .padding(.vertical)
            .sheet(isPresented: $isInfoPopupPresented) {
                InfoPopupView(isPresented: $isInfoPopupPresented) // Menampilkan pop-up
            }
        }

    
    
    // MARK: - Search Bar
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .padding(.trailing, 8)
            TextField("Search Food or Drink", text: $search)
                .onChange(of: search) { _ in
                    // Triggered when search text changes
                }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(10.0)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.gray.opacity(0.5), lineWidth: 0.5)
        )
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    // MARK: - Categories Section
    private func categoriesSection(scrollProxy: ScrollViewProxy) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(categories, id: \.self) { category in
                    Button(action: {
                        withAnimation {
                            selectedCategory = category
                            scrollProxy.scrollTo(category, anchor: .top)
                        }
                    }) {
                        Text(category)
                            .font(.system(size: 14))
                            .padding(.vertical, 8)
                            .padding(.horizontal, 16)
                            .background(selectedCategory == category ? Color.primaryApp : Color.white.opacity(0.7))
                            .foregroundColor(selectedCategory == category ? .white : .primaryApp)
                            .cornerRadius(10)
                    }
                }
            }
        }
    }

    // MARK: - Menu List Section
    private func menuListSection(scrollProxy: ScrollViewProxy) -> some View {
        LazyVStack(spacing: 16) {
            if search.isEmpty {
                if selectedCategory == "All" {
                    // Remove the redundant "All" header
                    ForEach(categories.filter { $0 != "All" }, id: \.self) { category in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(category)
                                .font(.headline)
                                .id(category)
                            
                            ForEach(homeViewModel.menus.filter { $0.category == category }) { menu in
                                menuItemView(menu: menu)
                            }
                        }
                        .padding(.bottom, 16)
                    }
                } else {
                    // Rest of the code remains the same
                    ForEach(homeViewModel.menus.filter { $0.category == selectedCategory }, id: \.self) { menu in
                        menuItemView(menu: menu)
                    }
                }
            } else {
                // Search results code remains the same
                ForEach(homeViewModel.menus.filter {
                    $0.title.lowercased().contains(search.lowercased())
                }, id: \.self) { menu in
                    menuItemView(menu: menu)
                }
            }
        }
        .padding(.vertical)
    }
    
    private func menuItemView(menu: Menu) -> some View {
        NavigationLink(destination: DetailView(menu: menu)) {
            HStack(alignment: .bottom) {
                WebImage(url: URL(string: menu.image))
                    .resizable()
                    .scaledToFill()
                    .frame(width: 110, height: 118)
                    .cornerRadius(8)
                    .clipped()

                VStack(alignment: .leading, spacing: 8) {
                    Text(menu.title)
                        .font(.headline)
                        .lineLimit(2)
                        .foregroundColor(.black)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer()
                    Text("Rp \(formattedPrice(menu.price))") // Gunakan formatter
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .padding(.vertical)
                .frame(maxWidth: .infinity, alignment: .leading)
                Spacer()
                NavigationLink(destination: DetailView(menu: menu)) {
                    Image(systemName: "plus.circle.fill")
                        .resizable()
                        .frame(width: 24, height: 24)
                        .foregroundColor(.primaryApp)
                }
                .padding()
            }
            .frame(maxHeight: 110)
            .background(Color.white)
            .cornerRadius(10)
            .shadow(radius: 3)
        }
    }
    
    // MARK: - Load Categories
    private func loadCategories() {
        categories = ["All"] + Array(Set(homeViewModel.menus.map { $0.category })).sorted()
        selectedCategory = "All"
    }
    
    private func formattedPrice(_ price: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = "."
        return formatter.string(from: NSNumber(value: price)) ?? "\(price)"
    }

}

