import SwiftUI

/// Navigation destination for the Venmo feature. Owns the `VenmoViewModel` for as long as the
/// screen is on the navigation stack.
///
/// The view model is held in `@State` so its lifetime is tied to this screen's identity, not to
/// how often a parent's `body` or `navigationDestination` closure is re-evaluated. This matters
/// for Venmo because `handleReturnURL` must reach the same `VenmoClient` that started checkout.
///
/// It is created lazily on first appearance rather than with `State(initialValue:)` in `init`:
/// SwiftUI re-runs a view's `init` whenever the parent re-renders, and an initial-value
/// expression would build (and throw away) a new view model and SDK client each time.
struct VenmoScreen: View {

    @Environment(AppDependencies.self)
    private var dependencies

    @State private var viewModel: VenmoViewModel?

    var body: some View {
        if let viewModel {
            VenmoPaymentsView()
                .environment(viewModel)
        } else {
            Color.clear
                .onAppear {
                    viewModel = dependencies.makeVenmoViewModel()
                }
        }
    }
}
