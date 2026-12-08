import SwiftUI

struct CheckoutScreen: View {
    @State private var model: CheckoutModel
    /// Which promo card the carousel is scrolled to.
    @State private var carouselID: String?
    @FocusState private var playerFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let onBack: () -> Void
    let onComplete: () -> Void

    init(bundle: PointsBundle, onBack: @escaping () -> Void, onComplete: @escaping () -> Void) {
        _model = State(initialValue: CheckoutModel(bundle: bundle))
        self.onBack = onBack
        self.onComplete = onComplete
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            screen
                // The keyboard covers the footer instead of pushing it up, so Buy Now and the
                // total aren't on screen at the same time as the field being typed into.
                .ignoresSafeArea(.keyboard, edges: .bottom)

            // This layer keeps the keyboard safe area, so the bar sits right on top of it.
            if playerFocused {
                FormAccessoryBar(onDone: { playerFocused = false })
                    .padding(.horizontal, 8)
                    .padding(.bottom, 6)
                    .transition(.opacity)
            }
        }
        .animation(Motion.easeOut, value: playerFocused)
    }

    private var screen: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                VStack(spacing: 0) {
                    CheckoutHeader(title: "Checkout", onBack: onBack)

                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            playerSection.padding(.top, 24)
                            promoSection.padding(.top, 40)
                            paymentSection.padding(.top, 40)
                            discountSection.padding(.top, 40)
                            contactSection.padding(.top, 40)
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 24)
                    }
                    .scrollIndicators(.hidden)
                    .scrollDismissesKeyboard(.interactively)
                    .background(Palette.bg)

                    StickyFooter(
                        total: model.total,
                        cta: "Buy Now",
                        disabled: !model.canCheckout,
                        action: onComplete
                    )
                }
                // Same parallax + dim as the screen push, so both levels of the flow move alike.
                .offset(x: model.showAddPromo && !reduceMotion ? -geo.size.width * Motion.parallax : 0)
                .overlay(Color.black.opacity(model.showAddPromo ? Motion.coveredDim : 0).ignoresSafeArea())

                PromoToast(visible: model.toastVisible, message: model.toastMessage)

                // Promo Codes sub-screen slides in from the right.
                AddPromoScreen(model: model)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .offset(x: model.showAddPromo || reduceMotion ? 0 : geo.size.width)
                    .opacity(reduceMotion && !model.showAddPromo ? 0 : 1)
                    .allowsHitTesting(model.showAddPromo)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .onDisappear { model.cancelPendingWork() }
        .sensoryFeedback(.success, trigger: model.promoAppliedID) { _, new in new != nil }
    }

    // MARK: - Player information

    private var playerSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionDescription(title: "PLAYER INFORMATION", done: model.playerDone)

            VStack(alignment: .leading, spacing: 12) {
                PlayerIDField(
                    text: $model.playerID,
                    placeholder: "Player ID",
                    maxLength: CheckoutModel.playerIDLength,
                    focus: $playerFocused
                )

                Button {
                    model.saveDetails.toggle()
                } label: {
                    HStack(spacing: 8) {
                        CheckboxBox(checked: model.saveDetails)
                        Text("Save details for next time")
                            .barlow(16, lineHeight: 24)
                            .foregroundStyle(Palette.text600)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 12).fill(Palette.surfaceAlt))
        }
    }

    // MARK: - Payment methods

    private var paymentSection: some View {
        let methods = Catalog.paymentMethods
        return VStack(alignment: .leading, spacing: 0) {
            SectionDescriptionWithSubtitle(
                title: "PAYMENT METHODS",
                done: model.paymentDone,
                subtitle: "All transactions are secure and encrypted"
            ) {
                HStack(spacing: 8) {
                    VStack(alignment: .trailing, spacing: 0) {
                        Text("SAFE CHECKOUT")
                            .barlow(12, lineHeight: 16)
                            .foregroundStyle(Palette.text900)
                        Text("GUARANTEED")
                            .barlow(12, lineHeight: 16)
                            .foregroundStyle(Palette.successText)
                    }
                    .fixedSize()
                    Icons.safeCheckout(size: 20)
                }
            }

            VStack(spacing: 0) {
                ForEach(Array(methods.enumerated()), id: \.element.id) { index, method in
                    Button {
                        withAnimation(Motion.tap) { model.selectedPayment = method.id }
                    } label: {
                        PaymentRow(
                            method: method,
                            selected: model.selectedPayment == method.id,
                            isFirst: index == 0,
                            isLast: index == methods.count - 1
                        )
                    }
                    // Rows sit in a joined, clipped group: dim on press instead of scaling.
                    .buttonStyle(PressableStyle(scale: 1))
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 11))
            .padding(1)
            .background(RoundedRectangle(cornerRadius: 12).strokeBorder(Palette.borderFaint, lineWidth: 1))

            Button {} label: {
                HStack(spacing: 6) {
                    Icons.plus(size: 16)
                    Text("Add payment method")
                        .barlow(16, .medium, lineHeight: 24)
                        .foregroundStyle(Palette.bluePrimary)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressableStyle())
            .padding(.top, 8)
        }
    }

    // MARK: - Promo code carousel

    private var promoSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionDescription(title: "PROMO CODE", done: model.promoDone) {
                Button {
                    model.openAddPromo()
                } label: {
                    Text("Add promo code")
                        .barlow(16, .medium, lineHeight: 24)
                        .foregroundStyle(Palette.bluePrimary)
                }
                .buttonStyle(PressableStyle())
            }

            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(model.promoList) { code in
                        PromoCard(
                            code: code,
                            applied: model.promoAppliedID == code.id,
                            loading: model.promoLoadingID == code.id,
                            highlight: model.promoHighlightID == code.id,
                            onUse: { model.usePromo(code.id) },
                            onRemove: { model.removePromo(code.id) }
                        )
                        .frame(width: 280)
                        .transition(.scale(scale: 0.95).combined(with: .opacity))
                    }
                }
                .scrollTargetLayout()
                .padding(.bottom, 4)
            }
            .scrollIndicators(.hidden)
            .scrollTargetBehavior(.viewAligned)
            .contentMargins(.horizontal, 16, for: .scrollContent)
            .scrollPosition(id: $carouselID, anchor: .leading)
            .padding(.horizontal, -16)
            .onChange(of: model.promoList.count) {
                // A typed code was prepended: bring the new left-most card into view.
                withAnimation(Motion.flip) { carouselID = model.promoList.first?.id }
            }
        }
    }

    // MARK: - Get a discount

    private var discountSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionDescription(title: "GET A DISCOUNT", done: model.discountDone)

            Button {
                withAnimation(Motion.easeOut) { model.useDiscount.toggle() }
            } label: {
                HStack(spacing: 12) {
                    CheckboxBox(checked: model.useDiscount)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("7,000 Points")
                            .barlow(16, .semibold, lineHeight: 24)
                            .foregroundStyle(Palette.text900)
                        (Text("Spend Points and pay ").foregroundStyle(Palette.text500)
                            + Text("$3 less").font(Typography.font(14, .bold)).foregroundStyle(Palette.text900))
                            .barlow(14, lineHeight: 20)
                    }
                    Spacer(minLength: 0)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 12).fill(Palette.surfaceAlt))
                .overlay(alignment: .trailing) {
                    AsyncImage(url: Catalog.discountArtURL) { image in
                        image.resizable().scaledToFit()
                    } placeholder: {
                        Color.clear
                    }
                    .frame(width: 93.12, height: 87.62)
                    .offset(x: 27)
                    .allowsHitTesting(false)
                }
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(model.useDiscount ? Palette.bluePrimary : Palette.borderFaint, lineWidth: 1)
                )
                .contentShape(Rectangle())
            }
            .buttonStyle(PressableStyle(scale: 0.98))
        }
    }

    // MARK: - Contact information

    private var contactSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionDescription(title: "CONTACT INFORMATION", done: model.contactDone)

            VStack(spacing: 0) {
                ChoiceRow(selected: model.contactChoice == .profile, position: .top) {
                    withAnimation(Motion.easeOut) { model.contactChoice = .profile }
                } content: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Use profile information")
                            .barlow(16, .medium, lineHeight: 24)
                            .foregroundStyle(Palette.text900)
                        Text(Catalog.profileContact)
                            .barlow(14, lineHeight: 20)
                            .foregroundStyle(Palette.text500)
                    }
                }

                ChoiceRow(selected: model.contactChoice == .different, position: .bottom) {
                    withAnimation(Motion.easeOut) { model.contactChoice = .different }
                } content: {
                    Text("Use different information")
                        .barlow(16, .medium, lineHeight: 24)
                        .foregroundStyle(Palette.text900)
                }
            }
        }
    }
}

