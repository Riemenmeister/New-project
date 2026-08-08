import Testing
import SwiftUI
@testable import AegisMobile

@Suite("ThemeManager Tests")
struct ThemeManagerTests {

    @Test("Default theme has system color scheme")
    @MainActor
    func defaultTheme() {
        let manager = ThemeManager()
        #expect(manager.colorScheme == .system)
        #expect(manager.accentColor == .blue)
        #expect(!manager.isHighContrast)
        #expect(manager.fontScale == .medium)
    }

    @Test("Set color scheme persists")
    @MainActor
    func setColorScheme() {
        let manager = ThemeManager()
        manager.setColorScheme(.dark)
        #expect(manager.colorScheme == .dark)
    }

    @Test("Set accent color persists")
    @MainActor
    func setAccentColor() {
        let manager = ThemeManager()
        manager.setAccentColor(.purple)
        #expect(manager.accentColor == .purple)
    }

    @Test("Toggle high contrast")
    @MainActor
    func toggleHighContrast() {
        let manager = ThemeManager()
        #expect(!manager.isHighContrast)
        manager.toggleHighContrast()
        #expect(manager.isHighContrast)
        manager.toggleHighContrast()
        #expect(!manager.isHighContrast)
    }

    @Test("Set font scale persists")
    @MainActor
    func setFontScale() {
        let manager = ThemeManager()
        manager.setFontScale(.large)
        #expect(manager.fontScale == .large)
    }

    @Test("System color scheme resolves to nil")
    @MainActor
    func systemColorScheme() {
        let manager = ThemeManager()
        manager.setColorScheme(.system)
        #expect(manager.resolvedColorScheme == nil)
    }

    @Test("Light color scheme resolves to light")
    @MainActor
    func lightColorScheme() {
        let manager = ThemeManager()
        manager.setColorScheme(.light)
        #expect(manager.resolvedColorScheme == .light)
    }

    @Test("Dark color scheme resolves to dark")
    @MainActor
    func darkColorScheme() {
        let manager = ThemeManager()
        manager.setColorScheme(.dark)
        #expect(manager.resolvedColorScheme == .dark)
    }

    @Test("Accent color resolves to SwiftUI Color")
    @MainActor
    func accentColorResolution() {
        let manager = ThemeManager()
        #expect(manager.resolvedAccentColor == .blue)
        manager.setAccentColor(.red)
        #expect(manager.resolvedAccentColor == .red)
    }

    @Test("Font multiplier is correct for each scale")
    @MainActor
    func fontMultipliers() {
        let manager = ThemeManager()
        manager.setFontScale(.small)
        #expect(manager.resolvedFontMultiplier == 0.9)
        manager.setFontScale(.medium)
        #expect(manager.resolvedFontMultiplier == 1.0)
        manager.setFontScale(.large)
        #expect(manager.resolvedFontMultiplier == 1.15)
        manager.setFontScale(.extraLarge)
        #expect(manager.resolvedFontMultiplier == 1.3)
    }
}

@Suite("AppColorScheme Tests")
struct AppColorSchemeTests {

    @Test("All cases have labels")
    func labels() {
        for scheme in AppColorScheme.allCases {
            #expect(!scheme.label.isEmpty)
        }
    }

    @Test("All cases have system images")
    func systemImages() {
        for scheme in AppColorScheme.allCases {
            #expect(!scheme.systemImage.isEmpty)
        }
    }

    @Test("IDs are unique")
    func uniqueIDs() {
        let ids = AppColorScheme.allCases.map(\.id)
        #expect(Set(ids).count == ids.count)
    }
}

@Suite("AppAccentColor Tests")
struct AppAccentColorTests {

    @Test("All cases have labels")
    func labels() {
        for color in AppAccentColor.allCases {
            #expect(!color.label.isEmpty)
        }
    }

    @Test("All cases have valid colors")
    func validColors() {
        for color in AppAccentColor.allCases {
            let _ = color.color
        }
    }

    @Test("IDs are unique")
    func uniqueIDs() {
        let ids = AppAccentColor.allCases.map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    @Test("Default is blue")
    func defaultBlue() {
        #expect(AppAccentColor.blue.color == .blue)
    }
}

@Suite("FontScale Tests")
struct FontScaleTests {

    @Test("All cases have labels")
    func labels() {
        for scale in FontScale.allCases {
            #expect(!scale.label.isEmpty)
        }
    }

    @Test("All cases have valid multipliers")
    func validMultipliers() {
        for scale in FontScale.allCases {
            #expect(scale.multiplier > 0)
            #expect(scale.multiplier <= 2.0)
        }
    }

    @Test("IDs are unique")
    func uniqueIDs() {
        let ids = FontScale.allCases.map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    @Test("Medium is 1.0")
    func mediumIsOne() {
        #expect(FontScale.medium.multiplier == 1.0)
    }

    @Test("Small is less than medium")
    func smallLessThanMedium() {
        #expect(FontScale.small.multiplier < FontScale.medium.multiplier)
    }

    @Test("Large is greater than medium")
    func largeGreaterThanMedium() {
        #expect(FontScale.large.multiplier > FontScale.medium.multiplier)
    }

    @Test("Extra large is greatest")
    func extraLargestGreatest() {
        #expect(FontScale.extraLarge.multiplier > FontScale.large.multiplier)
    }
}
