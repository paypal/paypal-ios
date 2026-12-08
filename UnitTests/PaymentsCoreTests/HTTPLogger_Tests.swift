import Foundation
import XCTest
import CustomDump
@testable import TestShared
@testable import CorePayments

class HTTPLogger_Tests: XCTestCase {

    // MARK: - Fixtures
    let sandboxConfig = CoreConfig(
        clientID: "123", environment: .sandbox, merchantID: "sample-merchant_id")
    let liveConfig = CoreConfig(
        clientID: "456", environment: .live, merchantID: "sample-merchant_id")
    
    // NOTE: this can be empty, none of these values are encoded by the
    // PayPalCheckoutAnalyticsData.encode() method
    let checkoutAnalyticsData = PayPalCheckoutAnalyticsData()
    
    var http: MockHTTP!
    var dateProvider: MockDateProvider!

    override func setUp() {
        super.setUp()
        http = MockHTTP(coreConfig: sandboxConfig)
        dateProvider = MockDateProvider()
    }
    
    func makeHTTPLogger(config: CoreConfig) -> HTTPLogger {
        return HTTPLogger(coreConfig: config, http: http, dateProvider: dateProvider)
    }
    
    func testSendEvent_withSandboxConfig_configuresSandboxHTTPRequestProperly() async throws {
        let sut = makeHTTPLogger(config: sandboxConfig)
        let analyticsEventData = AnalyticsEventData(
            environment: "sample-environment",
            eventName: "sample-event-name",
            clientID: "sample-client-id",
            merchantID: "sample-merchant-id",
        )
        
        http.stubHTTPResponse = HTTPResponse(status: 200, body: nil)
        _ = try await sut.track(with: analyticsEventData)
        
        let capturedRequest = try XCTUnwrap(http.capturedHTTPRequest)
        XCTAssertEqual(capturedRequest.method, .post)
        
        let expectedHeaders: [HTTPHeader: String] = [
            .accept: "application/json",
            .contentType : "application/json"
        ]
        XCTAssertEqual(capturedRequest.headers, expectedHeaders)

        let expectedURL = URL(string: "https://www.sandbox.paypal.com/xoplatform/logger/api/logger?disableSetCookie=true")
        XCTAssertEqual(capturedRequest.url.absoluteString, expectedURL?.absoluteString)
    }
    
    func testSendEvent_withLiveConfig_configuresLiveHTTPRequestProperly() async throws {
        let sut = makeHTTPLogger(config: liveConfig)
        let analyticsEventData = AnalyticsEventData(
            environment: "sample-environment",
            eventName: "sample-event-name",
            clientID: "sample-client-id",
            merchantID: "sample-merchant-id",
        )
        
        http.stubHTTPResponse = HTTPResponse(status: 200, body: nil)
        _ = try await sut.track(with: analyticsEventData)
        
        let capturedRequest = try XCTUnwrap(http.capturedHTTPRequest)
        XCTAssertEqual(capturedRequest.method, .post)

        let expectedHeaders: [HTTPHeader: String] = [
            .accept: "application/json",
            .contentType : "application/json"
        ]
        XCTAssertEqual(capturedRequest.headers, expectedHeaders)

        let expectedURL = URL(string: "https://www.paypal.com/xoplatform/logger/api/logger?disableSetCookie=true")
        XCTAssertEqual(capturedRequest.url.absoluteString, expectedURL?.absoluteString)
    }
    
