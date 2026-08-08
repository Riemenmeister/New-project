import Foundation
import Observation

@MainActor
@Observable
public final class OnboardingManager {
    public private(set) var currentWalkthrough: Walkthrough?
    public private(set) var currentStepIndex = 0
    public private(set) var activeTooltips: [TooltipItem] = []
    public private(set) var completedWalkthroughs: Set<String> = []
    public private(set) var dismissedTooltips: Set<String> = []

    private let completedKey = "aegis_onboarding_v2_completed"
    private let dismissedTooltipsKey = "aegis_tooltip_dismissed_v1"

    public init() {
        completedWalkthroughs = PersistenceHelper.loadOrDefault(Set<String>.self, forKey: completedKey, defaultValue: [])
        dismissedTooltips = PersistenceHelper.loadOrDefault(Set<String>.self, forKey: dismissedTooltipsKey, defaultValue: [])
    }

    // MARK: - Walkthroughs

    public var availableWalkthroughs: [Walkthrough] {
        Walkthrough.allCases.filter { !completedWalkthroughs.contains($0.id) }
    }

    public var hasAvailableWalkthroughs: Bool {
        !availableWalkthroughs.isEmpty
    }

    public func startWalkthrough(_ walkthrough: Walkthrough) {
        currentWalkthrough = walkthrough
        currentStepIndex = 0
    }

    public var currentStep: WalkthroughStep? {
        guard let walkthrough = currentWalkthrough,
              currentStepIndex < walkthrough.steps.count else { return nil }
        return walkthrough.steps[currentStepIndex]
    }

    public var isLastStep: Bool {
        guard let walkthrough = currentWalkthrough else { return true }
        return currentStepIndex >= walkthrough.steps.count - 1
    }

    public func nextStep() {
        guard let walkthrough = currentWalkthrough else { return }
        if currentStepIndex < walkthrough.steps.count - 1 {
            currentStepIndex += 1
        } else {
            completeWalkthrough()
        }
    }

    public func previousStep() {
        if currentStepIndex > 0 {
            currentStepIndex -= 1
        }
    }

    public func completeWalkthrough() {
        guard let walkthrough = currentWalkthrough else { return }
        completedWalkthroughs.insert(walkthrough.id)
        PersistenceHelper.save(completedWalkthroughs, forKey: completedKey)
        currentWalkthrough = nil
        currentStepIndex = 0
    }

    public func dismissWalkthrough() {
        currentWalkthrough = nil
        currentStepIndex = 0
    }

    // MARK: - Tooltips

    public func showTooltip(_ tooltip: TooltipItem) {
        guard !dismissedTooltips.contains(tooltip.id) else { return }
        activeTooltips.append(tooltip)
    }

    public func dismissTooltip(id: String) {
        dismissedTooltips.insert(id)
        PersistenceHelper.save(dismissedTooltips, forKey: dismissedTooltipsKey)
        activeTooltips.removeAll { $0.id == id }
    }

    public func dismissAllTooltips() {
        for tooltip in activeTooltips {
            dismissedTooltips.insert(tooltip.id)
        }
        PersistenceHelper.save(dismissedTooltips, forKey: dismissedTooltipsKey)
        activeTooltips.removeAll()
    }

    public func resetTooltips() {
        dismissedTooltips.removeAll()
        PersistenceHelper.save(dismissedTooltips, forKey: dismissedTooltipsKey)
    }

    // MARK: - Reset

    public func resetAll() {
        completedWalkthroughs.removeAll()
        PersistenceHelper.save(completedWalkthroughs, forKey: completedKey)
        dismissAllTooltips()
        resetTooltips()
        dismissWalkthrough()
    }
}

// MARK: - Walkthrough

