import Foundation

public enum PreviewFixtures {
    public static let hosts: [HostSnapshot] = [
        HostSnapshot(hostname: "LOCAL-PC", timestamp: "2026-06-30T10:00:00", score: 92, errors: 0, warnings: 1, durationMs: 240, severity: .normal),
        HostSnapshot(hostname: "LAB-NODE", timestamp: "2026-06-30T10:01:00", score: 64, errors: 1, warnings: 4, durationMs: 520, severity: .warning)
    ]
}