    func testSendEvent_sendsAllProperties() async throws {
        let sut = makeHTTPLogger(config: sandboxConfig)
        
        let checkoutAnalyticsData = PayPalCheckoutAnalyticsData()
        checkoutAnalyticsData.ineligibleReason = "sample-ineligible-reason"
        checkoutAnalyticsData.appSwitchEligible = true
        checkoutAnalyticsData.isCachedSession = true
        checkoutAnalyticsData.isVaultRequest = true
        checkoutAnalyticsData.paypalNativeAppInstalled = true
        checkoutAnalyticsData.shopperSessionExpiration = "sample-shopper-session-expiration"
        checkoutAnalyticsData.shopperSessionID = "sample-shopper-session-id"
        checkoutAnalyticsData.userAction = "sample-user-action"
        checkoutAnalyticsData.venmoInstalled = true
        checkoutAnalyticsData.cancelAppURL = URL(string: "/sample/cancel/app/url")
        checkoutAnalyticsData.returnAppURL = URL(string: "/sample/return/app/url")
        checkoutAnalyticsData.fallbackUrl = "/sample/fallback/url"
        checkoutAnalyticsData.fallbackSchemeURL = URL(string: "/sample/fallback/scheme/url")
        checkoutAnalyticsData.url = URL(string: "/sample/url")

        let deviceData = DeviceData(
            appID: "sample-app-id",
            appName: "sample-app-name",
            merchantAppVersion: "sample-merchant-app-version",
            clientSDKVersion: "1.2.3",
            clientOS: "SampleOS 1.2.3",
            packageManager: "sample-package-manager",
            isSimulator: true,
            deviceModel: "Sample Device 456"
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
            endpoint: "/sample/endpoint",
            presentationType: "sample-presentation-type",
            flow: "sample-flow",
            checkoutAnalyticsData: checkoutAnalyticsData,
            deviceData: deviceData
        )
        http.stubHTTPResponse = HTTPResponse(status: 200, body: nil)
        
        dateProvider.stubNow(withValue: 123456789)
        _ = try await sut.track(with: analyticsEventData)
        
        let capturedRequest = try XCTUnwrap(http.capturedHTTPRequest)
        XCTAssertEqual(capturedRequest.method, .post)
        
        let actualBody = try XCTUnwrap(capturedRequest.body)
        let expectedBody = """
            {
               "tracking": [
                    {
                         "app_id": "sample-app-id",
                         "app_name": "sample-app-name",
                         "app_switch_eligible": true,
                         "bn_code": "sample-bn-code",
                         "button_type": "sample-button-type",
                         "cancel_app_url": "/sample/cancel/app/url",
                         "partner_client_id": "sample-client-id",
                         "client_os": "SampleOS 1.2.3",
                         "c_sdk_ver": "1.2.3",
                         "comp": "ppcpclientsdk",
                         "correlation_id": "sample-correlation-id",
                         "device_manufacturer": "Apple",
                         "mobile_device_model": "Sample Device 456",
                         "endpoint": "/sample/endpoint",
                         "end_time": 456,
                         "merchant_sdk_env": "sample-environment",
                         "error_desc": "sample-error-description",
                         "event_name": "sample-event-name",
                         "event_source": "mobile-native",
                         "fallback_scheme_url": "/sample/fallback/scheme/url",
                         "fallback_url": "/sample/fallback/url",
                         "flow": "sample-flow",
                         "ineligible_reason": "sample-ineligible-reason",
                         "is_cached_session": true,
                         "is_simulator": true,
                         "is_vault": true,
                         "mapv": "sample-merchant-app-version",
                         "merchant_id": "sample-merchant-id",
                         "order_id": "sample-order-id",
                         "ios_package_manager": "sample-package-manager",
                         "paypal_installed": true,
                         "platform": "iOS",
                         "presentation_type": "sample-presentation-type",
                         "return_app_url": "/sample/return/app/url",
                         "vault_setup_token": "sample-setup-token",
                         "shopper_session_expiration": "sample-shopper-session-expiration",
                         "shopper_session_id": "sample-shopper-session-id",
                         "start_time": 123,
                         "tenant_name": "PayPal",
                         "t": "123456789",
                         "url": "/sample/url",
                         "user_action": "sample-user-action",
                         "venmo_installed": true
                    }
                ]
            }
        """
        expectNoDifference(parseJSON(actualBody), parseJSON(expectedBody))
    }
    
