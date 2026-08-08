import Foundation
import Observation

@MainActor
@Observable
public final class HelpManager {
    public private(set) var lastTipDate: Date?
    public private(set) var currentTipIndex: Int = 0
    public private(set) var showingTipOnLaunch: Bool

    private let lastTipDateKey = "aegis_help_last_tip_date"
    private let tipIndexKey = "aegis_help_tip_index"
    private let showTipOnLaunchKey = "aegis_help_show_tip_on_launch"

    public init() {
        self.lastTipDate = PersistenceHelper.object(forKey: "aegis_help_last_tip_date")
        self.currentTipIndex = PersistenceHelper.integer(forKey: "aegis_help_tip_index")
        self.showingTipOnLaunch = PersistenceHelper.bool(forKey: "aegis_help_show_tip_on_launch")
    }

    // MARK: - Topics

    public let topics: [HelpTopic] = [
        HelpTopic(
            id: "getting_started",
            titleKey: "help.topic.getting_started",
            icon: "hand.wave",
            sections: [
                HelpSection(
                    titleKey: "help.section.welcome.title",
                    contentKey: "help.section.welcome.content"
                ),
                HelpSection(
                    titleKey: "help.section.onboarding.title",
                    contentKey: "help.section.onboarding.content"
                ),
                HelpSection(
                    titleKey: "help.section.firstimport.title",
                    contentKey: "help.section.firstimport.content"
                ),
            ]
        ),
        HelpTopic(
            id: "imports",
            titleKey: "help.topic.imports",
            icon: "tray.and.arrow.down",
            sections: [
                HelpSection(
                    titleKey: "help.section.importformat.title",
                    contentKey: "help.section.importformat.content"
                ),
                HelpSection(
                    titleKey: "help.section.importsources.title",
                    contentKey: "help.section.importsources.content"
                ),
                HelpSection(
                    titleKey: "help.section.importmerge.title",
                    contentKey: "help.section.importmerge.content"
                ),
            ]
        ),
        HelpTopic(
            id: "chat",
            titleKey: "help.topic.chat",
            icon: "bubble.left.and.bubble.right",
            sections: [
                HelpSection(
                    titleKey: "help.section.chaticonversation.title",
                    contentKey: "help.section.chaticonversation.content"
                ),
                HelpSection(
                    titleKey: "help.section.chatmodes.title",
                    contentKey: "help.section.chatmodes.content"
                ),
                HelpSection(
                    titleKey: "help.section.chatimage.title",
                    contentKey: "help.section.chatimage.content"
                ),
            ]
        ),
        HelpTopic(
            id: "interfaces",
            titleKey: "help.topic.interfaces",
            icon: "cable.connector",
            sections: [
                HelpSection(
                    titleKey: "help.section.interfaceshutdown.title",
                    contentKey: "help.section.interfaceshutdown.content"
                ),
                HelpSection(
                    titleKey: "help.section.interfacechecklist.title",
                    contentKey: "help.section.interfacechecklist.content"
                ),
            ]
        ),
        HelpTopic(
            id: "core",
            titleKey: "help.topic.core",
            icon: "brain.head.profile",
            sections: [
                HelpSection(
                    titleKey: "help.section.coreautonomy.title",
                    contentKey: "help.section.coreautonomy.content"
                ),
                HelpSection(
                    titleKey: "help.section.corehyperempathy.title",
                    contentKey: "help.section.corehyperempathy.content"
                ),
                HelpSection(
                    titleKey: "help.section.coresonance.title",
                    contentKey: "help.section.coresonance.content"
                ),
            ]
        ),
        HelpTopic(
            id: "training",
            titleKey: "help.topic.training",
            icon: "sparkles",
            sections: [
                HelpSection(
                    titleKey: "help.section.trainingrpg.title",
                    contentKey: "help.section.trainingrpg.content"
                ),
                HelpSection(
                    titleKey: "help.section.trainingactions.title",
                    contentKey: "help.section.trainingactions.content"
                ),
                HelpSection(
                    titleKey: "help.section.trainingenergy.title",
                    contentKey: "help.section.trainingenergy.content"
                ),
            ]
        ),
        HelpTopic(
            id: "backup",
            titleKey: "help.topic.backup",
            icon: "arrow.triangle.2.circlepath",
            sections: [
                HelpSection(
                    titleKey: "help.section.backupexport.title",
                    contentKey: "help.section.backupexport.content"
                ),
                HelpSection(
                    titleKey: "help.section.backuprestore.title",
                    contentKey: "help.section.backuprestore.content"
                ),
            ]
        ),
        HelpTopic(
            id: "safety",
            titleKey: "help.topic.safety",
            icon: "shield.checkered",
            sections: [
                HelpSection(
                    titleKey: "help.section.safetyrules.title",
                    contentKey: "help.section.safetyrules.content"
                ),
                HelpSection(
                    titleKey: "help.section.safetylocal.title",
                    contentKey: "help.section.safetylocal.content"
                ),
            ]
        ),
    ]

    // MARK: - Tips

