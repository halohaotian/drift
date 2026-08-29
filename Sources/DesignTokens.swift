// DesignTokens.swift
// Preset B (温暖米黄) — warm cream + warm dark, with deliberate non-uniform radii.
// Locked from product-strategy.md §3.

import SwiftUI

enum DesignTokens {

    // MARK: - Colors
    enum Colors {
        // Backgrounds
        static let bgLight = Color(red: 0.980, green: 0.969, blue: 0.949)        // #FAF7F2 warm cream
        static let bgDark  = Color(red: 0.122, green: 0.118, blue: 0.106)        // #1F1E1B warm gray (NOT pure black)

        // Foreground
        static let textPrimaryLight   = Color(red: 0.235, green: 0.227, blue: 0.212)  // #3C3A36 (8.7:1 on cream — AAA)
        static let textSecondaryLight = Color(red: 0.42, green: 0.40, blue: 0.38)    // #6B6661
        static let textPrimaryDark    = Color(red: 0.91, green: 0.90, blue: 0.87)    // #E8E5DE
        static let textSecondaryDark  = Color(red: 0.65, green: 0.62, blue: 0.58)    // #A6A093

        // Accent — single warm orange, like a sealed wax stamp
        static let accent = Color(red: 1.00, green: 0.584, blue: 0.0)            // #FF9500
        static let accentDeep = Color(red: 0.78, green: 0.40, blue: 0.05)        // darker for pressed

        // Subtle dividers, hairlines
        static let dividerLight = Color(red: 0.91, green: 0.90, blue: 0.87)
        static let dividerDark  = Color(red: 0.20, green: 0.19, blue: 0.17)

        // Card surface (slightly lifted from bg)
        static let surfaceLight = Color(red: 0.99, green: 0.98, blue: 0.965)
        static let surfaceDark  = Color(red: 0.155, green: 0.15, blue: 0.135)

        // AI bubble
        static let aiBubbleLight = Color(red: 0.95, green: 0.93, blue: 0.90)
        static let aiBubbleDark  = Color(red: 0.18, green: 0.175, blue: 0.16)
    }

    // MARK: - Typography
    enum Fonts {
        // Use system fonts only (苹方 / SF Pro) — no custom fonts to avoid asset bloat
        static let questionTitle = Font.system(size: 22, weight: .regular, design: .serif)  // serif for the "letter" feel
        static let body          = Font.system(size: 17, weight: .regular)
        static let bodyEmph      = Font.system(size: 17, weight: .medium)
        static let aiResponse    = Font.system(size: 17, weight: .regular)
        static let meta          = Font.system(size: 13, weight: .regular)
        static let streak        = Font.system(size: 14, weight: .semibold)
        static let button        = Font.system(size: 16, weight: .medium)
    }

    // MARK: - Spacing
    enum Spacing {
        static let xs: CGFloat = 4
        static let s:  CGFloat = 8
        static let m:  CGFloat = 16
        static let l:  CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }

    // MARK: - Radius (deliberately non-uniform, anti AI-taste)
    enum Radius {
        static let button:    CGFloat = 12
        static let card:      CGFloat = 18
        static let bubble:    CGFloat = 14
        static let streakTag: CGFloat = 6
    }

    // MARK: - Motion (spring-based, per Part 3 §4)
    enum Motion {
        // Buttons: short, snappy
        static let press  = Animation.spring(response: 0.25, dampingFraction: 0.7)
        // Page transitions: deliberate
        static let page   = Animation.spring(response: 0.35, dampingFraction: 0.85)
        // Popups / sheets: a touch bouncier
        static let popup  = Animation.spring(response: 0.4,  dampingFraction: 0.75)
        // Card-in from bottom: "opening a letter"
        static let letter = Animation.spring(response: 0.5,  dampingFraction: 0.85)
        // Typewriter cadence
        static let typewriterCharDelay: TimeInterval = 0.030  // 30ms per char
    }

    // MARK: - Haptics
    enum Haptic {
        static func streakIncrement() {
            let g = UINotificationFeedbackGenerator()
            g.notificationOccurred(.success)
        }
        static func longPress() {
            let g = UIImpactFeedbackGenerator(style: .medium)
            g.impactOccurred()
        }
        static func send() {
            let g = UISelectionFeedbackGenerator()
            g.selectionChanged()
        }
    }
}

// Color hex bridge for Asset Catalog
extension Color {
    init(hex: UInt32, opacity: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8)  & 0xFF) / 255.0
        let b = Double(hex         & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b, opacity: opacity)
    }
}
