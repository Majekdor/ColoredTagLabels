//
//  LegibilityTests.swift
//  ColoredTagLabels
//
//  Created by Kevin Barnes on 10/19/26.
//

import Foundation
import Testing
@testable import ColoredTagLabels

private func rgb(_ hex: String) -> RGB {
    let value = UInt64(hex.replacingOccurrences(of: "#", with: ""), radix: 16)!
    return RGB(
        red: Double((value >> 16) & 0xFF) / 255,
        green: Double((value >> 8) & 0xFF) / 255,
        blue: Double(value & 0xFF) / 255
    )
}

private func hex(_ color: RGB) -> String {
    String(format: "#%02X%02X%02X", Int((color.red * 255).rounded()), Int((color.green * 255).rounded()), Int((color.blue * 255).rounded()))
}

/// Navies, saturated blues and purples (which never reached 4.5:1 in Dark Mode before), the
/// pastels that wash out in Light Mode, and the extremes.
private let colors = [
    "#002868", "#1C1C84", "#0000FF", "#000080", "#007AFF", "#4B9CD3", "#8000FF", "#AF52DE",
    "#800000", "#FF0000", "#FF8000", "#80EF80", "#90EE90", "#EEDAB5", "#FFFF00", "#C19A6B",
    "#000000", "#FFFFFF", "#808080",
]

struct LegibilityTests {

    @Test(arguments: colors, [false, true])
    func everyColorReads(hexCode: String, isDark: Bool) {
        let color = rgb(hexCode)
        let legible = Legibility.legible(color, isDark: isDark)
        let contrast = Legibility.contrastRatio(legible, Legibility.background(for: color, isDark: isDark))
        #expect(contrast >= Legibility.minimumContrast, "\(hexCode) → \(hex(legible)) is \(contrast):1")
    }

    @Test(arguments: colors, [false, true])
    func keepsTheHue(hexCode: String, isDark: Bool) {
        let color = rgb(hexCode)
        let legible = Legibility.legible(color, isDark: isDark)
        let before = Legibility.hsb(color)
        let after = Legibility.hsb(legible)
        guard before.saturation > 0.05, after.saturation > 0.05 else { return }
        let drift = abs(before.hue - after.hue)
        #expect(min(drift, 1 - drift) < 0.01, "\(hexCode) → \(hex(legible))")
    }

    @Test func leavesALegibleColorAlone() {
        let yellow = rgb("#FFCC00")
        #expect(Legibility.legible(yellow, isDark: true) == yellow)
        let maroon = rgb("#800000")
        #expect(Legibility.legible(maroon, isDark: false) == maroon)
    }

    /// Full brightness alone leaves navy as pure blue, about 2:1 on the dark sheet, so it has to
    /// move toward white too.
    @Test func navyInDarkModeGoesPale() {
        let legible = Legibility.legible(rgb("#002868"), isDark: true)
        let (_, saturation, brightness) = Legibility.hsb(legible)
        #expect(brightness == 1)
        #expect(saturation < 0.75)
    }

    @Test(arguments: colors)
    func hsbRoundTrips(hexCode: String) {
        let color = rgb(hexCode)
        let (h, s, b) = Legibility.hsb(color)
        #expect(hex(Legibility.rgb(hue: h, saturation: s, brightness: b)) == hexCode)
    }
}
