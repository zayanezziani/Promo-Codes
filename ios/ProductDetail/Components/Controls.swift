import SwiftUI

/// Green / grey tick shown before each checkout section title.
struct SectionCheck: View {
    let done: Bool

    var body: some View {
        ZStack {
            Icons.checkCircle(size: 24, color: Palette.borderFilled)
            Icons.checkCircle(size: 24, color: Palette.successGreen)
                .opacity(done ? 1 : 0)
                .scaleEffect(done ? 1 : 0.8)
        }
        .animation(done ? Motion.check : Motion.easeOut, value: done)
    }
}

struct SectionTitle: View {
    let title: String
    let done: Bool

    var body: some View {
        HStack(spacing: 4) {
            SectionCheck(done: done)
            Text(title)
                .barlow(18, .bold, lineHeight: 24, tracking: 0.3)
                .foregroundStyle(Palette.text900)
        }
    }
}

/// Section heading with an optional trailing action.
struct SectionDescription<Action: View>: View {
    let title: String
    let done: Bool
    @ViewBuilder var action: () -> Action

    var body: some View {
        HStack(spacing: 8) {
            SectionTitle(title: title, done: done)
            Spacer(minLength: 8)
            action()
        }
        .padding(.bottom, 16)
    }
}

extension SectionDescription where Action == EmptyView {
    init(title: String, done: Bool) {
        self.init(title: title, done: done, action: { EmptyView() })
    }
}

/// Section heading with a subtitle line and trailing content.
struct SectionDescriptionWithSubtitle<Trailing: View>: View {
    let title: String
    let done: Bool
    let subtitle: String
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(spacing: 4) {
            VStack(alignment: .leading, spacing: 0) {
                SectionTitle(title: title, done: done)
                Text(subtitle)
                    .barlow(14, lineHeight: 20)
                    .foregroundStyle(Palette.text900)
            }
            Spacer(minLength: 4)
            trailing()
        }
        .padding(.bottom, 16)
    }
}

/// 18pt rounded checkbox.
struct CheckboxBox: View {
    let checked: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 4)
                .fill(checked ? Palette.bluePrimary : Palette.white)
            RoundedRectangle(cornerRadius: 4)
                .strokeBorder(checked ? Palette.bluePrimary : Palette.borderInput, lineWidth: 1.5)
            if checked {
                Icons.check(size: 12, color: .white, lineWidth: 3)
                    .transition(.scale(scale: 0.6).combined(with: .opacity))
            }
        }
        .frame(width: 18, height: 18)
        .animation(Motion.easeOut, value: checked)
    }
}

/// 16pt radio dot.
struct RadioDot: View {
    let selected: Bool

    var body: some View {
        ZStack {
            Circle().fill(Palette.white)
            Circle().strokeBorder(selected ? Palette.bluePrimary : Palette.borderInput, lineWidth: 1.5)
            if selected {
                Circle()
                    .fill(Palette.bluePrimary)
                    .frame(width: 8, height: 8)
                    .transition(.scale(scale: 0.4).combined(with: .opacity))
            }
        }
        .frame(width: 16, height: 16)
        .animation(Motion.easeOut, value: selected)
    }
}

/// White tile that frames a card-brand logo.
struct LogoTile<Content: View>: View {
    var width: CGFloat = 34
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .frame(width: width, height: 24)
            .background(RoundedRectangle(cornerRadius: 4).fill(Palette.white))
            .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(Palette.borderFaint, lineWidth: 1))
    }
}

/// 40pt ring spinner with a blue quarter arc (`border-top-color`).
struct Spinner: View {
    var size: CGFloat = 40

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            let degrees = (t.truncatingRemainder(dividingBy: 0.9) / 0.9) * 360
            ZStack {
                Circle().strokeBorder(Color(hex: 0xE5E7EB), lineWidth: 4)
                Circle()
                    .inset(by: 2)
                    .trim(from: 0, to: 0.25)
                    .stroke(Palette.bluePrimary, lineWidth: 4)
                    .rotationEffect(.degrees(-135 + degrees))
            }
            .frame(width: size, height: size)
        }
        .accessibilityLabel("Loading")
    }
}
