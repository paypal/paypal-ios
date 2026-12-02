
# PayPal iOS SDK Release Notes

## unreleased

* PayPalPayments
  * Fix cancel detection for PayPal checkout and vault app-switch returns when the merchant's cancel URL path does not contain "cancel"; `handleReturnURL(_:)` now matches the returned URL against the configured `cancelAppURL`

## 3.2.0 (2026-11-02)

* VenmoPayments (New Module)
  * Add `VenmoClient` with `start(orderID:completion:)` and `start(orderID:) async throws` for Venmo checkout; opens the Venmo app when installed, otherwise Safari
  * Add `handleReturnURL(_:)` for processing the return URL from Venmo
  * Add `VenmoCheckoutResult` with `orderID` and `payerID` properties
  * Add `VenmoError` with error codes for URL errors, malformed results, and cancellation
  * Add `VenmoError.isCheckoutCanceled(_:)` helper to distinguish user cancellation

## 3.1.1 (2026-10-08)

* PayPal
  * Internal Send `bnCode` within `ShopperSessionExperimentationContext` internally.

## 3.1.0 (2026-08-28)

* All Modules
  * **Breaking:** Bump minimum iOS version from 14 to 16.
* FraudProtection
  * Migrate SDK to use new PPRiskMagnes Swift Package
  * Remove PPRiskManges.xcframework from project
* PayPalPayments
  * **Breaking:** Rename the `PayPalWebPayments` module to `PayPalPayments` — update `import PayPalWebPayments` to `import PayPalPayments`
  * **Breaking:** Rename `PayPalWebCheckoutClient` to `PayPalClient`
  * **Breaking:** Rename `PayPalWebCheckoutResult` to `PayPalCheckoutResult`
  * **Breaking:** Rename `PayPalWebCheckoutFundingSource` to `PayPalCheckoutFundingSource`
  * Add `PayPalClient.createPayPalSession(sessionType, userIdentity, urlConfig, userAction)` — establishes a shopper session that must be created prior to calling `start()` or `vault()`
  * Add `PayPalSessionType` enum (`.checkout`, `.vaultWithoutPurchase`) — replaces `PayPalFlowType` and expresses the caller's intent, independent of the underlying token/query-parameter representation
  * Add `PayPalClient.start(orderId, completion)` method — requires a prior call to `createPayPalSession()`
  * Add `PayPalClient.vault(setupTokenId, completion)` method — requires a prior call to `createPayPalSession()`
  * Add `PayPalPhoneNumber` type and update `PayPalUserIdentity(email:phone:)` to accept a structured `PayPalPhoneNumber` (country code + national number) instead of a `String`
  * Fix `start()` and `vault()` silently ignoring `updateClientConfig` failures — errors are now surfaced to the completion handler and reported via analytics instead of proceeding with a stale client config
  * **Breaking:** Remove `PayPalClient.start(request, completion)` and `start(request)` — use `createPayPalSession()` followed by `start(orderId, completion)` instead
  * **Breaking:** Remove `PayPalClient.vault(request, completion)` and `vault(request)` — use `createPayPalSession()` followed by `vault(setupTokenID, completion)` instead
  * **Breaking:** Remove `PayPalWebCheckoutRequest` and `PayPalVaultRequest` types (used only by the removed APIs)
  * Fix `createPayPalSession()` sending a hardcoded `PAY` payment type in the shopper session experimentation context regardless of the caller's `userAction` — now correctly passes `CONTINUE`, `PAY`, or `COMMIT` based on `userAction`
* CorePayments
  * **Breaking:** `CoreConfig` requires a `merchantID` parameter; optional `bnCode` parameter added. See the [v3 Migration Guide](v3_MIGRATION_GUIDE.md) for details.
  * **Breaking:** Remove `PatchCCOWithAppSwitchEligibility` (and its `AppSwitchEligibility` response type) and the `ExternalTokenKind` constants — the legacy PatchCCO app-switch-eligibility path is no longer used
  * **Breaking:** Rename `Environment` to `CoreEnvironment`
  * Improve error messages for non-JSON/unstructured error responses to include the HTTP status, request URL, and raw response body
  * **Deprecated:** `UIApplication.isPayPalAppInstalled()` has been removed

