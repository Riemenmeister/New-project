import Foundation

public final class PerformanceMonitor: Sendable {
    public static let shared = PerformanceMonitor()

    private let startTime = CFAbsoluteTimeGetCurrent()
    private var memoryWarningCount: Int = 0
    private var cacheHits: Int = 0
    private var cacheMisses: Int = 0

    private init() {
        NotificationCenter.default.addObserver(
            forName: UIApplication.didReceiveMemoryWarningNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.memoryWarningCount += 1
        }
    }

    // MARK: - Uptime

    public var uptime: TimeInterval {
        CFAbsoluteTimeGetCurrent() - startTime
    }

    public var uptimeFormatted: String {
        let totalSeconds = Int(uptime)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }

    // MARK: - Memory

    public var memoryUsage: UInt64 {
        var info = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size) / 4
        let result = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &count)
            }
        }
        return result == KERN_SUCCESS ? info.resident_size : 0
    }

    public var memoryUsageFormatted: String {
        let bytes = memoryUsage
        if bytes < 1024 * 1024 {
            return String(format: "%.1f KB", Double(bytes) / 1024.0)
        } else {
            return String(format: "%.1f MB", Double(bytes) / (1024.0 * 1024.0))
        }
    }

    public var memoryWarningCountValue: Int {
        memoryWarningCount
    }

    // MARK: - Cache Tracking

    public func recordCacheHit() {
        cacheHits += 1
    }

    public func recordCacheMiss() {
        cacheMisses += 1
    }

    public var cacheHitRate: Double {
        let total = cacheHits + cacheMisses
        guard total > 0 else { return 0 }
        return Double(cacheHits) / Double(total)
    }

    public var cacheStats: String {
        let total = cacheHits + cacheMisses
        let rate = total > 0 ? String(format: "%.1f%%", cacheHitRate * 100) : "0%"
        return "Hits: \(cacheHits) | Misses: \(cacheMisses) | Rate: \(rate)"
    }

    // MARK: - Metrics

    public struct Metrics: Sendable {
        public let uptime: String
        public let memoryUsage: String
        public let memoryWarnings: Int
        public let cacheHitRate: String
        public let cacheHits: Int
        public let cacheMisses: Int

        public init(
            uptime: String,
            memoryUsage: String,
            memoryWarnings: Int,
            cacheHitRate: String,
            cacheHits: Int,
            cacheMisses: Int
        ) {
            self.uptime = uptime
            self.memoryUsage = memoryUsage
            self.memoryWarnings = memoryWarnings
            self.cacheHitRate = cacheHitRate
            self.cacheHits = cacheHits
            self.cacheMisses = cacheMisses
        }
    }

    public func snapshot() -> Metrics {
        Metrics(
            uptime: uptimeFormatted,
            memoryUsage: memoryUsageFormatted,
            memoryWarnings: memoryWarningCount,
            cacheHitRate: String(format: "%.1f%%", cacheHitRate * 100),
            cacheHits: cacheHits,
            cacheMisses: cacheMisses
        )
    }
}
