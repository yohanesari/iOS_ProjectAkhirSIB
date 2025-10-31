//
//  StaffView.swift
//  iOS_Coffee
//
//  Created by Yohanes  Ari on 06/01/25.
//

import SwiftUI
import FirebaseFirestore
import SDWebImageSwiftUI

struct StaffView: View {
    @StateObject private var ordersViewModel = OrdersViewModel()
    @EnvironmentObject var viewModel: AuthViewModel
    
    var body: some View {
        ZStack(alignment: .top) {
            LinearGradient(gradient: Gradient(colors: [Color.primaryApp.opacity(0.7), Color.white]),
                          startPoint: .top,
                          endPoint: .bottom)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                HStack {
                    Text("Customer Orders")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Spacer()
                    
                    Button(action: { viewModel.signOut() }) {
                        HStack(spacing: 4) {
                            Text("Logout")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundStyle(Color.black)
                            
                            Image(systemName: "door.left.hand.open")
                                .foregroundStyle(Color.red)
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 12)
                .background(Color.white)
                .shadow(color: Color.black.opacity(0.05), radius: 3, y: 2)
                
                ScrollView {
                    VStack(spacing: 16) {
                        if ordersViewModel.orders.isEmpty {
                            EmptyStateView()
                        } else {
                            ForEach(ordersViewModel.orders.indices, id: \.self) { index in
                                OrderCard(
                                    orderIndex: index + 1,
                                    order: ordersViewModel.orders[index]
                                )
                            }
                        }
                    }
                    .padding()
                }
            }
        }
        .onAppear {
            ordersViewModel.fetchOrders()
        }
    }
}


// MARK: - Supporting Views
struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "tray.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .foregroundColor(.gray.opacity(0.7))
            
            Text("Belum ada pesanan")
                .font(.title3)
                .fontWeight(.medium)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, 100)
    }
}

struct OrderStatusBadge: View {
    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(Color.green)
                .frame(width: 8, height: 8)
            
            Text("Order Success")
                .font(.subheadline)
                .foregroundColor(.green)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(Color.green.opacity(0.1))
        .cornerRadius(12)
    }
}

struct OrderCard: View {
    let orderIndex: Int
    let order: FirebaseOrder
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Order #\(orderIndex)")
                        .font(.title3)
                        .fontWeight(.bold)
                    
                    Spacer()
                    
                    OrderStatusBadge()
                }
                
                Text("Customer: \(order.customerName)")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                Text("Order Date: \(formatDate(order.timestamp))")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                Text("Total: \(formatPrice(Double(order.totalAmount)))")
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }
            .padding(.bottom, 4)
            
            Divider()
            
            ForEach(order.orders) { item in
                OrderItemRow(item: item)
                
                if item.id != order.orders.last?.id {
                    Divider()
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func formatPrice(_ price: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "IDR"
        formatter.locale = Locale(identifier: "id_ID")
        return formatter.string(from: NSNumber(value: price)) ?? "Rp 0"
    }
}

struct OrderItemRow: View {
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

struct LogoutButton: View {
    @ObservedObject var viewModel: AuthViewModel
    
    var body: some View {
        Button(action: { viewModel.signOut() }) {
            Image(systemName: "door.left.hand.open")
                .foregroundColor(.primary)
                .font(.system(size: 20))
        }
    }
}

// MARK: - Helper Extension
extension Order {
    func getOrderDetails() -> String {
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
