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
                PromoCardSkeleton()
                    .transition(.opacity)
            } else {
                details
                    .transition(.opacity)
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

/// Grey placeholder with the same layout and height as the card's details,
/// shown while a code is being applied or removed.
private struct PromoCardSkeleton: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                bar(width: 96, height: 12).frame(height: 20)          // code
                VStack(alignment: .leading, spacing: 0) {             // title, 2 lines
                    bar(width: 200, height: 14).frame(height: 24)
                    bar(width: 140, height: 14).frame(height: 24)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 8)
            .overlay(alignment: .bottom) {
                Rectangle().fill(Palette.borderHair).frame(height: 1)
            }

            HStack(spacing: 8) {
                bar(width: 120, height: 12)                           // expiry
                Spacer(minLength: 0)
                RoundedRectangle(cornerRadius: 8)                     // button
                    .fill(Palette.skeleton)
                    .frame(width: 72, height: 36)
            }
            .frame(height: 36)
        }
        .modifier(Shimmer())
        .accessibilityElement()
        .accessibilityLabel("Loading")
    }

    private func bar(width: CGFloat, height: CGFloat) -> some View {
        Capsule().fill(Palette.skeleton).frame(width: width, height: height)
    }
}

/// A soft highlight sweeping left to right across the content's shapes.
/// Constant motion, so linear; off under Reduce Motion.
private struct Shimmer: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .overlay {
                if !reduceMotion {
                    GeometryReader { geo in
                        let band = geo.size.width * 0.6
                        LinearGradient(
                            colors: [.white.opacity(0), .white.opacity(0.7), .white.opacity(0)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .frame(width: band)
                        .offset(x: -band + phase * (geo.size.width + band))
                    }
                    .mask(content)
                    .allowsHitTesting(false)
                }
            }
            .onAppear {
                withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) { phase = 1 }
            }
    }
}

/// "Promo code applied!" toast that drops in from the top.
struct PromoToast: View {
    let visible: Bool
    let message: String
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        // The card is inserted and removed as a whole, flattened into one layer,
        // so the label always arrives and leaves with its card.
        ZStack {
            if visible {
                card
                    .compositingGroup()
                    .transition(reduceMotion ? .opacity : .offset(y: -100).combined(with: .opacity))
            }
        }
        .animation(visible ? Motion.toastIn : Motion.toastOut, value: visible)
        .allowsHitTesting(false)
    }

    private var card: some View {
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
    }
}
