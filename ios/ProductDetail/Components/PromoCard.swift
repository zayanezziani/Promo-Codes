import SwiftUI

/// Promo code card used on the checkout carousel and the Promo Codes list.
struct PromoCard: View {
    let code: PromoCode
    let applied: Bool
    let loading: Bool
    let highlight: Bool
    var disabled = false
    var onUse: () -> Void = {}
    var onRemove: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if loading {
                Spinner()
                    .frame(maxWidth: .infinity, minHeight: 125)
                    .transition(.blurReplace)
            } else {
                details
                    .transition(.blurReplace)
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 12).fill(highlight ? Palette.blueLight : Palette.surface))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Palette.borderSoft, lineWidth: 1))
        .opacity(disabled ? 0.6 : 1)
        .animation(Motion.highlight, value: highlight)
        .animation(Motion.swap, value: loading)
    }

    @ViewBuilder
    private var details: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Icons.tagSolid(size: 16, color: Palette.bluePrimary)
                Text(code.code)
                    .barlow(14, lineHeight: 20)
                    .foregroundStyle(Palette.bluePrimary)
            }
            .padding(.trailing, 24)

            Text(code.title)
                .barlow(18, .semibold, lineHeight: 24)
                .foregroundStyle(Palette.text)
                .lineLimit(2)
                .frame(minHeight: 48, alignment: .topLeading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 8)
        .overlay(alignment: .topTrailing) {
            Icons.infoCircle(size: 16)
        }
        .overlay(alignment: .bottom) {
            Rectangle().fill(Palette.borderHair).frame(height: 1)
        }

        HStack(spacing: 8) {
            HStack(spacing: 4) {
                Icons.clock(size: 16)
                Text(code.expires)
                    .barlow(14, lineHeight: 20)
                    .foregroundStyle(Palette.text500)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            if !disabled {
                if applied {
                    Button(action: onRemove) {
                        Text("Remove")
                            .barlow(16, .semibold, lineHeight: 24, tracking: 0.1)
                            .foregroundStyle(Palette.text600)
                            .padding(.horizontal, 4)
                            .frame(height: 36)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PressableStyle())
                } else {
                    Button(action: onUse) {
                        Text("Use")
                            .barlow(16, .medium, lineHeight: 24)
                            .foregroundStyle(Palette.text600)
                            .padding(.horizontal, 24)
                            .frame(height: 36)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Palette.white)
                                    .shadow(color: Palette.shadowXS, radius: 1, y: 1)
                            )
                            .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Palette.borderInput, lineWidth: 1))
                    }
                    .buttonStyle(PressableStyle())
                }
            }
        }
        .frame(height: 36)
    }
}

/// "Promo code applied!" toast that drops in from the top.
struct PromoToast: View {
    let visible: Bool
    let message: String
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 12) {
            Icons.check(size: 18, color: Palette.bluePrimary, lineWidth: 2.6)
                .frame(width: 32, height: 32)
                .background(RoundedRectangle(cornerRadius: 8).fill(Palette.blueLighter))
            Text(message)
                .barlow(16, .medium, lineHeight: 24)
                .foregroundStyle(Palette.text900)
                .frame(maxWidth: .infinity, alignment: .leading)
            Icons.xMark(size: 16)
                .frame(width: 20, height: 20)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .frame(maxWidth: 344)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Palette.white)
                .shadow(color: Color(hex: 0x101828, opacity: 0.10), radius: 12, y: 8)
                .shadow(color: Color(hex: 0x101828, opacity: 0.04), radius: 3, y: 2)
        )
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Palette.border, lineWidth: 1))
        .padding(.horizontal, 16)
        .padding(.top, 3)
        .offset(y: visible || reduceMotion ? 0 : -100)
        .opacity(visible ? 1 : 0)
        .animation(visible ? Motion.toastIn : Motion.toastOut, value: visible)
        .allowsHitTesting(false)
        .accessibilityHidden(!visible)
    }
}
