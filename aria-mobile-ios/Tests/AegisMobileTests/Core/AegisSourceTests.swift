import XCTest
@testable import AegisMobile

final class AegisSourceTests: XCTestCase {

    func testSourceConfirmedWithValidValue() {
        XCTAssertEqual(AegisSource.confirmed("manual"), .manual)
        XCTAssertEqual(AegisSource.confirmed("local_file"), .localFile)
        XCTAssertEqual(AegisSource.confirmed("explicit_export"), .explicitExport)
    }

    func testSourceConfirmedWithInvalidValue() {
        XCTAssertEqual(AegisSource.confirmed("unknown_source"), .unclear)
    }

    func testSourceConfirmedWithNil() {
        XCTAssertEqual(AegisSource.confirmed(nil), .unclear)
    }

    func testSeverityColors() {
        XCTAssertEqual(AegisSeverity.normal.color, .green)
        XCTAssertEqual(AegisSeverity.notice.color, .yellow)
        XCTAssertEqual(AegisSeverity.warning.color, .orange)
        XCTAssertEqual(AegisSeverity.critical.color, .red)
        XCTAssertEqual(AegisSeverity.unknown.color, .gray)
    }

    func testSeverityLabels() {
        XCTAssertEqual(AegisSeverity.normal.label, "Normal")
        XCTAssertEqual(AegisSeverity.notice.label, "Notice")
        XCTAssertEqual(AegisSeverity.warning.label, "Warning")
        XCTAssertEqual(AegisSeverity.critical.label, "Critical")
        XCTAssertEqual(AegisSeverity.unknown.label, "UNKLAR")
    }

    func testAllSeverityCases() {
        XCTAssertEqual(AegisSeverity.allCases.count, 5)
    }

    func testAllSourceCases() {
        XCTAssertEqual(AegisSource.allCases.count, 4)
    }

    func testAllQuestionModeCases() {
        XCTAssertEqual(AriaQuestionMode.allCases.count, 5)
    }

    func testAllVoiceModeCases() {
        XCTAssertEqual(AriaVoiceMode.allCases.count, 4)
    }

    func testAllInterfaceKindCases() {
        XCTAssertEqual(InterfaceKind.allCases.count, 5)
    }

    func testAllInterfaceStatusCases() {
        XCTAssertEqual(InterfaceStatus.allCases.count, 6)
    }
}
