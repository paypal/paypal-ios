import Foundation

protocol LoggerAPI {
    func track(with data: AnalyticsEventData) async throws -> HTTPResponse
}
