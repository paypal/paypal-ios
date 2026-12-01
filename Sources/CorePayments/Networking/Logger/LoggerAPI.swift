import Foundation

/// This class coordinates networking logic for sending log events.
class LoggerAPI: AnalyticsEventTracking {

    // MARK: - Private Properties

    private let coreConfig: CoreConfig
    private var http: HTTP

    // MARK: - Initializer
    
    convenience init(coreConfig: CoreConfig) {
        let http = HTTP(coreConfig: coreConfig)
        self.init(coreConfig: coreConfig, http: http)
    }

    // for testing; this should not be used directly
    init(coreConfig: CoreConfig, http: HTTP) {
        self.coreConfig = coreConfig
        self.http = http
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

        let headers: [HTTPHeader: String] = [
            .accept: "application/json",
            .contentType : "application/json"
        ]
        let url = URL(string: "")!
        let httpRequest = HTTPRequest(headers: headers, method: .post, url: url, body: body)
        
        return try await http.performRequest(httpRequest)
    }
}
