//
//  OrderViewModel.swift
//  iOS_ProjectAkhirSIB
//
//  Created by Yohanes  Ari on 17/01/25.
//

import SwiftUI
import FirebaseFirestore

class OrdersViewModel: ObservableObject {
    @Published var orders: [FirebaseOrder] = []
    
    func fetchOrders() {
        let db = Firestore.firestore()
        db.collection("orders")
            .order(by: "timestamp", descending: true)
            .addSnapshotListener { querySnapshot, error in
                if let error = error {
                    print("Error fetching orders: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = querySnapshot?.documents else {
                    print("No documents found")
                    return
                }
                
                self.orders = documents.compactMap { document in
                    do {
                        let data = document.data()
                        let timestamp = (data["timestamp"] as? Timestamp)?.dateValue() ?? Date()
                        let customerName = data["customerName"] as? String ?? "Unknown"
                        let totalAmount = data["totalAmount"] as? Int ?? 0
                        let ordersArray = data["orders"] as? [[String: Any]] ?? []
                        
                        let orderItems = try ordersArray.map { orderData -> Order in
                            return Order(
                                id: UUID(uuidString: orderData["id"] as? String ?? UUID().uuidString) ?? UUID(),
                                image: orderData["image"] as? String ?? "",
                                jenisMenu: orderData["jenisMenu"] as? String ?? "",
                                category: orderData["category"] as? String ?? "",
                                menuTitle: orderData["menuTitle"] as? String ?? "",
                                quantity: orderData["quantity"] as? Int ?? 0,
                                drinkType: orderData["drinkType"] as? String ?? "",
                                sweetness: orderData["sweetness"] as? String ?? "",
                                cupSize: orderData["cupSize"] as? String ?? "",
                                iceLevel: orderData["iceLevel"] as? String,
                                notes: orderData["notes"] as? String ?? "",
                                totalPrice: orderData["totalPrice"] as? Double ?? 0.0,
                                customerName: customerName,
                                orderDate: timestamp
                            )
                        }
                        
                        return FirebaseOrder(
                            id: document.documentID,
                            customerName: customerName,
                            timestamp: timestamp,
                            totalAmount: totalAmount,
                            orders: orderItems
                        )
                    } catch {
                        print("Error decoding order: \(error.localizedDescription)")
                        return nil
                    }
                }
            }
    }
}

// FirebaseOrder.swift
struct FirebaseOrder: Identifiable {
    let id: String
    let customerName: String
    let timestamp: Date
    let totalAmount: Int
    let orders: [Order]
}
