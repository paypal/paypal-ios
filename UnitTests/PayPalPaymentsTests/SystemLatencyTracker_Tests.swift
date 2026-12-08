import XCTest
@testable import CorePayments
@testable import PayPalPayments
@testable import TestShared

class SystemLatencyTracker_Tests: XCTestCase {

    // MARK: - Helpers

    var config: CoreConfig!
    var logger: MockLoggerAPI!
    var analyticsService: AnalyticsService!
    var sut: SystemLatencyTracker!

    // MARK: - Setup

    override func setUp() {
        super.setUp()
        config = CoreConfig(clientID: "testClientID", environment: .sandbox, merchantID: "testMerchantID")
        logger = MockLoggerAPI()
        analyticsService = AnalyticsService(
            coreConfig: config,
            orderID: "test-order-id",
            logger: logger
        )
        sut = SystemLatencyTracker()
    }

    // MARK: - send(...)

    func testSend_withoutBegin_doesNotEmit() {
        sut.send(presentationType: .browser, using: analyticsService, checkoutAnalyticsData: nil)

        XCTAssertEqual(logger.numTrackWithDataInvocations, 0)
        XCTAssertNil(logger.capturedAnalyticsEventData)
    }

    func testSend_afterBegin_emitsEventWithParameters() async {
        let expectation = expectation(description: "system-latency event sent")
        logger.onTrackWithDataCalled = { expectation.fulfill() }

        sut.begin(flow: .checkout)
        // Use `.appSwitch` so the event dispatches via the background-protected (awaited, `.utility`) path.
        // The default `.background` fire-and-forget QoS is deferred indefinitely on loaded CI and can't be
        // observed deterministically within a timeout.
        sut.send(presentationType: .appSwitch, using: analyticsService, checkoutAnalyticsData: nil)

        await fulfillment(of: [expectation], timeout: 10.0)

        let captured = logger.capturedAnalyticsEventData
        XCTAssertEqual(captured?.eventName, "paypal-payments:system-latency")
        XCTAssertEqual(captured?.presentationType, "app-switch")
        XCTAssertEqual(captured?.flow, "checkout")
        let startTime = try? XCTUnwrap(captured?.startTime)
        let endTime = try? XCTUnwrap(captured?.endTime)
        XCTAssertNotNil(startTime)
        XCTAssertNotNil(endTime)
        if let startTime, let endTime {
            XCTAssertGreaterThanOrEqual(endTime, startTime)
        }
    }

    func testSend_calledTwiceAfterSingleBegin_emitsOnce() async {
        let expectation = expectation(description: "system-latency event sent once")
        logger.onTrackWithDataCalled = { expectation.fulfill() }

        sut.begin(flow: .vault)
        sut.send(presentationType: .appSwitch, using: analyticsService, checkoutAnalyticsData: nil)
        // Second call in the same flow must be a no-op (measurement already consumed).
        sut.send(presentationType: .browser, using: analyticsService, checkoutAnalyticsData: nil)

        await fulfillment(of: [expectation], timeout: 10.0)

        XCTAssertEqual(logger.numTrackWithDataInvocations, 1)
        XCTAssertEqual(logger.capturedAnalyticsEventData?.presentationType, "app-switch")
        XCTAssertEqual(logger.capturedAnalyticsEventData?.flow, "vault")
    }

    func testReset_afterBegin_preventsEmit() {
        sut.begin(flow: .checkout)
        sut.reset()
        sut.send(presentationType: .browser, using: analyticsService, checkoutAnalyticsData: nil)

        XCTAssertEqual(logger.numTrackWithDataInvocations, 0)
        XCTAssertNil(logger.capturedAnalyticsEventData)
    }
}
