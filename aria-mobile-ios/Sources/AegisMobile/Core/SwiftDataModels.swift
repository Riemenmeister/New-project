import Foundation
import SwiftData

// MARK: - Import Bundle Model

@Model
public final class ImportBundleModel {
    public var bundleId: UUID
    public var sourceName: String
    public var sourceRaw: String
    public var importedAt: Date
    public var hostsData: Data?
    public var baselinesData: Data?
    public var predictiveAlertsData: Data?
    public var notesData: Data?

    public init(bundle: AegisImportBundle) {
        self.bundleId = bundle.id
        self.sourceName = bundle.sourceName
        self.sourceRaw = bundle.source.rawValue
        self.importedAt = bundle.importedAt
        self.hostsData = try? JSONEncoder().encode(bundle.hosts)
        self.baselinesData = try? JSONEncoder().encode(bundle.baselines)
        self.predictiveAlertsData = try? JSONEncoder().encode(bundle.predictiveAlerts)
        self.notesData = try? JSONEncoder().encode(bundle.notes)
    }

    public var hosts: [HostSnapshot] {
        guard let data = hostsData else { return [] }
        return (try? JSONDecoder().decode([HostSnapshot].self, from: data)) ?? []
    }

    public var baselines: [BaselineSnapshot] {
        guard let data = baselinesData else { return [] }
        return (try? JSONDecoder().decode([BaselineSnapshot].self, from: data)) ?? []
    }

    public var predictiveAlerts: [PredictiveAlert] {
        guard let data = predictiveAlertsData else { return [] }
        return (try? JSONDecoder().decode([PredictiveAlert].self, from: data)) ?? []
    }

    public var notes: [String] {
        guard let data = notesData else { return [] }
        return (try? JSONDecoder().decode([String].self, from: data)) ?? []
    }

    public var source: AegisSource {
        AegisSource(rawValue: sourceRaw) ?? .unclear
    }

    public var toBundle: AegisImportBundle {
        AegisImportBundle(
            sourceName: sourceName,
            source: source,
            importedAt: importedAt,
            hosts: hosts,
            baselines: baselines,
            predictiveAlerts: predictiveAlerts,
            notes: notes
        )
    }
}

// MARK: - Chat Message Model

@Model
public final class ChatMessageModel {
    public var messageId: UUID
    public var roleRaw: String
    public var text: String
    public var createdAt: Date
    public var questionModeRaw: String
    public var circlebackStateRaw: String
    public var imageData: Data?
    public var thumbnailData: Data?

    public init(message: AriaChatMessage) {
        self.messageId = message.id
        self.roleRaw = message.role.rawValue
        self.text = message.text
        self.createdAt = message.createdAt
        self.questionModeRaw = message.questionMode.rawValue
        self.circlebackStateRaw = message.circlebackState.rawValue
        self.imageData = message.imageData
        self.thumbnailData = message.thumbnailData
    }

    public var role: AriaChatRole {
        AriaChatRole(rawValue: roleRaw) ?? .aria
    }

    public var questionMode: AriaQuestionMode {
        AriaQuestionMode(rawValue: questionModeRaw) ?? .free
    }

    public var circlebackState: AriaCirclebackState {
        AriaCirclebackState(rawValue: circlebackStateRaw) ?? .none
    }

    public var toMessage: AriaChatMessage {
        AriaChatMessage(
            id: messageId,
            role: role,
            text: text,
            createdAt: createdAt,
            questionMode: questionMode,
            circlebackState: circlebackState,
            imageData: imageData,
            thumbnailData: thumbnailData
        )
    }
}

// MARK: - Interface Shutdown Entry Model

@Model
public final class InterfaceEntryModel {
    public var entryId: UUID
    public var createdAt: Date
    public var kindRaw: String
    public var toolName: String
    public var softwareDisconnected: Bool
    public var portReleased: Bool
    public var osAccessClear: Bool
    public var physicallyDisconnected: Bool
    public var localDataReadable: Bool
    public var toolingHealthy: Bool
    public var unclearOrFault: Bool
    public var statusRaw: String
    public var notes: String

    public init(entry: InterfaceShutdownEntry) {
        self.entryId = entry.id
        self.createdAt = entry.createdAt
        self.kindRaw = entry.kind.rawValue
        self.toolName = entry.toolName
        self.softwareDisconnected = entry.softwareDisconnected
        self.portReleased = entry.portReleased
        self.osAccessClear = entry.osAccessClear
        self.physicallyDisconnected = entry.physicallyDisconnected
        self.localDataReadable = entry.localDataReadable
        self.toolingHealthy = entry.toolingHealthy
        self.unclearOrFault = entry.unclearOrFault
        self.statusRaw = entry.status.rawValue
        self.notes = entry.notes
    }

