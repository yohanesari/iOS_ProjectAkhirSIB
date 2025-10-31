//
//  CartManager.swift
//  iOS_Coffee
//
//  Created by Yohanes Ari on 18/11/24.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth

@MainActor
class CartManager: ObservableObject {
    @Published var cartItems: [Order] = []
    @Published var isOrderSuccessful: Bool = false
    @Published var points: Int = 0
    @Published var navigateToStaffView: Bool = false
    
    private let lastUpdateKey = "lastPointUpdateDate"
    
    init() {
        loadCart()
        checkAndResetPointsIfNeeded()
    }
    
    func addToCart(_ item: Order) {
        cartItems.append(item)
        saveCart()
    }
    
    func removeFromCart(at offsets: IndexSet) {
        cartItems.remove(atOffsets: offsets)
        saveCart()
    }
    
    func clearCart() {
        cartItems.removeAll()
        UserDefaults.standard.removeObject(forKey: "cartItems")
    }
    
    func addPoints(for totalPrice: Int) {
        let additionalPoints = totalPrice / 35000 * 1000 // 1 poin per kelipatan Rp35.000
        points += additionalPoints
        savePoints()
    }
    
    func usePoints(for totalPrice: Int) -> Bool {
        if points >= totalPrice {
            points -= totalPrice
            savePoints()
            return true
        } else {
            return false
        }
    }
    
    private func saveCart() {
        do {
            let encoded = try JSONEncoder().encode(cartItems)
            UserDefaults.standard.set(encoded, forKey: "cartItems")
        } catch {
            print("Failed to encode cart items: \(error.localizedDescription)")
        }
    }
    
    private func loadCart() {
        guard let data = UserDefaults.standard.data(forKey: "cartItems") else { return }
        do {
            cartItems = try JSONDecoder().decode([Order].self, from: data)
        } catch {
            print("Failed to decode cart items: \(error.localizedDescription)")
        }
    }
    
    private func savePoints() {
        UserDefaults.standard.set(points, forKey: "userPoints")
        UserDefaults.standard.set(Date(), forKey: lastUpdateKey) // Simpan tanggal terakhir pembaruan poin
    }
    
    private func checkAndResetPointsIfNeeded() {
        let calendar = Calendar.current
        let currentDate = Date()
        let lastUpdateDate = UserDefaults.standard.object(forKey: lastUpdateKey) as? Date ?? Date.distantPast
        
        let currentYear = calendar.component(.year, from: currentDate)
        let lastUpdateYear = calendar.component(.year, from: lastUpdateDate)
        
        if currentYear != lastUpdateYear {
            points = 0
            savePoints()
        } else {
            points = UserDefaults.standard.integer(forKey: "userPoints")
        }
    }
    
    func getPointExpiryDate() -> String {
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())
        if let expiryDate = calendar.date(from: DateComponents(year: currentYear, month: 12, day: 31)) {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            return formatter.string(from: expiryDate)
        }
        return "Unknown"
    }
    
    func calculateTotalPriceWithTax() -> Int {
        let subtotal = cartItems.reduce(0) { $0 + $1.totalPrice }
        let tax = subtotal * 0.11
        return Int(subtotal + tax)
    }
    
    func calculateTotalPriceWithOutTax() -> Int {
        let subtotal = cartItems.reduce(0) { $0 + $1.totalPrice }
        return Int(subtotal)
    }
    
    func calculateTotalPriceTax() -> Int {
        let subtotal = cartItems.reduce(0) { $0 + $1.totalPrice }
        let tax = subtotal * 0.11
        return Int(tax)
    }
    
    func generateOrderDetails(for item: Order) -> String {
        var details: [String] = []
        if item.jenisMenu == "Minuman" && item.menuTitle != "Mineral Water" {
            details.append(item.drinkType)
            details.append(item.sweetness)
            details.append(item.cupSize)
            if let iceLevel = item.iceLevel {
                details.append(iceLevel)
            }
        }
        if !item.notes.isEmpty {
            details.append("Notes: \(item.notes)")
        }
        
        return details.joined(separator: ", ")
    }
    
    func saveToHistory() {
        do {
            let historyKey = "orderHistory"
            var currentHistory: [[Order]] = []
            if let data = UserDefaults.standard.data(forKey: historyKey) {
                currentHistory = try JSONDecoder().decode([[Order]].self, from: data)
            }
            
            currentHistory.append(cartItems)
            let encoded = try JSONEncoder().encode(currentHistory)
            UserDefaults.standard.set(encoded, forKey: historyKey)
            clearCart()
        } catch {
            print("Failed to save order history: \(error.localizedDescription)")
        }
    }
    
    func loadHistory() -> [[Order]] {
        do {
            guard let data = UserDefaults.standard.data(forKey: "orderHistory") else { return [] }
            return try JSONDecoder().decode([[Order]].self, from: data)
        } catch {
            print("Failed to load order history: \(error.localizedDescription)")
            return []
        }
    }
    
    func saveToHistoryInFirebase(customerName: String) {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("User not logged in")
            return
        }
        
        let db = Firestore.firestore()
        let historyCollection = db.collection("orders")
        let orderDocument = historyCollection.document()
        let currentTimestamp = Date()
        
        do {
            let orderDictionaries = cartItems.map { order -> [String: Any] in
                return [
                    "id": order.id.uuidString,
                    "image": order.image,
                    "jenisMenu": order.jenisMenu,
                    "category": order.category,
                    "menuTitle": order.menuTitle,
                    "quantity": order.quantity,
                    "drinkType": order.drinkType,
                    "sweetness": order.sweetness,
                    "cupSize": order.cupSize,
                    "iceLevel": order.iceLevel ?? "",
                    "notes": order.notes,
                    "totalPrice": order.totalPrice,
                    "customerName": customerName,
                    // Use the same timestamp for all items
                    "orderDate": currentTimestamp
                ]
            }
            
            let documentData: [String: Any] = [
                "orders": orderDictionaries,
                "timestamp": FieldValue.serverTimestamp(),
                "totalAmount": calculateTotalPriceWithTax(),
                "customerName": customerName,
                "userId": userId
            ]
            
            orderDocument.setData(documentData) { [weak self] error in
                if let error = error {
                    print("Failed to save order history: \(error.localizedDescription)")
                } else {
                    print("Order history successfully saved to Firebase")
                    DispatchQueue.main.async {
                        self?.clearCart()
                        self?.navigateToStaffView = true
                    }
                }
            }
        }
    }
}
