import XCTest
@testable import AegisMobile

@MainActor
final class AppStoreTests: XCTestCase {

    // MARK: - AppReviewHelper

    func testAppReviewHelperInitialization() {
        let helper = AppReviewHelper()
        XCTAssertFalse(helper.appVersion.isEmpty)
        XCTAssertFalse(helper.buildNumber.isEmpty)
        XCTAssertFalse(helper.bundleID.isEmpty)
        XCTAssertFalse(helper.platform.isEmpty)
        XCTAssertEqual(helper.minOSVersion, "17.0")
    }

    func testShouldRequestReview() {
        let helper = AppReviewHelper()
        // Should be true if no previous review requests
        XCTAssertTrue(helper.shouldRequestReview)
    }

    func testRecordReviewRequest() {
        let helper = AppReviewHelper()
        helper.recordReviewRequest()
        XCTAssertNotNil(helper.lastReviewRequestDate)
        XCTAssertGreaterThanOrEqual(helper.reviewRequestCount, 1)
    }

    func testMaxReviewRequests() {
        let helper = AppReviewHelper()
        for _ in 0..<3 {
            helper.recordReviewRequest()
        }
        XCTAssertFalse(helper.shouldRequestReview)
    }

    func testResetReviewHistory() {
        let helper = AppReviewHelper()
        helper.recordReviewRequest()
        helper.resetReviewHistory()
        XCTAssertNil(helper.lastReviewRequestDate)
        XCTAssertEqual(helper.reviewRequestCount, 0)
    }

    // MARK: - App Store Metadata

    func testAppStoreMetadata() {
        let helper = AppReviewHelper()
        let metadata = helper.appStoreMetadata
        XCTAssertEqual(metadata.name, "AEGIS Mobile")
        XCTAssertEqual(metadata.minOS, "17.0")
        XCTAssertFalse(metadata.networkRequired)
        XCTAssertFalse(metadata.inAppPurchases)
        XCTAssertFalse(metadata.subscription)
    }

    func testAppStoreMetadataPermissions() {
        let helper = AppReviewHelper()
        let metadata = helper.appStoreMetadata
        XCTAssertGreaterThanOrEqual(metadata.permissions.count, 3)
    }

    func testAppStoreMetadataCategory() {
        let helper = AppReviewHelper()
        let metadata = helper.appStoreMetadata
        XCTAssertEqual(metadata.category, .utilities)
    }

    func testAppStoreMetadataContentRating() {
        let helper = AppReviewHelper()
        let metadata = helper.appStoreMetadata
        XCTAssertEqual(metadata.contentRating, .age4Plus)
    }

    func testAppStoreMetadataPrice() {
        let helper = AppReviewHelper()
        let metadata = helper.appStoreMetadata
        if case .free = metadata.price {
            // pass
        } else {
            XCTFail("Expected free price")
        }
    }

    // MARK: - Privacy Nutrition Labels

    func testPrivacyNutritionLabels() {
        let helper = AppReviewHelper()
        let labels = helper.privacyNutritionLabels
        XCTAssertFalse(labels.isEmpty)
        for label in labels {
            XCTAssertFalse(label.dataType.isEmpty)
            XCTAssertFalse(label.purpose.isEmpty)
            XCTAssertFalse(label.usedForTracking)
        }
    }

    // MARK: - Review Notes

    func testReviewNotes() {
        let helper = AppReviewHelper()
        XCTAssertFalse(helper.reviewNotes.isEmpty)
        XCTAssertTrue(helper.reviewNotes.contains("local"))
        XCTAssertTrue(helper.reviewNotes.contains("no network"))
    }

    func testDemoAccount() {
        let helper = AppReviewHelper()
        XCTAssertNil(helper.demoAccount)
    }

    func testSupportURL() {
        let helper = AppReviewHelper()
        XCTAssertNil(helper.supportURL)
    }

    // MARK: - AppCategory

    func testAppCategoryRawValues() {
        XCTAssertEqual(AppCategory.utilities.rawValue, "Utilities")
        XCTAssertEqual(AppCategory.productivity.rawValue, "Productivity")
        XCTAssertEqual(AppCategory.developer.rawValue, "Developer Tools")
    }

    // MARK: - ContentRating

    func testContentRatingRawValues() {
        XCTAssertEqual(ContentRating.age4Plus.rawValue, "4+")
        XCTAssertEqual(ContentRating.age9Plus.rawValue, "9+")
        XCTAssertEqual(ContentRating.age12Plus.rawValue, "12+")
        XCTAssertEqual(ContentRating.age17Plus.rawValue, "17+")
    }

    // MARK: - AppPermission

    func testAppPermissionLabels() {
        XCTAssertEqual(AppPermission.camera(description: "").label, "Kamera")
        XCTAssertEqual(AppPermission.photos(description: "").label, "Fotos")
        XCTAssertEqual(AppPermission.fileAccess(description: "").label, "Dateizugriff")
        XCTAssertEqual(AppPermission.microphone(description: "").label, "Mikrofon")
        XCTAssertEqual(AppPermission.location(description: "").label, "Standort")
        XCTAssertEqual(AppPermission.notifications(description: "").label, "Benachrichtigungen")
    }

    func testAppPermissionDescriptions() {
        let desc = "Test description"
        XCTAssertEqual(AppPermission.camera(description: desc).description, desc)
        XCTAssertEqual(AppPermission.photos(description: desc).description, desc)
        XCTAssertEqual(AppPermission.fileAccess(description: desc).description, desc)
    }

    // MARK: - PrivacyNutritionLabel

    func testPrivacyNutritionLabelProperties() {
        let label = PrivacyNutritionLabel(
            dataType: "Test",
            purpose: "Functional",
            linkedToUser: false,
            usedForTracking: false
        )
        XCTAssertEqual(label.dataType, "Test")
        XCTAssertEqual(label.purpose, "Functional")
        XCTAssertFalse(label.linkedToUser)
        XCTAssertFalse(label.usedForTracking)
    }
}
