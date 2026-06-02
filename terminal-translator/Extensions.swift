//
//  Extensions.swift
//  terminal-translator
//

import SwiftUI
import AppKit

// MARK: - Color

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:  (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:  (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:  (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 200, 200, 200)
        }
        self.init(.sRGB,
                  red: Double(r) / 255,
                  green: Double(g) / 255,
                  blue: Double(b) / 255,
                  opacity: Double(a) / 255)
    }

    static let accent      = Color.accentColor
    static let accentDark  = Color.accentColor.opacity(0.8)
    static let dividerLine = Color(NSColor.separatorColor)
    static let textPrimary = Color.primary
    static let textSecondary = Color.secondary
    static let textTertiary  = Color(NSColor.tertiaryLabelColor)
    static let surfaceLight  = Color(NSColor.controlBackgroundColor).opacity(0.6)
    static let panelBackground = Color(NSColor.windowBackgroundColor)
    static let panelTopGlow = Color.accent.opacity(0.16)
    static let surfaceBase = Color(NSColor.controlBackgroundColor).opacity(0.72)
    static let surfaceElevated = Color.white.opacity(0.08)
    static let borderSubtle = Color.white.opacity(0.10)
    static let shadowStrong = Color.black.opacity(0.18)
    static let shadowSoft = Color.black.opacity(0.08)
}

// MARK: - VisualEffectView

struct VisualEffectView: NSViewRepresentable {
    var material: NSVisualEffectView.Material
    var blendingMode: NSVisualEffectView.BlendingMode

    func makeNSView(context: Context) -> NSVisualEffectView {
        let v = NSVisualEffectView()
        v.material = material
        v.blendingMode = blendingMode
        v.state = .active
        v.isEmphasized = true
        return v
    }

    func updateNSView(_ v: NSVisualEffectView, context: Context) {
        v.material = material
        v.blendingMode = blendingMode
    }
}

// MARK: - Shared Styles

struct GlassCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.surfaceElevated, Color.surfaceBase],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.borderSubtle, lineWidth: 1)
            )
            .shadow(color: .shadowSoft, radius: 10, x: 0, y: 8)
    }
}

struct CapsuleButtonModifier: ViewModifier {
    let filled: Bool

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                Capsule(style: .continuous)
                    .fill(
                        filled
                        ? AnyShapeStyle(
                            LinearGradient(
                                colors: [Color.accent.opacity(0.95), Color.accent.opacity(0.72)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        : AnyShapeStyle(Color.surfaceLight)
                    )
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(filled ? Color.white.opacity(0.14) : Color.borderSubtle, lineWidth: 1)
            )
            .shadow(color: filled ? .accent.opacity(0.24) : .clear, radius: 10, x: 0, y: 6)
    }
}

extension View {
    func glassCard() -> some View {
        modifier(GlassCardModifier())
    }

    func capsuleButtonStyle(filled: Bool = false) -> some View {
        modifier(CapsuleButtonModifier(filled: filled))
    }
}
