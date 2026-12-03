import XCTest
import AuthenticationServices
@testable import CorePayments
@testable import PayPalPayments
@testable import TestShared

class PayPalClient_HandleReturnURL_Tests: XCTestCase {

    var config: CoreConfig!
    var mockWebAuthenticationSession: MockWebAuthenticationSession!
    var payPalClient: PayPalClient!
    var mockNetworkingClient: MockNetworkingClient!
    var mockClientConfigAPI: MockClientConfigAPI!
    var mockCreateShopperSessionAPI: MockCreateShopperSessionAPI!

    override func setUp() {
        super.setUp()
        config = CoreConfig(clientID: "testClientID", environment: .sandbox, merchantID: "testMerchantID")
        mockWebAuthenticationSession = MockWebAuthenticationSession()
        mockNetworkingClient = MockNetworkingClient(http: MockHTTP(coreConfig: config))
        mockClientConfigAPI = MockClientConfigAPI(coreConfig: config, networkingClient: mockNetworkingClient)
        mockCreateShopperSessionAPI = MockCreateShopperSessionAPI(coreConfig: config)

        payPalClient = PayPalClient(
            config: config,
            clientConfigAPI: mockClientConfigAPI,
            createShopperSessionAPI: mockCreateShopperSessionAPI,
            webAuthenticationSession: mockWebAuthenticationSession
        )
    }

    // MARK: - handleReturnURL tests

    func testHandleReturnURL_success_callsAppSwitchCompletionWithResult() {
        var received: Result<PayPalCheckoutResult, CoreSDKError>?
        payPalClient.appSwitchCompletion = { received = $0 }

        let url = URL(string:
            "https://appSwitchURL/success?token=ORDER123&PayerID=PAYER456&switch_initiated_time=1757431432185")!

        payPalClient.handleReturnURL(url)

        switch received {
        case .success(let result)?:
            XCTAssertEqual(result.orderID, "ORDER123")
            XCTAssertEqual(result.payerID, "PAYER456")
        default:
            XCTFail("Expected success with PayPalCheckoutResult")
        }

        XCTAssertNil(payPalClient.appSwitchCompletion)
    }

    func testHandleReturnURL_cancel_mapsToCheckoutCanceledError() {
        var received: Result<PayPalCheckoutResult, CoreSDKError>?
        payPalClient.appSwitchCompletion = { received = $0 }
        payPalClient.createPayPalSession(
            sessionType: .checkout,
            urlConfig: PayPalURLConfig(
                returnAppURL: URL(string: "myapp://paypal/return")!,
                cancelAppURL: URL(string: "https://appSwitchURL/cancel")!,
                fallbackSchemeURL: nil
            )
        )

        let url = URL(string:
            "https://appSwitchURL/cancel?token=ORDER123&PayerID=PAYER456&switch_initiated_time=1757431432185"
        )!

        payPalClient.handleReturnURL(url)

        if case .failure(let error)? = received {
            XCTAssertTrue(PayPalError.isCheckoutCanceled(error))
        } else {
            XCTFail("Expected cancellation error")
        }
        XCTAssertNil(payPalClient.appSwitchCompletion)
    }

    func testHandleReturnURL_cancelURLWithoutCancelInPath_mapsToCheckoutCanceledError() {
        var received: Result<PayPalCheckoutResult, CoreSDKError>?
        payPalClient.appSwitchCompletion = { received = $0 }
        payPalClient.createPayPalSession(
            sessionType: .checkout,
            urlConfig: PayPalURLConfig(
                returnAppURL: URL(string: "myapp://paypal/return")!,
                cancelAppURL: URL(string: "myapp://paypal/abort")!,
                fallbackSchemeURL: nil
            )
        )

        payPalClient.handleReturnURL(URL(string: "myapp://paypal/abort?token=ORDER123")!)

        if case .failure(let error)? = received {
            XCTAssertTrue(PayPalError.isCheckoutCanceled(error))
        } else {
            XCTFail("Expected cancellation error")
        }
    }

