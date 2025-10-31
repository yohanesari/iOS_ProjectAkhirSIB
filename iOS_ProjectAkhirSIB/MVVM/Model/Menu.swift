//
//  Cart.swift
//  iOS_Coffee
//
//  Created by Yohanes  Ari on 18/11/24.
//

import Foundation

struct Menu: Identifiable, Codable, Hashable {
    var id: String
    var image: String
    var title: String
    var description: String
    var category: String
    var price: Double
    var stock: Int
    var jenisMenu: String
    
    // Custom initializer untuk memudahkan pembuatan instance
    init(id: String = UUID().uuidString,
         image: String,
         title: String,
         description: String,
         category: String,
         price: Double,
         stock: Int,
         jenisMenu: String) {
        self.id = id
        self.image = image
        self.title = title
        self.description = description
        self.category = category
        self.price = price
        self.stock = stock
        self.jenisMenu = jenisMenu
    }
    
    // Implementasi Hashable secara eksplisit (optional, tapi bisa membantu debugging)
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    // Implementasi Equatable secara eksplisit (optional, tapi membantu memastikan perbandingan yang benar)
    static func == (lhs: Menu, rhs: Menu) -> Bool {
        return lhs.id == rhs.id
    }
}
