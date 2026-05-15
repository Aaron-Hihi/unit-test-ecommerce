//
//  ProductRepository.swift
//  ECommerce
//
//  Created by student on 15/05/26.
//

protocol ProductRepository{
    func fetchProducts() async throws -> [Product]
    func submitOrder(_ order: Order) async throws -> Bool
}

class ProductRepositoryImplementation: ProductRepository{
    func fetchProducts() async throws -> [Product] {
        return [
            Product(id: "P-1", name: "Earbuds", price: 200),
            Product(id: "P-2", name: "Charger MacBook", price: 300),
            ]
    }
    
    func submitOrder(_ order: Order) async throws -> Bool {
        return true
    }
}
