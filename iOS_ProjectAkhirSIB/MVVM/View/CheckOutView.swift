//
//  CheckOutView.swift
//  iOS_Coffee
//
//  Created by Yohanes Ari on 20/11/24.
//

import SwiftUI
import SDWebImageSwiftUI
import FirebaseAuth
import FirebaseFirestore

struct CheckOutView: View {
    @EnvironmentObject var cartManager: CartManager
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showSuccessPopup = false
    @State private var showErrorPopup = false
    @State private var paymentMethod: String = "Cash"

    var body: some View {
            ZStack {
                if !cartManager.cartItems.isEmpty {
                    NavigationStack {
                        VStack(alignment: .leading) {
                            ScrollView {
                                cartItemsSection
                                priceSection
                                paymentMethodSection
                            }
                            checkoutSection
                        }
                    }
                    .navigationDestination(isPresented: $cartManager.navigateToStaffView) {
                        StaffView()
                            .navigationBarBackButtonHidden(true)
                    }
                } else {
                    resultCartView
                }
            }
            .alert(isPresented: $showErrorPopup) {
                Alert(
                    title: Text("Insufficient Points"),
                    message: Text("You don't have enough points to complete this order."),
                    dismissButton: .default(Text("OK"))
                )
            }
        }


    private var cartItemsSection: some View {
        ScrollView {
            ForEach(cartManager.cartItems) { item in
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        WebImage(url: URL(string: item.image))
                            .resizable()
                            .scaledToFill()
                            .frame(width: 100, height: 105)
                            .cornerRadius(8)
                            .clipped()
                        
                        VStack {
                            HStack {
                                Text(item.menuTitle)
                                    .font(.headline)
                                    .multilineTextAlignment(.leading)
                                Spacer()
                            }
                            
                            // Show different details based on menu type
                            if item.jenisMenu == "Makanan"  {
                                // For food items, only show notes
                                if !item.notes.isEmpty {
                                    HStack {
                                        Text("Notes")
                                            .font(.system(size: 14))
                                            .foregroundColor(.gray)
                                        Spacer()
                                        Text(item.notes)
                                            .font(.system(size: 14))
                                            .foregroundColor(.gray)
                                    }
                                }
                            } else if item.jenisMenu == "Minuman" && item.menuTitle != "Mineral Water" {
                                // For beverages, show type first
                                HStack {
                                    Text("Type")
                                        .font(.system(size: 14))
                                        .foregroundColor(.gray)
                                    Spacer()
                                    Text(item.drinkType)
                                        .font(.system(size: 14))
                                        .foregroundColor(.gray)
                                }
                                
                                // Show cup size for all drinks
                                HStack {
                                    Text("Cup Size")
                                        .font(.system(size: 14))
                                        .foregroundColor(.gray)
                                    Spacer()
                                    Text(item.cupSize)
                                        .font(.system(size: 14))
                                        .foregroundColor(.gray)
                                }
                                
                                // Show sweetness for all drinks
                                HStack {
                                    Text("Sweetness")
                                        .font(.system(size: 14))
                                        .foregroundColor(.gray)
                                    Spacer()
                                    Text(item.sweetness)
                                        .font(.system(size: 14))
                                        .foregroundColor(.gray)
                                }
                                
                                // Show ice level only for iced drinks
                                if item.drinkType == "Iced", let iceLevel = item.iceLevel {
                                    HStack {
                                        Text("Ice Level")
                                            .font(.system(size: 14))
                                            .foregroundColor(.gray)
                                        Spacer()
                                        Text(iceLevel)
                                            .font(.system(size: 14))
                                            .foregroundColor(.gray)
                                    }
                                }
                                
                                // Show notes if any
                                if !item.notes.isEmpty {
                                    HStack {
                                        Text("Notes")
                                            .font(.system(size: 14))
                                            .foregroundColor(.gray)
                                        Spacer()
                                        Text(item.notes)
                                            .font(.system(size: 14))
                                            .foregroundColor(.gray)
                                    }
                                }
                            }
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Divider()
                        HStack {
                            Text("\(item.quantity)x")
                                .font(.subheadline)
                                .foregroundColor(.black)
                            Spacer()
                            Text(formattedPrice(Int(item.totalPrice)))
                                .font(.subheadline)
                                .foregroundColor(.black)
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
            }
            .onDelete(perform: cartManager.removeFromCart)
        }
    }

    private var priceSection: some View {
        VStack(alignment: .leading) {
            Text("Price Details")
                .font(.headline)
                .padding(.bottom, 8)
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Total Order")
                        .font(.subheadline)
                        .foregroundColor(.black)
                    Spacer()
                    Text(formattedPrice(cartManager.calculateTotalPriceWithOutTax()))
                        .font(.subheadline)
                        .foregroundColor(.black)
                }
                HStack {
                    Text("PPN (11%)")
                        .font(.subheadline)
                        .foregroundColor(.black)
                    Spacer()
                    Text(formattedPrice(cartManager.calculateTotalPriceTax()))
                        .font(.subheadline)
                        .foregroundColor(.black)
                }
                HStack {
                    Text("Total")
                        .font(.headline)
                        .foregroundColor(.black)
                    Spacer()
                    Text(formattedPrice(cartManager.calculateTotalPriceWithTax()))
                        .font(.headline)
                        .foregroundColor(.black)
                }
            }
            .padding()
            .background(Color.white)
            .cornerRadius(8)
            .shadow(radius: 10)
        }
        .padding()
    }

