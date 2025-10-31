//
//  DetailView.swift
//  iOS_Coffee
//
//  Created by Yohanes Ari on 16/11/24.
//

import SwiftUI
import SDWebImageSwiftUI

struct DetailView: View {
    var menu: Menu
    @State private var notes: String = ""
    @State private var quantity: Int = 1
    @State private var drinkType: String = "Iced"
    @State private var sweetness: String = "Normal Sweet"
    @State private var cupSize: String = "Regular Cup"
    @State private var iceLevel: String = "Normal Ice"
    @State private var finalPrice: Int = 0
    @EnvironmentObject var cartManager: CartManager
    @State private var showToast: Bool = false 

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        // Gambar Menu
                        WebImage(url: URL(string: menu.image))
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 300)
                            .cornerRadius(10)

                        // Judul dan Harga
                        VStack(alignment: .leading) {
                            Text(menu.title)
                                .font(.title)
                                .fontWeight(.bold)

                            Text(menu.description)
                                .font(.system(size: 12))
                                .padding(.vertical)

                            Text("Rp \(formattedPrice(menu.price))")
                                .font(.system(size: 16))
                                .foregroundColor(.primaryApp)
                        }

                        Divider()

                        // Pilihan Tersedia (Drink Type, Ukuran Cup, Ice Level, Sweetness)
                        if menu.jenisMenu == "Minuman" && menu.title != "Mineral Water" {
                            drinkOptions
                        }

                        // Catatan
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Add Notes:")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                            TextField("E.g., Less sugar, extra ice", text: $notes)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                        }
                    }
                    .padding()
                }

                // Sticky Order Section
                HStack {
                    HStack(spacing: 16) {
                        Button(action: {
                            if quantity > 1 {
                                quantity -= 1
                                calculateFinalPrice()
                            }
                        }) {
                            Image(systemName: "minus.circle")
                                .resizable()
                                .frame(width: 24, height: 24)
                                .foregroundColor(.primaryApp)
                        }

                        Text("\(quantity)")
                            .font(.title2)
                            .fontWeight(.semibold)

                        Button(action: {
                            quantity += 1
                            calculateFinalPrice()
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .resizable()
                                .frame(width: 24, height: 24)
                                .foregroundColor(.primaryApp)
                        }
                    }

                    Button(action: {
                        let order = Order(
                            id: UUID(),
                            image: menu.image,
                            jenisMenu: menu.jenisMenu,
                            category: menu.category,
                            menuTitle: menu.title,
                            quantity: quantity,
                            drinkType: drinkType,
                            sweetness: sweetness,
                            cupSize: cupSize,
                            iceLevel: drinkType == "Iced" ? iceLevel : nil,
                            notes: notes,
                            totalPrice: Double(finalPrice),
                            customerName: "",
                            orderDate: Date()
                        )
                        cartManager.addToCart(order)
                        withAnimation {
                            showToast = true
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            withAnimation {
                                showToast = false
                            }
                        }
                    }) {
                        Text("Add to Cart - Rp \(finalPrice)")
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.primaryApp)
                            .cornerRadius(25)
                    }
                }
                .padding()
                .background(Color.white)
                .shadow(radius: 5)
            }
            .onAppear {
                calculateFinalPrice()
            }
            .navigationTitle("Menu Detail")

            // Toast Notification
            if showToast {
                VStack {
                    Text("Item berhasil ditambahkan ke keranjang.")
                        .font(.subheadline)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.primaryApp)
                        .cornerRadius(10)
                        .shadow(radius: 5)
                        .padding(.top, 50)
                        .transition(.move(edge: .top))
                    Spacer()
                }
                .zIndex(1) // Agar Toast berada di atas
            }
        }
    }

    // Fungsi Menghitung Harga Total
    func calculateFinalPrice() {
        var price = menu.price
        if cupSize.contains("Large") {
            price += 6000
        }
        finalPrice = Int(price) * quantity
    }

    // Fungsi Format Harga
    private func formattedPrice(_ price: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = "."
        return formatter.string(from: NSNumber(value: price)) ?? "\(price)"
    }

    // Komponen untuk Pilihan Minuman
    private var drinkOptions: some View {
        VStack(spacing: 16) {
            // Pilihan "Drink Type" (Hot/Iced)
            VStack(alignment: .leading, spacing: 8) {
                Text("Pilihan Tersedia")
                    .font(.headline)
                HStack(spacing: 20) {
                    drinkTypeButton(type: "Hot", imageName: "hot")
                    drinkTypeButton(type: "Iced", imageName: "ice")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Divider()

            // Pilihan Ukuran Cup
            VStack(alignment: .leading, spacing: 8) {
                Text("Cup Size")
                    .font(.headline)
                ForEach(["Regular Cup", "Large Cup (+Rp6,000)"], id: \.self) { size in
                    HStack {
                        Text(size)
                            .font(.body)
                        Spacer()
                        Image(systemName: cupSize == size ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(cupSize == size ? .primaryApp : .primaryApp)
                            .onTapGesture {
                                cupSize = size
                                calculateFinalPrice()
                            }
                    }
                    .padding(.vertical, 4)
                }
            }
            Divider()

            // Pilihan Tingkat Es
            if drinkType == "Iced" {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Ice Cube")
                        .font(.headline)
                    ForEach(["Normal Ice", "Less Ice", "More Ice", "No Ice", "Ice Separately"], id: \.self) { level in
                        HStack {
                            Text(level)
                                .font(.body)
                            Spacer()
                            Image(systemName: iceLevel == level ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(iceLevel == level ? .primaryApp : .primaryApp)
                                .onTapGesture {
                                    iceLevel = level
                                }
                        }
                        .padding(.vertical, 4)
                    }
                }
                Divider()
            }

            // Pilihan Tingkat Manis
            VStack(alignment: .leading, spacing: 8) {
                Text("Sweetness")
                    .font(.headline)
                ForEach(["Normal Sweet", "Less Sweet"], id: \.self) { sweet in
                    HStack {
                        Text(sweet)
                            .font(.body)
                        Spacer()
                        Image(systemName: sweetness == sweet ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(sweetness == sweet ? .primaryApp : .primaryApp)
                            .onTapGesture {
                                sweetness = sweet
                            }
                    }
                    .padding(.vertical, 4)
                }
            }
            Divider()
        }
    }

    // Tombol Pilihan Minuman
    private func drinkTypeButton(type: String, imageName: String) -> some View {
        Button(action: {
            drinkType = type
            calculateFinalPrice()
        }) {
            VStack {
                Image(imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 64, height: 64)
                Text(type)
                    .foregroundColor(.primary)
                    .fontWeight(drinkType == type ? .bold : .regular)
            }
            .cornerRadius(10)
            .padding()
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(drinkType == type ? Color.primaryApp : Color.clear, lineWidth: 2)
            )
        }
    }
}
