//
//  CartView.swift
//  iOS_Coffee
//
//  Created by Yohanes Ari on 18/11/24.
//

import SwiftUI
import SDWebImageSwiftUI

struct CartView: View {
    @EnvironmentObject var cartManager: CartManager
    @State private var showSuccessPopup = false
    @State private var animate = false

    var body: some View {
        if !cartManager.cartItems.isEmpty {
            NavigationStack {
                VStack(alignment: .leading, spacing: 0) { // Atur spacing 0 agar tidak ada jarak
                    // Section untuk menampilkan item keranjang
                    cartItemsSection
                    
                    // Spacer mengatur agar List mengambil ruang penuh
                    Spacer()
                    
                    // Section untuk menampilkan total harga dan tombol order
                    checkoutSection
                }
                .padding() // Padding umum untuk layar
                .navigationBarTitle("Your Cart", displayMode: .inline)
            }
            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.primaryApp.opacity(0.7), Color.white]),
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                                .edgesIgnoringSafeArea(.all)
                            )
            
        } else {
            emptyCartView
        }
    }

    private var cartItemsSection: some View {
        List {
            ForEach(cartManager.cartItems) { item in
                HStack(alignment: .top, spacing: 12) {
                    // Gambar Menu
                    WebImage(url: URL(string: item.image))
                        .resizable()
                        .scaledToFill()
                        .frame(width: 100, height: 100) // Sesuaikan ukuran gambar
                        .cornerRadius(8)
                        .clipped()

                    // Informasi Menu
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.menuTitle)
                            .font(.headline)
                            .multilineTextAlignment(.leading)
                            .lineLimit(2) // Batasi dua baris untuk judul

                        Text(cartManager.generateOrderDetails(for: item))
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .lineLimit(1) // Batasi satu baris agar rapi

                        Text("Qty: \(item.quantity)")
                            .font(.subheadline)
                            .foregroundColor(.gray)

                        Text(formattedPrice(Int(item.totalPrice)))
                            .fontWeight(.bold)
                            .foregroundColor(Color.primaryApp)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading) // Pastikan rata kiri
                }
                .padding(.all, 8) // Spasi dalam item
                .frame(maxWidth: .infinity) // Pastikan seluruh row mengambil ruang penuh
                .background(Color.white) // Latar belakang putih
                .cornerRadius(8) // Sudut membulat
                .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2) // Bayangan
            }
            .onDelete(perform: cartManager.removeFromCart) // Swipe-to-delete
            .listRowInsets(EdgeInsets()) // Hilangkan margin default
            .listRowSeparator(.hidden) // Hilangkan separator
            .listRowBackground(Color.clear) // Transparan untuk menyamakan background
            .padding(.vertical, 5)
        }
        .listStyle(.plain) // List sederhana
        .padding(.top, 12) // Padding atas
    }



    private var checkoutSection: some View {
        VStack(spacing: 12) {
            // Tombol Order
            NavigationLink(destination: CheckOutView()) {
                Text("Order Now - \(formattedPrice(cartManager.cartItems.reduce(0) { $0 + Int($1.totalPrice) }))")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.primaryApp)
                    .cornerRadius(10)
            }
            .padding(.horizontal)
            
        }
    }

    private var emptyCartView: some View {
        VStack {
            Image("cart_empty") // Sesuaikan dengan nama gambar kosong Anda
                .resizable()
                .scaledToFit()
                .frame(width: 200, height: 200)
                .padding()
            
            Text("Your cart is empty")
                .font(.headline)
                .foregroundColor(.black)
            Text("Looks like you haven't added anything to your cart yet.")
                .font(.subheadline)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity) // Mengisi ruang kosong
        .background(Color(UIColor.systemGroupedBackground)) // Warna latar belakang
    }
    
    private func formattedPrice(_ amount: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "IDR"
        formatter.locale = Locale(identifier: "id_ID") // Lokalisasi Indonesia
        
        return formatter.string(from: NSNumber(value: amount)) ?? "Rp 0"
    }
}

// Preview
struct CartView_Previews: PreviewProvider {
    static var previews: some View {
        CartView()
            .environmentObject(CartManager()) // Mock environment object
    }
}
