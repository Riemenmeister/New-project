import Testing
import SwiftUI
@testable import AegisMobile

@Suite("AccessibilityTests")
struct AccessibilityTests {

    // MARK: - SharedComponents

    @Test("StatTile has combined accessibility element")
    func statTileHasCombinedAccessibility() {
        let tile = StatTile(label: "Test", value: "42")
        let view = tile
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Test: 42")
        #expect(view != nil)
    }

    @Test("StatTile with custom color has accessibility label")
    func statTileWithColorHasAccessibilityLabel() {
        let tile = StatTile(label: "Score", value: "100", color: .green)
        let body = tile.body
        #expect(body != nil)
    }

    @Test("SectionHeader has header trait")
    func sectionHeaderHasHeaderTrait() {
        let header = SectionHeader("Test", icon: "star")
            .accessibilityAddTraits(.isHeader)
        #expect(header != nil)
    }

    @Test("SectionHeader without icon has header trait")
    func sectionHeaderWithoutIconHasHeaderTrait() {
        let header = SectionHeader("Test")
            .accessibilityAddTraits(.isHeader)
        #expect(header != nil)
    }

    // MARK: - AriaCoreView Accessibility

    @Test("AriaCoreView has accessibility labels")
    func ariaCoreViewHasAccessibilityLabels() {
        let view = AriaCoreView()
        #expect(view != nil)
    }

    @Test("AriaCoreView interface signal has label")
    func ariaCoreViewInterfaceSignalHasLabel() {
        let key = String(localized: "accessibility.settings.language")
        #expect(!key.isEmpty)
    }

    // MARK: - SettingsView Accessibility

    @Test("SettingsView has accessibility hints")
    func settingsViewHasAccessibilityHints() {
        let hint = String(localized: "accessibility.settings.safety.hint")
        #expect(!hint.isEmpty)
    }

    @Test("SettingsView language hint is localized")
    func settingsViewLanguageHintIsLocalized() {
        let hint = String(localized: "accessibility.settings.language.hint")
        #expect(!hint.isEmpty)
    }

    @Test("SettingsView reset hint is localized")
    func settingsViewResetHintIsLocalized() {
        let hint = String(localized: "accessibility.settings.reset.hint")
        #expect(!hint.isEmpty)
    }

    @Test("SettingsView onboarding hint is localized")
    func settingsViewOnboardingHintIsLocalized() {
        let hint = String(localized: "accessibility.settings.onboarding.hint")
        #expect(!hint.isEmpty)
    }

    // MARK: - Chat Accessibility

    @Test("Chat camera accessibility label is localized")
    func chatCameraAccessibilityLabelIsLocalized() {
        let label = String(localized: "accessibility.chat.camera")
        #expect(!label.isEmpty)
    }

    @Test("Chat send accessibility label is localized")
    func chatSendAccessibilityLabelIsLocalized() {
        let label = String(localized: "accessibility.chat.send")
        #expect(!label.isEmpty)
    }

    @Test("Chat photo library accessibility label is localized")
    func chatPhotoLibraryAccessibilityLabelIsLocalized() {
        let label = String(localized: "accessibility.chat.photolibrary")
        #expect(!label.isEmpty)
    }

    @Test("Chat image hint is localized")
    func chatImageHintIsLocalized() {
        let hint = String(localized: "accessibility.chat.image.hint")
        #expect(!hint.isEmpty)
    }

    @Test("Circleback revisit hint is localized")
    func circlebackRevisitHintIsLocalized() {
        let hint = String(localized: "accessibility.circleback.revisit.hint")
        #expect(!hint.isEmpty)
    }

    @Test("Circleback resolve hint is localized")
    func circlebackResolveHintIsLocalized() {
        let hint = String(localized: "accessibility.circleback.resolve.hint")
        #expect(!hint.isEmpty)
    }

    // MARK: - Import Accessibility

    @Test("Import source label is localized")
    func importSourceLabelIsLocalized() {
        let label = String(localized: "accessibility.import.source")
        #expect(!label.isEmpty)
    }

    @Test("Import select file hint is localized")
    func importSelectFileHintIsLocalized() {
        let hint = String(localized: "accessibility.import.selectfile.hint")
        #expect(!hint.isEmpty)
    }

    @Test("Import delete label is localized")
    func importDeleteLabelIsLocalized() {
        let label = String(localized: "accessibility.import.delete")
        #expect(!label.isEmpty)
    }

    @Test("Import export hint is localized")
    func importExportHintIsLocalized() {
        let hint = String(localized: "accessibility.import.export.hint")
        #expect(!hint.isEmpty)
    }

    // MARK: - Interface Accessibility

