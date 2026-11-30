import Foundation

/// This class coordinates networking logic for sending log events.
class LoggerAPI: AnalyticsEventTracking {

    // MARK: - Private Properties

    private let coreConfig: CoreConfig
    private let networkingClient: NetworkingClient

    // MARK: - Initializer

    init(coreConfig: CoreConfig) {
        self.coreConfig = coreConfig
        self.networkingClient = NetworkingClient(coreConfig: coreConfig)
    }

    /// Exposed for injecting MockNetworkingClient in tests
    init(coreConfig: CoreConfig, networkingClient: NetworkingClient) {
        self.coreConfig = coreConfig
        self.networkingClient = networkingClient
    }
    
    func sendEvent(with analyticsEventData: AnalyticsEventData) async throws -> HTTPResponse {
        throw CoreSDKError(
            code: 123,
            domain: "com.paypal.ios.core",
            errorDescription: "TODO: implement"
        )
    }
}
