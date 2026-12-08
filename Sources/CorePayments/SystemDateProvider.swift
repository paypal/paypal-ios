import Foundation

class SystemDateProvider: DateProvider {
    static let shared = SystemDateProvider()
    private init() {}
    
    func nowInMilliseconds() -> Int64 {
        return Int64(Date().timeIntervalSince1970 * 1000)
    }
}
