import Foundation
import MultipeerConnectivity

// MARK: - Sync Direction

public enum SyncDirection: String, Codable, CaseIterable, Identifiable {
    case send
    case receive
    case bidirectional

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .send: String(localized: "sync.direction.send")
        case .receive: String(localized: "sync.direction.receive")
        case .bidirectional: String(localized: "sync.direction.bidirectional")
        }
    }

    public var icon: String {
        switch self {
        case .send: "arrow.up.circle"
        case .receive: "arrow.down.circle"
        case .bidirectional: "arrow.left.arrow.right"
        }
    }
}

// MARK: - Sync Module

public enum SyncModule: String, Codable, CaseIterable, Identifiable {
    case imports
    case chat
    case interfaces
    case core
    case training
    case tags
    case settings

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .imports: String(localized: "sync.module.imports")
        case .chat: String(localized: "sync.module.chat")
        case .interfaces: String(localized: "sync.module.interfaces")
        case .core: String(localized: "sync.module.core")
        case .training: String(localized: "sync.module.training")
        case .tags: String(localized: "sync.module.tags")
        case .settings: String(localized: "sync.module.settings")
        }
    }

    public var icon: String {
        switch self {
        case .imports: "tray.and.arrow.down"
        case .chat: "bubble.left.and.bubble.right"
        case .interfaces: "cable.connector"
        case .core: "brain.head.profile"
        case .training: "sparkles"
        case .tags: "tag"
        case .settings: "gearshape"
        }
    }
}

// MARK: - Conflict Resolution Strategy

public enum ConflictResolution: String, Codable, CaseIterable, Identifiable {
    case keepLocal
    case keepRemote
    case merge
    case askUser

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .keepLocal: String(localized: "sync.conflict.keeplocal")
        case .keepRemote: String(localized: "sync.conflict.keepremote")
        case .merge: String(localized: "sync.conflict.merge")
        case .askUser: String(localized: "sync.conflict.askuser")
        }
    }

    public var icon: String {
        switch self {
        case .keepLocal: "arrow.down.circle.fill"
        case .keepRemote: "arrow.up.circle.fill"
        case .merge: "arrow.triangle.merge"
        case .askUser: "questionmark.circle.fill"
        }
    }
}

// MARK: - Sync Peer

public struct SyncPeer: Identifiable, Hashable {
    public let id: MCPeerID
    public let name: String
    public var isConnected: Bool
    public var lastSeen: Date

    public static func == (lhs: SyncPeer, rhs: SyncPeer) -> Bool {
        lhs.id == rhs.id
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// MARK: - Sync Conflict

public struct SyncConflict: Identifiable {
    public let id = UUID()
    public let module: SyncModule
    public let localTimestamp: Date
    public let remoteTimestamp: Date
    public let localItemName: String
    public let remoteItemName: String

    public init(module: SyncModule, localTimestamp: Date, remoteTimestamp: Date, localItemName: String, remoteItemName: String) {
        self.module = module
        self.localTimestamp = localTimestamp
        self.remoteTimestamp = remoteTimestamp
        self.localItemName = localItemName
        self.remoteItemName = remoteItemName
    }
}

// MARK: - Sync History Entry

public struct SyncHistoryEntry: Identifiable, Codable {
    public let id: UUID
    public let timestamp: Date
    public let peerName: String
    public let direction: SyncDirection
    public let modules: [SyncModule]
    public let itemCount: Int
    public let conflicts: Int
    public let success: Bool

    public init(timestamp: Date, peerName: String, direction: SyncDirection, modules: [SyncModule], itemCount: Int, conflicts: Int, success: Bool) {
        self.id = UUID()
        self.timestamp = timestamp
        self.peerName = peerName
        self.direction = direction
        self.modules = modules
        self.itemCount = itemCount
        self.conflicts = conflicts
        self.success = success
    }
}

// MARK: - Sync Payload

public struct SyncPayload: Codable {
    public let deviceId: String
    public let deviceName: String
    public let timestamp: Date
    public let version: String
    public let modules: [SyncModule: Data]

    public init(deviceId: String, deviceName: String, timestamp: Date, version: String, modules: [SyncModule: Data]) {
        self.deviceId = deviceId
        self.deviceName = deviceName
        self.timestamp = timestamp
        self.version = version
        self.modules = modules
    }
}

// MARK: - SyncableStores

public struct SyncableStores {
    public let imports: [AegisImportBundle]
    public let chat: [ChatMessage]
    public let interfaces: [InterfaceEvent]
    public let core: [InterfaceEreignis]
    public let tags: [AegisTag]

    public init(imports: [AegisImportBundle] = [], chat: [ChatMessage] = [], interfaces: [InterfaceEvent] = [], core: [InterfaceEreignis] = [], tags: [AegisTag] = []) {
        self.imports = imports
        self.chat = chat
        self.interfaces = interfaces
        self.core = core
        self.tags = tags
    }
}

// MARK: - Merge Extensions

extension Array where Element == AegisImportBundle {
    func merge(_ remote: [AegisImportBundle], strategy: ConflictResolution) -> [AegisImportBundle] {
        switch strategy {
        case .keepLocal:
            return self
        case .keepRemote:
            return remote
        case .merge, .askUser:
            var merged = self
            for item in remote {
                if !merged.contains(where: { $0.id == item.id }) {
                    merged.append(item)
                }
            }
            return merged
        }
    }
}

extension Array where Element == ChatMessage {
    func merge(_ remote: [ChatMessage], strategy: ConflictResolution) -> [ChatMessage] {
        switch strategy {
        case .keepLocal:
            return self
        case .keepRemote:
            return remote
        case .merge, .askUser:
            var merged = self
            for item in remote {
                if !merged.contains(where: { $0.id == item.id }) {
                    merged.append(item)
                }
            }
            return merged.sorted { $0.timestamp < $1.timestamp }
        }
    }
}

extension Array where Element == InterfaceEvent {
    func merge(_ remote: [InterfaceEvent], strategy: ConflictResolution) -> [InterfaceEvent] {
        switch strategy {
        case .keepLocal:
            return self
        case .keepRemote:
            return remote
        case .merge, .askUser:
            var merged = self
            for item in remote {
                if !merged.contains(where: { $0.id == item.id }) {
                    merged.append(item)
                }
            }
            return merged
        }
    }
}

extension Array where Element == InterfaceEreignis {
    func merge(_ remote: [InterfaceEreignis], strategy: ConflictResolution) -> [InterfaceEreignis] {
        switch strategy {
        case .keepLocal:
            return self
        case .keepRemote:
            return remote
        case .merge, .askUser:
            var merged = self
            for item in remote {
                if !merged.contains(where: { $0.id == item.id }) {
                    merged.append(item)
                }
            }
            return merged
        }
    }
}

extension Array where Element == AegisTag {
    func merge(_ remote: [AegisTag], strategy: ConflictResolution) -> [AegisTag] {
        switch strategy {
        case .keepLocal:
            return self
        case .keepRemote:
            return remote
        case .merge, .askUser:
            var merged = self
            for item in remote {
                if !merged.contains(where: { $0.id == item.id }) {
                    merged.append(item)
                }
            }
            return merged
        }
    }
}
