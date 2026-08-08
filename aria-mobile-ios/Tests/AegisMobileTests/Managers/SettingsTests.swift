import Testing
@testable import AegisMobile

@Suite("SettingsTests")
struct SettingsTests {

    // MARK: - Language Keys

    @Test("Language section labels are not empty")
    func languageSectionLabelsAreNotEmpty() {
        let labels = [
            String(localized: "settings.section.language"),
            String(localized: "settings.language"),
            String(localized: "settings.language.hint")
        ]
        for label in labels {
            #expect(!label.isEmpty)
        }
    }

    // MARK: - Storage Keys

    @Test("Storage section labels are not empty")
    func storageSectionLabelsAreNotEmpty() {
        let labels = [
            String(localized: "settings.section.storage"),
            String(localized: "settings.rpgstorage"),
            String(localized: "settings.hosts"),
            String(localized: "settings.images"),
            String(localized: "settings.events"),
            String(localized: "settings.fortified")
        ]
        for label in labels {
            #expect(!label.isEmpty)
        }
    }

    @Test("Storage detail labels are not empty")
    func storageDetailLabelsAreNotEmpty() {
        let labels = [
            String(localized: "settings.storage.total"),
            String(localized: "settings.storage.items"),
            String(localized: "settings.storage.bundles"),
            String(localized: "settings.storage.messages"),
            String(localized: "settings.storage.events"),
            String(localized: "settings.storage.nodes")
        ]
        for label in labels {
            #expect(!label.isEmpty)
        }
    }

    // MARK: - Debug Keys

    @Test("Debug section labels are not empty")
    func debugSectionLabelsAreNotEmpty() {
        let labels = [
            String(localized: "settings.section.debug"),
            String(localized: "settings.onboarding"),
            String(localized: "settings.complete"),
            String(localized: "settings.pending"),
            String(localized: "settings.storagelayer"),
            String(localized: "settings.datasync"),
            String(localized: "settings.async"),
            String(localized: "settings.securitymodel"),
            String(localized: "settings.localonly")
        ]
        for label in labels {
            #expect(!label.isEmpty)
        }
    }

    // MARK: - Reset Keys

    @Test("Reset section labels are not empty")
    func resetSectionLabelsAreNotEmpty() {
        let labels = [
            String(localized: "settings.section.reset"),
            String(localized: "settings.resetall"),
            String(localized: "settings.resetall.confirm.title"),
            String(localized: "settings.resetall.confirm.message"),
            String(localized: "settings.resetall.confirm.yes")
        ]
        for label in labels {
            #expect(!label.isEmpty)
        }
    }

    // MARK: - Bundle Name Key

    @Test("Bundle name label is not empty")
    func bundleNameLabelIsNotEmpty() {
        let label = String(localized: "settings.bundlename")
        #expect(!label.isEmpty)
    }

    // MARK: - Existing Settings Keys

    @Test("All existing settings keys are not empty")
    func allExistingSettingsKeysAreNotEmpty() {
        let labels = [
            String(localized: "settings.section.appinfo"),
            String(localized: "settings.section.sourcestatus"),
            String(localized: "settings.section.safety"),
            String(localized: "settings.section.autonomy"),
            String(localized: "settings.section.data"),
            String(localized: "settings.section.interpretation"),
            String(localized: "settings.section.onboarding"),
            String(localized: "settings.version"),
            String(localized: "settings.build"),
            String(localized: "settings.platform"),
            String(localized: "settings.currentsource"),
            String(localized: "settings.imports"),
            String(localized: "settings.hoststotal"),
            String(localized: "settings.alertstotal"),
            String(localized: "settings.showdetails"),
            String(localized: "settings.safety.nopolling"),
            String(localized: "settings.safety.noremote"),
            String(localized: "settings.safety.nousb"),
            String(localized: "settings.safety.noalerts"),
            String(localized: "settings.safety.nodevice"),
            String(localized: "settings.safety.unconfirmed"),
            String(localized: "settings.lastcheck"),
            String(localized: "settings.norequest"),
            String(localized: "settings.importstorage"),
            String(localized: "settings.chatstorage"),
            String(localized: "settings.interfacesstorage"),
            String(localized: "settings.ariacore"),
            String(localized: "settings.active"),
            String(localized: "settings.empty"),
            String(localized: "settings.interpretation.text"),
            String(localized: "settings.showonboarding")
        ]
        for label in labels {
            #expect(!label.isEmpty)
        }
    }

    // MARK: - Reset Functionality

    @Test("AriaChatStore reset clears messages")
    func ariaChatStoreResetClearsMessages() async {
        let chatStore = await AriaChatStore()
        await chatStore.reset()
        let count = await chatStore.messages.count
        #expect(count == 1) // seed message
    }

    @Test("AriaCoreStore clearInterfaceEvents clears events")
    func ariaCoreStoreClearInterfaceEventsClearsEvents() async {
        let coreStore = await AriaCoreStore()
        await coreStore.clearInterfaceEvents()
        let count = await coreStore.interfaceEreignisse.count
        #expect(count == 0)
    }
}
