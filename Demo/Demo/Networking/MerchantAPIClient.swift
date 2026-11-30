import Foundation

/// The merchant-server operations a view model depends on.
///
/// View models take this protocol instead of reaching for `DemoMerchantAPI.shared`, so the
/// dependency is visible at the call site and can be replaced with a fake in tests.
protocol MerchantAPIClient {

    func createOrder(orderParams: CreateOrderParams) async throws -> Order
    func captureOrder(orderID: String, clientMetadataID: String?) async throws -> Order
    func authorizeOrder(orderID: String, clientMetadataID: String?) async throws -> Order
}

extension MerchantAPIClient {

    func captureOrder(orderID: String) async throws -> Order {
        try await captureOrder(orderID: orderID, clientMetadataID: nil)
    }

    func authorizeOrder(orderID: String) async throws -> Order {
        try await authorizeOrder(orderID: orderID, clientMetadataID: nil)
    }
}

extension DemoMerchantAPI: MerchantAPIClient {}