    func testHandleReturnURL_pathContainsCancelButDoesNotMatchConfig_isNotCanceled() {
        var received: Result<PayPalCheckoutResult, CoreSDKError>?
        payPalClient.appSwitchCompletion = { received = $0 }
        payPalClient.createPayPalSession(
            sessionType: .checkout,
            urlConfig: PayPalURLConfig(
                returnAppURL: URL(string: "myapp://paypal/return")!,
                cancelAppURL: URL(string: "myapp://paypal/abort")!,
                fallbackSchemeURL: nil
            )
        )

        payPalClient.handleReturnURL(
            URL(string: "myapp://paypal/cancel-success?token=ORDER123&PayerID=PAYER456")!
        )

        if case .success(let result)? = received {
            XCTAssertEqual(result.orderID, "ORDER123")
        } else {
            XCTFail("Expected success")
        }
    }

    func testHandleReturnURL_successPathMissingPayerID_isMalformedResultError() {
        var received: Result<PayPalCheckoutResult, CoreSDKError>?
        payPalClient.appSwitchCompletion = { received = $0 }

        // Missing PayerID
        let url = URL(string:
            "https://appSwitchURL/success?token=ORDER123&switch_initiated_time=1757431432185"
        )!

        payPalClient.handleReturnURL(url)

        if case .failure(let error)? = received {
            XCTAssertEqual(error.code, PayPalError.malformedResultError.code)
            XCTAssertEqual(error.domain, PayPalError.domain)
        } else {
            XCTFail("Expected malformedResultError")
        }
        XCTAssertNil(payPalClient.appSwitchCompletion)
    }

    func testHandleReturnURL_successPathIncorrectPayerIdFormat_isMalformedResultError() {
        var received: Result<PayPalCheckoutResult, CoreSDKError>?
        payPalClient.appSwitchCompletion = { received = $0 }

        // Should be PayerID
        let url = URL(string:
            "https://appSwitchURL/success?token=ORDER123&PayerId=PAYER456&switch_initiated_time=1757431432185"
        )!

        payPalClient.handleReturnURL(url)

        if case .failure(let error)? = received {
            XCTAssertEqual(error.code, PayPalError.malformedResultError.code)
            XCTAssertEqual(error.domain, PayPalError.domain)
        } else {
            XCTFail("Expected malformedResultError")
        }
        XCTAssertNil(payPalClient.appSwitchCompletion)
    }

    func testHandleReturnURL_successPathIncorrectPayeridFormat_isMalformedResultError() {
        var received: Result<PayPalCheckoutResult, CoreSDKError>?
        payPalClient.appSwitchCompletion = { received = $0 }

        // Should be PayerID
        let url = URL(string:
            "https://appSwitchURL/success?token=ORDER123&Payer_id=PAYER456&switch_initiated_time=1757431432185"
        )!

        payPalClient.handleReturnURL(url)

        if case .failure(let error)? = received {
            XCTAssertEqual(error.code, PayPalError.malformedResultError.code)
            XCTAssertEqual(error.domain, PayPalError.domain)
        } else {
            XCTFail("Expected malformedResultError")
        }
        XCTAssertNil(payPalClient.appSwitchCompletion)
    }

    func testHandleReturnURL__onlyCompletesOnce() {
        var completionCount = 0
        payPalClient.appSwitchCompletion = { _ in completionCount += 1 }

        let url = URL(string:
            "https://appSwitchURL/success?token=ORDER123&PayerID=PAYER456&switch_initiated_time=1757431432185"
        )!

        payPalClient.handleReturnURL(url)
        // Second call should do nothing because appSwitchCompletion was cleared
        payPalClient.handleReturnURL(url)

        XCTAssertEqual(completionCount, 1, "Completion should be called exactly once")
        XCTAssertNil(payPalClient.appSwitchCompletion)
    }

