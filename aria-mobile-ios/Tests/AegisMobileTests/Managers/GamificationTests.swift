import XCTest
@testable import AegisMobile

@MainActor
final class GamificationTests: XCTestCase {

    // MARK: - GamificationManager

    func testGamificationManagerInitialization() {
        let manager = GamificationManager()
        XCTAssertNotNil(manager.userProfile)
        XCTAssertFalse(manager.milestones.isEmpty)
        XCTAssertFalse(manager.badges.isEmpty)
    }

    func testAddXP() {
        let manager = GamificationManager()
        let initialXP = manager.userProfile.xp
        manager.addXP(50, reason: "Test")
        XCTAssertEqual(manager.userProfile.xp, initialXP + 50)
    }

    func testLevelUp() {
        let manager = GamificationManager()
        let initialLevel = manager.userProfile.level
        manager.addXP(10000, reason: "Big XP gain")
        XCTAssertGreaterThan(manager.userProfile.level, initialLevel)
    }

    func testXPProgress() {
        let manager = GamificationManager()
        let progress = manager.xpProgress()
        XCTAssertGreaterThanOrEqual(progress, 0)
        XCTAssertLessThanOrEqual(progress, 1)
    }

    func testXPForNextLevel() {
        let manager = GamificationManager()
        let xp = manager.xpForNextLevel()
        XCTAssertGreaterThan(xp, 0)
    }

    func testUpdateStreak() {
        let manager = GamificationManager()
        manager.updateStreak(type: .daily)
        XCTAssertGreaterThanOrEqual(manager.currentStreak(type: .daily), 1)
    }

    func testBestStreak() {
        let manager = GamificationManager()
        let best = manager.bestStreak(type: .daily)
        XCTAssertGreaterThanOrEqual(best, 0)
    }

    func testUnlockBadge() {
        let manager = GamificationManager()
        manager.unlockBadge(id: "badge_newcomer")
        let badge = manager.badges.first(where: { $0.id == "badge_newcomer" })
        XCTAssertTrue(badge?.isUnlocked ?? false)
    }

    func testUnlockedBadgeCount() {
        let manager = GamificationManager()
        manager.unlockBadge(id: "badge_newcomer")
        XCTAssertGreaterThanOrEqual(manager.unlockedBadgeCount, 1)
    }

    func testUpdateMilestone() {
        let manager = GamificationManager()
        manager.updateMilestone(id: "ms_first_import", value: 1)
        let milestone = manager.milestones.first(where: { $0.id == "ms_first_import" })
        XCTAssertTrue(milestone?.isCompleted ?? false)
    }

    func testCompletedMilestoneCount() {
        let manager = GamificationManager()
        manager.updateMilestone(id: "ms_first_import", value: 1)
        XCTAssertGreaterThanOrEqual(manager.completedMilestoneCount, 1)
    }

    func testMilestonesForCategory() {
        let manager = GamificationManager()
        let importMilestones = manager.milestones(for: .import_data)
        XCTAssertFalse(importMilestones.isEmpty)
    }

    func testRecentActivity() {
        let manager = GamificationManager()
        manager.addXP(10, reason: "Test activity")
        XCTAssertFalse(manager.recentActivity.isEmpty)
    }

    func testResetAll() {
        let manager = GamificationManager()
        manager.addXP(100, reason: "Before reset")
        manager.resetAll()
        XCTAssertEqual(manager.userProfile.level, 1)
        XCTAssertEqual(manager.userProfile.xp, 0)
    }

    // MARK: - UserProfile

    func testUserProfileDefaults() {
        let profile = UserProfile()
        XCTAssertEqual(profile.level, 1)
        XCTAssertEqual(profile.xp, 0)
        XCTAssertEqual(profile.totalXP, 0)
    }

    func testUserProfileCodable() throws {
        let profile = UserProfile(level: 5, xp: 500, totalXP: 1000, joinDate: Date())
        let data = try JSONEncoder().encode(profile)
        let decoded = try JSONDecoder().decode(UserProfile.self, from: data)
        XCTAssertEqual(decoded.level, 5)
        XCTAssertEqual(decoded.xp, 500)
    }

    // MARK: - Milestone

    func testMilestoneProgress() {
        let milestone = Milestone(id: "m1", name: "Test", description: "Desc", icon: "star", category: .import_data, targetValue: 10, currentValue: 5, isCompleted: false)
        XCTAssertEqual(milestone.progress, 0.5)
    }

    func testMilestoneCompleted() {
        let milestone = Milestone(id: "m1", name: "Test", description: "Desc", icon: "star", category: .import_data, targetValue: 10, currentValue: 10, isCompleted: true)
        XCTAssertEqual(milestone.progress, 1.0)
        XCTAssertTrue(milestone.isCompleted)
    }

