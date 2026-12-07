import Foundation
import XCTest
@testable import TestShared
@testable import CorePayments

class HTTPLogger_Tests: XCTestCase {

    // MARK: - Fixtures
    let sandboxConfig = CoreConfig(
        clientID: "123", environment: .sandbox, merchantID: "sample-merchant_id")
    
    // NOTE: this can be empty, none of these values are encoded by the
    // PayPalCheckoutAnalyticsData.encode() method
    let checkoutAnalyticsData = PayPalCheckoutAnalyticsData()

    var http: MockHTTP!
    
    override func setUp() {
        super.setUp()
        http = MockHTTP(coreConfig: sandboxConfig)
    }
    
    func makeHTTPLogger(config: CoreConfig) -> HTTPLogger {
        return HTTPLogger(coreConfig: config, http: http)
    }
    
    func testSendEvent_placeholder() async throws {
        let sut = makeHTTPLogger(config: sandboxConfig)
        
        let checkoutAnalyticsData = PayPalCheckoutAnalyticsData()
        
        let analyticsEventData = AnalyticsEventData(
            environment: "sample-environment",
            eventName: "sample-event-name",
            clientID: "sample-client-id",
            merchantID: "sample-merchant-id",
            bnCode: "sample-bn-code",
            orderID: "sample-order-id",
            correlationID: "sample-correlation-id",
            setupToken: "sample-setup-token",
            buttonType: "sample-button-type",
            errorDescription: "sample-error-description",
            startTime: 123,
            endTime: 456,
            endpoint: "sample-endpoint",
            presentationType: "sample-presentation-type",
            flow: "sample-flow",
            checkoutAnalyticsData: PayPalCheckoutAnalyticsData()
        )
        http.stubHTTPResponse = HTTPResponse(status: 200, body: nil)
        
        _ = try await sut.sendEvent(with: analyticsEventData)
        
        let capturedRequest = try XCTUnwrap(http.capturedHTTPRequest)
        XCTAssertEqual(capturedRequest.method, .post)
    }
}
