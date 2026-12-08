import SwiftUI

@main
struct ProductDetailApp: App {
    init() {
        Typography.registerBundledFonts()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.light)
        }
    }
}
