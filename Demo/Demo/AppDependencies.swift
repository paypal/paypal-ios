import Foundation
import CorePayments
import VenmoPayments

/// The single place the Demo app builds its dependencies.
///
/// Created once in `DemoApp` and placed in the SwiftUI environment. Screens ask it for a
/// fully-configured view model instead of each view model building its own SDK client and
/// reading globals (`DemoMerchantAPI.shared`, `DemoSettings`) directly.
///
/// Settings are read at view-model creation time, so a view model is built against whatever
/// environment and merchant integration are selected when its screen is opened.
@MainActor
@Observable
final class AppDependencies {

    @ObservationIgnored let merchantAPI: any MerchantAPIClient
    @ObservationIgnored private let makeCoreConfig: (_ domain: String) -> CoreConfig
    @ObservationIgnored private let returnBaseURL: () -> String

    init(
        merchantAPI: any MerchantAPIClient,
        makeCoreConfig: @escaping (_ domain: String) -> CoreConfig,
        returnBaseURL: @escaping () -> String
    ) {
        self.merchantAPI = merchantAPI
        self.makeCoreConfig = makeCoreConfig
        self.returnBaseURL = returnBaseURL
    }

    /// Dependencies backed by the real merchant server and the user's current `DemoSettings`.
    static func live() -> AppDependencies {
        AppDependencies(
            merchantAPI: DemoMerchantAPI.shared,
            makeCoreConfig: { domain in CoreConfigManager(domain: domain).getCoreConfig() },
            returnBaseURL: { DemoSettings.environment.returnBaseURL }
        )
    }

    // MARK: - View Model Factories

    func makeVenmoViewModel() -> VenmoViewModel {
        VenmoViewModel(
            venmoClient: VenmoClient(config: makeCoreConfig("Venmo Payments")),
            api: merchantAPI,
            returnBaseURL: returnBaseURL()
        )
    }
}
