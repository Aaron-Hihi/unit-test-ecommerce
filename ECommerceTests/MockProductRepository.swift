//
//  MockProductRepository.swift
//  ECommerce
//
//  Created by student on 15/05/26.
//

import Foundation
@testable import ECommerce

class MockProductRepository: ProductRepository {
    var shouldFail = false
    var submitOrderCalled = false
    var lastSubmittedOrder: Order?
    
    func fetchProducts() async throws -> [Product] {
        if shouldFail { throw NSError(domain: "TestError", code: 500) }
        return [Product(id: "P-Test", name: "Test Item", price: 100.0)]
    }
    
    func submitOrder(_ order: Order) async throws -> Bool {
        if shouldFail { throw NSError(domain: "TestError", code: 500) }
        submitOrderCalled = true
        lastSubmittedOrder = order
        return true
    }
}