    private var paymentMethodSection: some View {
        VStack(alignment: .leading) {
            Text("Choose Payment Method")
                .font(.headline)
                .padding(.bottom, 8)
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Button(action: {
                        paymentMethod = "Cash"
                    }) {
                        HStack {
                            Image(systemName: "dollarsign.circle")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 20, height: 20)
                            Text("Cash")
                            Spacer()
                            Image(systemName: paymentMethod == "Cash" ? "largecircle.fill.circle" : "circle")
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding()
                }
                .background(Color.white)
                .cornerRadius(8)
                .shadow(radius: 10)
                
                HStack {
                    Button(action: {
                        paymentMethod = "Points"
                    }) {
                        HStack {
                            Image("coin")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 20, height: 20)
                                .clipShape(Circle())
                            Text("Points (\(cartManager.points) points)")
                            Spacer()
                            Image(systemName: paymentMethod == "Points" ? "largecircle.fill.circle" : "circle")
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding()
                }
                .background(Color.white)
                .cornerRadius(8)
                .shadow(radius: 10)
            }
        }
        .padding()
    }
    
    private var checkoutSection: some View {
        VStack(spacing: 12) {
            Divider()
            HStack {
                Text(formattedPrice(cartManager.calculateTotalPriceWithTax()))
                    .font(.headline)
                    .fontWeight(.bold)

                Spacer()

                Button(action: placeOrder) {
                    Text("Order Now")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.primaryApp)
                        .cornerRadius(10)
                }
                .padding(.horizontal)
            }
            .padding(.horizontal)
        }
    }

    private var resultCartView: some View {
        VStack {
            Text("Order Success!")
                .font(.title)
                .foregroundColor(.gray)
            NavigationLink(destination: HomeView().navigationBarBackButtonHidden(true)) {
                Text("Go Home")
                    .font(.body)
                    .foregroundColor(.white)
                    .frame(width: 150, height: 55)
                    .background(Color.primaryApp)
                    .cornerRadius(50)
            }
            .padding()
        }
        .padding()
    }

    private func formattedPrice(_ amount: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "IDR"
        formatter.locale = Locale(identifier: "id_ID")
        return formatter.string(from: NSNumber(value: amount)) ?? "Rp 0"
    }

    private func placeOrder() {
        let totalPrice = cartManager.calculateTotalPriceWithTax()
        
        if paymentMethod == "Points" {
            if cartManager.usePoints(for: totalPrice) {
                processOrder(totalPrice: totalPrice)
            } else {
                showErrorPopup = true
            }
        } else {
            cartManager.addPoints(for: totalPrice)
            processOrder(totalPrice: totalPrice)
        }
    }

    private func processOrder(totalPrice: Int) {
        
        let customerName = authViewModel.currentUser?.fullname ?? "Unknown Customer"
        cartManager.saveToHistoryInFirebase(customerName: customerName)
        
        withAnimation {
            showSuccessPopup = true
        }
        cartManager.isOrderSuccessful = true
    }

}