    func testHandleReturnURL_success_callsVaultAppSwitchCompletionWithResult() {
        var received: Result<PayPalVaultResult, CoreSDKError>?
        payPalClient.vaultAppSwitchCompletion = { received = $0 }

        let url = URL(string:
            "https://appSwitchURL/success?approval_token_id=345&approval_session_id=12345&PayerID=PAYER456&switch_initiated_time=1757431432185")!

        payPalClient.handleReturnURL(url)

        switch received {
        case .success(let result)?:
            XCTAssertEqual(result.approvalSessionID, "12345")
            XCTAssertEqual(result.tokenID, "345")
        default:
            XCTFail("Expected success with PayPalVaultResult")
        }

        XCTAssertNil(payPalClient.vaultAppSwitchCompletion)
    }

    func testHandleReturnURL_cancel_mapsToVaultCheckoutCanceledError() {
        var received: Result<PayPalVaultResult, CoreSDKError>?
        payPalClient.vaultAppSwitchCompletion = { received = $0 }
        payPalClient.createPayPalSession(
            sessionType: .checkout,
            urlConfig: PayPalURLConfig(
                returnAppURL: URL(string: "myapp://paypal/return")!,
                cancelAppURL: URL(string: "https://appSwitchURL/cancel")!,
                fallbackSchemeURL: nil
            )
        )

        let url = URL(string:
            "https://appSwitchURL/cancel?approval_token_id=345&approval_session_id=12345&PayerID=PAYER456&switch_initiated_time=1757431432185"
        )!

        payPalClient.handleReturnURL(url)

        if case .failure(let error)? = received {
            XCTAssertTrue(PayPalError.isVaultCanceled(error))
        } else {
            XCTFail("Expected cancellation error")
        }
        XCTAssertNil(payPalClient.vaultAppSwitchCompletion)
    }

    func testHandleReturnURL_successPathMissingTokenID_isMalformedResultError() {
        var received: Result<PayPalCheckoutResult, CoreSDKError>?
        payPalClient.appSwitchCompletion = { received = $0 }

        // Missing token
        let url = URL(string:
            "https://appSwitchURL/success?approval_session_id=12345&PayerID=PAYER456&switch_initiated_time=1757431432185"
        )!

        payPalClient.handleReturnURL(url)

        if case .failure(let error)? = received {
            XCTAssertEqual(error.code, PayPalError.malformedResultError.code)
            XCTAssertEqual(error.domain, PayPalError.domain)
        } else {
            XCTFail("Expected malformedResultError")
        }
        XCTAssertNil(payPalClient.appSwitchCompletion)
    }


    func testHandleReturnURL_successPathMissingApprovalSessionID_isMalformedResultError() {
        var received: Result<PayPalCheckoutResult, CoreSDKError>?
        payPalClient.appSwitchCompletion = { received = $0 }

        // Missing token
        let url = URL(string:
            "https://appSwitchURL/success?PayerID=PAYER456&switch_initiated_time=1757431432185"
        )!

        payPalClient.handleReturnURL(url)

        if case .failure(let error)? = received {
            XCTAssertEqual(error.code, PayPalError.malformedResultError.code)
            XCTAssertEqual(error.domain, PayPalError.domain)
        } else {
            XCTFail("Expected malformedResultError")
        }
        XCTAssertNil(payPalClient.appSwitchCompletion)
    }

    func testHandleReturnURL_onlyCompletesOnce_forVault() {
        var completionCount = 0
        payPalClient.vaultAppSwitchCompletion = { _ in completionCount += 1 }

        let url = URL(string:
            "https://appSwitchURL/success?approval_token_id=345&approval_session_id=12345&PayerID=PAYER456&switch_initiated_time=1757431432185"
        )!

        payPalClient.handleReturnURL(url)
        // Second call should do nothing because vaultAppSwitchCompletion was cleared
        payPalClient.handleReturnURL(url)

        XCTAssertEqual(completionCount, 1, "Completion should be called exactly once")
        XCTAssertNil(payPalClient.vaultAppSwitchCompletion)
    }
}
