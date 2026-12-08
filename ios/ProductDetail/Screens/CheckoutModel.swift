import SwiftUI
import Observation

/// Checkout state and the promo-code flow, mirroring `Checkout` in the prototype:
/// tap Use → 700ms loader → applied + highlight (450ms) + toast (2s).
@MainActor
@Observable
final class CheckoutModel {
    let bundle: PointsBundle

    var playerID = ""
    var saveDetails = false
    var selectedPayment: String? = "mc8099"
    var useDiscount = false
    var contactChoice: ContactChoice? = .profile

    var promoList: [PromoCode] = Catalog.promoCodes
    var promoLoadingID: String?
    var promoAppliedID: String?
    var promoHighlightID: String?
    var toastVisible = false
    var toastMessage = ""
    var showAddPromo = false

    @ObservationIgnored private var tasks: [Task<Void, Never>] = []
    @ObservationIgnored private var toastHide: Task<Void, Never>?

    init(bundle: PointsBundle) {
        self.bundle = bundle
    }

    // MARK: derived

    /// Player IDs are exactly this many digits.
    static let playerIDLength = 9

    var playerDone: Bool { playerID.count == Self.playerIDLength }
    var paymentDone: Bool { selectedPayment != nil }
    var discountDone: Bool { useDiscount }
    var contactDone: Bool { contactChoice != nil }
    var promoDone: Bool { promoAppliedID != nil }

    /// Bundle price + $2 service fee, −$3 with points, −$1 with a promo; never below $1.
    var total: Int {
        var t = bundle.price + 2
        if useDiscount { t -= 3 }
        if promoAppliedID != nil { t -= 1 }
        return max(t, 1)
    }

    var canCheckout: Bool { playerDone && paymentDone && contactDone }

    // MARK: promo flow

    func usePromo(_ id: String) {
        guard promoLoadingID == nil, promoAppliedID == nil else { return }
        promoLoadingID = id
        after(700) { [weak self] in self?.resolveApplied(id) }
    }

    func removePromo(_ id: String) {
        guard promoLoadingID == nil else { return }
        promoLoadingID = id
        after(700) { [weak self] in
            guard let self else { return }
            promoLoadingID = nil
            promoAppliedID = nil
            promoHighlightID = nil
            showToast("Promo code removed")
        }
    }

    func openAddPromo() {
        withAnimation(Motion.slide) { showAddPromo = true }
    }

    func closeAddPromo() {
        hideKeyboard()
        withAnimation(Motion.slide) { showAddPromo = false }
    }

    /// From the Promo Codes screen: slide back, then run the flow on the carousel.
    func applyFromAdd(_ id: String) {
        closeAddPromo()
        after(220) { [weak self] in self?.usePromo(id) }
    }

    func removeFromAdd(_ id: String) {
        closeAddPromo()
        after(220) { [weak self] in self?.removePromo(id) }
    }

    /// A valid hand-typed code: prepend a card already loading, slide back,
    /// then resolve it through the normal loader → highlight → applied flow.
    func applyTyped(_ raw: String) {
        let code = raw.trimmingCharacters(in: .whitespaces).uppercased()
        guard code.count >= 3 else { return }
        let id = "typed-\(UUID().uuidString)"
        let promo = PromoCode(id: id, code: code, title: "8% off (up to US$15)", expires: "Expires in 20 days")

        withAnimation(Motion.flip) {
            promoList.insert(promo, at: 0)
        }
        promoLoadingID = id
        closeAddPromo()
        after(700) { [weak self] in self?.resolveApplied(id) }
    }

    func cancelPendingWork() {
        tasks.forEach { $0.cancel() }
        tasks.removeAll()
        toastHide?.cancel()
    }

    // MARK: private

    private func resolveApplied(_ id: String) {
        promoLoadingID = nil
        promoAppliedID = id
        promoHighlightID = id
        showToast("Promo code applied!")
        after(450) { [weak self] in self?.promoHighlightID = nil }
    }

    private func showToast(_ message: String) {
        toastMessage = message
        toastVisible = true
        // A newer toast restarts the clock instead of being hidden by the old timer.
        toastHide?.cancel()
        toastHide = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled else { return }
            self?.toastVisible = false
        }
    }

    private func after(_ milliseconds: Int, _ work: @escaping @MainActor () -> Void) {
        let task = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(milliseconds))
            guard !Task.isCancelled else { return }
            work()
        }
        tasks.append(task)
    }
}