// MARK: - Payment row

private struct PaymentRow: View {
    let method: PaymentMethod
    let selected: Bool
    let isFirst: Bool
    let isLast: Bool

    private var shape: Corners {
        Corners(
            topLeading: isFirst ? 12 : 0,
            topTrailing: isFirst ? 12 : 0,
            bottomLeading: isLast ? 12 : 0,
            bottomTrailing: isLast ? 12 : 0
        )
    }

    var body: some View {
        HStack(spacing: 8) {
            HStack(spacing: 12) {
                RadioDot(selected: selected)
                VStack(alignment: .leading, spacing: 2) {
                    Text(method.name)
                        .barlow(16, .medium, lineHeight: 24)
                        .foregroundStyle(Palette.text900)
                    if let sub = method.sub {
                        Text(sub)
                            .barlow(14, lineHeight: 20)
                            .foregroundStyle(Palette.text500)
                    }
                }
                if method.preferred {
                    Text("PREFERRED")
                        .barlow(12, .semibold, lineHeight: 16)
                        .foregroundStyle(Color(hex: 0x026AA2))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(RoundedRectangle(cornerRadius: 9).fill(Color(hex: 0xF0F9FF)))
                        .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Color(hex: 0xD1E9FF), lineWidth: 1))
                }
            }
            Spacer(minLength: 0)
            LogoTile { Icons.mastercard() }
        }
        .padding(16)
        .background(shape.fill(selected ? Palette.blueLight : Palette.surfaceAlt))
        .overlay(alignment: .bottom) {
            if !isLast && !selected {
                Rectangle().fill(Palette.border).frame(height: 1)
            }
        }
        .overlay(shape.strokeBorder(Palette.bluePrimary, lineWidth: 1).opacity(selected ? 1 : 0))
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    }
}

