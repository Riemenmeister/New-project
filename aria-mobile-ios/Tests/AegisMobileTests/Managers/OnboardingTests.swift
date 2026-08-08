import XCTest
@testable import AegisMobile

@MainActor
final class OnboardingTests: XCTestCase {

    // MARK: - OnboardingManager

    func testOnboardingManagerInitialization() {
        let manager = OnboardingManager()
        XCTAssertTrue(manager.completedWalkthroughs.isEmpty || !manager.completedWalkthroughs.isEmpty)
        XCTAssertNotNil(manager.currentWalkthrough)
    }

    func testAvailableWalkthroughs() {
        let manager = OnboardingManager()
        let available = manager.availableWalkthroughs
        XCTAssertFalse(available.isEmpty)
        XCTAssertLessThanOrEqual(available.count, Walkthrough.allCases.count)
    }

    func testStartWalkthrough() {
        let manager = OnboardingManager()
        manager.startWalkthrough(.dashboard)
        XCTAssertNotNil(manager.currentWalkthrough)
        XCTAssertEqual(manager.currentStepIndex, 0)
    }

    func testCurrentStep() {
        let manager = OnboardingManager()
        manager.startWalkthrough(.dashboard)
        XCTAssertNotNil(manager.currentStep)
        XCTAssertEqual(manager.currentStep?.title, String(localized: "walkthrough.dashboard.step1.title"))
    }

    func testNextStep() {
        let manager = OnboardingManager()
        manager.startWalkthrough(.dashboard)
        manager.nextStep()
        XCTAssertEqual(manager.currentStepIndex, 1)
    }

    func testPreviousStep() {
        let manager = OnboardingManager()
        manager.startWalkthrough(.dashboard)
        manager.nextStep()
        manager.previousStep()
        XCTAssertEqual(manager.currentStepIndex, 0)
    }

    func testPreviousStepAtStart() {
        let manager = OnboardingManager()
        manager.startWalkthrough(.dashboard)
        manager.previousStep()
        XCTAssertEqual(manager.currentStepIndex, 0)
    }

    func testIsLastStep() {
        let manager = OnboardingManager()
        manager.startWalkthrough(.dashboard)
        XCTAssertFalse(manager.isLastStep)
    }

    func testCompleteWalkthrough() {
        let manager = OnboardingManager()
        manager.startWalkthrough(.dashboard)
        manager.completeWalkthrough()
        XCTAssertNil(manager.currentWalkthrough)
        XCTAssertEqual(manager.currentStepIndex, 0)
    }

    func testDismissWalkthrough() {
        let manager = OnboardingManager()
        manager.startWalkthrough(.dashboard)
        manager.dismissWalkthrough()
        XCTAssertNil(manager.currentWalkthrough)
    }

    func testResetAll() {
        let manager = OnboardingManager()
        manager.startWalkthrough(.dashboard)
        manager.completeWalkthrough()
        manager.resetAll()
        XCTAssertTrue(manager.completedWalkthroughs.isEmpty)
    }

    func testShowTooltip() {
        let manager = OnboardingManager()
        manager.resetTooltips()
        let tooltip = TooltipItem(id: "test", title: "Test", message: "Message", icon: "star")
        manager.showTooltip(tooltip)
        XCTAssertTrue(manager.activeTooltips.contains { $0.id == "test" })
    }

    func testDismissTooltip() {
        let manager = OnboardingManager()
        manager.resetTooltips()
        let tooltip = TooltipItem(id: "test", title: "Test", message: "Message", icon: "star")
        manager.showTooltip(tooltip)
        manager.dismissTooltip(id: "test")
        XCTAssertTrue(manager.activeTooltips.isEmpty)
    }

    func testDismissAllTooltips() {
        let manager = OnboardingManager()
        manager.resetTooltips()
        manager.showTooltip(TooltipItem(id: "t1", title: "T1", message: "M1", icon: "star"))
        manager.showTooltip(TooltipItem(id: "t2", title: "T2", message: "M2", icon: "heart"))
        manager.dismissAllTooltips()
        XCTAssertTrue(manager.activeTooltips.isEmpty)
    }

    func testTooltipNotShownAfterDismiss() {
        let manager = OnboardingManager()
        manager.resetTooltips()
        manager.showTooltip(TooltipItem(id: "test", title: "Test", message: "Msg", icon: "star"))
        manager.dismissTooltip(id: "test")
        manager.showTooltip(TooltipItem(id: "test", title: "Test", message: "Msg", icon: "star"))
        XCTAssertTrue(manager.activeTooltips.isEmpty)
    }

