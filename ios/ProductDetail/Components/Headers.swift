import SwiftUI

/// Back button with a 24pt glyph and a 44pt hit area.
struct BackButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Icons.chevronLeft(size: 24)
                .frame(width: 24, height: 24)
                .padding(10)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(-10)
        .accessibilityLabel("Back")
    }
}

/// Product-detail header: back / search field / cart with badge.
struct ProductHeader: View {
    var onBack: () -> Void = {}

    var body: some View {
        HStack(spacing: 12) {
            BackButton(action: onBack)

            HStack(spacing: 8) {
                Icons.search(size: 18)
                Text("Search games & more")
                    .barlow(16, lineHeight: 24)
                    .foregroundStyle(Palette.text500)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Icons.mic(size: 18)
            }
            .padding(.horizontal, 8)
            .frame(height: 36)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Palette.white)
                    .shadow(color: Palette.shadowXS, radius: 1, y: 1)
            )
            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Palette.borderInput, lineWidth: 1))

            ZStack(alignment: .topLeading) {
                Icons.cart(size: 22, color: Palette.text600)
                Text("2")
                    .barlow(13, .semibold)
                    .foregroundStyle(Palette.error)
                    .padding(.horizontal, 6)
                    .frame(minWidth: 19, minHeight: 19, maxHeight: 19)
                    .background(Capsule().fill(Palette.white))
                    .overlay(Capsule().strokeBorder(Palette.border, lineWidth: 1))
                    .offset(x: 24)
            }
            .frame(width: 47, height: 24, alignment: .topLeading)
        }
        .padding(.horizontal, 16)
        .frame(height: 64)
        .background(Palette.white)
    }
}

/// Checkout / Promo Codes header: back + centred title + bottom hairline.
struct CheckoutHeader: View {
    var title = "Checkout"
    let onBack: () -> Void

    var body: some View {
        ZStack {
            Text(title)
                .barlow(18, .bold)
                .foregroundStyle(Palette.text900)
                .allowsHitTesting(false)
            HStack {
                BackButton(action: onBack)
                Spacer()
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 64)
        .background(Palette.white)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Palette.border).frame(height: 1)
        }
    }
}
