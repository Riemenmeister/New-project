import Foundation
import SwiftUI
import Observation

@MainActor
@Observable
public final class ThemeManager {
    public var colorScheme: AppColorScheme
    public var accentColor: AppAccentColor
    public var isHighContrast: Bool
    public var fontScale: FontScale

    private let colorSchemeKey = "aegis_theme_color_scheme"
    private let accentColorKey = "aegis_theme_accent_color"
    private let highContrastKey = "aegis_theme_high_contrast"
    private let fontScaleKey = "aegis_theme_font_scale"

    public init() {
        self.colorScheme = AppColorScheme(rawValue: PersistenceHelper.string(forKey: "aegis_theme_color_scheme") ?? "system") ?? .system
        self.accentColor = AppAccentColor(rawValue: PersistenceHelper.string(forKey: "aegis_theme_accent_color") ?? "blue") ?? .blue
        self.isHighContrast = PersistenceHelper.bool(forKey: "aegis_theme_high_contrast")
        self.fontScale = FontScale(rawValue: PersistenceHelper.string(forKey: "aegis_theme_font_scale") ?? "medium") ?? .medium
    }

    // MARK: - Color Scheme

    public var resolvedColorScheme: ColorScheme? {
        switch colorScheme {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }

    public func setColorScheme(_ scheme: AppColorScheme) {
        colorScheme = scheme
        PersistenceHelper.set(scheme.rawValue, forKey: colorSchemeKey)
    }

    // MARK: - Accent Color

    public var resolvedAccentColor: Color {
        accentColor.color
    }

    public func setAccentColor(_ color: AppAccentColor) {
        accentColor = color
        PersistenceHelper.set(color.rawValue, forKey: accentColorKey)
    }

    // MARK: - High Contrast

    public func toggleHighContrast() {
        isHighContrast.toggle()
        PersistenceHelper.set(isHighContrast, forKey: highContrastKey)
    }

    // MARK: - Font Scale

    public var resolvedFontMultiplier: CGFloat {
        fontScale.multiplier
    }

    public func setFontScale(_ scale: FontScale) {
        fontScale = scale
        PersistenceHelper.set(scale.rawValue, forKey: fontScaleKey)
    }

    // MARK: - Convenience

    public func applyToEnvironment() {
        // Called from app entry to apply theme
    }
}

// MARK: - Color Scheme

public enum AppColorScheme: String, CaseIterable, Identifiable, Sendable {
    case system
    case light
    case dark

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .system: String(localized: "theme.colorscheme.system")
        case .light: String(localized: "theme.colorscheme.light")
        case .dark: String(localized: "theme.colorscheme.dark")
        }
    }

    public var systemImage: String {
        switch self {
        case .system: "circle.lefthalf.filled"
        case .light: "sun.max.fill"
        case .dark: "moon.fill"
        }
    }
}

// MARK: - Accent Color

public enum AppAccentColor: String, CaseIterable, Identifiable, Sendable {
    case blue
    case purple
    case pink
    case red
    case orange
    case yellow
    case green
    case teal
    case cyan
    case indigo

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .blue: String(localized: "theme.accent.blue")
        case .purple: String(localized: "theme.accent.purple")
        case .pink: String(localized: "theme.accent.pink")
        case .red: String(localized: "theme.accent.red")
        case .orange: String(localized: "theme.accent.orange")
        case .yellow: String(localized: "theme.accent.yellow")
        case .green: String(localized: "theme.accent.green")
        case .teal: String(localized: "theme.accent.teal")
        case .cyan: String(localized: "theme.accent.cyan")
        case .indigo: String(localized: "theme.accent.indigo")
        }
    }

    public var color: Color {
        switch self {
        case .blue: .blue
        case .purple: .purple
        case .pink: .pink
        case .red: .red
        case .orange: .orange
        case .yellow: .yellow
        case .green: .green
        case .teal: .teal
        case .cyan: .cyan
        case .indigo: .indigo
        }
    }
}

// MARK: - Font Scale

public enum FontScale: String, CaseIterable, Identifiable, Sendable {
    case small
    case medium
    case large
    case extraLarge

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .small: String(localized: "theme.font.small")
        case .medium: String(localized: "theme.font.medium")
        case .large: String(localized: "theme.font.large")
        case .extraLarge: String(localized: "theme.font.extralarge")
        }
    }

    public var multiplier: CGFloat {
        switch self {
        case .small: 0.9
        case .medium: 1.0
        case .large: 1.15
        case .extraLarge: 1.3
        }
    }
}
