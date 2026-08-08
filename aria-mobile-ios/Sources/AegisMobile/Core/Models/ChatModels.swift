import Foundation
import SwiftUI

// MARK: - AriaChatRole

public enum AriaChatRole: String, Codable, Hashable {
    case user
    case aria

    public var label: String {
        switch self {
        case .user: String(localized: "chat.role.user")
        case .aria: String(localized: "chat.role.aria")
        }
    }
}

// MARK: - AriaQuestionMode

public enum AriaQuestionMode: String, CaseIterable, Identifiable, Hashable {
    case free
    case status
    case training
    case importData
    case safety

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .free: String(localized: "chat.mode.free")
        case .status: String(localized: "chat.mode.status")
        case .training: String(localized: "chat.mode.training")
        case .importData: String(localized: "chat.mode.import")
        case .safety: String(localized: "chat.mode.safety")
        }
    }
}

// MARK: - AriaVoiceMode

public enum AriaVoiceMode: String, CaseIterable, Identifiable, Hashable {
    case brief
    case calm
    case workshop
    case chronicle

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .brief: String(localized: "chat.voice.brief")
        case .calm: String(localized: "chat.voice.calm")
        case .workshop: String(localized: "chat.voice.workshop")
        case .chronicle: String(localized: "chat.voice.chronicle")
        }
    }

    public func apply(to text: String) -> String {
        switch self {
        case .brief:
            text
        case .calm:
            "\(String(localized: "chat.voice.calm.prefix")): \(text) \(String(localized: "chat.voice.calm.suffix"))"
        case .workshop:
            "\(String(localized: "chat.voice.workshop.prefix")): \(text) \(String(localized: "chat.voice.workshop.suffix"))"
        case .chronicle:
            "\(String(localized: "chat.voice.chronicle.prefix")): \(text) \(String(localized: "chat.voice.chronicle.suffix"))"
        }
    }
}

// MARK: - AriaCirclebackState

public enum AriaCirclebackState: String, Codable, Hashable {
    case none
    case open
    case resolved

    public var label: String {
        switch self {
        case .none: ""
        case .open: String(localized: "chat.circleback.open")
        case .resolved: String(localized: "chat.circleback.resolved")
        }
    }
}

// MARK: - AriaChatMessage

public struct AriaChatMessage: Identifiable, Codable, Hashable {
    public let id: UUID
    public let role: AriaChatRole
    public let text: String
    public let createdAt: Date
    public let questionMode: AriaQuestionMode
    public let circlebackState: AriaCirclebackState
    public let imageData: Data?
    public let thumbnailData: Data?

    public var hasImage: Bool { imageData != nil }

    private static let imageCache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 20
        cache.totalCostLimit = 50 * 1024 * 1024
        return cache
    }()

    public var uiImage: UIImage? {
        guard let imageData else { return nil }
        let key = id.uuidString as NSString
        if let cached = Self.imageCache.object(forKey: key) {
            PerformanceMonitor.shared.recordCacheHit()
            return cached
        }
        PerformanceMonitor.shared.recordCacheMiss()
        guard let decoded = UIImage(data: imageData) else { return nil }
        Self.imageCache.setObject(decoded, forKey: key, cost: imageData.count)
        return decoded
    }

    public var uiThumbnail: UIImage? {
        if let thumbData = thumbnailData {
            let key = (id.uuidString + "_thumb") as NSString
            if let cached = Self.imageCache.object(forKey: key) {
                PerformanceMonitor.shared.recordCacheHit()
                return cached
            }
            PerformanceMonitor.shared.recordCacheMiss()
            if let decoded = UIImage(data: thumbData) {
                Self.imageCache.setObject(decoded, forKey: key, cost: thumbData.count)
                return decoded
            }
        }
        return uiImage
    }

    public init(
        id: UUID = UUID(),
        role: AriaChatRole,
        text: String,
        createdAt: Date = Date(),
        questionMode: AriaQuestionMode = .free,
        circlebackState: AriaCirclebackState = .none,
        imageData: Data? = nil,
        thumbnailData: Data? = nil
    ) {
        self.id = id
        self.role = role
        self.text = text
        self.createdAt = createdAt
        self.questionMode = questionMode
        self.circlebackState = circlebackState
        self.imageData = imageData
        self.thumbnailData = thumbnailData
    }

    enum CodingKeys: String, CodingKey {
        case id
        case role
        case text
        case createdAt
        case questionMode
        case circlebackState
        case imageData
        case thumbnailData
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        role = try container.decode(AriaChatRole.self, forKey: .role)
        text = try container.decode(String.self, forKey: .text)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        questionMode = try container.decodeIfPresent(AriaQuestionMode.self, forKey: .questionMode) ?? .free
        circlebackState = try container.decodeIfPresent(AriaCirclebackState.self, forKey: .circlebackState) ?? .none
        imageData = try container.decodeIfPresent(Data.self, forKey: .imageData)
        thumbnailData = try container.decodeIfPresent(Data.self, forKey: .thumbnailData)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(role, forKey: .role)
        try container.encode(text, forKey: .text)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(questionMode, forKey: .questionMode)
        try container.encode(circlebackState, forKey: .circlebackState)
        try container.encodeIfPresent(imageData, forKey: .imageData)
        try container.encodeIfPresent(thumbnailData, forKey: .thumbnailData)
    }

    public func updatingCirclebackState(_ state: AriaCirclebackState) -> AriaChatMessage {
        AriaChatMessage(
            id: id,
            role: role,
            text: text,
            createdAt: createdAt,
            questionMode: questionMode,
            circlebackState: state,
            imageData: imageData,
            thumbnailData: thumbnailData
        )
    }

    public static let seed: [AriaChatMessage] = [
        AriaChatMessage(
            role: .aria,
            text: String(localized: "chat.seed.message")
        )
    ]
}

// MARK: - AriaChatAnalytics

public struct AriaChatAnalytics: Hashable {
    public let totalQuestions: Int
    public let openQuestions: Int
    public let resolvedQuestions: Int
    public let modeCounts: [AriaQuestionMode: Int]

    public init(messages: [AriaChatMessage]) {
        let userMessages = messages.filter { $0.role == .user }
        totalQuestions = userMessages.count
        openQuestions = userMessages.filter { $0.circlebackState == .open }.count
        resolvedQuestions = userMessages.filter { $0.circlebackState == .resolved }.count

        var counts: [AriaQuestionMode: Int] = [:]
        for mode in AriaQuestionMode.allCases {
            counts[mode] = 0
        }
        for message in userMessages {
            counts[message.questionMode, default: 0] += 1
        }
        modeCounts = counts
    }

    public var completionRate: Double {
        guard totalQuestions > 0 else { return 0 }
        return Double(resolvedQuestions) / Double(totalQuestions)
    }

    public var dominantMode: AriaQuestionMode {
        modeCounts.max { left, right in
            left.value < right.value
        }?.key ?? .free
    }

    public var nextLocalAction: String {
        if openQuestions == 0 {
            return String(localized: "chat.analytics.noopen")
        }

        switch dominantMode {
        case .status:
            return String(localized: "chat.analytics.dominant.status")
        case .training:
            return String(localized: "chat.analytics.dominant.training")
        case .importData:
            return String(localized: "chat.analytics.dominant.import")
        case .safety:
            return String(localized: "chat.analytics.dominant.safety")
        case .free:
            return String(localized: "chat.analytics.dominant.free")
        }
    }
}
