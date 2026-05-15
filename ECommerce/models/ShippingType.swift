//
//  ShippingType.swift
//  ECommerce
//
//  Created by student on 15/05/26.
//

enum ShippingType {
    case standard
    case express
    
    var fee: Double {
        switch self {
        case .standard: return 50.0
        case .express: return 150.0
        }
    }
}
