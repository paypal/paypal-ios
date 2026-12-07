import Foundation
import XCTest
@testable import TestShared
@testable import CorePayments

class HTTPLoggerAPI_Tests: XCTestCase {

    // MARK: - Fixtures
    let sandboxConfig = CoreConfig(
        clientID: "123", environment: .sandbox, merchantID: "sample-merchant_id")
    
    // NOTE: this can be empty, none of these values are encoded by the
    // PayPalCheckoutAnalyticsData.encode() method
    let checkoutAnalyticsData: PayPalCheckoutAnalyticsData()

    var sut: HTTPLogger!
    var http: MockHTTP!
    
    override func setUp() {
        super.setUp()
        http = MockHTTP(coreConfig: coreConfig)
    }

    func testSendEvent_placeholder() {
        sut = HTTPLogger(coreConfig: sandboxConfig, http: http)
        
        let checkoutAnalyticsData = PayPalCheckoutAnalyticsData(
            tokenType: .orderID,
            userIdentity: .init(existingPayPalSessionID: ""),
            urlConfig: PayPalURLConfig(returnAppURL: URL(), cancelAppURL: URL(), fallbackSchemeURL: URL()),
            userAction: PayPalUserAction()
        )
        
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
        http.stubHTTPResponse = HTTPResponse(status: 200)
        
        sut.sendEvent(with: analyticsEventData)
        
        let capturedRequest = XCTUnwrap(http.capturedHTTPRequest)
    }
}
