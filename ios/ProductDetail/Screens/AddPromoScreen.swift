import SwiftUI

/// "Promo Codes" sub-screen: type a code (only TEST01 is valid) or pick one
/// from the Applicable / Others lists.
struct AddPromoScreen: View {
    private enum Tab: CaseIterable {
        case applicable
        case others

        var title: String {
            switch self {
            case .applicable: return "Applicable"
            case .others: return "Others"
            }
        }
    }

    let model: CheckoutModel

    @State private var tab: Tab = .applicable
    @State private var input = ""
    @State private var error = false
    /// Bumped on each rejected code to play the shake.
    @State private var rejections = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var valid: Bool {
        input.trimmingCharacters(in: .whitespaces).count >= 3
    }

    private var list: [PromoCode] {
        tab == .applicable ? model.promoList : Catalog.otherCodes
    }

    var body: some View {
        VStack(spacing: 0) {
            CheckoutHeader(title: "Promo Codes") { model.closeAddPromo() }

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    entryCard
                        .padding(.top, 24)

                    Rectangle()
                        .fill(Palette.border)
                        .frame(height: 1)
                        .padding(.top, 24)

                    HStack(spacing: 24) {
                        ForEach(Tab.allCases, id: \.self) { t in
                            Button {
                                withAnimation(Motion.easeOut) { tab = t }
                            } label: {
                                Text(t.title)
                                    .barlow(18, .semibold, lineHeight: 24)
                                    .foregroundStyle(tab == t ? Palette.text900 : Palette.text900.opacity(0.4))
                                    .padding(.bottom, 6)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.top, 24)
                    .padding(.bottom, 16)

                    VStack(spacing: 12) {
                        ForEach(list) { code in
                            PromoCard(
                                code: code,
                                applied: model.promoAppliedID == code.id,
                                loading: model.promoLoadingID == code.id,
                                highlight: model.promoHighlightID == code.id,
                                disabled: tab == .others,
                                onUse: { model.applyFromAdd(code.id) },
                                onRemove: { model.removeFromAdd(code.id) }
                            )
                            .transition(.opacity)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.bg)
        }
        .background(Palette.bg)
    }

    private var entryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            PromoInputField(text: $input, error: error, onSubmit: handleUse)
                .modifier(Shake(attempts: CGFloat(rejections)))

            if error {
                Text("The promo code is invalid. Please try another.")
                    .barlow(16, lineHeight: 24)
                    .foregroundStyle(Palette.error)
                    .padding(.top, -4)
                    .transition(.opacity.combined(with: .offset(y: -4)))
            }

            PrimaryButton(title: "Use", enabled: valid, dimmed: error, action: handleUse)
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 12).fill(Palette.surfaceAlt))
        .sensoryFeedback(.error, trigger: rejections)
        .onChange(of: input) {
            if error {
                withAnimation(Motion.easeOut) { error = false }
            }
        }
    }

    private func handleUse() {
        guard valid else { return }
        if input.trimmingCharacters(in: .whitespaces).uppercased() == Catalog.validTypedCode {
            model.applyTyped(input)
            input = ""
            error = false
        } else {
            withAnimation(Motion.easeOut) { error = true }
            if !reduceMotion {
                withAnimation(.linear(duration: 0.4)) { rejections += 1 }
            } else {
                rejections += 1
            }
        }
    }
}

#Preview {
    AddPromoScreen(model: CheckoutModel(bundle: Catalog.bundles[0]))
}
