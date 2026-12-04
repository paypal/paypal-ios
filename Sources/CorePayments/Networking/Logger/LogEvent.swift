import Foundation

struct LogEvent {
    let level: LogLevel
    let event: String
    let payload: [String: Any]

    init(_ data: AnalyticsEventData) {
        self.level = .info
        self.event = data.eventName

        // Optional values are only included when present, since JSONSerialization can't serialize nil.
        // URLs are converted to strings for the same reason.
        let parameters: [AnalyticsEventData.EventParameterKeys : Any?] = [
            .appID: data.appID,
            .appName: data.appName,
            .appSwitchEligible: data.appSwitchEligible,
            .bnCode: data.bnCode,
            .buttonType: data.buttonType,
            .cancelAppURL: data.cancelAppURL?.absoluteString,
            .clientID: data.clientID,
            .clientOS: data.clientOS,
            .clientSDKVersion: data.clientSDKVersion,
            .component: data.component,
            .correlationID: data.correlationID,
            .deviceManufacturer: data.deviceManufacturer,
            .deviceModel: data.deviceModel,
            .endpoint: data.endpoint,
            .endTime: data.endTime,
            .environment: data.environment,
            .errorDescription: data.errorDescription,
            .eventName: data.eventName,
            .eventSource: data.eventSource,
            .fallbackSchemeURL: data.fallbackSchemeURL?.absoluteString,
            .fallbackUrl: data.fallbackUrl,
            .flow: data.flow,
            .ineligibleReason: data.ineligibleReason,
            .isCachedSession: data.isCachedSession,
            .isSimulator: data.isSimulator,
            .isVaultRequest: data.isVaultRequest,
            .merchantAppVersion: data.merchantAppVersion,
            .merchantID: data.merchantID,
            .orderID: data.orderID,
            .packageManager: data.packageManager,
            .paypalNativeAppInstalled: data.paypalNativeAppInstalled,
            .platform: data.platform,
            .presentationType: data.presentationType,
            .returnAppURL: data.returnAppURL?.absoluteString,
            .setupToken: data.setupToken,
            .shopperSessionExpiration: data.shopperSessionExpiration,
            .shopperSessionId: data.shopperSessionId,
            .startTime: data.startTime,
            .tenantName: data.tenantName,
            .timestamp: data.timestamp,
            .url: data.url?.absoluteString,
            .userAction: data.userAction,
            .venmoInstalled: data.venmoInstalled
        ]

        self.payload = parameters.reduce(into: [:]) { result, parameter in
            if let value = parameter.value {
                result[parameter.key.rawValue] = value
            }
        }
    }
}
