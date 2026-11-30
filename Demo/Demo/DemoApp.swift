import SwiftUI

@main
struct DemoApp: App {

    @State private var dependencies = AppDependencies.live()

    var body: some Scene {
        WindowGroup {
            FeatureSelectionView()
                .environment(dependencies)
        }
    }
}
