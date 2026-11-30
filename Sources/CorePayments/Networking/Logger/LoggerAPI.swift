import Foundation

/// This class coordinates networking logic for sending log events.
class LoggerAPI: AnalyticsEventTracking {

    // MARK: - Private Properties

    private let coreConfig: CoreConfig
    private let networkingClient: NetworkingClient

    // MARK: - Initializer
    
    convenience init(coreConfig: CoreConfig) {
        let networkingClient = NetworkingClient(coreConfig: coreConfig)
        self.init(coreConfig: coreConfig, networkingClient: networkingClient)
    }

    // for testing; this should not be used directly
    init(coreConfig: CoreConfig, networkingClient: NetworkingClient) {
        self.coreConfig = coreConfig
        self.networkingClient = networkingClient
    }
    
    func sendEvent(with analyticsEventData: AnalyticsEventData) async throws -> HTTPResponse {
        
        let logEvent = LogEvent(analyticsEventData)
        let jsonObject: [String: Any] = [
            "events": [
                "level": logEvent.level.rawValue,
                "event": logEvent.event,
                "payload": logEvent.payload
            ]
        ]
        // TODO: consider throwing an SDK error instead of forwarding a raw error from
        // the JSONSerialization class
        let body = try JSONSerialization.data(withJSONObject: jsonObject)

        let restRequest = RESTDataRequest(
            path: "TODO: place logger URL",
            method: .post,
            queryParameters: nil,
            body: body
        )
        return try await networkingClient.fetch(request: restRequest)
    }
}
