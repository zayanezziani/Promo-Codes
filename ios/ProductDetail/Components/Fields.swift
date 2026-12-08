import SwiftUI

/// Border, focus ring and fill shared by the 56pt text fields.
struct FieldChrome: View {
    let borderColor: Color
    /// Colour of the 3pt outer ring (focus or error), if any.
    let ring: Color?

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .stroke(ring ?? .clear, lineWidth: 6)
            RoundedRectangle(cornerRadius: 8)
                .fill(Palette.white)
                .shadow(color: ring == nil ? Palette.shadowXS : .clear, radius: 1, y: 1)
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(borderColor, lineWidth: 1)
        }
    }
}

/// Player ID input: default / filled / focused states, help icon on the right.
struct PlayerIDField: View {
    @Binding var text: String
    let placeholder: String
    /// Maximum number of digits; extra input is dropped.
    var maxLength = Int.max
    @FocusState private var focused: Bool

    var body: some View {
        let filled = !text.isEmpty
        let border = focused ? Palette.bluePrimary : filled ? Palette.borderFilled : Palette.borderInput

        HStack(spacing: 8) {
            TextField("", text: $text, prompt: Text(placeholder).foregroundStyle(Palette.text500))
                .font(Typography.font(16))
                .foregroundStyle(filled ? Palette.text900 : Palette.text500)
                .keyboardType(.numberPad)
                .focused($focused)
                .frame(maxHeight: .infinity)
            Icons.helpCircle(size: 20)
        }
        .padding(.horizontal, 16)
        .frame(height: 56)
        .background(FieldChrome(borderColor: border, ring: focused ? Palette.bluePrimary.opacity(0.12) : nil))
        .contentShape(Rectangle())
        .onTapGesture { focused = true }
        .onChange(of: text) { _, newValue in
            // Digits only (the number pad can't type letters, but paste can), capped at maxLength.
            // Any script's digits (e.g. Arabic-Indic ٣) are normalised to 0-9.
            let digits = String(newValue.compactMap { c in c.wholeNumberValue.flatMap { (0...9).contains($0) ? String($0) : nil } }.joined().prefix(maxLength))
            if digits != newValue { text = digits }
        }
        .toolbar {
            // The number pad has no return key; this is the native iOS "Done" bar.
            ToolbarItemGroup(placement: .keyboard) {
                if focused {
                    Spacer()
                    Button("Done") { focused = false }
                        .fontWeight(.semibold)
                        .tint(Palette.bluePrimary)
                }
            }
        }
        .animation(Motion.easeOut, value: focused)
        .animation(Motion.easeOut, value: filled)
    }
}

/// Promo entry field: tag icon, floating "Promo Code" label, error state.
/// Input is forced to upper case, as in the prototype.
struct PromoInputField: View {
    @Binding var text: String
    var error = false
    var onSubmit: () -> Void = {}
    @FocusState private var focused: Bool

    var body: some View {
        let filled = !text.isEmpty
        let showLabel = focused || filled
        let border = error ? Palette.errorBorder
            : focused ? Palette.bluePrimary
            : filled ? Palette.borderFilled
            : Palette.borderInput
        let ring: Color? = error ? Palette.error.opacity(0.12)
            : focused ? Palette.bluePrimary.opacity(0.12)
            : nil

        HStack(spacing: 8) {
            Icons.tagOutline(size: 20, color: filled ? Palette.text900 : Color(hex: 0x7E7E7E))

            VStack(alignment: .leading, spacing: 0) {
                if showLabel {
                    Text("Promo Code")
                        .barlow(12, .semibold, lineHeight: 16)
                        .foregroundStyle(Palette.bluePrimary)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
                TextField("", text: $text, prompt: showLabel ? nil : Text("Enter Promo Code").foregroundStyle(Palette.text500))
                    .font(Typography.font(16))
                    .foregroundStyle(filled ? Palette.text900 : Palette.text500)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .submitLabel(.go)
                    .focused($focused)
                    .onSubmit(onSubmit)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if error {
                Icons.alertCircle(size: 24)
                    .transition(.opacity.combined(with: .scale(scale: 0.8)))
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 56)
        .background(FieldChrome(borderColor: border, ring: ring))
        .contentShape(Rectangle())
        .onTapGesture { focused = true }
        .onChange(of: text) { _, newValue in
            let upper = newValue.uppercased()
            if upper != newValue { text = upper }
        }
        .animation(Motion.easeOut, value: showLabel)
        .animation(Motion.easeOut, value: focused)
        .animation(Motion.easeOut, value: error)
    }
}
