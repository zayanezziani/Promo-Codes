import SwiftUI

/// Product Detail → Checkout, pushed with the prototype's horizontal slide.
struct RootView: View {
    private enum Screen {
        case detail
        case checkout
    }

    @State private var screen: Screen = .detail
    @State private var chosenBundle = Catalog.bundles[0]
    /// Bumped on every "Proceed to Checkout" so each visit starts a fresh checkout.
    @State private var checkoutKey = 0

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            ZStack {
                ProductDetailScreen(onProceed: proceed)
                    .offset(x: screen == .detail ? 0 : -width)
                    .allowsHitTesting(screen == .detail)

                CheckoutScreen(bundle: chosenBundle, onBack: backToDetail, onComplete: backToDetail)
                    .id(checkoutKey)
                    .offset(x: screen == .checkout ? 0 : width)
                    .allowsHitTesting(screen == .checkout)
            }
        }
        .background(Palette.white.ignoresSafeArea())
    }

    private func proceed(_ bundle: PointsBundle) {
        chosenBundle = bundle
        checkoutKey += 1
        withAnimation(Motion.slide) { screen = .checkout }
    }

    private func backToDetail() {
        hideKeyboard()
        withAnimation(Motion.slide) { screen = .detail }
    }
}

#Preview {
    RootView()
}
