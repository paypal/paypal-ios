import UIKit

struct DeviceData {
    
    static let shared = DeviceData(
        appID: Bundle.main.infoDictionary?[kCFBundleIdentifierKey as String] as? String ?? "N/A",
        appName: Bundle.main.infoDictionary?[kCFBundleNameKey as String] as? String ?? "N/A",
        merchantAppVersion: Bundle.main.infoDictionary?[kCFBundleVersionKey as String] as? String ?? "N/A",
        clientSDKVersion: PayPalCoreConstants.payPalSDKVersion,
        clientOS: UIDevice.current.systemName + " " + UIDevice.current.systemVersion,
        packageManager: {
        #if COCOAPODS
            "CocoaPods"
        #elseif SWIFT_PACKAGE
            "Swift Package Manager"
        #else
            "Carthage or Other"
        #endif
        }(),
        isSimulator: {
            #if targetEnvironment(simulator)
                true
            #else
                false
            #endif
        }(),
        deviceModel: {
            var systemInfo = utsname()
            uname(&systemInfo)
            let machineMirror = Mirror(reflecting: systemInfo.machine)
            let identifier = machineMirror.children.reduce("") { identifier, element in
                guard let value = element.value as? Int8, value != 0 else { return identifier }
                return identifier + String(UnicodeScalar(UInt8(value)))
            }
            return identifier
        }()
    )
    
    let appID: String
    let appName: String
    let merchantAppVersion: String
    let clientSDKVersion: String
    let clientOS: String
    let packageManager: String
    let isSimulator: Bool
    let deviceModel: String
}
