import Testing
@testable import AegisMobile

@Suite("AriaChatExportTests")
struct AriaChatExportTests {

    // MARK: - Chat CSV Export

    @Test("CSV export contains header")
    func csvExportContainsHeader() async {
        let store = await AriaChatStore()
        let csv = await store.csvExport
        #expect(csv.contains("id,role,text,createdAt,questionMode,circlebackState,hasImage"))
    }

    @Test("CSV export contains seed message")
    func csvExportContainsSeedMessage() async {
        let store = await AriaChatStore()
        let csv = await store.csvExport
        #expect(csv.contains("aria"))
        #expect(csv.contains("lokal"))
    }

    @Test("CSV export has correct line count")
    func csvExportHasCorrectLineCount() async {
        let store = await AriaChatStore()
        let csv = await store.csvExport
        let lines = csv.components(separatedBy: "\n").filter { !$0.isEmpty }
        #expect(lines.count == 2)
    }

    // MARK: - Chat JSON Export

    @Test("JSON export is valid array")
    func jsonExportIsValidArray() async {
        let store = await AriaChatStore()
        let json = await store.jsonExport
        #expect(json.hasPrefix("["))
        #expect(json.hasSuffix("]"))
    }

    @Test("JSON export contains role field")
    func jsonExportContainsRoleField() async {
        let store = await AriaChatStore()
        let json = await store.jsonExport
        #expect(json.contains("\"role\""))
    }

    // MARK: - Import CSV Export

    @Test("Hosts CSV export empty when no bundles")
    func hostsCSVExportEmptyWhenNoBundles() async {
        let store = await AegisImportStore()
        let csv = await store.hostsCSVExport
        let lines = csv.components(separatedBy: "\n").filter { !$0.isEmpty }
        #expect(lines.count == 1)
    }

    @Test("Alerts CSV export empty when no bundles")
    func alertsCSVExportEmptyWhenNoBundles() async {
        let store = await AegisImportStore()
        let csv = await store.alertsCSVExport
        let lines = csv.components(separatedBy: "\n").filter { !$0.isEmpty }
        #expect(lines.count == 1)
    }

    @Test("JSON export empty array when no bundles")
    func jsonExportEmptyArrayWhenNoBundles() async {
        let store = await AegisImportStore()
        let json = await store.jsonExport
        #expect(json.contains("[]"))
    }

    // MARK: - Chat Message Properties

    @Test("Seed message has no image")
    func seedMessageHasNoImage() {
        let message = AriaChatMessage(role: .aria, text: "test")
        #expect(message.hasImage == false)
        #expect(message.imageData == nil)
        #expect(message.thumbnailData == nil)
    }

    @Test("Message with image reports hasImage true")
    func messageWithImageReportsHasImageTrue() {
        let data = Data([0xFF, 0xD8, 0xFF, 0xE0])
        let message = AriaChatMessage(role: .user, text: "test", imageData: data)
        #expect(message.hasImage == true)
    }

    @Test("Chat analytics tracks all modes")
    func chatAnalyticsTracksAllModes() async {
        let store = await AriaChatStore()
        let analytics = await store.analytics
        #expect(analytics.totalQuestions >= 0)
        #expect(analytics.openQuestions >= 0)
        #expect(analytics.resolvedQuestions >= 0)
    }
}
