import SwiftUI

struct PointsBundle: Identifiable, Equatable {
    let id: String
    let points: String
    let price: Int
    var original: Int?
    var discount: String?
    var badge: String?
    var badgeColor: Color?
}

struct PromoCode: Identifiable, Equatable {
    let id: String
    let code: String
    let title: String
    let expires: String
}

struct Chip: Identifiable {
    let id: String
    let label: String
}

struct PaymentMethod: Identifiable {
    let id: String
    let name: String
    let sub: String?
    let preferred: Bool
}

enum ContactChoice {
    case profile
    case different
}

/// Static content from the prototype (BUNDLES, CHIPS, PROMO_CODES, OTHER_CODES).
enum Catalog {
    static let bundles: [PointsBundle] = [
        PointsBundle(id: "b1", points: "1,050", price: 5, original: 6, discount: "5% off", badge: "Most Popular"),
        PointsBundle(id: "b2", points: "2,200", price: 8, original: 10, discount: "10% off"),
        PointsBundle(id: "b3", points: "5,900", price: 12, original: 15, discount: "15% off"),
        PointsBundle(id: "b4", points: "12,000", price: 20, original: 25, discount: "20% off")
    ]

    static let chips: [Chip] = [
        Chip(id: "all", label: "All (6)"),
        Chip(id: "b10", label: "10% Bonus Silver (4)"),
        Chip(id: "b20", label: "20% Bonus Silver (4)")
    ]

    static let promoCodes: [PromoCode] = [
        PromoCode(id: "a", code: "CARRY20OFF", title: "15% off (up to US$20)", expires: "Expires in 20 days"),
        PromoCode(id: "b", code: "SAVE10NOW", title: "10% off (up to US$15)", expires: "Expires in 14 days"),
        PromoCode(id: "c", code: "FCMOBILE5", title: "$5 off FC™ Mobile", expires: "Expires in 3 days")
    ]

    /// Codes the user isn't eligible for yet — shown dimmed under "Others".
    static let otherCodes: [PromoCode] = [
        PromoCode(id: "d", code: "WELCOME25", title: "25% off first order", expires: "Eligible for new users only"),
        PromoCode(id: "e", code: "BUNDLE15", title: "15% off bundles", expires: "On selected bundles")
    ]

    static let paymentMethods: [PaymentMethod] = [
        PaymentMethod(id: "mc8099", name: "Mastercard ••••8099", sub: "Exp.  12/26", preferred: true),
        PaymentMethod(id: "mc3478", name: "Mastercard ••••3478", sub: "Exp.  08/27", preferred: false)
    ]

    /// The only manually typed code that resolves to a real promo.
    static let validTypedCode = "TEST01"

    static let profileContact = "contact@zayan.design   |   +212639182215"

    static let discountArtURL = URL(string: "https://res.cloudinary.com/dk6ygi5j6/image/upload/v1778878316/CDP_fz03xk.png")
}
