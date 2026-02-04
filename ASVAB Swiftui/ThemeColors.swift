//
//  ThemeColors.swift
//  ASVAB Swiftui
//
//  Created by Garry Moyer on 2/3/26.
//

import SwiftUI

extension Color {
    // ─── BASE COLORS ───
    static let bg = Color(hex: "0a0e1a")
    static let surface = Color(hex: "131928")
    static let surface2 = Color(hex: "1a2236")
    static let border = Color(white: 1.0, opacity: 0.06)
    static let textPrimary = Color(hex: "e8eaf0")
    static let textDim = Color(hex: "6b7a99")
    
    // ─── ACCENT COLORS ───
    static let accent = Color(hex: "00d4aa")
    static let accentDim = Color(hex: "00d4aa", opacity: 0.15)
    static let danger = Color(hex: "ff5c6b")
    static let dangerDim = Color(hex: "ff5c6b", opacity: 0.15)
    static let warn = Color(hex: "f0a832")
    static let warnDim = Color(hex: "f0a832", opacity: 0.15)
    
    // ─── SECTION-SPECIFIC ACCENTS ───
    static let accentAR = Color(hex: "5b8cff")
    static let accentARDim = Color(hex: "5b8cff", opacity: 0.15)
    static let accentWK = Color(hex: "c77dff")
    static let accentWKDim = Color(hex: "c77dff", opacity: 0.15)
    static let accentPC = Color(hex: "56c8d8")
    static let accentPCDim = Color(hex: "56c8d8", opacity: 0.15)
    static let accentMK = Color(hex: "f0a832")
    static let accentMKDim = Color(hex: "f0a832", opacity: 0.15)
    
    // ─── HEX INITIALIZER ───
    init(hex: String, opacity: Double = 1.0) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: UInt64
        switch hex.count {
        case 6: // RGB (24-bit)
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: opacity
        )
    }
}

// ─── CUSTOM FONTS ───
extension Font {
    static func sora(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        // TODO: Add Sora font to project and register in Info.plist
        // For now, fallback to system
        return .system(size: size, weight: weight, design: .default)
    }
    
    static func spaceMono(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        // TODO: Add Space Mono font to project
        return .system(size: size, weight: weight, design: .monospaced)
    }
}

// ─── CUSTOM BUTTON STYLES ───
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.sora(15, weight: .bold))
            .foregroundColor(Color.bg)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(Color.accent)
            .cornerRadius(14)
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
    }
}

struct GhostButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.sora(14))
            .foregroundColor(configuration.isPressed ? .accent : .textDim)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color.clear)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(configuration.isPressed ? Color.accent : Color.border, lineWidth: 1)
            )
    }
}
