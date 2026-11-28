//
//  Color+AdjustedForLegibility.swift
//  ColoredTagLabels
//
//  Created by Kevin Barnes on 12/9/25.
//

#if canImport(UIKit)
import SwiftUI
import UIKit

extension Color {

    /// Ensures at least a 4.5:1 contrast against a tag's capsule — the light or dark sheet, tinted
    /// with this color — by darkening it in Light Mode, and brightening it and then moving it toward
    /// white in Dark Mode.
    public func adjustedForLegibility() -> Color {
        let base = UIColor(self)

        let dynamic = UIColor { traits in
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            base.resolvedColor(with: traits).getRed(&r, green: &g, blue: &b, alpha: &a)

            let clamp = { (c: CGFloat) in min(max(Double(c), 0), 1) }
            let legible = Legibility.legible(
                RGB(red: clamp(r), green: clamp(g), blue: clamp(b)),
                isDark: traits.userInterfaceStyle == .dark
            )

            return UIColor(red: legible.red, green: legible.green, blue: legible.blue, alpha: a)
        }

        return Color(dynamic)
    }
}
#elseif canImport(AppKit)
import AppKit
import SwiftUI

extension Color {

    /// The same adjustment on a Mac: the color is resolved in the light or dark appearance it's drawn
    /// in, then made legible on that appearance's tinted capsule.
    public func adjustedForLegibility() -> Color {
        let base = NSColor(self)

        let dynamic = NSColor(name: nil) { appearance in
            var resolved = base
            appearance.performAsCurrentDrawingAppearance {
                resolved = base.usingColorSpace(.sRGB) ?? base
            }

            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            resolved.getRed(&r, green: &g, blue: &b, alpha: &a)

            let clamp = { (c: CGFloat) in min(max(Double(c), 0), 1) }
            let legible = Legibility.legible(
                RGB(red: clamp(r), green: clamp(g), blue: clamp(b)),
                isDark: appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            )

            return NSColor(srgbRed: legible.red, green: legible.green, blue: legible.blue, alpha: a)
        }

        return Color(nsColor: dynamic)
    }
}
#endif
