import Foundation

/// This class coordinates networking logic for sending log events.
class HTTPLogger: LoggerAPI {

    // MARK: - Private Properties

    private let coreConfig: CoreConfig
    private let http: HTTP
    private let dateProvider: DateProvider
    
    // MARK: - Initializer
    
    convenience init(coreConfig: CoreConfig) {
        let http = HTTP(coreConfig: coreConfig)
        self.init(coreConfig: coreConfig, http: http, dateProvider: SystemDateProvider.shared)
    }

    // for testing; this should not be used directly
    init(coreConfig: CoreConfig, http: HTTP, dateProvider: DateProvider) {
        self.coreConfig = coreConfig
        self.http = http
        self.dateProvider = dateProvider
    }
    
    func track(with data: AnalyticsEventData) async throws -> HTTPResponse {
        
//        type TransportData = {
//          meta: Record<string, unknown>;
//          events: Array<LogEvent>;
//          metrics: Array<LoggerNodeWebMetricPayload>;
//          tracking: Array<LogPayload>;
//        };
        
        
//        type LoggerNodeWebMetricPayload = {
//          metricNamespace: string;
//          metricEventName: string;
//          metricValue: number;
//          metricType: "counter" | "histogram";
//          dimensions?: Record<string, unknown>;
//        };
        
        
        let jsonObject: [String: Any] = [
            "tracking": [
                convertAnalyticsEventDataToDictionary(analyticsEventData: data)
            ]
        ]
        // TODO: consider throwing an SDK error instead of forwarding a raw error from
        // the JSONSerialization class
        let body = try JSONSerialization.data(withJSONObject: jsonObject)

        let headers: [HTTPHeader: String] = [
            .accept: "application/json",
            .contentType : "application/json"
        ]
        
        if let url = makeLoggerURL() {
            let httpRequest = HTTPRequest(headers: headers, method: .post, url: url, body: body)
            return try await http.performRequest(httpRequest)
        }
        
        throw NetworkingError.loggerURLInvalidError
    }
    
    private func makeLoggerURL() -> URL? {
        let baseURL: URL?
        switch coreConfig.environment {
        case .sandbox:
            baseURL = URL(string: "https://www.sandbox.paypal.com")
        case .live:
            baseURL = URL(string: "https://www.paypal.com")
        case .custom(_, _):
            // TODO: consider providing support for custom logger endpoints
            baseURL = nil
        }
        let href = "xoplatform/logger/api/logger?disableSetCookie=true"
        return URL(string: href, relativeTo: baseURL)
    }
    
    private func convertAnalyticsEventDataToDictionary(analyticsEventData data: AnalyticsEventData) -> [String: Any] {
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
            .timestamp: "\(dateProvider.nowInMilliseconds())",
            .url: data.url?.absoluteString,
            .userAction: data.userAction,
            .venmoInstalled: data.venmoInstalled
        ]

        return parameters.reduce(into: [:]) { result, parameter in
            if let value = parameter.value {
                result[parameter.key.rawValue] = value
            }
        }
    }
}
