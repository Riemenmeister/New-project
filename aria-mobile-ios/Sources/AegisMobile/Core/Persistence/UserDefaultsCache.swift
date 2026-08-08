import Foundation

public enum UserDefaultsCache {
    private static var cache: [String: Any] = [:]
    private static let lock = NSLock()

    public static func get<T>(_ key: String, type: T.Type) -> T? {
        lock.lock()
        defer { lock.unlock() }
        return cache[key] as? T
    }

    public static func set(_ key: String, value: Any) {
        lock.lock()
        defer { lock.unlock() }
        cache[key] = value
    }

    public static func remove(_ key: String) {
        lock.lock()
        defer { lock.unlock() }
        cache.removeValue(forKey: key)
    }

    public static func clear() {
        lock.lock()
        defer { lock.unlock() }
        cache.removeAll()
    }

    public static func cachedCount() -> Int {
        lock.lock()
        defer { lock.unlock() }
        return cache.count
    }
}
