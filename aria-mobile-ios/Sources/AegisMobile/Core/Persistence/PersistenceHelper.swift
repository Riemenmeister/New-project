import Foundation

public enum PersistenceHelper {

    // MARK: - Save

    public static func save<T: Encodable>(_ object: T, forKey key: String) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(object) else {
            print("[AegisMobile] WARNING: Konnte Daten fuer '\(key)' nicht kodieren.")
            return
        }
        UserDefaults.standard.set(data, forKey: key)
    }

    public static func saveAsync<T: Encodable>(_ object: T, forKey key: String) {
        let snapshot = object
        let k = key
        Task.detached { @Sendable in
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.sortedKeys]
            encoder.dateEncodingStrategy = .iso8601
            guard let data = try? encoder.encode(snapshot) else {
                print("[AegisMobile] WARNING: Konnte Daten fuer '\(k)' nicht kodieren.")
                return
            }
            UserDefaults.standard.set(data, forKey: k)
        }
    }

    // MARK: - Load

    public static func load<T: Decodable>(_ type: T.Type, forKey key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    public static func loadOrDefault<T: Decodable>(_ type: T.Type, forKey key: String, defaultValue: T) -> T {
        load(type, forKey: key) ?? defaultValue
    }

    // MARK: - Exists

    public static func exists(forKey key: String) -> Bool {
        UserDefaults.standard.data(forKey: key) != nil
    }

    // MARK: - Remove

    public static func remove(forKey key: String) {
        UserDefaults.standard.removeObject(forKey: key)
    }

    // MARK: - UserDefaults Primitives

    public static func set(_ value: Any?, forKey key: String) {
        UserDefaults.standard.set(value, forKey: key)
    }

    public static func bool(forKey key: String) -> Bool {
        UserDefaults.standard.bool(forKey: key)
    }

    public static func integer(forKey key: String) -> Int {
        UserDefaults.standard.integer(forKey: key)
    }

    public static func string(forKey key: String) -> String? {
        UserDefaults.standard.string(forKey: key)
    }

    public static func object<T>(forKey key: String) -> T? {
        UserDefaults.standard.object(forKey: key) as? T
    }

    // MARK: - Bulk

    public static func clearAll(keys: [String]) {
        for key in keys {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }
}