public enum Walkthrough: CaseIterable, Identifiable {
    case dashboard
    case imports
    case core
    case training
    case chat
    case settings

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .dashboard: String(localized: "walkthrough.dashboard.title")
        case .imports: String(localized: "walkthrough.imports.title")
        case .core: String(localized: "walkthrough.core.title")
        case .training: String(localized: "walkthrough.training.title")
        case .chat: String(localized: "walkthrough.chat.title")
        case .settings: String(localized: "walkthrough.settings.title")
        }
    }

    public var description: String {
        switch self {
        case .dashboard: String(localized: "walkthrough.dashboard.description")
        case .imports: String(localized: "walkthrough.imports.description")
        case .core: String(localized: "walkthrough.core.description")
        case .training: String(localized: "walkthrough.training.description")
        case .chat: String(localized: "walkthrough.chat.description")
        case .settings: String(localized: "walkthrough.settings.description")
        }
    }

    public var icon: String {
        switch self {
        case .dashboard: "gauge.with.dots.needle.50percent"
        case .imports: "tray.and.arrow.down"
        case .core: "brain.head.profile"
        case .training: "sparkles"
        case .chat: "bubble.left.and.bubble.right"
        case .settings: "gear"
        }
    }

    public var steps: [WalkthroughStep] {
        switch self {
        case .dashboard:
            [
                WalkthroughStep(
                    title: String(localized: "walkthrough.dashboard.step1.title"),
                    message: String(localized: "walkthrough.dashboard.step1.message"),
                    icon: "gauge.with.dots.needle.50percent"
                ),
                WalkthroughStep(
                    title: String(localized: "walkthrough.dashboard.step2.title"),
                    message: String(localized: "walkthrough.dashboard.step2.message"),
                    icon: "square.grid.2x2"
                ),
                WalkthroughStep(
                    title: String(localized: "walkthrough.dashboard.step3.title"),
                    message: String(localized: "walkthrough.dashboard.step3.message"),
                    icon: "gearshape"
                ),
            ]
        case .imports:
            [
                WalkthroughStep(
                    title: String(localized: "walkthrough.imports.step1.title"),
                    message: String(localized: "walkthrough.imports.step1.message"),
                    icon: "tray.and.arrow.down"
                ),
                WalkthroughStep(
                    title: String(localized: "walkthrough.imports.step2.title"),
                    message: String(localized: "walkthrough.imports.step2.message"),
                    icon: "doc.text"
                ),
                WalkthroughStep(
                    title: String(localized: "walkthrough.imports.step3.title"),
                    message: String(localized: "walkthrough.imports.step3.message"),
                    icon: "arrow.triangle.2.circlepath"
                ),
            ]
        case .core:
            [
                WalkthroughStep(
                    title: String(localized: "walkthrough.core.step1.title"),
                    message: String(localized: "walkthrough.core.step1.message"),
                    icon: "brain.head.profile"
                ),
                WalkthroughStep(
                    title: String(localized: "walkthrough.core.step2.title"),
                    message: String(localized: "walkthrough.core.step2.message"),
                    icon: "waveform.path.ecg"
                ),
                WalkthroughStep(
                    title: String(localized: "walkthrough.core.step3.title"),
                    message: String(localized: "walkthrough.core.step3.message"),
                    icon: "chart.line.uptrend.xyaxis"
                ),
            ]
        case .training:
            [
                WalkthroughStep(
                    title: String(localized: "walkthrough.training.step1.title"),
                    message: String(localized: "walkthrough.training.step1.message"),
                    icon: "sparkles"
                ),
                WalkthroughStep(
                    title: String(localized: "walkthrough.training.step2.title"),
                    message: String(localized: "walkthrough.training.step2.message"),
                    icon: "brain"
                ),
                WalkthroughStep(
                    title: String(localized: "walkthrough.training.step3.title"),
                    message: String(localized: "walkthrough.training.step3.message"),
                    icon: "arrow.up.circle"
                ),
            ]
        case .chat:
            [
                WalkthroughStep(
                    title: String(localized: "walkthrough.chat.step1.title"),
                    message: String(localized: "walkthrough.chat.step1.message"),
                    icon: "bubble.left.and.bubble.right"
                ),
                WalkthroughStep(
                    title: String(localized: "walkthrough.chat.step2.title"),
                    message: String(localized: "walkthrough.chat.step2.message"),
                    icon: "photo"
                ),
                WalkthroughStep(
                    title: String(localized: "walkthrough.chat.step3.title"),
                    message: String(localized: "walkthrough.chat.step3.message"),
                    icon: "square.and.arrow.up"
                ),
            ]
        case .settings:
            [
                WalkthroughStep(
                    title: String(localized: "walkthrough.settings.step1.title"),
                    message: String(localized: "walkthrough.settings.step1.message"),
                    icon: "gear"
                ),
                WalkthroughStep(
                    title: String(localized: "walkthrough.settings.step2.title"),
                    message: String(localized: "walkthrough.settings.step2.message"),
                    icon: "paintbrush"
                ),
                WalkthroughStep(
                    title: String(localized: "walkthrough.settings.step3.title"),
                    message: String(localized: "walkthrough.settings.step3.message"),
                    icon: "lock.shield"
                ),
            ]
        }
    }
}

// MARK: - WalkthroughStep

public struct WalkthroughStep: Identifiable {
    public let id = UUID()
    public let title: String
    public let message: String
    public let icon: String

    public init(title: String, message: String, icon: String) {
        self.title = title
        self.message = message
        self.icon = icon
    }
}

// MARK: - TooltipItem

public struct TooltipItem: Identifiable {
    public let id: String
    public let title: String
    public let message: String
    public let icon: String
    public let position: TooltipPosition

    public init(id: String, title: String, message: String, icon: String, position: TooltipPosition = .top) {
        self.id = id
        self.title = title
        self.message = message
        self.icon = icon
        self.position = position
    }
}

public enum TooltipPosition: String, CaseIterable, Sendable {
    case top
    case bottom
    case leading
    case trailing
}

// MARK: - Feature Tips

public struct FeatureTip: Identifiable {
    public let id = String
    public let title: String
    public let message: String
    public let icon: String
    public let category: TipCategory

    public init(id: String, title: String, message: String, icon: String, category: TipCategory) {
        self.id = id
        self.title = title
        self.message = message
        self.icon = icon
        self.category = category
    }
}

public enum TipCategory: String, CaseIterable, Sendable {
    case gettingStarted
    case advanced
    case privacy
    case tips

    public var label: String {
        switch self {
        case .gettingStarted: String(localized: "tooltip.category.gettingstarted")
        case .advanced: String(localized: "tooltip.category.advanced")
        case .privacy: String(localized: "tooltip.category.privacy")
        case .tips: String(localized: "tooltip.category.tips")
        }
    }
}
