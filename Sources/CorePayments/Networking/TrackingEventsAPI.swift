import Foundation

protocol AnalyticsEventTracking {
    func sendEvent(with analyticsEventData: AnalyticsEventData) async throws -> HTTPResponse
}
/// This class coordinates networking logic for communicating with the v1/tracking/events API.
///
/// Details on this PayPal API can be found in PPaaS under Infrastructure > Experimentation > Tracking Events > v1.
class TrackingEventsAPI: AnalyticsEventTracking {
        
    // MARK: - Internal Properties

    var coreConfig: CoreConfig // exposed for testing
    private var networkingClient: NetworkingClient
    private var logger: HTTPLogger

    // MARK: - Initializer
    
    init(coreConfig merchantConfig: CoreConfig) {
        // api-m.sandbox.paypal.com does not currently send FPTI events to BigQuery/Looker
        self.coreConfig = CoreConfig(
            clientID: merchantConfig.clientID,
            environment: .live,
            merchantID: merchantConfig.merchantID,
            bnCode: merchantConfig.bnCode
        )
        self.networkingClient = NetworkingClient(coreConfig: coreConfig)
        self.logger = HTTPLogger(coreConfig: coreConfig)
    }
    
    /// Exposed for injecting MockNetworkingClient in tests
    init(coreConfig: CoreConfig, networkingClient: NetworkingClient, logger: HTTPLogger) {
        self.coreConfig = coreConfig
        self.networkingClient = networkingClient
        self.logger = logger
    }
    
    // MARK: - Internal Functions
        
    func sendEvent(with analyticsEventData: AnalyticsEventData) async throws -> HTTPResponse {
        return try await logger.sendEvent(with: analyticsEventData)
        
//        let restRequest = RESTRequest(
//            path: "v1/tracking/events",
//            method: .post,
//            queryParameters: nil,
//            postParameters: analyticsEventData
//        )
//        
//        return try await networkingClient.fetch(request: restRequest)
    }
}
