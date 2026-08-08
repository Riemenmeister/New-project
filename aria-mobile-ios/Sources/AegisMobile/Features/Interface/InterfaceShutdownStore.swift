import Foundation
import Observation

@MainActor
@Observable
public final class InterfaceShutdownStore {
    public private(set) var entries: [InterfaceShutdownEntry]
    public var draft = InterfaceShutdownDraft()

    private let storageKey = "aegis_interface_shutdown_entries_v1"

    public init() {
        entries = PersistenceHelper.loadOrDefault([InterfaceShutdownEntry].self, forKey: storageKey, defaultValue: [])
    }

    public var latestEntry: InterfaceShutdownEntry? {
        entries.last
    }

    public var isPersisted: Bool {
        PersistenceHelper.exists(forKey: storageKey)
    }

    public var analyticsJSONL: String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return entries.compactMap { entry in
            guard let data = try? encoder.encode(entry.analyticsPayload) else { return nil }
            return String(data: data, encoding: .utf8)
        }
        .joined(separator: "\n")
    }

    public func saveDraft() {
        entries.append(InterfaceShutdownEntry(draft: draft))
        draft.reset()
        persist()
    }

    public func resetDraft() {
        draft.reset()
    }

    public func clearEntries() {
        entries.removeAll()
        persist()
    }

    public func restoreEntries(_ newEntries: [InterfaceShutdownEntry]) {
        entries = newEntries
        persist()
    }

    private func persist() {
        PersistenceHelper.saveAsync(entries, forKey: storageKey)
    }
}
