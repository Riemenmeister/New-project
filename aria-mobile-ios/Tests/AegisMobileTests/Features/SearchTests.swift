import Testing
import Foundation
@testable import AegisMobile

@Suite("SearchTests")
struct SearchTests {

    // MARK: - SearchStore Init

    @Test("SearchStore initializes with empty query")
    func searchStoreInitializesWithEmptyQuery() {
        let store = SearchStore()
        #expect(store.query.isEmpty)
        #expect(store.results.isEmpty)
    }

    @Test("SearchStore default module is .all")
    func searchStoreDefaultModuleIsAll() {
        let store = SearchStore()
        #expect(store.selectedModule == .all)
    }

    // MARK: - SearchModule

    @Test("SearchModule has correct count")
    func searchModuleHasCorrectCount() {
        #expect(SearchStore.SearchModule.allCases.count == 6)
    }

    @Test("SearchModule all has label")
    func searchModuleAllHasLabel() {
        let label = SearchStore.SearchModule.all.label
        #expect(!label.isEmpty)
    }

    @Test("SearchModule chat has label")
    func searchModuleChatHasLabel() {
        let label = SearchStore.SearchModule.chat.label
        #expect(!label.isEmpty)
    }

    @Test("SearchModule imports has label")
    func searchModuleImportsHasLabel() {
        let label = SearchStore.SearchModule.imports.label
        #expect(!label.isEmpty)
    }

    @Test("SearchModule interfaces has label")
    func searchModuleInterfacesHasLabel() {
        let label = SearchStore.SearchModule.interfaces.label
        #expect(!label.isEmpty)
    }

    @Test("SearchModule core has label")
    func searchModuleCoreHasLabel() {
        let label = SearchStore.SearchModule.core.label
        #expect(!label.isEmpty)
    }

    @Test("SearchModule training has label")
    func searchModuleTrainingHasLabel() {
        let label = SearchStore.SearchModule.training.label
        #expect(!label.isEmpty)
    }

    // MARK: - SearchResultModule

    @Test("SearchResultModule has correct cases")
    func expectedResultModuleCases() {
        let cases = SearchStore.SearchResultModule.allCases
        #expect(cases.count == 5)
    }

    @Test("SearchResultModule labels are non-empty")
    func resultModuleLabelsAreNonEmpty() {
        for module in SearchStore.SearchResultModule.allCases {
            #expect(!module.label.isEmpty, "Module \(module) has empty label")
        }
    }

    // MARK: - SearchResult

    @Test("SearchResult has unique id")
    func searchResultHasUniqueId() {
        let r1 = SearchStore.SearchResult(module: .chat, title: "A", subtitle: "B", detail: "C", icon: "star")
        let r2 = SearchStore.SearchResult(module: .chat, title: "A", subtitle: "B", detail: "C", icon: "star")
        #expect(r1.id != r2.id)
    }

    @Test("SearchResult stores module correctly")
    func searchResultStoresModuleCorrectly() {
        let result = SearchStore.SearchResult(module: .importModule, title: "Test", subtitle: "Sub", detail: "Detail", icon: "tray")
        #expect(result.module == .importModule)
    }

    @Test("SearchResult stores title correctly")
    func searchResultStoresTitleCorrectly() {
        let result = SearchStore.SearchResult(module: .core, title: "Autonomy Check", subtitle: "Blocked", detail: "Rule 1", icon: "shield")
        #expect(result.title == "Autonomy Check")
    }

    @Test("SearchResult stores icon correctly")
    func searchResultStoresIconCorrectly() {
        let result = SearchStore.SearchResult(module: .training, title: "Node", subtitle: "Details", detail: "", icon: "sparkles")
        #expect(result.icon == "sparkles")
    }

    @Test("SearchResult with match ranges stores correctly")
    func searchResultWithMatchRangesStoresCorrectly() {
        let text = "Hello World"
        let query = "world"
        let ranges = text.lowercased().ranges(of: query)
        let result = SearchStore.SearchResult(module: .chat, title: text, subtitle: "", detail: "", icon: "bubble", matchRanges: ranges)
        #expect(!result.matchRanges.isEmpty)
    }

    // MARK: - Empty Query

    @Test("Empty query returns no results")
    func emptyQueryReturnsNoResults() {
        let store = SearchStore()
        let chat = AriaChatStore()
        let imp = AegisImportStore()
        let intf = InterfaceShutdownStore()
        let core = AriaCoreStore()
        let rpg = NodeRPGStore()

        store.query = ""
        store.search(chatStore: chat, importStore: imp, interfaceStore: intf, coreStore: core, rpgStore: rpg)
        #expect(store.results.isEmpty)
    }

