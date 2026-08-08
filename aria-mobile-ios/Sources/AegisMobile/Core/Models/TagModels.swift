import Foundation

// MARK: - Tag

public struct Tag: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let color: TagColor
    public let createdAt: Date

    public init(id: String, name: String, color: TagColor, createdAt: Date) {
        self.id = id
        self.name = name
        self.color = color
        self.createdAt = createdAt
    }
}

// MARK: - TagColor

public enum TagColor: String, CaseIterable, Codable, Sendable {
    case red
    case orange
    case yellow
    case green
    case blue
    case purple
    case pink
    case gray

    public var label: String {
        switch self {
        case .red: String(localized: "tag.color.red")
        case .orange: String(localized: "tag.color.orange")
        case .yellow: String(localized: "tag.color.yellow")
        case .green: String(localized: "tag.color.green")
        case .blue: String(localized: "tag.color.blue")
        case .purple: String(localized: "tag.color.purple")
        case .pink: String(localized: "tag.color.pink")
        case .gray: String(localized: "tag.color.gray")
        }
    }

    public var swiftUIColor: String {
        switch self {
        case .red: "red"
        case .orange: "orange"
        case .yellow: "yellow"
        case .green: "green"
        case .blue: "blue"
        case .purple: "purple"
        case .pink: "pink"
        case .gray: "gray"
        }
    }
}

// MARK: - ActiveFilter

public struct ActiveFilter: Codable, Identifiable, Sendable {
    public let id: String
    public var tagIds: [String]?
    public var searchText: String?
    public var minScore: Double?
    public var maxScore: Double?

    public init(id: String = UUID().uuidString, tagIds: [String]? = nil, searchText: String? = nil, minScore: Double? = nil, maxScore: Double? = nil) {
        self.id = id
        self.tagIds = tagIds
        self.searchText = searchText
        self.minScore = minScore
        self.maxScore = maxScore
    }

    public var hasActiveCriteria: Bool {
        (tagIds != nil && !(tagIds?.isEmpty ?? true)) ||
        (searchText != nil && !(searchText?.isEmpty ?? true)) ||
        minScore != nil ||
        maxScore != nil
    }
}

// MARK: - SavedFilter

public struct SavedFilter: Codable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let filter: ActiveFilter
    public let createdAt: Date

    public init(id: String, name: String, filter: ActiveFilter, createdAt: Date) {
        self.id = id
        self.name = name
        self.filter = filter
        self.createdAt = createdAt
    }
}

// MARK: - Taggable Protocol

public protocol Taggable {
    var tagId: String { get }
    var searchText: String { get }
    var score: Double { get }
}

// MARK: - TagStats

public struct TagStats: Sendable {
    public let tagId: String
    public let tagName: String
    public let tagColor: TagColor
    public let itemCount: Int

    public init(tagId: String, tagName: String, tagColor: TagColor, itemCount: Int) {
        self.tagId = tagId
        self.tagName = tagName
        self.tagColor = tagColor
        self.itemCount = itemCount
    }
}
