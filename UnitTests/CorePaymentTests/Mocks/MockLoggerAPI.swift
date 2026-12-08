import Foundation
@testable import CorePayments

class MockLoggerAPI: LoggerAPI {

    var stubHTTPResponse: HTTPResponse?
    var stubError: Error?
    var sendEventDelay: UInt64 = 0
    var onSendEvent: (() -> Void)?

    var capturedAnalyticsEventData: AnalyticsEventData?

    func track(with data: AnalyticsEventData) async throws -> HTTPResponse {
        if sendEventDelay > 0 {
            try await Task.sleep(nanoseconds: sendEventDelay)
        }

        capturedAnalyticsEventData = data
        onSendEvent?()

        if let stubError {
            throw stubError
        }

        if let stubHTTPResponse {
            return stubHTTPResponse
        }

        throw CoreSDKError(code: 0, domain: "", errorDescription: "Stubbed responses not implemented for this mock.")
    }
}
