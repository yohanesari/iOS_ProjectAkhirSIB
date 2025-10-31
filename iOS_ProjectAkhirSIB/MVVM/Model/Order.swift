//
//  Cart.swift
//  iOS_Coffee
//
//  Created by Yohanes  Ari on 18/11/24.
//

import Foundation

struct Order: Identifiable, Codable {
    let id: UUID
    let image: String
    let jenisMenu: String
    let category: String
    let menuTitle: String
    let quantity: Int
    let drinkType: String
    let sweetness: String
    let cupSize: String
    let iceLevel: String?
    let notes: String
    let totalPrice: Double
    let customerName: String
    let orderDate: Date 
    
}

