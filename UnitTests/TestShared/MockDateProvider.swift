@testable import CorePayments
import Foundation

class MockDateProvider: DateProvider {
    private var nowStub: Int64?
    
    func nowInMilliseconds() -> Int64 {
        return nowStub ?? -123
    }
    
    func stubNow(withValue value: Int64) {
        nowStub = value
    }
}
