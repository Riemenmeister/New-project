import Foundation

public struct BackupArchive: Codable, Sendable {
    public let version: String
    public let createdAt: Date
    public let appName: String
    public let importBundles: [AegisImportBundle]
    public let chatMessages: [AriaChatMessage]
    public let interfaceEntries: [InterfaceShutdownEntry]
    public let coreEvents: [SchnittstellenEreignis]
    public let coreResonanceStufe: ResonanzStufeKey
    public let rpgNodes: [NodeRPGNode]
    public let rpgEnergy: Int
    public let rpgInsight: Int
    public let rpgLog: [String]
    public let rpgTotalTrainingActions: Int
    public let rpgTotalRestCycles: Int
    public let onboardingComplete: Bool
    public let selectedLanguage: String

    public init(
        importBundles: [AegisImportBundle] = [],
        chatMessages: [AriaChatMessage] = [],
        interfaceEntries: [InterfaceShutdownEntry] = [],
        coreEvents: [SchnittstellenEreignis] = [],
        coreResonanceStufe: ResonanzStufeKey = .I,
        rpgNodes: [NodeRPGNode] = NodeRPGNode.startingGrid,
        rpgEnergy: Int = 12,
        rpgInsight: Int = 0,
        rpgLog: [String] = [],
        rpgTotalTrainingActions: Int = 0,
        rpgTotalRestCycles: Int = 0,
        onboardingComplete: Bool = false,
        selectedLanguage: String = "de"
    ) {
        self.version = "1.0"
        self.createdAt = Date()
        self.appName = "AEGIS Mobile"
        self.importBundles = importBundles
        self.chatMessages = chatMessages
        self.interfaceEntries = interfaceEntries
        self.coreEvents = coreEvents
        self.coreResonanceStufe = coreResonanceStufe
        self.rpgNodes = rpgNodes
        self.rpgEnergy = rpgEnergy
        self.rpgInsight = rpgInsight
        self.rpgLog = rpgLog
        self.rpgTotalTrainingActions = rpgTotalTrainingActions
        self.rpgTotalRestCycles = rpgTotalRestCycles
        self.onboardingComplete = onboardingComplete
        self.selectedLanguage = selectedLanguage
    }

    public var totalEntries: Int {
        importBundles.count +
        chatMessages.count +
        interfaceEntries.count +
        coreEvents.count +
        rpgNodes.count
    }

    public var summary: String {
        var parts: [String] = []
        if !importBundles.isEmpty { parts.append("\(importBundles.count) \(String(localized: "backup.summary.imports"))") }
        if !chatMessages.isEmpty { parts.append("\(chatMessages.count) \(String(localized: "backup.summary.messages"))") }
        if !interfaceEntries.isEmpty { parts.append("\(interfaceEntries.count) \(String(localized: "backup.summary.interfaces"))") }
        if !coreEvents.isEmpty { parts.append("\(coreEvents.count) \(String(localized: "backup.summary.coreevents"))") }
        if rpgTotalTrainingActions > 0 { parts.append("\(rpgTotalTrainingActions) \(String(localized: "backup.summary.trainings"))") }
        return parts.isEmpty ? String(localized: "backup.summary.empty") : parts.joined(separator: ", ")
    }

    public static let empty = BackupArchive()
}
