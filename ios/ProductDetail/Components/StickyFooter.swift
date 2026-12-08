import SwiftUI

/// Total row + primary CTA pinned to the bottom of each screen.
struct StickyFooter: View {
    let total: Int
    let cta: String
    let disabled: Bool
    let action: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                HStack(spacing: 8) {
                    Text("Total")
                        .barlow(16, .medium, lineHeight: 24)
                        .foregroundStyle(Palette.text600)
                    Text("(Service fee is applied)")
                        .barlow(14, lineHeight: 20)
                        .foregroundStyle(Palette.text500)
                        .lineLimit(1)
                }
                Spacer(minLength: 8)
                HStack(spacing: 4) {
                    Text("$\(total)")
                        .barlow(18, .bold, lineHeight: 24)
                        .foregroundStyle(Palette.text900)
                        .contentTransition(.numericText(value: Double(total)))
                        .animation(.easeInOut(duration: 0.25), value: total)
                    Icons.chevronUp(size: 20)
                }
            }
            .padding(.horizontal, 4)

            PrimaryButton(title: cta, enabled: !disabled, action: action)
        }
        .padding(.top, 12)
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        .background(Palette.white)
        .overlay(alignment: .top) {
            Rectangle().fill(Palette.border).frame(height: 1)
        }
    }
}

/// 48pt blue button; pale blue when disabled.
struct PrimaryButton: View {
    let title: String
    var enabled = true
    /// Show the pale "disabled" fill while still accepting taps.
    var dimmed = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .barlow(18, .semibold, lineHeight: 24)
                .foregroundStyle(Palette.white)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(enabled && !dimmed ? Palette.bluePrimary : Palette.blueDisabled)
                        .shadow(color: Palette.shadowXS, radius: 1, y: 1)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
        .disabled(!enabled)
        .animation(Motion.tap, value: enabled)
        .animation(Motion.tap, value: dimmed)
    }
}
