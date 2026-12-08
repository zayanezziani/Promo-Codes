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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let pushed = screen == .checkout
            ZStack {
                ProductDetailScreen(onProceed: proceed)
                    // Covered screen drifts a third of the way and dims, like a UINavigationController push.
                    .offset(x: pushed && !reduceMotion ? -width * Motion.parallax : 0)
                    .overlay(Color.black.opacity(pushed ? Motion.coveredDim : 0).ignoresSafeArea())
                    .allowsHitTesting(!pushed)

                CheckoutScreen(bundle: chosenBundle, onBack: backToDetail, onComplete: backToDetail)
                    .id(checkoutKey)
                    .offset(x: pushed || reduceMotion ? 0 : width)
                    .opacity(reduceMotion && !pushed ? 0 : 1)
                    .allowsHitTesting(pushed)
            }
        }
        .background(Palette.white.ignoresSafeArea())
    }

    private func proceed(_ bundle: PointsBundle) {
        chosenBundle = bundle
        checkoutKey += 1
        withAnimation(reduceMotion ? Motion.easeOut : Motion.slide) { screen = .checkout }
    }

    private func backToDetail() {
        hideKeyboard()
        withAnimation(reduceMotion ? Motion.easeOut : Motion.slide) { screen = .detail }
    }
}

#Preview {
    RootView()
}