    func testMilestoneCategoryLabels() {
        XCTAssertFalse(MilestoneCategory.import_data.label.isEmpty)
        XCTAssertFalse(MilestoneCategory.chat.label.isEmpty)
        XCTAssertFalse(MilestoneCategory.export_data.label.isEmpty)
        XCTAssertFalse(MilestoneCategory.streak.label.isEmpty)
        XCTAssertFalse(MilestoneCategory.tags.label.isEmpty)
        XCTAssertFalse(MilestoneCategory.level.label.isEmpty)
        XCTAssertFalse(MilestoneCategory.security.label.isEmpty)
    }

    func testMilestoneCategoryAllCases() {
        XCTAssertEqual(MilestoneCategory.allCases.count, 7)
    }

    // MARK: - Badge

    func testBadgeProperties() {
        let badge = Badge(id: "b1", name: "Test", description: "Desc", icon: "star", color: .yellow, rarity: .common, isUnlocked: false)
        XCTAssertEqual(badge.id, "b1")
        XCTAssertFalse(badge.isUnlocked)
    }

    func testBadgeCodable() throws {
        let badge = Badge(id: "b1", name: "Test", description: "Desc", icon: "star", color: .blue, rarity: .rare, isUnlocked: true, unlockedAt: Date())
        let data = try JSONEncoder().encode(badge)
        let decoded = try JSONDecoder().decode(Badge.self, from: data)
        XCTAssertTrue(decoded.isUnlocked)
        XCTAssertEqual(decoded.rarity, .rare)
    }

    // MARK: - BadgeRarity

    func testBadgeRarityRawValues() {
        XCTAssertEqual(BadgeRarity.common.rawValue, "common")
        XCTAssertEqual(BadgeRarity.uncommon.rawValue, "uncommon")
        XCTAssertEqual(BadgeRarity.rare.rawValue, "rare")
        XCTAssertEqual(BadgeRarity.epic.rawValue, "epic")
        XCTAssertEqual(BadgeRarity.legendary.rawValue, "legendary")
    }

    func testBadgeRarityXP() {
        XCTAssertEqual(BadgeRarity.common.xpReward, 10)
        XCTAssertEqual(BadgeRarity.uncommon.xpReward, 25)
        XCTAssertEqual(BadgeRarity.rare.xpReward, 50)
        XCTAssertEqual(BadgeRarity.epic.xpReward, 100)
        XCTAssertEqual(BadgeRarity.legendary.xpReward, 250)
    }

    func testBadgeRarityLabels() {
        XCTAssertFalse(BadgeRarity.common.label.isEmpty)
        XCTAssertFalse(BadgeRarity.legendary.label.isEmpty)
    }

    func testBadgeRarityAllCases() {
        XCTAssertEqual(BadgeRarity.allCases.count, 5)
    }

    // MARK: - BadgeColor

    func testBadgeColorAllCases() {
        XCTAssertEqual(BadgeColor.allCases.count, 7)
    }

    // MARK: - Streak

    func testStreakProperties() {
        let streak = Streak(type: .daily, currentCount: 5, bestCount: 10, lastActiveDate: Date())
        XCTAssertEqual(streak.currentCount, 5)
        XCTAssertEqual(streak.bestCount, 10)
        XCTAssertEqual(streak.type, .daily)
    }

    func testStreakTypeLabels() {
        XCTAssertFalse(StreakType.daily.label.isEmpty)
        XCTAssertFalse(StreakType.weekly.label.isEmpty)
        XCTAssertFalse(StreakType.monthly.label.isEmpty)
    }

    func testStreakTypeAllCases() {
        XCTAssertEqual(StreakType.allCases.count, 3)
    }

    // MARK: - GamificationActivity

    func testGamificationActivityProperties() {
        let activity = GamificationActivity(id: "a1", type: .xpGain, details: "+10 XP", timestamp: Date())
        XCTAssertEqual(activity.type, .xpGain)
        XCTAssertEqual(activity.details, "+10 XP")
    }

    func testGamificationActivityTypeLabels() {
        XCTAssertFalse(GamificationActivityType.xpGain.label.isEmpty)
        XCTAssertFalse(GamificationActivityType.levelUp.label.isEmpty)
        XCTAssertFalse(GamificationActivityType.badgeUnlocked.label.isEmpty)
        XCTAssertFalse(GamificationActivityType.milestoneCompleted.label.isEmpty)
        XCTAssertFalse(GamificationActivityType.streakUpdated.label.isEmpty)
    }

    func testGamificationActivityTypeIcons() {
        XCTAssertFalse(GamificationActivityType.xpGain.icon.isEmpty)
        XCTAssertFalse(GamificationActivityType.levelUp.icon.isEmpty)
        XCTAssertFalse(GamificationActivityType.badgeUnlocked.icon.isEmpty)
        XCTAssertFalse(GamificationActivityType.milestoneCompleted.icon.isEmpty)
        XCTAssertFalse(GamificationActivityType.streakUpdated.icon.isEmpty)
    }

    func testGamificationActivityTypeAllCases() {
        XCTAssertEqual(GamificationActivityType.allCases.count, 5)
    }
}
