import XCTest
@testable import CorePayments

final class DeviceData_Tests: XCTestCase {

    let sut = DeviceData.shared
    
    func testAppID() {
        XCTAssertEqual(sut.appID, "com.apple.dt.xctest.tool")
    }

    func testAppName() {
        XCTAssertEqual(sut.appName, "xctest")
    }

    func testMerchantAppVersion() throws {
        throw XCTSkip("This can't be tested at the moment because we cannot specify the bundle version number within test targets")
    }

    func testClientSDKVersion() {
        XCTAssertTrue(sut.clientSDKVersion.matches("^\\d+\\.\\d+\\.\\d+(-[0-9a-zA-Z-]+)?$"))
    }

    func testClientOS() {
        XCTAssertTrue(sut.clientOS.matches("iOS \\d+\\.\\d+|iPadOS \\d+\\.\\d+"))
    }

    func testPackageManager() {
        // NOTE: this isn't a very good test because this value is dependent on a build macro, so it will always be static in our CI
        XCTAssertTrue(sut.packageManager.matches("Carthage or Other|CocoaPods|Swift Package Manager"))
    }

    func testIsSimulator() {
        XCTAssertTrue(sut.isSimulator)
    }

    func testDeviceModel() throws {
        throw XCTSkip("Historically this property has not been tested.")
    }
}
