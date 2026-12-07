@testable import CorePayments

class MockLoggerAPI: LoggerAPI {
    
    func sendEvent(with data: AnalyticsEventData) async throws -> HTTPResponse {
        // TODO: implement
        return HTTPResponse(status: -1, body: nil)
    }
}