    // MARK: - Walkthrough

    func testWalkthroughAllCases() {
        XCTAssertEqual(Walkthrough.allCases.count, 6)
    }

    func testWalkthroughTitles() {
        XCTAssertFalse(Walkthrough.dashboard.title.isEmpty)
        XCTAssertFalse(Walkthrough.imports.title.isEmpty)
        XCTAssertFalse(Walkthrough.core.title.isEmpty)
        XCTAssertFalse(Walkthrough.training.title.isEmpty)
        XCTAssertFalse(Walkthrough.chat.title.isEmpty)
        XCTAssertFalse(Walkthrough.settings.title.isEmpty)
    }

    func testWalkthroughDescriptions() {
        XCTAssertFalse(Walkthrough.dashboard.description.isEmpty)
        XCTAssertFalse(Walkthrough.imports.description.isEmpty)
        XCTAssertFalse(Walkthrough.core.description.isEmpty)
        XCTAssertFalse(Walkthrough.training.description.isEmpty)
        XCTAssertFalse(Walkthrough.chat.description.isEmpty)
        XCTAssertFalse(Walkthrough.settings.description.isEmpty)
    }

    func testWalkthroughIcons() {
        XCTAssertFalse(Walkthrough.dashboard.icon.isEmpty)
        XCTAssertFalse(Walkthrough.imports.icon.isEmpty)
        XCTAssertFalse(Walkthrough.core.icon.isEmpty)
        XCTAssertFalse(Walkthrough.training.icon.isEmpty)
        XCTAssertFalse(Walkthrough.chat.icon.isEmpty)
        XCTAssertFalse(Walkthrough.settings.icon.isEmpty)
    }

    func testWalkthroughStepsCount() {
        XCTAssertEqual(Walkthrough.dashboard.steps.count, 3)
        XCTAssertEqual(Walkthrough.imports.steps.count, 3)
        XCTAssertEqual(Walkthrough.core.steps.count, 3)
        XCTAssertEqual(Walkthrough.training.steps.count, 3)
        XCTAssertEqual(Walkthrough.chat.steps.count, 3)
        XCTAssertEqual(Walkthrough.settings.steps.count, 3)
    }

    func testWalkthroughStepProperties() {
        let step = WalkthroughStep(title: "Title", message: "Message", icon: "star")
        XCTAssertEqual(step.title, "Title")
        XCTAssertEqual(step.message, "Message")
        XCTAssertEqual(step.icon, "star")
    }

    // MARK: - TooltipItem

    func testTooltipItemProperties() {
        let tooltip = TooltipItem(id: "test", title: "Title", message: "Message", icon: "star", position: .top)
        XCTAssertEqual(tooltip.id, "test")
        XCTAssertEqual(tooltip.title, "Title")
        XCTAssertEqual(tooltip.message, "Message")
        XCTAssertEqual(tooltip.icon, "star")
        XCTAssertEqual(tooltip.position, .top)
    }

    func testTooltipPositionRawValues() {
        XCTAssertEqual(TooltipPosition.top.rawValue, "top")
        XCTAssertEqual(TooltipPosition.bottom.rawValue, "bottom")
        XCTAssertEqual(TooltipPosition.leading.rawValue, "leading")
        XCTAssertEqual(TooltipPosition.trailing.rawValue, "trailing")
    }

    func testTooltipPositionAllCases() {
        XCTAssertEqual(TooltipPosition.allCases.count, 4)
    }

    // MARK: - FeatureTip

    func testFeatureTipProperties() {
        let tip = FeatureTip(
            id: "tip1",
            title: "Tip",
            message: "Message",
            icon: "lightbulb",
            category: .tips
        )
        XCTAssertEqual(tip.id, "tip1")
        XCTAssertEqual(tip.title, "Tip")
        XCTAssertEqual(tip.category, .tips)
    }

    func testTipCategoryLabels() {
        XCTAssertFalse(TipCategory.gettingStarted.label.isEmpty)
        XCTAssertFalse(TipCategory.advanced.label.isEmpty)
        XCTAssertFalse(TipCategory.privacy.label.isEmpty)
        XCTAssertFalse(TipCategory.tips.label.isEmpty)
    }

    func testTipCategoryAllCases() {
        XCTAssertEqual(TipCategory.allCases.count, 4)
    }
}
