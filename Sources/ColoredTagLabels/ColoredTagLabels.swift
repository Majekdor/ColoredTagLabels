//
//  ColoredTagLabels.swift
//  ColoredTagLabels
//
//  Created by Kevin Barnes on 12/9/25.
//

import SwiftUI

public struct ColoredTagLabel: View {
    
    @Environment(\.colorScheme) private var colorScheme
    
    let label: String
    let color: String?
    var sfSymbol: String?
    var labelFont: Font
    var symbolFont: Font
    
    public init(
        label: String,
        color: String?,
        sfSymbol: String? = nil,
        labelFont: Font = .callout,
        symbolFont: Font = .footnote
    ) {
        self.label = label
        self.color = color
        self.sfSymbol = sfSymbol
        self.labelFont = labelFont
        self.symbolFont = symbolFont
    }
    
    public var body: some View {
        if #available(iOS 26.0, macOS 26.0, *) {
            tagLabel
                .glassEffect(.regular.tint(backgroundColor).interactive(), in: .capsule)
        } else {
            tagLabel
                .background(
                    (color == nil ? Color.secondary : Color(hex: color!))
                        .opacity(colorScheme == .light ? 0.15 : 0.4)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 50)
                        .stroke(color == nil ? Color.secondary : Color(hex: color!), lineWidth: 3.0)
                }
                .cornerRadius(50)
        }
    }
    
    private var tagLabel: some View {
        HStack {
            if let sfSymbol {
                Image(systemName: sfSymbol)
                    .font(symbolFont)
            }
            
            if !label.isEmpty {
                Text(label)
                    .font(labelFont)
            }
        }
        .foregroundStyle(foregroundColor)
        .padding(.all, 6)
        .padding(.horizontal, 4)
    }
    
    private var foregroundColor: Color {
        if let color {
            return Color(hex: color).adjustedForLegibility()
        }
        
        return .primary
    }
    
    private var backgroundColor: Color {
        if let color {
            return Color(hex: color).opacity(0.15)
        }
        
        return colorScheme == .dark ? Self.darkSurface.opacity(0.15) : .white.opacity(0.15)
    }

    /// The dark sheet a tag sits on: systemGray5 on iOS, and the same color on a Mac, which has no
    /// systemGray5 (`Legibility.darkSurface`).
    private static var darkSurface: Color {
        #if canImport(UIKit)
        Color(uiColor: .systemGray5)
        #else
        let surface = Legibility.darkSurface
        return Color(red: surface.red, green: surface.green, blue: surface.blue)
        #endif
    }
}

#Preview {
    VStack(spacing: 20) {
        ColoredTagLabel(
            label: "Five Stars",
            color: "#80EF80",
            sfSymbol: "star.fill"
        )
        
        ColoredTagLabel(
            label: "McLaren",
            color: "#FF8000"
        )
        
        ColoredTagLabel(
            label: "Carolina",
            color: "#4B9CD3"
        )
        
        ColoredTagLabel(
            label: "Navy",
            color: "#002868",
            sfSymbol: "tree"
        )
        
        ColoredTagLabel(
            label: "Blue",
            color: "#0000FF"
        )
        
        ColoredTagLabel(
            label: "Light Mode",
            color: nil
        )
        .environment(\.colorScheme, .light)
        
        ColoredTagLabel(
            label: "Dark Mode",
            color: nil
        )
        .environment(\.colorScheme, .dark)
    }
}
