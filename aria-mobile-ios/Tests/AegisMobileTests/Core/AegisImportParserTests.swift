import XCTest
@testable import AegisMobile

final class AegisImportParserTests: XCTestCase {

    func testParseSingleHostJSON() throws {
        let json = """
        {
            "hostname": "TEST-HOST",
            "timestamp": "2026-06-30T10:00:00",
            "score": 85,
            "errors": 0,
            "warnings": 2,
            "duration_ms": 300,
            "severity": "normal"
        }
        """
        let bundle = try AegisImportParser.parse(text: json, sourceName: "test.json", source: .localFile)
        XCTAssertEqual(bundle.hosts.count, 1)
        XCTAssertEqual(bundle.hosts.first?.hostname, "TEST-HOST")
        XCTAssertEqual(bundle.hosts.first?.score, 85)
        XCTAssertEqual(bundle.source, .localFile)
    }

    func testParseHostArrayJSON() throws {
        let json = """
        [
            {"hostname": "HOST-1", "timestamp": "2026-06-30T10:00:00", "score": 90, "errors": 0, "warnings": 0, "duration_ms": 100, "severity": "normal"},
            {"hostname": "HOST-2", "timestamp": "2026-06-30T10:01:00", "score": 50, "errors": 3, "warnings": 5, "duration_ms": 500, "severity": "warning"}
        ]
        """
        let bundle = try AegisImportParser.parse(text: json, sourceName: "hosts.json", source: .explicitExport)
        XCTAssertEqual(bundle.hosts.count, 2)
        XCTAssertEqual(bundle.hosts[0].hostname, "HOST-1")
        XCTAssertEqual(bundle.hosts[1].hostname, "HOST-2")
        XCTAssertEqual(bundle.source, .explicitExport)
    }

    func testParseBaselineJSON() throws {
        let json = """
        {
            "baselines": [
                {
                    "hostname": "BASE-HOST",
                    "avg_score": 88.5,
                    "std_score": 5.2,
                    "avg_errors": 0.5,
                    "std_errors": 0.3,
                    "avg_warnings": 1.2,
                    "std_warnings": 0.8,
                    "runs_count": 10,
                    "ready": true
                }
            ]
        }
        """
        let bundle = try AegisImportParser.parse(text: json, sourceName: "baselines.json", source: .manual)
        XCTAssertEqual(bundle.baselines.count, 1)
        XCTAssertEqual(bundle.baselines.first?.hostname, "BASE-HOST")
        XCTAssertEqual(bundle.baselines.first?.runsCount, 10)
        XCTAssertTrue(bundle.baselines.first?.ready ?? false)
    }

    func testParsePredictiveAlertJSON() throws {
        let json = """
        [
            {
                "hostname": "ALERT-HOST",
                "event_timestamp": "2026-06-30T12:00:00",
                "severity": "warning",
                "type": "score_decline",
                "message": "Score declining over 3 runs",
                "score_slope": -2.5,
                "warning_slope": 1.0,
                "flags": ["declining", "needs_review"]
            }
        ]
        """
        let bundle = try AegisImportParser.parse(text: json, sourceName: "alerts.json", source: .localFile)
        XCTAssertEqual(bundle.predictiveAlerts.count, 1)
        XCTAssertEqual(bundle.predictiveAlerts.first?.type, "score_decline")
        XCTAssertEqual(bundle.predictiveAlerts.first?.flags.count, 2)
    }

    func testParseJSONL() throws {
        let jsonl = """
        {"hostname": "L1", "timestamp": "2026-06-30T10:00:00", "score": 80, "errors": 0, "warnings": 1, "duration_ms": 200, "severity": "normal"}
        {"hostname": "L2", "timestamp": "2026-06-30T10:01:00", "score": 60, "errors": 2, "warnings": 3, "duration_ms": 400, "severity": "warning"}
        """
        let bundle = try AegisImportParser.parse(text: jsonl, sourceName: "data.jsonl", source: .localFile)
        XCTAssertEqual(bundle.hosts.count, 2)
        XCTAssertEqual(bundle.hosts[0].hostname, "L1")
        XCTAssertEqual(bundle.hosts[1].hostname, "L2")
    }

    func testParseEmptyTextThrows() {
        XCTAssertThrowsError(try AegisImportParser.parse(text: "", sourceName: "empty", source: .manual)) { error in
            XCTAssertTrue(error is AegisImportError)
        }
    }

    func testParseInvalidJSONThrows() {
        XCTAssertThrowsError(try AegisImportParser.parse(text: "not json at all", sourceName: "bad", source: .manual)) { error in
            XCTAssertTrue(error is AegisImportError)
        }
    }

    func testHostSnapshotDecoderWithSeverity() throws {
        let json = """
        {"hostname": "H", "timestamp": "T", "score": 0, "errors": 0, "warnings": 0, "duration_ms": 0, "severity": "critical"}
        """
        let data = json.data(using: .utf8)!
        let host = try JSONDecoder().decode(HostSnapshot.self, from: data)
        XCTAssertEqual(host.severity, .critical)
    }

    func testHostSnapshotDecoderWithOverallStatus() throws {
        let json = """
        {"hostname": "H", "timestamp": "T", "score": 0, "errors": 0, "warnings": 0, "duration_ms": 0, "overall_status": "notice"}
        """
        let data = json.data(using: .utf8)!
        let host = try JSONDecoder().decode(HostSnapshot.self, from: data)
        XCTAssertEqual(host.severity, .notice)
    }

    func testHostSnapshotDecoderFallbackDefaults() throws {
        let json = "{}"
        let data = json.data(using: .utf8)!
        let host = try JSONDecoder().decode(HostSnapshot.self, from: data)
        XCTAssertEqual(host.hostname, "UNKLAR")
        XCTAssertEqual(host.score, 0)
        XCTAssertEqual(host.severity, .unknown)
    }
}
