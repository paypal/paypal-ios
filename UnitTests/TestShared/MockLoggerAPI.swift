import Foundation
@testable import CorePayments

class MockLoggerAPI: LoggerAPI {

    var stubHTTPResponse: HTTPResponse?
    var stubError: Error?
    var trackWithDataDelay: UInt64 = 0
    var onTrackWithDataCalled: (() -> Void)?
    var numTrackWithDataInvocations = 0
    
    var capturedAnalyticsEventData: AnalyticsEventData?

    func track(with data: AnalyticsEventData) async throws -> HTTPResponse {
        numTrackWithDataInvocations += 1
        if trackWithDataDelay > 0 {
            try await Task.sleep(nanoseconds: trackWithDataDelay)
        }

        capturedAnalyticsEventData = data
        onTrackWithDataCalled?()

        if let stubError {
            throw stubError
        }

        if let stubHTTPResponse {
            return stubHTTPResponse
        }

        throw CoreSDKError(code: 0, domain: "", errorDescription: "Stubbed responses not implemented for this mock.")
    }
}