    func testSendEvent_omitsOptionalPropertiesWhenTheyAreNotPresent() async throws {
        let sut = makeHTTPLogger(config: sandboxConfig)
        
        let checkoutAnalyticsData = PayPalCheckoutAnalyticsData()

        let deviceData = DeviceData(
            appID: "sample-app-id",
            appName: "sample-app-name",
            merchantAppVersion: "sample-merchant-app-version",
            clientSDKVersion: "1.2.3",
            clientOS: "SampleOS 1.2.3",
            packageManager: "sample-package-manager",
            isSimulator: true,
            deviceModel: "Sample Device 456"
        )
        
        let analyticsEventData = AnalyticsEventData(
            environment: "sample-environment",
            eventName: "sample-event-name",
            clientID: "sample-client-id",
            merchantID: "sample-merchant-id",
            checkoutAnalyticsData: checkoutAnalyticsData,
            deviceData: deviceData
        )

        http.stubHTTPResponse = HTTPResponse(status: 200, body: nil)
        
        dateProvider.stubNow(withValue: 123456789)
        _ = try await sut.track(with: analyticsEventData)
        
        let capturedRequest = try XCTUnwrap(http.capturedHTTPRequest)
        XCTAssertEqual(capturedRequest.method, .post)
        
        let actualBody = try XCTUnwrap(capturedRequest.body)
        let expectedBody = """
            {
               "tracking": [
                    {
                         "app_id": "sample-app-id",
                         "app_name": "sample-app-name",
                         "partner_client_id": "sample-client-id",
                         "client_os": "SampleOS 1.2.3",
                         "c_sdk_ver": "1.2.3",
                         "comp": "ppcpclientsdk",
                         "device_manufacturer": "Apple",
                         "mobile_device_model": "Sample Device 456",
                         "merchant_sdk_env": "sample-environment",
                         "event_name": "sample-event-name",
                         "event_source": "mobile-native",
                         "is_simulator": true,
                         "mapv": "sample-merchant-app-version",
                         "merchant_id": "sample-merchant-id",
                         "ios_package_manager": "sample-package-manager",
                         "platform": "iOS",
                         "tenant_name": "PayPal",
                         "t": "123456789",
                    }
                ]
            }
        """
        expectNoDifference(parseJSON(actualBody), parseJSON(expectedBody))
    }
    
    func testSendEvent_whenSuccess_bubblesHTTPResponse() async throws {
        let sut = makeHTTPLogger(config: liveConfig)
        let analyticsEventData = AnalyticsEventData(
            environment: "sample-environment",
            eventName: "sample-event-name",
            clientID: "sample-client-id",
            merchantID: "sample-merchant-id",
        )
        
        let stubHTTPResponse = HTTPResponse(status: 200, body: nil)
        http.stubHTTPResponse = stubHTTPResponse
        let httpResponse = try await sut.track(with: analyticsEventData)
        XCTAssertEqual(httpResponse, stubHTTPResponse)
    }
    
    func testSendEvent_whenError_bubblesNetworkingClientErrorThrow() async throws {
        http.stubHTTPError = CoreSDKError(code: 0, domain: "", errorDescription: "Fake error from NetworkingClient")
        
        do {
            let sut = makeHTTPLogger(config: liveConfig)
            let analyticsEventData = AnalyticsEventData(
                environment: "sample-environment",
                eventName: "sample-event-name",
                clientID: "sample-client-id",
                merchantID: "sample-merchant-id",
            )
            _ = try await sut.track(with: analyticsEventData)
            XCTFail("Expected an error to be thrown.")
        } catch {
            let error = error as NSError
            XCTAssertEqual(error.localizedDescription, "Fake error from NetworkingClient")
        }
    }
}

fileprivate func parseJSON(_ jsonData: Data) -> AnyHashable {
    return try! JSONSerialization.jsonObject(with: jsonData) as! AnyHashable
}

fileprivate func parseJSON(_ jsonString: String) -> AnyHashable {
    let jsonData = jsonString.data(using: .utf8)!
    return parseJSON(jsonData)
}
