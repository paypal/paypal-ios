import Foundation

protocol LoggerAPI {
    func sendEvent(with data: AnalyticsEventData) async throws -> HTTPResponse
}
