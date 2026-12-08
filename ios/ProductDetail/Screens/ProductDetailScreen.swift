import SwiftUI

struct ProductDetailScreen: View {
    let onProceed: (PointsBundle) -> Void

    @State private var activeChip = "all"
    @State private var selectedID: String?

    private var selected: PointsBundle? {
        Catalog.bundles.first { $0.id == selectedID }
    }

    var body: some View {
        VStack(spacing: 0) {
            ProductHeader()
            ProductCover()
            ChipRow(active: $activeChip, chips: Catalog.chips)

            ScrollView {
                VStack(spacing: 12) {
                    ForEach(Catalog.bundles) { bundle in
                        Button {
                            withAnimation(Motion.tap) { selectedID = bundle.id }
                        } label: {
                            BundleTile(bundle: bundle, selected: selectedID == bundle.id)
                        }
                        .buttonStyle(PressableStyle(scale: 0.98))
                    }

                    Button {} label: {
                        HStack(spacing: 6) {
                            Text("See more")
                                .barlow(16, .medium, lineHeight: 24)
                                .foregroundStyle(Palette.bluePrimary)
                            Icons.chevronDown(size: 16)
                        }
                        .frame(height: 40)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PressableStyle())
                    .padding(.top, 8)
                }
                .padding(16)
            }
            .scrollIndicators(.hidden)
            .background(Palette.bg)
            .sensoryFeedback(.selection, trigger: selectedID)

            StickyFooter(
                total: selected?.price ?? 0,
                cta: "Proceed to Checkout",
                disabled: selected == nil
            ) {
                if let selected { onProceed(selected) }
            }
        }
    }
}

// MARK: - Cover

private struct ProductCover: View {
    var body: some View {
        HStack(spacing: 20) {
            Image("FCMobileCover")
                .resizable()
                .scaledToFill()
                .frame(width: 100, height: 100)
                .background(Color(hex: 0x0B3D2E))
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 8) {
                Text("EA SPORTS FC™ MOBILE")
                    .barlow(16, .semibold, lineHeight: 24, tracking: 0.2)
                    .foregroundStyle(Palette.text900)

                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        Pill(icon: Icons.shield()) { Text("Secure Payment") }
                        Pill(icon: Icons.zap()) { Text("Official Partner") }
                    }
                    Pill(icon: Icons.globe()) {
                        Text("Global with ").foregroundStyle(Palette.text900)
                            + Text("exclusions").foregroundStyle(Palette.bluePrimary).underline()
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(Palette.white)
    }
}

private struct Pill<Label: View>: View {
    let icon: VectorIcon
    @ViewBuilder var label: () -> Label

    var body: some View {
        HStack(spacing: 4) {
            icon
            label()
                .barlow(14, lineHeight: 20)
                .foregroundStyle(Palette.textHeader)
                .lineLimit(1)
        }
    }
}

// MARK: - Chips

private struct ChipRow: View {
    @Binding var active: String
    let chips: [Chip]
    @Namespace private var pill

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 16) {
                ForEach(chips) { chip in
                    let isActive = chip.id == active
                    Button {
                        withAnimation(Motion.select) { active = chip.id }
                    } label: {
                        Text(chip.label)
                            .barlow(16, .medium, lineHeight: 24)
                            .foregroundStyle(isActive ? Palette.blueDark : Palette.text600)
                            .padding(.horizontal, isActive ? 20 : 8)
                            .padding(.vertical, isActive ? 4 : 2)
                            .background {
                                // One pill that slides between chips instead of popping in place.
                                if isActive {
                                    Capsule()
                                        .fill(Palette.blueLight)
                                        .matchedGeometryEffect(id: "pill", in: pill)
                                }
                            }
                            .fixedSize()
                    }
                    .buttonStyle(PressableStyle())
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .scrollIndicators(.hidden)
        .background(Palette.white)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Palette.borderFaint).frame(height: 1)
        }
    }
}

// MARK: - Bundle tile

private struct BundleTile: View {
    let bundle: PointsBundle
    let selected: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image("FCBundle")
                .resizable()
                .scaledToFill()
                .frame(width: 84, height: 53)
                .clipShape(RoundedRectangle(cornerRadius: 4))

            Text("\(bundle.points) FC Points")
                .barlow(16, .semibold, lineHeight: 24)
                .foregroundStyle(Palette.text900)
                .lineLimit(1)

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 2) {
                Text("$\(bundle.price)")
                    .barlow(16, .semibold, lineHeight: 24)
                    .foregroundStyle(Palette.bluePrice)

                if let discount = bundle.discount {
                    HStack(spacing: 4) {
                        HStack(spacing: 2) {
                            Icons.tagSolid(size: 10, color: .white)
                            Text(discount)
                                .barlow(12, .medium, lineHeight: 16)
                                .foregroundStyle(Palette.white)
                        }
                        .padding(.vertical, 2)
                        .padding(.horizontal, 4)
                        .background(Capsule().fill(Palette.successGreen))

                        if let original = bundle.original {
                            Text("$\(original)")
                                .barlow(12, lineHeight: 16)
                                .foregroundStyle(Palette.text600)
                                .strikethrough()
                        }
                    }
                }
            }
        }
        .padding(.leading, 8)
        .padding(.trailing, 12)
        .padding(.vertical, 8)
        .frame(height: 72)
        .background(RoundedRectangle(cornerRadius: 12).fill(selected ? Palette.blueLight : Palette.white))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(selected ? Palette.bluePrimary : Palette.border, lineWidth: 1))
        .padding(.top, bundle.badge == nil ? 0 : 4)
        .overlay(alignment: .topLeading) {
            if let badge = bundle.badge {
                BundleBadge(text: badge, color: bundle.badgeColor ?? Palette.warning)
                    .offset(x: -4)
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    }
}

/// "Most Popular" ribbon with the notched tail.
private struct BundleBadge: View {
    let text: String
    let color: Color

    var body: some View {
        HStack(spacing: 0) {
            HStack(spacing: 4) {
                Icons.award(size: 10, color: .white)
                Text(text)
                    .barlow(12, .medium)
                    .foregroundStyle(Palette.white)
            }
            .padding(.leading, 4)
            .padding(.trailing, 6)
            .frame(height: 18)
            .background(Corners(topLeading: 4, bottomLeading: 4).fill(color))

            BadgeNotch()
                .fill(color)
                .frame(width: 8, height: 18)
        }
        .frame(height: 18)
    }
}

/// `M0 0 H7 L2 9 L7 18 H0 Z` in an 8×18 box.
private struct BadgeNotch: Shape {
    func path(in rect: CGRect) -> Path {
        let sx = rect.width / 8
        let sy = rect.height / 18
        var p = Path()
        p.move(to: CGPoint(x: 0, y: 0))
        p.addLine(to: CGPoint(x: 7 * sx, y: 0))
        p.addLine(to: CGPoint(x: 2 * sx, y: 9 * sy))
        p.addLine(to: CGPoint(x: 7 * sx, y: 18 * sy))
        p.addLine(to: CGPoint(x: 0, y: 18 * sy))
        p.closeSubpath()
        return p
    }
}

#Preview {
    ProductDetailScreen(onProceed: { _ in })
}