    public let tips: [HelpTip] = [
        HelpTip(
            titleKey: "help.tip.firstimport.title",
            bodyKey: "help.tip.firstimport.body",
            icon: "tray.and.arrow.down",
            category: .gettingStarted
        ),
        HelpTip(
            titleKey: "help.tip.chatquestion.title",
            bodyKey: "help.tip.chatquestion.body",
            icon: "bubble.left",
            category: .chat
        ),
        HelpTip(
            titleKey: "help.tip.trainingenergy.title",
            bodyKey: "help.tip.trainingenergy.body",
            icon: "bolt.fill",
            category: .training
        ),
        HelpTip(
            titleKey: "help.tip.backupreminder.title",
            bodyKey: "help.tip.backupreminder.body",
            icon: "arrow.triangle.2.circlepath",
            category: .backup
        ),
        HelpTip(
            titleKey: "help.tip.interfaceshutdown.title",
            bodyKey: "help.tip.interfaceshutdown.body",
            icon: "cable.connector.slash",
            category: .interfaces
        ),
        HelpTip(
            titleKey: "help.tip.dashboardcustom.title",
            bodyKey: "help.tip.dashboardcustom.body",
            icon: "rectangle.grid.2x2",
            category: .dashboard
        ),
        HelpTip(
            titleKey: "help.tip.search.title",
            bodyKey: "help.tip.search.body",
            icon: "magnifyingglass",
            category: .search
        ),
        HelpTip(
            titleKey: "help.tip.theme.title",
            bodyKey: "help.tip.theme.body",
            icon: "paintbrush",
            category: .settings
        ),
        HelpTip(
            titleKey: "help.tip.notification.title",
            bodyKey: "help.tip.notification.body",
            icon: "bell.badge",
            category: .settings
        ),
        HelpTip(
            titleKey: "help.tip.merge.title",
            bodyKey: "help.tip.merge.body",
            icon: "arrow.triangle.merge",
            category: .imports
        ),
    ]

    // MARK: - Tip of the Day

    public var todayTip: HelpTip {
        tips[currentTipIndex % tips.count]
    }

    public func showNextTip() {
        currentTipIndex = (currentTipIndex + 1) % tips.count
        lastTipDate = Date()
        PersistenceHelper.set(currentTipIndex, forKey: tipIndexKey)
        PersistenceHelper.set(lastTipDate, forKey: lastTipDateKey)
    }

    public func shouldShowTipOnLaunch() -> Bool {
        guard showingTipOnLaunch else { return false }
        guard let lastDate = lastTipDate else { return true }
        return !Calendar.current.isDateInToday(lastDate)
    }

    public func setShowingTipOnLaunch(_ enabled: Bool) {
        showingTipOnLaunch = enabled
        PersistenceHelper.set(enabled, forKey: showTipOnLaunchKey)
    }

    // MARK: - Search

    public func searchTopics(query: String) -> [HelpTopic] {
        guard !query.isEmpty else { return topics }
        let lowercased = query.lowercased()
        return topics.filter { topic in
            let title = String(localized: .init(stringLiteral: topic.titleKey))
            if title.lowercased().contains(lowercased) { return true }
            for section in topic.sections {
                let sectionTitle = String(localized: .init(stringLiteral: section.titleKey))
                let content = String(localized: .init(stringLiteral: section.contentKey))
                if sectionTitle.lowercased().contains(lowercased) { return true }
                if content.lowercased().contains(lowercased) { return true }
            }
            return false
        }
    }

    public func searchTips(query: String) -> [HelpTip] {
        guard !query.isEmpty else { return tips }
        let lowercased = query.lowercased()
        return tips.filter { tip in
            let title = String(localized: .init(stringLiteral: tip.titleKey))
            let body = String(localized: .init(stringLiteral: tip.bodyKey))
            return title.lowercased().contains(lowercased) || body.lowercased().contains(lowercased)
        }
    }
}

// MARK: - Models

public struct HelpTopic: Identifiable, Sendable {
    public let id: String
    public let titleKey: String
    public let icon: String
    public let sections: [HelpSection]

    public var title: String {
        String(localized: .init(stringLiteral: titleKey))
    }
}

public struct HelpSection: Identifiable, Sendable {
    public let titleKey: String
    public let contentKey: String

    public var id: String { titleKey }

    public var title: String {
        String(localized: .init(stringLiteral: titleKey))
    }

    public var content: String {
        String(localized: .init(stringLiteral: contentKey))
    }
}

public struct HelpTip: Identifiable, Sendable {
    public let titleKey: String
    public let bodyKey: String
    public let icon: String
    public let category: HelpTipCategory

    public var id: String { titleKey }

    public var title: String {
        String(localized: .init(stringLiteral: titleKey))
    }

    public var body: String {
        String(localized: .init(stringLiteral: bodyKey))
    }
}

public enum HelpTipCategory: String, CaseIterable, Sendable {
    case gettingStarted
    case chat
    case training
    case backup
    case interfaces
    case dashboard
    case search
    case settings
    case imports

    public var label: String {
        switch self {
        case .gettingStarted: String(localized: "help.category.gettingstarted")
        case .chat: String(localized: "help.category.chat")
        case .training: String(localized: "help.category.training")
        case .backup: String(localized: "help.category.backup")
        case .interfaces: String(localized: "help.category.interfaces")
        case .dashboard: String(localized: "help.category.dashboard")
        case .search: String(localized: "help.category.search")
        case .settings: String(localized: "help.category.settings")
        case .imports: String(localized: "help.category.imports")
        }
    }
}
