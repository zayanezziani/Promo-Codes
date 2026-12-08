# Product Detail — native iOS (SwiftUI)

A SwiftUI port of `project/Product Detail Prototype.html` (`project/product-detail-app.jsx`):
Product Detail → Checkout → Promo Codes, with the prototype's states, timings and animations.

## Run it

Requirements: a Mac with **Xcode 16 or later** (the project uses Xcode 16's synchronized folders) and an iOS 17+ simulator.

1. Open `ios/ProductDetail.xcodeproj`.
2. Pick an iPhone simulator (e.g. iPhone 16) in the toolbar.
3. Press **⌘R**.

To run on a real iPhone, select the **ProductDetail** target → *Signing & Capabilities*, pick your Team, and change the bundle ID from `com.example.ProductDetail` if needed.

Every file inside `ios/ProductDetail/` is part of the target automatically. Add or remove files in Finder and Xcode picks them up.

## Fonts (Barlow)

The prototype uses **Barlow** (Google Fonts, SIL Open Font License). Font files aren't checked in. Until you add them, the app falls back to SF Pro at the same sizes and weights.

To match the design, download Barlow from https://fonts.google.com/specimen/Barlow and copy these four files anywhere into `ios/ProductDetail/` (e.g. a `Fonts/` folder):

- `Barlow-Regular.ttf`
- `Barlow-Medium.ttf`
- `Barlow-SemiBold.ttf`
- `Barlow-Bold.ttf`

They're registered at launch (`Typography.registerBundledFonts()`), so no Info.plist changes are needed.

## What's implemented

| Prototype | SwiftUI |
| --- | --- |
| `ProductDetail`: header, cover, chip row, bundle tiles with "Most Popular" ribbon, sticky footer | `Screens/ProductDetailScreen.swift` |
| `Checkout`: Player ID, payment methods, promo carousel, Get a Discount, contact info, Buy Now gating | `Screens/CheckoutScreen.swift` |
| Promo flow: 700ms loader → applied + 450ms highlight → 2s toast; remove flow | `Screens/CheckoutModel.swift` |
| `AddPromoScreen`: typed entry (`TEST01` is the only valid code), error state, Applicable / Others tabs | `Screens/AddPromoScreen.swift` |
| Typed code is prepended to the carousel already loading, existing cards slide over, carousel scrolls back to it | `CheckoutModel.applyTyped` + `.scrollPosition` |
| Design tokens, CSS timing curves | `Theme/Palette.swift`, `Theme/Motion.swift`, `Theme/Typography.swift` |
| Inline SVG icons (drawn from the same path data) | `Icons/Icons.swift` + `Icons/SVGPath.swift` |

Pricing matches the prototype: bundle price + $2 fee, −$3 with points, −$1 with a promo code, never below $1.

## Differences from the web prototype

- **Safe Checkout badge**: the prototype loads an SVG from Cloudinary, which iOS's `AsyncImage` can't decode, so it's replaced by a drawn green shield-and-tick icon. To use the original, add the SVG to `Assets.xcassets` and swap `Icons.safeCheckout` for `Image("SafeCheckout")`.
- **Coins artwork** in "Get a Discount" is still loaded at runtime from the prototype's Cloudinary PNG, so it needs network access in the simulator.
- **Frame / home indicator**: the prototype fakes a 430pt-wide phone frame and a 34pt bottom bar. The app uses the device's real safe areas instead.
- **Buy Now** returns to Product Detail, as in the prototype. There's no order confirmation screen.
