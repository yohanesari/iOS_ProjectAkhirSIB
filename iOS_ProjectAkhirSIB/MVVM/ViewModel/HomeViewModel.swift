//
//  HomeViewModel.swift
//  iOS_ProjectAkhirSIB
//
//  Created by Yohanes  Ari on 16/01/25.
//

import SwiftUI
import FirebaseFirestore

class HomeViewModel: ObservableObject {
    @Published var menus: [Menu] = []
    @Published var categories: [String] = []
    
    private let db = Firestore.firestore()
    
    init() {
        loadMenus()
    }
    
    func loadMenus() {
        db.collection("menus").addSnapshotListener { [weak self] snapshot, error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                if let error = error {
                    print("Error loading menus: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    print("No documents found")
                    return
                }
                
                self.menus = documents.compactMap { doc -> Menu? in
                    let data = doc.data()
                    return Menu(
                        id: doc.documentID,
                        image: data["image"] as? String ?? "",
                        title: data["title"] as? String ?? "",
                        description: data["description"] as? String ?? "",
                        category: data["category"] as? String ?? "",
                        price: data["price"] as? Double ?? 0.0,
                        stock: data["stock"] as? Int ?? 0,
                        jenisMenu: data["jenisMenu"] as? String ?? ""
                    )
                }
            }
        }
    }
    
    // MARK: - Extract Categories
    private func extractCategories() {
        // Gunakan Set untuk memastikan kategori unik, lalu diurutkan
        categories = Array(Set(menus.map { $0.category })).sorted()
    }
    
    // MARK: - Filter Menus by Category
    func filterMenus(by category: String) -> [Menu] {
        return menus.filter { $0.category == category }
    }
    
    func filteredMenus(search: String) -> [Menu] {
        if search.isEmpty {
            return menus
        } else {
            return menus.filter { $0.title.lowercased().contains(search.lowercased()) }
        }
    }
}