    public var kind: InterfaceKind {
        InterfaceKind(rawValue: kindRaw) ?? .unknown
    }

    public var status: InterfaceStatus {
        InterfaceStatus(rawValue: statusRaw) ?? .pending
    }

    public var toEntry: InterfaceShutdownEntry {
        InterfaceShutdownEntry(
            draft: InterfaceShutdownDraft(
                kind: kind,
                toolName: toolName,
                softwareDisconnected: softwareDisconnected,
                portReleased: portReleased,
                osAccessClear: osAccessClear,
                physicallyDisconnected: physicallyDisconnected,
                localDataReadable: localDataReadable,
                toolingHealthy: toolingHealthy,
                unclearOrFault: unclearOrFault,
                notes: notes
            ),
            createdAt: createdAt
        )
    }
}

// MARK: - RPG Node Model

@Model
public final class RPGNodeModel {
    public var nodeId: Int
    public var coordinate: String
    public var strength: Int
    public var resonance: Int
    public var drift: Int

    public init(node: NodeRPGNode) {
        self.nodeId = node.id
        self.coordinate = node.coordinate
        self.strength = node.strength
        self.resonance = node.resonance
        self.drift = node.drift
    }

    public var toNode: NodeRPGNode {
        NodeRPGNode(
            id: nodeId,
            coordinate: coordinate,
            strength: strength,
            resonance: resonance,
            drift: drift
        )
    }
}

// MARK: - RPG Game State Model

@Model
public final class RPGGameStateModel {
    public var energy: Int
    public var insight: Int
    public var totalTrainingActions: Int
    public var totalRestCycles: Int
    public var logData: Data?

    public init(energy: Int, insight: Int, totalTrainingActions: Int, totalRestCycles: Int, log: [String]) {
        self.energy = energy
        self.insight = insight
        self.totalTrainingActions = totalTrainingActions
        self.totalRestCycles = totalRestCycles
        self.logData = try? JSONEncoder().encode(log)
    }

    public var log: [String] {
        guard let data = logData else { return [] }
        return (try? JSONDecoder().decode([String].self, from: data)) ?? []
    }
}

// MARK: - Interface Event Model (Aria Core)

@Model
public final class InterfaceEventModel {
    public var zeitstempel: String
    public var verbindungRaw: String
    public var tool: String
    public var softwareGetrennt: Bool
    public var portFreigegeben: Bool
    public var osZugriffFrei: Bool
    public var physischGetrennt: Bool
    public var lokaleDatenLesbar: Bool
    public var toolingFehlfrei: Bool
    public var fehlerOderUnklar: Bool
    public var notiz: String

    public init(event: SchnittstellenEreignis) {
        self.zeitstempel = event.zeitstempel
        self.verbindungRaw = event.verbindung.rawValue
        self.tool = event.tool
        self.softwareGetrennt = event.softwareGetrennt
        self.portFreigegeben = event.portFreigegeben
        self.osZugriffFrei = event.osZugriffFrei
        self.physischGetrennt = event.physischGetrennt
        self.lokaleDatenLesbar = event.lokaleDatenLesbar
        self.toolingFehlfrei = event.toolingFehlfrei
        self.fehlerOderUnklar = event.fehlerOderUnklar
        self.notiz = event.notiz
    }

    public var verbindung: Verbindungstyp {
        Verbindungstyp(rawValue: verbindungRaw) ?? .unklar
    }

    public var toEvent: SchnittstellenEreignis {
        SchnittstellenEreignis(
            zeitstempel: zeitstempel,
            verbindung: verbindung,
            tool: tool,
            softwareGetrennt: softwareGetrennt,
            portFreigegeben: portFreigegeben,
            osZugriffFrei: osZugriffFrei,
            physischGetrennt: physischGetrennt,
            lokaleDatenLesbar: lokaleDatenLesbar,
            toolingFehlfrei: toolingFehlfrei,
            fehlerOderUnklar: fehlerOderUnklar,
            notiz: notiz
        )
    }
}

// MARK: - Resonance Stufe Model

@Model
public final class ResonanceStufeModel {
    public var stufeRaw: String
    public var lastUpdated: Date

    public init(stufe: ResonanzStufeKey) {
        self.stufeRaw = stufe.rawValue
        self.lastUpdated = Date()
    }

    public var stufe: ResonanzStufeKey {
        ResonanzStufeKey(rawValue: stufeRaw) ?? .I
    }
}