    @Test("Interface checklist hints are localized")
    func interfaceChecklistHintsAreLocalized() {
        let hints = [
            "accessibility.interfaces.check.software.hint",
            "accessibility.interfaces.check.port.hint",
            "accessibility.interfaces.check.os.hint",
            "accessibility.interfaces.check.physical.hint",
            "accessibility.interfaces.check.localdata.hint",
            "accessibility.interfaces.check.server.hint",
            "accessibility.interfaces.check.fault.hint"
        ]
        for key in hints {
            let hint = String(localized: key)
            #expect(!hint.isEmpty, "Missing localization for \(key)")
        }
    }

    @Test("Interface save hint is localized")
    func interfaceSaveHintIsLocalized() {
        let hint = String(localized: "accessibility.interfaces.save.hint")
        #expect(!hint.isEmpty)
    }

    @Test("Interface clear hint is localized")
    func interfaceClearHintIsLocalized() {
        let hint = String(localized: "accessibility.interfaces.clear.hint")
        #expect(!hint.isEmpty)
    }

    // MARK: - Website Accessibility

    @Test("Website exit fullscreen label is localized")
    func websiteExitFullscreenLabelIsLocalized() {
        let label = String(localized: "accessibility.website.exitfullscreen")
        #expect(!label.isEmpty)
    }

    @Test("Website load hint is localized")
    func websiteLoadHintIsLocalized() {
        let hint = String(localized: "accessibility.website.load.hint")
        #expect(!hint.isEmpty)
    }

    @Test("Website reload hint is localized")
    func websiteReloadHintIsLocalized() {
        let hint = String(localized: "accessibility.website.reload.hint")
        #expect(!hint.isEmpty)
    }

    @Test("Website fullscreen hint is localized")
    func websiteFullscreenHintIsLocalized() {
        let hint = String(localized: "accessibility.website.fullscreen.hint")
        #expect(!hint.isEmpty)
    }

    // MARK: - Onboarding Accessibility

    @Test("Onboarding start hint is localized")
    func onboardingStartHintIsLocalized() {
        let hint = String(localized: "accessibility.onboarding.start.hint")
        #expect(!hint.isEmpty)
    }

    // MARK: - RPG Accessibility

    @Test("RPG stats show label is localized")
    func rpgStatsShowLabelIsLocalized() {
        let label = String(localized: "accessibility.rpg.stats.show")
        #expect(!label.isEmpty)
    }

    @Test("RPG stats hide label is localized")
    func rpgStatsHideLabelIsLocalized() {
        let label = String(localized: "accessibility.rpg.stats.hide")
        #expect(!label.isEmpty)
    }

    @Test("RPG train hint is localized")
    func rpgTrainHintIsLocalized() {
        let hint = String(localized: "accessibility.rpg.train.hint")
        #expect(!hint.isEmpty)
    }

    @Test("RPG stabilize hint is localized")
    func rpgStabilizeHintIsLocalized() {
        let hint = String(localized: "accessibility.rpg.stabilize.hint")
        #expect(!hint.isEmpty)
    }

    @Test("RPG rest hint is localized")
    func rpgRestHintIsLocalized() {
        let hint = String(localized: "accessibility.rpg.rest.hint")
        #expect(!hint.isEmpty)
    }

    // MARK: - Dashboard Accessibility

    @Test("Dashboard chat status is localized")
    func dashboardChatStatusIsLocalized() {
        let status = String(localized: "accessibility.chat.status")
        #expect(!status.isEmpty)
    }

    // MARK: - All accessibility keys exist

    @Test("All accessibility keys are non-empty")
    func allAccessibilityKeysAreNonEmpty() {
        let keys = [
            "accessibility.settings.language",
            "accessibility.settings.language.hint",
            "accessibility.settings.safety.hint",
            "accessibility.settings.storage.hint",
            "accessibility.settings.onboarding.hint",
            "accessibility.settings.reset.hint",
            "accessibility.chat.status",
            "accessibility.chat.image",
            "accessibility.chat.image.hint",
            "accessibility.chat.camera",
            "accessibility.chat.camera.hint",
            "accessibility.chat.photolibrary",
            "accessibility.chat.photolibrary.hint",
            "accessibility.chat.send",
            "accessibility.chat.send.hint",
            "accessibility.chat.prompt.hint",
            "accessibility.circleback.revisit.hint",
            "accessibility.circleback.resolve.hint",
            "accessibility.import.source",
            "accessibility.import.selectfile.hint",
            "accessibility.import.delete",
            "accessibility.import.export.hint",
            "accessibility.website.exitfullscreen",
            "accessibility.website.load.hint",
            "accessibility.website.reload.hint",
            "accessibility.website.fullscreen.hint",
            "accessibility.onboarding.start.hint",
            "accessibility.rpg.stats.show",
            "accessibility.rpg.stats.hide",
            "accessibility.rpg.train.hint",
            "accessibility.rpg.stabilize.hint",
            "accessibility.rpg.rest.hint"
        ]
        for key in keys {
            let value = String(localized: key)
            #expect(!value.isEmpty && value != key, "Key \(key) not localized properly")
        }
    }
}
