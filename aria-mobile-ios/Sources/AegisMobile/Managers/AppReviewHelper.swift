import Foundation
import SwiftUI

@MainActor
@Observable
public final class AppReviewHelper {
    public private(set) var appVersion: String
    public private(set) var buildNumber: String
    public private(set) var bundleID: String
    public private(set) var platform: String
    public private(set) var minOSVersion: String
    public private(set) var lastReviewRequestDate: Date?
    public private(set) var reviewRequestCount: Int

    private let reviewDateKey = "aegis_app_review_last_date"
    private let reviewCountKey = "aegis_app_review_count"
    private let minDaysBetweenReviews = 90
    private let maxReviewRequests = 3

    public init() {
        self.appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "unknown"
        self.buildNumber = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "unknown"
        self.bundleID = Bundle.main.bundleIdentifier ?? "unknown"
        self.platform = "iOS \(UIDevice.current.systemVersion)"
        self.minOSVersion = "17.0"
        self.lastReviewRequestDate = PersistenceHelper.object(forKey: "aegis_app_review_last_date")
        self.reviewRequestCount = PersistenceHelper.integer(forKey: "aegis_app_review_count")
    }

    // MARK: - Review Request Logic

    public var shouldRequestReview: Bool {
        guard reviewRequestCount < maxReviewRequests else { return false }
        guard let lastDate = lastReviewRequestDate else { return true }
        let daysSinceLastReview = Calendar.current.dateComponents([.day], from: lastDate, to: Date()).day ?? 0
        return daysSinceLastReview >= minDaysBetweenReviews
    }

    public func recordReviewRequest() {
        lastReviewRequestDate = Date()
        reviewRequestCount += 1
        PersistenceHelper.set(lastReviewRequestDate, forKey: reviewDateKey)
        PersistenceHelper.set(reviewRequestCount, forKey: reviewCountKey)
    }

    public func resetReviewHistory() {
        lastReviewRequestDate = nil
        reviewRequestCount = 0
        PersistenceHelper.remove(forKey: reviewDateKey)
        PersistenceHelper.remove(forKey: reviewCountKey)
    }

    // MARK: - App Store Metadata

    public var appStoreMetadata: AppStoreInfo {
        AppStoreInfo(
            name: "AEGIS Mobile",
            bundleID: bundleID,
            version: appVersion,
            build: buildNumber,
            platform: platform,
            minOS: minOSVersion,
            category: .utilities,
            contentRating: .age4Plus,
            price: .free,
            inAppPurchases: false,
            subscription: false,
            networkRequired: false,
            dataCollection: [],
            permissions: [
                .camera(description: String(localized: "appreview.permission.camera")),
                .photos(description: String(localized: "appreview.permission.photos")),
                .fileAccess(description: String(localized: "appreview.permission.fileaccess"))
            ]
        )
    }

    public var privacyNutritionLabels: [PrivacyNutritionLabel] {
        [
            PrivacyNutritionLabel(
                dataType: String(localized: "appreview.privacy.contacts"),
                purpose: String(localized: "appreview.privacy.none"),
                linkedToUser: false,
                usedForTracking: false
            ),
            PrivacyNutritionLabel(
                dataType: String(localized: "appreview.privacy.location"),
                purpose: String(localized: "appreview.privacy.none"),
                linkedToUser: false,
                usedForTracking: false
            ),
            PrivacyNutritionLabel(
                dataType: String(localized: "appreview.privacy.sensor"),
                purpose: String(localized: "appreview.privacy.none"),
                linkedToUser: false,
                usedForTracking: false
            ),
            PrivacyNutritionLabel(
                dataType: String(localized: "appreview.privacy.accounts"),
                purpose: String(localized: "appreview.privacy.none"),
                linkedToUser: false,
                usedForTracking: false
            ),
            PrivacyNutritionLabel(
                dataType: String(localized: "appreview.privacy.accounts"),
                purpose: String(localized: "appreview.privacy.functionality"),
                linkedToUser: false,
                usedForTracking: false
            ),
        ]
    }

    // MARK: - App Review Notes

    public var reviewNotes: String {
        """
        AEGIS Mobile is a passive, local-only interface for Aria. All data stays on device. No network access. No background polling. No device control. Camera and photo access used only for local image analysis.
        """
    }

    public var demoAccount: String? {
        nil
    }

    public var supportURL: String? {
        nil
    }

    public var marketingURL: String? {
        nil
    }
}

// MARK: - App Store Models

public struct AppStoreInfo: Sendable {
    public let name: String
    public let bundleID: String
    public let version: String
    public let build: String
    public let platform: String
    public let minOS: String
    public let category: AppCategory
    public let contentRating: ContentRating
    public let price: AppPrice
    public let inAppPurchases: Bool
    public let subscription: Bool
    public let networkRequired: Bool
    public let dataCollection: [String]
    public let permissions: [AppPermission]
}

public enum AppCategory: String, Sendable {
    case utilities = "Utilities"
    case productivity = "Productivity"
    case lifestyle = "Lifestyle"
    case health = "Health & Fitness"
    case education = "Education"
    case entertainment = "Entertainment"
    case social = "Social Networking"
    case finance = "Finance"
    case business = "Business"
    case developer = "Developer Tools"
}

public enum ContentRating: String, Sendable {
    case age4Plus = "4+"
    case age9Plus = "9+"
    case age12Plus = "12+"
    case age17Plus = "17+"
}

public enum AppPrice: Sendable {
    case free
    case paid(amount: Double, currency: String)
}

public enum AppPermission: Sendable {
    case camera(description: String)
    case photos(description: String)
    case fileAccess(description: String)
    case microphone(description: String)
    case location(description: String)
    case notifications(description: String)

    public var label: String {
        switch self {
        case .camera: String(localized: "appreview.permission.camera.label")
        case .photos: String(localized: "appreview.permission.photos.label")
        case .fileAccess: String(localized: "appreview.permission.fileaccess.label")
        case .microphone: String(localized: "appreview.permission.microphone.label")
        case .location: String(localized: "appreview.permission.location.label")
        case .notifications: String(localized: "appreview.permission.notifications.label")
        }
    }

    public var description: String {
        switch self {
        case .camera(let desc), .photos(let desc), .fileAccess(let desc),
             .microphone(let desc), .location(let desc), .notifications(let desc):
            desc
        }
    }
}

public struct PrivacyNutritionLabel: Sendable {
    public let dataType: String
    public let purpose: String
    public let linkedToUser: Bool
    public let usedForTracking: Bool
}
