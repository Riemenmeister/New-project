import Foundation

// MARK: - Storage Module

public enum StorageModule: String, CaseIterable, Sendable {
    case chat
    case imports
    case interfaces
    case core
    case training
    case config

    public var label: String {
        switch self {
        case .chat: String(localized: "tab.chat")
        case .imports: String(localized: "tab.import")
        case .interfaces: String(localized: "tab.interfaces")
        case .core: String(localized: "tab.ariacore")
        case .training: String(localized: "tab.training")
        case .config: String(localized: "analytics.storage.config")
        }
    }

    public var color: String {
        switch self {
        case .chat: "green"
        case .imports: "blue"
        case .interfaces: "orange"
        case .core: "purple"
        case .training: "pink"
        case .config: "gray"
        }
    }
}

// MARK: - Module Storage Entry

public struct ModuleStorageEntry: Identifiable, Sendable {
    public let id = UUID()
    public let module: StorageModule
    public let byteSize: Int
    public let itemCount: Int
    public let itemLabel: String

    public init(module: StorageModule, byteSize: Int, itemCount: Int, itemLabel: String) {
        self.module = module
        self.byteSize = byteSize
        self.itemCount = itemCount
        self.itemLabel = itemLabel
    }
}
