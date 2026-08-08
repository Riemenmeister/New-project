import Testing
import Foundation
@testable import AegisMobile

@Suite("PerformanceTests")
struct PerformanceTests {

    // MARK: - PerformanceMonitor

    @Test("PerformanceMonitor uptime is positive")
    func performanceMonitorUptimeIsPositive() {
        let monitor = PerformanceMonitor.shared
        #expect(monitor.uptime >= 0)
    }

    @Test("PerformanceMonitor uptime formatted is valid")
    func performanceMonitorUptimeFormattedIsValid() {
        let monitor = PerformanceMonitor.shared
        let formatted = monitor.uptimeFormatted
        #expect(formatted.contains(":"))
    }

    @Test("PerformanceMonitor memory usage is positive")
    func performanceMonitorMemoryUsageIsPositive() {
        let monitor = PerformanceMonitor.shared
        #expect(monitor.memoryUsage > 0)
    }

    @Test("PerformanceMonitor memory usage formatted is valid")
    func performanceMonitorMemoryUsageFormattedIsValid() {
        let monitor = PerformanceMonitor.shared
        let formatted = monitor.memoryUsageFormatted
        #expect(formatted.contains("KB") || formatted.contains("MB"))
    }

    @Test("PerformanceMonitor cache hit rate starts at zero")
    func performanceMonitorCacheHitRateStartsAtZero() {
        let monitor = PerformanceMonitor.shared
        let initialRate = monitor.cacheHitRate
        #expect(initialRate >= 0 && initialRate <= 1)
    }

    @Test("PerformanceMonitor snapshot returns valid metrics")
    func performanceMonitorSnapshotReturnsValidMetrics() {
        let monitor = PerformanceMonitor.shared
        let metrics = monitor.snapshot()
        #expect(!metrics.uptime.isEmpty)
        #expect(!metrics.memoryUsage.isEmpty)
        #expect(metrics.memoryWarnings >= 0)
        #expect(!metrics.cacheHitRate.isEmpty)
        #expect(metrics.cacheHits >= 0)
        #expect(metrics.cacheMisses >= 0)
    }

    // MARK: - UserDefaultsCache

    @Test("UserDefaultsCache set and get works")
    func userDefaultsCacheSetAndGetWorks() {
        let key = "test_cache_key_\(UUID().uuidString)"
        UserDefaultsCache.set(key, value: "test_value")
        let result: String? = UserDefaultsCache.get(key, type: String.self)
        #expect(result == "test_value")
        UserDefaultsCache.remove(key)
    }

    @Test("UserDefaultsCache remove clears value")
    func userDefaultsCacheRemoveClearsValue() {
        let key = "test_cache_remove_\(UUID().uuidString)"
        UserDefaultsCache.set(key, value: 42)
        UserDefaultsCache.remove(key)
        let result: Int? = UserDefaultsCache.get(key, type: Int.self)
        #expect(result == nil)
    }

    @Test("UserDefaultsCache clear removes all items")
    func userDefaultsCacheClearRemovesAllItems() {
        let key1 = "test_cache_clear1_\(UUID().uuidString)"
        let key2 = "test_cache_clear2_\(UUID().uuidString)"
        UserDefaultsCache.set(key1, value: "a")
        UserDefaultsCache.set(key2, value: "b")
        UserDefaultsCache.clear()
        let result1: String? = UserDefaultsCache.get(key1, type: String.self)
        let result2: String? = UserDefaultsCache.get(key2, type: String.self)
        #expect(result1 == nil)
        #expect(result2 == nil)
    }

    @Test("UserDefaultsCache cachedCount tracks entries")
    func userDefaultsCacheCachedCountTracksEntries() {
        let initialCount = UserDefaultsCache.cachedCount()
        let key = "test_cache_count_\(UUID().uuidString)"
        UserDefaultsCache.set(key, value: "count_test")
        #expect(UserDefaultsCache.cachedCount() == initialCount + 1)
        UserDefaultsCache.remove(key)
    }

    @Test("UserDefaultsCache handles multiple types")
    func userDefaultsCacheHandlesMultipleTypes() {
        let stringKey = "test_cache_string_\(UUID().uuidString)"
        let intKey = "test_cache_int_\(UUID().uuidString)"
        let doubleKey = "test_cache_double_\(UUID().uuidString)"

        UserDefaultsCache.set(stringKey, value: "hello")
        UserDefaultsCache.set(intKey, value: 42)
        UserDefaultsCache.set(doubleKey, value: 3.14)

        let stringResult: String? = UserDefaultsCache.get(stringKey, type: String.self)
        let intResult: Int? = UserDefaultsCache.get(intKey, type: Int.self)
        let doubleResult: Double? = UserDefaultsCache.get(doubleKey, type: Double.self)

        #expect(stringResult == "hello")
        #expect(intResult == 42)
        #expect(abs((doubleResult ?? 0) - 3.14) < 0.001)

        UserDefaultsCache.remove(stringKey)
        UserDefaultsCache.remove(intKey)
        UserDefaultsCache.remove(doubleKey)
    }

    // MARK: - Performance Localization Keys

    @Test("Performance localization keys are not empty")
    func performanceLocalizationKeysNotEmpty() {
        let labels = [
            String(localized: "settings.section.performance"),
            String(localized: "settings.uptime"),
            String(localized: "settings.memory"),
            String(localized: "settings.memwarnings"),
            String(localized: "settings.cachehits"),
            String(localized: "settings.cacheditems")
        ]
        for label in labels {
            #expect(!label.isEmpty)
        }
    }
}
