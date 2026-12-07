import Foundation

protocol DateProvider {
    func nowInMilliseconds() -> Int64
}
