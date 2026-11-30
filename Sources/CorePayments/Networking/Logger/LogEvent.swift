import Foundation

struct LogEvent {
    let level: LogLevel
    let event: String
    let payload: [String: Any]
    
    init(_ analyticsEventData: AnalyticsEventData) {
        self.level = .info
        self.event = analyticsEventData.eventName
        self.payload = [
            "app_id": analyticsEventData.appID
        ]
    }
}