    // MARK: - Chat Search

    @Test("Chat search finds matching messages")
    func chatSearchFindsMatchingMessages() {
        let store = SearchStore()
        let chat = AriaChatStore()
        let imp = AegisImportStore()
        let intf = InterfaceShutdownStore()
        let core = AriaCoreStore()
        let rpg = NodeRPGStore()

        chat.send("Hallo Welt", mode: .free, voice: .calm, hostCount: 0, source: .manual)
        store.query = "Welt"
        store.search(chatStore: chat, importStore: imp, interfaceStore: intf, coreStore: core, rpgStore: rpg)

        let chatResults = store.results.filter { $0.module == .chat }
        #expect(chatResults.count >= 1)
    }

    @Test("Chat search is case insensitive")
    func chatSearchIsCaseInsensitive() {
        let store = SearchStore()
        let chat = AriaChatStore()
        let imp = AegisImportStore()
        let intf = InterfaceShutdownStore()
        let core = AriaCoreStore()
        let rpg = NodeRPGStore()

        chat.send("Hallo Welt", mode: .free, voice: .calm, hostCount: 0, source: .manual)
        store.query = "welt"
        store.search(chatStore: chat, importStore: imp, interfaceStore: intf, coreStore: core, rpgStore: rpg)

        let chatResults = store.results.filter { $0.module == .chat }
        #expect(chatResults.count >= 1)
    }

    @Test("Chat search non-matching query returns empty")
    func chatSearchNonMatchingQueryReturnsEmpty() {
        let store = SearchStore()
        let chat = AriaChatStore()
        let imp = AegisImportStore()
        let intf = InterfaceShutdownStore()
        let core = AriaCoreStore()
        let rpg = NodeRPGStore()

        chat.send("Hallo", mode: .free, voice: .calm, hostCount: 0, source: .manual)
        store.query = "xyz123"
        store.search(chatStore: chat, importStore: imp, interfaceStore: intf, coreStore: core, rpgStore: rpg)

        #expect(store.results.isEmpty)
    }

    // MARK: - Module Filter

    @Test("Module filter chat only returns chat results")
    func moduleFilterChatOnlyReturnsChatResults() {
        let store = SearchStore()
        let chat = AriaChatStore()
        let imp = AegisImportStore()
        let intf = InterfaceShutdownStore()
        let core = AriaCoreStore()
        let rpg = NodeRPGStore()

        chat.send("Hallo", mode: .free, voice: .calm, hostCount: 0, source: .manual)
        store.query = "Hallo"
        store.selectedModule = .chat
        store.search(chatStore: chat, importStore: imp, interfaceStore: intf, coreStore: core, rpgStore: rpg)

        for result in store.results {
            #expect(result.module == .chat)
        }
    }

    // MARK: - Localization Keys

    @Test("Search tab key is localized")
    func searchTabKeyIsLocalized() {
        let key = String(localized: "tab.search")
        #expect(!key.isEmpty)
    }

    @Test("Search title key is localized")
    func searchTitleKeyIsLocalized() {
        let key = String(localized: "search.title")
        #expect(!key.isEmpty)
    }

    @Test("Search placeholder key is localized")
    func searchPlaceholderKeyIsLocalized() {
        let key = String(localized: "search.placeholder")
        #expect(!key.isEmpty)
    }

    @Test("Search filter key is localized")
    func searchFilterKeyIsLocalized() {
        let key = String(localized: "search.filter")
        #expect(!key.isEmpty)
    }

    @Test("Search module all key is localized")
    func searchModuleAllKeyIsLocalized() {
        let key = String(localized: "search.module.all")
        #expect(!key.isEmpty)
    }

    @Test("Search empty key is localized")
    func searchEmptyKeyIsLocalized() {
        let key = String(localized: "search.empty")
        #expect(!key.isEmpty)
    }

    @Test("All search localization keys are non-empty")
    func allSearchKeysAreNonEmpty() {
        let keys = [
            "tab.search", "search.title", "search.placeholder",
            "search.filter", "search.module.all", "search.empty",
            "search.empty.description", "search.recent",
            "search.messages", "search.imports", "search.interfaces",
            "search.coreevents", "search.rpgnodes", "search.total"
        ]
        for key in keys {
            let value = String(localized: key)
            #expect(!value.isEmpty && value != key, "Key \(key) not localized")
        }
    }