## ~3.0.0 (2026-08-19)~

This version is no longer supported. Please use version 3.1.0 instead.

## 2.0.1 (2025-11-03)

* PayPalWebPayments
  * Update `PayPalWebCheckoutClient.start()` to recognize `cancel` opType in the deep link urls (fixes #361)
  * Update `PayPalWebCheckoutClient.vault()` to recognize `cancel` path in deep link urls (fixes #361)
  
## 2.0.0 (2025-03-18)
* Breaking Changes
  * PayPalNativePayments
    * Remove entire PayPalNativePayments module
  * PayPalWebPayments
    * Replace delegate pattern with completion handlers and Swift concurrency
        * Remove `PayPalWebCheckoutDelegate` and `PayPalVaultDelegate`
        * Remove `start(request:)` method that uses delegate callbacks
        * Remove `vault(vaultRequest:)` method that uses delegate callbacks
        * Add `start(request:completion(PayPalWebCheckoutResult?, CoreSDKError?) -> Void)` to `PayPalWebCheckoutClient`
        * Add `vault(vaultRequest:completion(PayPalVaultResult?, CoreSDKError?) -> Void)` to `PayPalWebCheckoutClient`
        * Add `start(request:) async throws -> PayPalCheckoutResult`
        * Add `vault(vaultRequest:) async throws -> PayPalVaultResult`
    * Update completion handler types to use `Result` instead of optional tuples
      * Change `start` completion from `(PayPalWebCheckoutResult?, CoreSDKError?)` to `Result<PayPalWebCheckoutResult, CoreSDKError>`
      * Change `vault` completion from `(PayPalVaultResult?, CoreSDKError?)` to `Result<PayPalVaultResult, CoreSDKError>`
  * CardPayments
    * Replace delegate pattern with completion handlers and Swift concurrency
      * Remove `CardDelegate` and `CardVaultDelegate`
      * Remove `approveOrder(request:)` method that uses delegate callbacks
      * Remove `vault(vaultRequest:)` method that uses delegate callbacks
      * Add `approveOrder(request:completion:(CardResult?, CoreSDKError?) -> Void)` to `CardClient`
      * Add `vault(request:completion:(CardVaultResult?, CoreSDKError?) -> Void)` to `CardClient`
      * Add `approveOrder(request:) async throws -> CardResult`
      * Add `vault(vaultRequest:) async throws -> CardVaultResult`   
    * Update completion handler types to use `Result` instead of optional tuples
      * Change `approveOrder` completion from `(CardResult?, CoreSDKError?)` to `Result<CardResult, CoreSDKError>`
      * Change `vault` completion from `(CardVaultResult?, CoreSDKError?)` to `Result<CardVaultResult, CoreSDKError>`
* CorePayments
  * Make `CoreSDKError` conform to Equatable
  * Rename `NetworkingClientError` to `NetworkingError`
  * Make `NetworkingError` enum and static constants public
* CardPayments
  * Make `CardError` enum and static constants public
  * Rename `CardClientError` to `CardError`
    * Add `threeDSecureCanceledError` to `CardError`
    * Add public static function `isThreeDSecureCanceled(Error)` to `CardError` to distinguish cancellation error from threeDSecure verification
    * Make `CardError` public to expose cancellation error handling helper
* PayPalWebPayments
  * Rename `PayPalWebCheckoutClientError` to `PayPalError`
  * Add `.checkoutCanceledError` and `vaultCanceledError` to `PayPalError`
  * Add public static functions `isCheckoutCanceled(Error)` and `isVaultCanceled(Error)` to `PayPalError` to distinguish cancellation errors in PayPal flows. 
  * Make `PayPalError` public to expose cancellation error handling helpers
  * Make `PayPalError` enum and static constants public   
      
## 2.0.0-beta2 (2024-12-11)
* CorePayments
  * Make `CoreSDKError` conform to Equatable
  * Rename `NetworkingClientError` to `NetworkingError`
  * Make `NetworkingError` enum and static constants public
* CardPayments
  * Make `CardError` enum and static constants public
* PayPalPayments
  * Make `PayPalError` enum and static constants public

## 2.0.0-beta1 (2024-11-20)
* Breaking Changes
  * PayPalNativePayments
    * Remove entire PayPalNativePayments module
  * PayPalWebPayments
    * Replace delegate pattern with completion handlers and Swift concurrency
      * Remove `PayPalWebCheckoutDelegate` and `PayPalVaultDelegate`
      * Remove `start(request:)` method that uses delegate callbacks
      * Remove `vault(vaultRequest:)` method that uses delegate callbacks
      * Add `start(request:completion(PayPalWebCheckoutResult?, CoreSDKError?) -> Void)` to `PayPalWebCheckoutClient`
      * Add `vault(vaultRequest:completion(PayPalVaultResult?, CoreSDKError?) -> Void)` to `PayPalWebCheckoutClient`
      * Add `start(request:) async throws -> PayPalCheckoutResult`
      * Add `vault(vaultRequest:) async throws -> PayPalVaultResult`
  * CardPayments
    * Replace delegate pattern with completion handlers and Swift concurrency
      * Remove `CardDelegate` and `CardVaultDelegate`
      * Remove `approveOrder(request:)` method that uses delegate callbacks
      * Remove `vault(vaultRequest:)` method that uses delegate callbacks
      * Add `approveOrder(request:completion:(CardResult?, CoreSDKError?) -> Void)` to `CardClient`
      * Add `vault(request:completion:(CardVaultResult?, CoreSDKError?) -> Void)` to `CardClient`
      * Add `approveOrder(request:) async throws -> CardResult`
      * Add `vault(vaultRequest:) async throws -> CardVaultResult`   
* PayPalWebPayments
  * Rename `PayPalWebCheckoutClientError` to `PayPalError`
  * Add `.checkoutCanceledError` and `vaultCanceledError` to `PayPalError`
  * Add public static functions `isCheckoutCanceled(Error)` and `isVaultCanceled(Error)` to `PayPalError` to distinguish cancellation errors in PayPal flows. 
  * Make `PayPalError` public to expose cancellation error handling helpers
* CardPayments
  * Rename `CardClientError` to `CardError`
  * Add `threeDSecureCanceledError` to `CardError`
  * Add public static function `isThreeDSecureCanceled(Error)` to `CardError` to distinguish cancellation error from threeDSecure verification
  * Make `CardError` public to expose cancellation error handling helper

## 1.5.0 (2024-10-24)
* PayPalWebPayments
  * Deprecate `PayPalVaultRequest(url:setupTokenID:)`
  * Add `PayPalVaultRequest(setupTokenID:)`
* CorePayments
  * Bug fix for live graphQL url

## 1.4.0 (2024-07-09)
* PayPalNativePayments (DEPRECATED)  
  * **Note:** This module is deprecated and will be removed in a future version of the SDK
  * Add deprecated warning message to all public classes and methods

## 1.3.2 (2024-05-23)
* PaymentButtons
  * Add black boundary around white buttons

## 1.3.1 (2024-04-29)
* FraudProtection
  * Include `DeviceID` privacy term in `PrivacyInfo.xcprivacy` file
  
## 1.3.0 (2024-04-25)
* PayPalNativePayments
  * Bump `PayPalCheckout` to `1.3.0` with code signing & a privacy manifest file
* PaymentButtons
  * Resolve assets not rendering when importing via CocoaPods (fixes #267)

## 1.2.0 (2024-03-27)
* Bump to PPRiskMagnes v5.5.0 with code signing & a privacy manifest file
* Require Xcode 15.0+ and Swift 5.9+ (per [App Store requirements](https://developer.apple.com/news/?id=khzvxn8a))
* [Meets Apple's new Privacy Update requirements](https://developer.apple.com/news/?id=3d8a9yyh)
* PaymentButtons
  * Add `custom` case for `PaymentButtonEdges`
  * Support VoiceOver by adding button accessibility labels
  * Fixed frame alignment and width issue occuring in SwiftUI
  * Fixed button alignment and size bug in SwiftUI with `intrinsicContentSize`
    * The height cannot be set smaller than 38px or width shorter than 300px
  * Added analytics events
    * `payment-button:initialized` and `payment-button:tapped`
* CardPayments
  * Add `status` property to `CardVaultResult`
  * Add `didAttemptThreeDSecureAuthentication` property to `CardVaultResult`
  * Add `status` property to `CardResult`
  * Add `didAttemptThreeDSecureAuthentication` property to `CardResult`
  * Add `cardThreeDSecureDidCancel()` to `CardVaultDelegate`
  * Add `cardThreeDSecureWillLaunch()` to `CardVaultDelegate`
  * Add `cardThreeDSecureDidFinish()` to `CardVaultDelegate`
* PayPalWebPayments  
  * Add `PayPalVaultRequest` type for interacting with `vault` method
  * Add `vault(_:)` method to `PayPalWebCheckoutClient`
  * Add `PayPalVaultResult` type to return vault result
  * Add `PayPalVaultDelegate` to handle results from vault flow
  * Add `PayPalWebCheckoutClientError.paypalVaultResponseError` for missing or invalid response from vaulting

## 1.1.0 (2023-11-16)
* PayPalNativePayments
  * Bump `PayPalCheckout` to `1.2.0`
  * Update `PayPalNativeCheckoutRequest` initalizer to accept optional param `userAuthenticationEmail`
* CorePayments
  * Analytics
    * Update `component` from `ppcpmobilesdk` to `ppcpclientsdk`
    * Send `correlation_id`, when possible, in PayPal Native Checkout analytic events

## 1.0.0 (2023-10-02)
* Breaking Changes
  * Require Xcode 14.3+ and Swift 5.8+
* Update Package.swift to include `PayPalCheckout` via a binary target. This works around an SPM bug that included `PayPalCheckout` even for integrations that did not include the `PayPalNativePayments` module.

## 0.0.11 (2023-08-22)
* PayPalNativePayments
  * Bump `PayPalCheckout` to `1.1.0`
* CardPayments
  * Add `vault` method 
  * Add `CardVaultRequest` and `CardVaultResult` types for interacting with `vault` method
  * Add `CardVaultDelegate` protocol to receive success and failure results
  * Add `CardVaultDelegate` property to `CardClient`
* Breaking Changes
  * FraudProtection
    * Update `PayPalDataCollector` constructor to require a configuration instead of an environment
    * Remove `PayPalDataCollectorEnvironment` enum

## 0.0.10 (2023-08-14)
* PayPalNativePayments
  * Bump `PayPalCheckout` to `1.0.0`
* PaymentsCore
  * Allow `ASWebAuthenticationSession` used for PayPal Web & 3DS flows to share cookies with Safari (fixes #179)
  
## 0.0.9 (2023-06-23)
* Breaking Changes
  * CardPayments
    * Remove `status` property from `CardResult`
    * Remove `paymentSource` property from `CardResult`
  * CorePayments
    * CoreConfig instances must now be instantiated using a `clientID` instead of an `accessToken`

## 0.0.8 (2023-05-08)
* PayPalNativePayments
  * Add `PayPalNativePaysheetActions` to `PayPalNativeShippingDelegate.didShippingAddressChange()` and `PayPalNativeShippingDelegate.didShippingMethodChange()`
* Card
  * Rename `Card.init()` parameter from `cardHolderName` to `cardholderName`
  * Remove unnecessary `Card.expiry` property
* CorePayments
  * Send `orderID` instead of `sessionID` for analytics

## 0.0.7 (2023-03-28)
* PayPalNativePayments
  * Update `PayPalNativeCheckoutDelegate.paypal(_:didFinishWithResult:)` to use `PayPalNativeCheckoutResult` instead of `PayPalCheckout.Approval` type.
  * Update `PayPalNativeCheckoutClient.start(presentingViewController:createOrder)` to `PayPalNativeCheckoutClient.start(request:presentingViewController:)`
    * Require `PayPalNativeCheckoutRequest` param instead of `PayPalCheckout.CheckoutConfig.CreateOrderCallback`
  * Add `PayPalNativeShippingDelegate` as optional delegate on `PayPalNativeCheckoutClient`
    * Add `PayPalNativeShippingDelegate.didShippingAddressChange()`
    * Add `PayPalNativeShippingDelegate.didShippingMethodChange()`
    * Remove `PayPalNativeCheckoutDelegate.paypalDidShippingAddressChange()`
  * Update `PayPalNativeCheckoutDelegate.paypal(_:didFinishWithResult:)` to use `PayPalNativeCheckoutResult` instead of `PayPalCheckout.Approval` type.

## 0.0.6 (2023-02-21)
* Fix CocoaPods build error for Xcode 13

## 0.0.5 (2023-02-21)
* Rename `PaymentsCore` to `CorePayments`
* Rename `PayPalDataCollector` to `FraudProtection`
* Rename `PayPalNativeCheckout` to `PayPalNativePayments`
* Rename `PayPalWebCheckout` to `PayPalWebPayments`
* Rename `PayPalUI` to `PaymentButtons`
* Rename `Card` to `CardPayments`
* PayPalUI
    * Fix issue where label was not being shown
* Rename `Environment.production` enum case to `Environment.live`
* Send analytic events for `PayPalNativePayments`, `PayPalWebPayments`, and `CardPayments` flows

## 0.0.4 (2023-01-17)
* Card
  * Remove `ThreeDSecureRequest` from `CardRequest` and create URLs internally 
  * Update `CardRequest` to optionally pass `sca`
  * Remove step requiring `ASWebAuthenticationPresentationContextProviding` conformance
* PayPalWebCheckout
  * Remove step requiring `ASWebAuthenticationPresentationContextProviding` conformance
* PayPalUI
  * Fix assets not rendering when importing with Swift Package Manager and CocoaPods

## 0.0.3 (2022-11-03)
* PayPalNativeCheckout
    * Expose PayPalNativeCheckout through Swift Package Manager

## 0.0.2 (2022-11-03)
* PayPalUI
    * Fix fatal crash with iOS 16: `UIViewRepresentables must be value types`. Separate buttons into `UIKit` and `SwiftUI` implementations.
    
    | UIKit      | SwiftUI |
    | ----------- | ----------- |
    | PayPalButton      | PayPalButton.Representable       |
    | PayPalCreditButton   | PayPalCreditButton.Representable        |
    | PayPalPayLaterButton   | PayPalPayLaterButton.Representable        |
    
* PayPalNativeCheckout
    * Update to version 0.109.0 that fixes shipping callback bug
* Bump minimum supported deployment target to iOS 14+
* Require Xcode 14
    * Bump Swift Tools Version to 5.7 for CocoaPods & SPM

## 0.0.1 (2022-07-21)

* Card
  * Add `Address`
  * Add `Card`
  * Add `CardClient`
  * Add `CardRequest`
  * Add `CardResult`
  
* PayPalCheckout
  * Add `PayPalWebCheckout`
  
* PayPalUI
  * Add `PayPalButton` Button
  * Add `PayPalPayLater` Button
  * Add `PayPalCredit` Button

* PayPalDataCollector
  * Add `PayPalDataCollector`
  * Add `MagnesSDK`