// MARK: - Contact choice row

private struct ChoiceRow<Content: View>: View {
    enum Position { case top, bottom }

    let selected: Bool
    let position: Position
    let action: () -> Void
    @ViewBuilder var content: () -> Content

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                RadioDot(selected: selected)
                content()
                Spacer(minLength: 0)
            }
            .padding(16)
            .background(fillShape.fill(selected ? Palette.blueLighter : Palette.surfaceAlt))
            .overlay { border }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle(scale: 1))
    }

    private var fillShape: Corners {
        position == .top
            ? Corners(topLeading: 12, topTrailing: 12)
            : Corners(bottomLeading: 12, bottomTrailing: 12)
    }

    private var borderColor: Color { selected ? Palette.bluePrimary : Palette.borderFaint }

    @ViewBuilder
    private var border: some View {
        if position == .top {
            Corners(topLeading: 12, topTrailing: 12).strokeBorder(borderColor, lineWidth: 1)
        } else {
            // The lower row has no top border (`borderTop: none`).
            OpenTopBorder(radius: 12).stroke(borderColor, lineWidth: 1)
        }
    }
}

/// Left, bottom and right edges of a rounded rect, drawn on the pixel inside.
private struct OpenTopBorder: Shape {
    let radius: CGFloat

    func path(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: 0.5, dy: 0.5)
        let rad = radius - 0.5
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: rect.minY))
        p.addArc(tangent1End: CGPoint(x: r.minX, y: r.maxY), tangent2End: CGPoint(x: r.maxX, y: r.maxY), radius: rad)
        p.addArc(tangent1End: CGPoint(x: r.maxX, y: r.maxY), tangent2End: CGPoint(x: r.maxX, y: rect.minY), radius: rad)
        p.addLine(to: CGPoint(x: r.maxX, y: rect.minY))
        return p
    }
}

#Preview {
    CheckoutScreen(bundle: Catalog.bundles[1], onBack: {}, onComplete: {})
}