    // MARK: - Import Search

    @Test("Import search finds bundles by source name")
    func importSearchFindsBundlesByName() {
        let store = SearchStore()
        let chat = AriaChatStore()
        let imp = AegisImportStore()
        let intf = InterfaceShutdownStore()
        let core = AriaCoreStore()
        let rpg = NodeRPGStore()

        let json = #"[{"hostname":"web01","timestamp":"t","score":90,"errors":0,"warnings":1,"duration_ms":50,"severity":"ok"}]"#
        imp.importText(json, sourceName: "SecurityScan", source: .manual)

        store.query = "SecurityScan"
        store.search(chatStore: chat, importStore: imp, interfaceStore: intf, coreStore: core, rpgStore: rpg)

        let importResults = store.results.filter { $0.module == .importModule }
        #expect(importResults.count >= 1)
    }

    @Test("Import search finds hosts by hostname")
    func importSearchFindsHostsByName() {
        let store = SearchStore()
        let chat = AriaChatStore()
        let imp = AegisImportStore()
        let intf = InterfaceShutdownStore()
        let core = AriaCoreStore()
        let rpg = NodeRPGStore()

        let json = #"[{"hostname":"web01","timestamp":"t","score":90,"errors":0,"warnings":1,"duration_ms":50,"severity":"ok"}]"#
        imp.importText(json, sourceName: "Test", source: .manual)

        store.query = "web01"
        store.search(chatStore: chat, importStore: imp, interfaceStore: intf, coreStore: core, rpgStore: rpg)

        let importResults = store.results.filter { $0.module == .importModule }
        #expect(importResults.count >= 1)
    }

    // MARK: - Interface Search

    @Test("Interface search finds entries by tool name")
    func interfaceSearchFindsByToolName() {
        let store = SearchStore()
        let chat = AriaChatStore()
        let imp = AegisImportStore()
        let intf = InterfaceShutdownStore()
        let core = AriaCoreStore()
        let rpg = NodeRPGStore()

        intf.draft.toolName = "ArduinoIDE"
        intf.draft.kind = .usb
        intf.saveDraft()

        store.query = "Arduino"
        store.search(chatStore: chat, importStore: imp, interfaceStore: intf, coreStore: core, rpgStore: rpg)

        let intfResults = store.results.filter { $0.module == .interfaces }
        #expect(intfResults.count >= 1)
    }

    @Test("Interface search finds entries by notes")
    func interfaceSearchFindsByNotes() {
        let store = SearchStore()
        let chat = AriaChatStore()
        let imp = AegisImportStore()
        let intf = InterfaceShutdownStore()
        let core = AriaCoreStore()
        let rpg = NodeRPGStore()

        intf.draft.toolName = "Tool"
        intf.draft.kind = .usb
        intf.draft.notes = "Important note about disconnection"
        intf.saveDraft()

        store.query = "Important"
        store.search(chatStore: chat, importStore: imp, interfaceStore: intf, coreStore: core, rpgStore: rpg)

        let intfResults = store.results.filter { $0.module == .interfaces }
        #expect(intfResults.count >= 1)
    }

    // MARK: - Training Search

    @Test("Training search finds log entries")
    func trainingSearchFindsLogEntries() {
        let store = SearchStore()
        let chat = AriaChatStore()
        let imp = AegisImportStore()
        let intf = InterfaceShutdownStore()
        let core = AriaCoreStore()
        let rpg = NodeRPGStore()

        store.query = "Rasterrand"
        store.search(chatStore: chat, importStore: imp, interfaceStore: intf, coreStore: core, rpgStore: rpg)

        let rpgResults = store.results.filter { $0.module == .training }
        #expect(rpgResults.count >= 1)
    }

    @Test("Training search finds nodes by role")
    func trainingSearchFindsNodesByRole() {
        let store = SearchStore()
        let chat = AriaChatStore()
        let imp = AegisImportStore()
        let intf = InterfaceShutdownStore()
        let core = AriaCoreStore()
        let rpg = NodeRPGStore()

        store.query = "Warden"
        store.search(chatStore: chat, importStore: imp, interfaceStore: intf, coreStore: core, rpgStore: rpg)

        let rpgResults = store.results.filter { $0.module == .training }
        #expect(rpgResults.count >= 1)
    }
}
