//
//  Legibility.swift
//  ColoredTagLabels
//
//  Created by Kevin Barnes on 10/19/26.
//

import Foundation

/// An sRGB color with components from 0 to 1.
struct RGB: Equatable {
    var red: Double
    var green: Double
    var blue: Double
}

/// The contrast math behind `adjustedForLegibility()`. It has no UIKit, so the tests run on a Mac.
enum Legibility {

    /// WCAG AA for body text.
    static let minimumContrast: Double = 4.5

    /// How strongly a tag's own color tints its capsule.
    static let tintOpacity: Double = 0.15

    /// The surfaces a tag sits on: the light sheet (systemGray6) and the dark one (systemGray5),
    /// which are lighter than the white and black the check used to measure against.
    static let lightSurface = RGB(red: 242 / 255, green: 242 / 255, blue: 247 / 255)
    static let darkSurface = RGB(red: 44 / 255, green: 44 / 255, blue: 46 / 255)

    /// The capsule behind the text: the surface with the tag's tint over it.
    static func background(for color: RGB, isDark: Bool) -> RGB {
        blend(color, over: isDark ? darkSurface : lightSurface, opacity: tintOpacity)
    }

    /// The closest color to `color` that reads at `minimumContrast` on its own tinted capsule.
    ///
    /// Light mode darkens it. Dark mode brightens it, and when full brightness still isn't enough
    /// (a saturated blue or purple tops out far too dark), it then moves toward white.
    static func legible(_ color: RGB, isDark: Bool) -> RGB {
        let background = background(for: color, isDark: isDark)

        func reads(_ candidate: RGB) -> Bool {
            contrastRatio(candidate, background) >= minimumContrast
        }

        guard !reads(color) else { return color }

        let (hue, saturation, brightness) = hsb(color)

        if isDark {
            let bright = { (b: Double) in rgb(hue: hue, saturation: saturation, brightness: b) }
            if reads(bright(1)) {
                return bright(closest(to: brightness, toward: 1, passing: { reads(bright($0)) }))
            }
            let pale = { (s: Double) in rgb(hue: hue, saturation: s, brightness: 1) }
            return pale(closest(to: saturation, toward: 0, passing: { reads(pale($0)) }))
        } else {
            let dark = { (b: Double) in rgb(hue: hue, saturation: saturation, brightness: b) }
            return dark(closest(to: brightness, toward: 0, passing: { reads(dark($0)) }))
        }
    }

    /// The value nearest `start` on the way to `end` that passes, where `end` passes and passing
    /// only gets easier toward `end`.
    private static func closest(to start: Double, toward end: Double, passing: (Double) -> Bool) -> Double {
        var failing = start
        var passed = end
        for _ in 0..<20 {
            let middle = (failing + passed) / 2
            if passing(middle) { passed = middle } else { failing = middle }
        }
        return passed
    }

    // MARK: WCAG

    static func relativeLuminance(_ color: RGB) -> Double {
        func linear(_ c: Double) -> Double {
            c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(color.red) + 0.7152 * linear(color.green) + 0.0722 * linear(color.blue)
    }

    static func contrastRatio(_ a: RGB, _ b: RGB) -> Double {
        let la = relativeLuminance(a)
        let lb = relativeLuminance(b)
        return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
    }

    static func blend(_ top: RGB, over bottom: RGB, opacity: Double) -> RGB {
        RGB(
            red: top.red * opacity + bottom.red * (1 - opacity),
            green: top.green * opacity + bottom.green * (1 - opacity),
            blue: top.blue * opacity + bottom.blue * (1 - opacity)
        )
    }

    // MARK: HSB

    static func hsb(_ color: RGB) -> (hue: Double, saturation: Double, brightness: Double) {
        let maximum = max(color.red, color.green, color.blue)
        let minimum = min(color.red, color.green, color.blue)
        let delta = maximum - minimum
        guard delta > 0 else { return (0, 0, maximum) }

        var hue: Double
        if maximum == color.red {
            hue = (color.green - color.blue) / delta
        } else if maximum == color.green {
            hue = (color.blue - color.red) / delta + 2
        } else {
            hue = (color.red - color.green) / delta + 4
        }
        hue /= 6
        if hue < 0 { hue += 1 }
        return (hue, delta / maximum, maximum)
    }

    static func rgb(hue: Double, saturation: Double, brightness: Double) -> RGB {
        let sector = (hue * 6).truncatingRemainder(dividingBy: 6)
        let chroma = brightness * saturation
        let x = chroma * (1 - abs(sector.truncatingRemainder(dividingBy: 2) - 1))
        let m = brightness - chroma
        let (r, g, b): (Double, Double, Double) = switch Int(sector) {
        case 0: (chroma, x, 0)
        case 1: (x, chroma, 0)
        case 2: (0, chroma, x)
        case 3: (0, x, chroma)
        case 4: (x, 0, chroma)
        default: (chroma, 0, x)
        }
        return RGB(red: r + m, green: g + m, blue: b + m)
    }
}
