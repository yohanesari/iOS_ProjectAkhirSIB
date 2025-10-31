//
//  HistoryView.swift
//  iOS_Coffee
//
//  Created by Yohanes Ari on 20/11/24.
//

import SwiftUI
import SDWebImageSwiftUI
import FirebaseAuth
import FirebaseFirestore

struct HistoryView: View {
    @State private var orderHistory: [[Order]] = []
    @EnvironmentObject var cartManager: CartManager
    
    var body: some View {
        ZStack(alignment: .top) {
            // Background
            LinearGradient(
                gradient: Gradient(colors: [Color.primaryApp.opacity(0.7), Color.white]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 16) {
                    if orderHistory.isEmpty {
                        EmptyHistoryStateView()
                    } else {
                        ForEach(orderHistory.indices, id: \.self) { index in
                            HistoryCard(historyIndex: index + 1, history: orderHistory[index])
                        }
                    }
                }
                .padding()
            }
        }
        .navigationTitle("History")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadHistoryFromFirebase()
        }
    }
    
    // Fixed Firebase loading function
    func loadHistoryFromFirebase() {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("User not logged in")
            return
        }
        
        let db = Firestore.firestore()
        // Change this to use the user's history collection
        let historyCollection = db.collection("users").document(userId).collection("history")
        
        historyCollection.order(by: "timestamp", descending: true).getDocuments { snapshot, error in
            if let error = error {
                print("Error loading history: \(error.localizedDescription)")
                return
            }
            
            guard let documents = snapshot?.documents else {
                print("No history documents found")
                return
            }
            
            self.orderHistory = documents.compactMap { document -> [Order]? in
                guard let ordersData = document.data()["orders"] as? [[String: Any]] else {
                    print("Invalid document structure")
                    return nil
                }
                
                return ordersData.compactMap { orderDict -> Order? in
                    do {
                        var mutableOrderDict = orderDict
                        
                        // Convert Timestamp to Date string if present
                        if let timestamp = orderDict["orderDate"] as? Timestamp {
                            let date = timestamp.dateValue()
                            let formatter = ISO8601DateFormatter()
                            mutableOrderDict["orderDate"] = formatter.string(from: date)
                        }
                        
                        // Remove any Timestamp fields that might cause issues
                        mutableOrderDict.removeValue(forKey: "timestamp")
                        
                        let jsonData = try JSONSerialization.data(withJSONObject: mutableOrderDict)
                        let decoder = JSONDecoder()
                        decoder.dateDecodingStrategy = .iso8601
                        
                        return try decoder.decode(Order.self, from: jsonData)
                    } catch {
                        print("Error decoding order: \(error.localizedDescription)")
                        return nil
                    }
                }
            }.filter { !$0.isEmpty } // Remove any empty order arrays
        }
    }
}

// MARK: - Supporting Views
struct EmptyHistoryStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "tray.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .foregroundColor(.gray.opacity(0.7))
            
            Text("Belum ada riwayat pesanan")
                .font(.title3)
                .fontWeight(.medium)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, 100)
    }
}

struct HistoryCard: View {
    let historyIndex: Int
    let history: [Order]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Order Header
            HStack {
                Text("Order #\(historyIndex)")
                    .font(.title3)
                    .fontWeight(.bold)
                
                Spacer()
                
                Text("Total: Rp \(calculateTotal())")
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }
            .padding(.bottom, 4)
            
            // Order Items
            ForEach(history) { item in
                HistoryItemRow(item: item)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private func calculateTotal() -> String {
        let total = history.reduce(0) { $0 + $1.totalPrice }
        let tax = total * 0.11
        return formatPrice(total+tax)
    }
    
    private func formatPrice(_ price: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        formatter.groupingSeparator = "."
        return formatter.string(from: NSNumber(value: price)) ?? "\(price)"
    }
}

struct HistoryItemRow: View {
    let item: Order
    
    var body: some View {
        HStack(spacing: 12) {
            // Menu Image
            WebImage(url: URL(string: item.image))
                .resizable()
                .scaledToFill()
                .frame(width: 70, height: 70)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            
            // Menu Details
            VStack(alignment: .leading, spacing: 4) {
                Text(item.menuTitle)
                    .font(.headline)
                    .lineLimit(2)
                
                if !item.getOrderDetails().isEmpty {
                    Text(item.getOrderDetails())
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .lineLimit(2)
                }
                
                HStack {
                    Text("Qty: \(item.quantity)")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    Text("Rp \(formatPrice(item.totalPrice))")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
            }
        }
        .padding(.vertical, 4)
    }
    
    private func formatPrice(_ price: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        formatter.groupingSeparator = "."
        return formatter.string(from: NSNumber(value: price)) ?? "\(price)"
    }
}


// MARK: - Helper Extension
extension Order {
    func getHistoryDetails() -> String {
        var details: [String] = []
        
        if jenisMenu == "Minuman" && category != "Mineral" {
            if !drinkType.isEmpty { details.append(drinkType) }
            if !sweetness.isEmpty { details.append(sweetness) }
            if !cupSize.isEmpty { details.append(cupSize) }
            if let iceLevel = iceLevel, !iceLevel.isEmpty { details.append(iceLevel) }
        }
        
        if !notes.isEmpty {
            details.append("Notes: \(notes)")
        }
        
        return details.joined(separator: ", ")
    }
}
