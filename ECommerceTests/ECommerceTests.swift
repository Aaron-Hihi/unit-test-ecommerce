//
//  ECommerceTests.swift
//  ECommerceTests
//
//  Created by student on 15/05/26.
//

import XCTest
@testable import ECommerce

@MainActor
final class ECommerceTests: XCTestCase {
    
    var mockRepo: MockProductRepository!
    var service: CheckoutService!
    var viewModel: ShopViewModel!
    var sampleProduct: Product!
    
    override func setUp() {
        super.setUp()
        mockRepo = MockProductRepository()
        service = CheckoutService(repository: mockRepo)
        viewModel = ShopViewModel(service: service)
        sampleProduct = Product(id: "1", name: "Keyboard", price: 100.0)
    }
    
    override func tearDown() {
        mockRepo = nil
        service = nil
        viewModel = nil
        sampleProduct = nil
        super.tearDown()
    }
    
    func test_Integration_CheckoutFullFlow() async throws {
        viewModel.addToCart(product: sampleProduct)
        await viewModel.checkout()
        
        XCTAssertTrue(mockRepo.submitOrderCalled)
        XCTAssertTrue(viewModel.cart.isEmpty)
    }
    
    func test_ViewModel_LoadProductSuccessfully() async {
        await viewModel.loadProducts()
        
        XCTAssertFalse(viewModel.products.isEmpty)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    func test_ViewModel_AddToCart_QuantityIncreased() {
        viewModel.addToCart(product: sampleProduct)
        viewModel.addToCart(product: sampleProduct)
        
        XCTAssertEqual(viewModel.cart.count, 1)
        XCTAssertEqual(viewModel.cart.first?.quantity, 2)
    }
    
    func test_ViewModel_ClearsCart_AfterCheckout() async {
        viewModel.addToCart(product: sampleProduct)
        await viewModel.checkout()
        
        XCTAssertTrue(viewModel.cart.isEmpty)
    }
    
    func test_Service_CalculateTotal() {
        let cart = [CartItem(product: sampleProduct, quantity: 2)]
        let total = service.calculateTotal(cart: cart)
        
        XCTAssertEqual(total, 200.0)
    }
    
    func test_Service_ApplyDiscount_AboveThreshold() {
        let total = service.applyDiscount(total: 1200.0)
        
        XCTAssertEqual(total, 1080.0)
    }
    
    func test_Service_ApplyDiscount_BelowThreshold() {
        let total = service.applyDiscount(total: 900.0)
        
        XCTAssertEqual(total, 900.0)
    }
    
    func test_Service_CheckoutSuccessfully() async throws {
        let cart = [CartItem(product: sampleProduct, quantity: 1)]
        let success = try await service.checkout(cart: cart)
        
        XCTAssertTrue(success)
        XCTAssertTrue(mockRepo.submitOrderCalled)
    }
    
    func test_Service_CheckoutFails_EmptyCart() async {
        let cart: [CartItem] = []
        
        do {
            _ = try await service.checkout(cart: cart)
            XCTFail("Checkout should throw error for empty cart")
        } catch {
            XCTAssertNotNil(error)
        }
    }
    
    func test_Service_CheckoutFails_RepositoryFails() async {
        mockRepo.shouldFail = true
        let cart = [CartItem(product: sampleProduct, quantity: 1)]
        
        do {
            _ = try await service.checkout(cart: cart)
            XCTFail("Checkout should fail because repo fails")
        } catch {
            XCTAssertNotNil(error)
        }
    }
    
    func test_Service_CalculateShippingFee_Standard() {
        XCTAssertEqual(ShippingType.standard.fee, 50.0)
    }
    
    func test_Service_CalculateShippingFee_Express() {
        XCTAssertEqual(ShippingType.express.fee, 150.0)
    }
    
    func test_Service_CheckoutWithShipping_IncludesShippingFee() async throws {
        let cart = [CartItem(product: sampleProduct, quantity: 1)] // 100
        _ = try await service.checkout(cart: cart, shipping: .standard) // +50
        
        XCTAssertEqual(mockRepo.lastSubmittedOrder?.total, 150.0)
    }
    
    func test_Service_CheckoutWithShipping_DiscountAppliedBeforeShipping() async throws {
        let expensive = Product(id: "2", name: "Laptop", price: 2000.0)
        let cart = [CartItem(product: expensive, quantity: 1)]
        _ = try await service.checkout(cart: cart, shipping: .express)
        
        XCTAssertEqual(mockRepo.lastSubmittedOrder?.total, 1950.0)
    }
    
    func test_Service_CheckoutWithShipping_CallsRepository() async throws {
        let cart = [CartItem(product: sampleProduct, quantity: 1)]
        _ = try await service.checkout(cart: cart, shipping: .standard)
        
        XCTAssertTrue(mockRepo.submitOrderCalled)
    }
    
    func test_Repository_FetchProduct() async throws {
        let repo = ProductRepositoryImplementation()
        let products = try await repo.fetchProducts()
        XCTAssertFalse(products.isEmpty)
    }
    
    func test_Repository_SubmitOrder() async throws {
        let repo = ProductRepositoryImplementation()
        let order = Order(items: [], total: 100.0)
        let success = try await repo.submitOrder(order)
        XCTAssertTrue(success)
    }
}
