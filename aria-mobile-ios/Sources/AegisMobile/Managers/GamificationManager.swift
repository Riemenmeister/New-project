import Foundation
import Observation

@MainActor
@Observable
public final class GamificationManager {
    public private(set) var userProfile: UserProfile
    public private(set) var milestones: [Milestone] = []
    public private(set) var badges: [Badge] = []
    public private(set) var streaks: [Streak] = []
    public private(set) var achievements: [Achievement] = []
    public private(set) var recentActivity: [GamificationActivity] = []

    private let profileKey = "aegis_gamification_profile_v1"
    private let milestonesKey = "aegis_gamification_milestones_v1"
    private let badgesKey = "aegis_gamification_badges_v1"
    private let streaksKey = "aegis_gamification_streaks_v1"
    private let achievementsKey = "aegis_gamification_achievements_v1"
    private let activityKey = "aegis_gamification_activity_v1"
    private let maxActivityCount = 50

    public init() {
        userProfile = PersistenceHelper.loadOrDefault(UserProfile.self, forKey: profileKey, defaultValue: UserProfile())
        milestones = PersistenceHelper.loadOrDefault([Milestone].self, forKey: milestonesKey, defaultValue: [])
        badges = PersistenceHelper.loadOrDefault([Badge].self, forKey: badgesKey, defaultValue: [])
        streaks = PersistenceHelper.loadOrDefault([Streak].self, forKey: streaksKey, defaultValue: [])
        achievements = PersistenceHelper.loadOrDefault([Achievement].self, forKey: achievementsKey, defaultValue: [])
        recentActivity = PersistenceHelper.loadOrDefault([GamificationActivity].self, forKey: activityKey, defaultValue: [])
        loadDefaultMilestones()
        loadDefaultBadges()
    }

    // MARK: - Defaults

    private func loadDefaultMilestones() {
        if milestones.isEmpty {
            milestones = [
                Milestone(id: "ms_first_import", name: String(localized: "milestone.firstimport"), description: String(localized: "milestone.firstimport.desc"), icon: "tray.and.arrow.down", category: .import_data, targetValue: 1, currentValue: 0, isCompleted: false),
                Milestone(id: "ms_10_imports", name: String(localized: "milestone.10imports"), description: String(localized: "milestone.10imports.desc"), icon: "tray.and.arrow.down", category: .import_data, targetValue: 10, currentValue: 0, isCompleted: false),
                Milestone(id: "ms_50_imports", name: String(localized: "milestone.50imports"), description: String(localized: "milestone.50imports.desc"), icon: "tray.and.arrow.down", category: .import_data, targetValue: 50, currentValue: 0, isCompleted: false),
                Milestone(id: "ms_first_chat", name: String(localized: "milestone.firstchat"), description: String(localized: "milestone.firstchat.desc"), icon: "bubble.left.and.bubble.right", category: .chat, targetValue: 1, currentValue: 0, isCompleted: false),
                Milestone(id: "ms_100_messages", name: String(localized: "milestone.100messages"), description: String(localized: "milestone.100messages.desc"), icon: "bubble.left.and.bubble.right", category: .chat, targetValue: 100, currentValue: 0, isCompleted: false),
                Milestone(id: "ms_first_export", name: String(localized: "milestone.firstexport"), description: String(localized: "milestone.firstexport.desc"), icon: "square.and.arrow.up", category: .export_data, targetValue: 1, currentValue: 0, isCompleted: false),
                Milestone(id: "ms_7_day_streak", name: String(localized: "milestone.7daystreak"), description: String(localized: "milestone.7daystreak.desc"), icon: "flame", category: .streak, targetValue: 7, currentValue: 0, isCompleted: false),
                Milestone(id: "ms_30_day_streak", name: String(localized: "milestone.30daystreak"), description: String(localized: "milestone.30daystreak.desc"), icon: "flame.fill", category: .streak, targetValue: 30, currentValue: 0, isCompleted: false),
                Milestone(id: "ms_first_tag", name: String(localized: "milestone.firsttag"), description: String(localized: "milestone.firsttag.desc"), icon: "tag", category: .tags, targetValue: 1, currentValue: 0, isCompleted: false),
                Milestone(id: "ms_level_5", name: String(localized: "milestone.level5"), description: String(localized: "milestone.level5.desc"), icon: "star.fill", category: .level, targetValue: 5, currentValue: 0, isCompleted: false),
                Milestone(id: "ms_level_10", name: String(localized: "milestone.level10"), description: String(localized: "milestone.level10.desc"), icon: "star.fill", category: .level, targetValue: 10, currentValue: 0, isCompleted: false),
                Milestone(id: "ms_level_25", name: String(localized: "milestone.level25"), description: String(localized: "milestone.level25.desc"), icon: "star.fill", category: .level, targetValue: 25, currentValue: 0, isCompleted: false),
            ]
            save()
        }
    }

    private func loadDefaultBadges() {
        if badges.isEmpty {
            badges = [
                Badge(id: "badge_newcomer", name: String(localized: "badge.newcomer"), description: String(localized: "badge.newcomer.desc"), icon: "star", color: .yellow, rarity: .common, isUnlocked: false),
                Badge(id: "badge_importer", name: String(localized: "badge.importer"), description: String(localized: "badge.importer.desc"), icon: "tray.and.arrow.down.fill", color: .blue, rarity: .common, isUnlocked: false),
                Badge(id: "badge_chatter", name: String(localized: "badge.chatter"), description: String(localized: "badge.chatter.desc"), icon: "bubble.left.and.bubble.right.fill", color: .green, rarity: .common, isUnlocked: false),
                Badge(id: "badge_exporter", name: String(localized: "badge.exporter"), description: String(localized: "badge.exporter.desc"), icon: "square.and.arrow.up.fill", color: .purple, rarity: .uncommon, isUnlocked: false),
                Badge(id: "badge_tagger", name: String(localized: "badge.tagger"), description: String(localized: "badge.tagger.desc"), icon: "tag.fill", color: .orange, rarity: .uncommon, isUnlocked: false),
                Badge(id: "badge_streak7", name: String(localized: "badge.streak7"), description: String(localized: "badge.streak7.desc"), icon: "flame.fill", color: .red, rarity: .rare, isUnlocked: false),
                Badge(id: "badge_streak30", name: String(localized: "badge.streak30"), description: String(localized: "badge.streak30.desc"), icon: "flame.circle.fill", color: .red, rarity: .epic, isUnlocked: false),
                Badge(id: "badge_privacy", name: String(localized: "badge.privacy"), description: String(localized: "badge.privacy.desc"), icon: "lock.shield.fill", color: .green, rarity: .uncommon, isUnlocked: false),
                Badge(id: "badge_master", name: String(localized: "badge.master"), description: String(localized: "badge.master.desc"), icon: "crown.fill", color: .yellow, rarity: .legendary, isUnlocked: false),
            ]
            save()
        }
    }

    // MARK: - Progress

    public func addXP(_ amount: Int, reason: String) {
        userProfile.xp += amount
        userProfile.totalXP += amount
        updateLevel()
        logActivity(type: .xpGain, details: "+\(amount) XP: \(reason)")
        save()
    }

    private func updateLevel() {
        let newLevel = Int(sqrt(Double(userProfile.xp) / 100.0)) + 1
        if newLevel > userProfile.level {
            userProfile.level = newLevel
            logActivity(type: .levelUp, details: String(localized: "gamification.levelup: \(newLevel)"))
            checkMilestones()
        }
    }

    public func xpForNextLevel() -> Int {
        let nextLevel = userProfile.level + 1
        return (nextLevel - 1) * (nextLevel - 1) * 100
    }

    public func xpProgress() -> Double {
        let currentLevelXP = (userProfile.level - 1) * (userProfile.level - 1) * 100
        let nextLevelXP = xpForNextLevel()
        guard nextLevelXP > currentLevelXP else { return 1.0 }
        return Double(userProfile.xp - currentLevelXP) / Double(nextLevelXP - currentLevelXP)
    }

    // MARK: - Streaks

    public func updateStreak(type: StreakType) {
        if let index = streaks.firstIndex(where: { $0.type == type }) {
            let calendar = Calendar.current
            if let lastDate = streaks[index].lastActiveDate,
               calendar.isDateInYesterday(lastDate) {
                streaks[index] = Streak(
                    type: type,
                    currentCount: streaks[index].currentCount + 1,
                    bestCount: max(streaks[index].bestCount, streaks[index].currentCount + 1),
                    lastActiveDate: Date()
                )
            } else if let lastDate = streaks[index].lastActiveDate,
                      calendar.isDate(lastDate, inSameDayAs: Date()) {
                // Already counted today
            } else {
                streaks[index] = Streak(type: type, currentCount: 1, bestCount: streaks[index].bestCount, lastActiveDate: Date())
            }
        } else {
            streaks.append(Streak(type: type, currentCount: 1, bestCount: 1, lastActiveDate: Date()))
        }
        save()
        checkMilestones()
    }

    public func currentStreak(type: StreakType) -> Int {
        streaks.first(where: { $0.type == type })?.currentCount ?? 0
    }

    public func bestStreak(type: StreakType) -> Int {
        streaks.first(where: { $0.type == type })?.bestCount ?? 0
    }

    // MARK: - Badges

    public func unlockBadge(id: String) {
        if let index = badges.firstIndex(where: { $0.id == id }), !badges[index].isUnlocked {
            badges[index] = Badge(
                id: badges[index].id,
                name: badges[index].name,
                description: badges[index].description,
                icon: badges[index].icon,
                color: badges[index].color,
                rarity: badges[index].rarity,
                isUnlocked: true,
                unlockedAt: Date()
            )
            addXP(badges[index].rarity.xpReward, reason: String(localized: "gamification.badge.unlocked: \(badges[index].name)"))
            logActivity(type: .badgeUnlocked, details: badges[index].name)
            save()
        }
    }

    public var unlockedBadgeCount: Int { badges.filter(\.isUnlocked).count }

    // MARK: - Milestones

    public func updateMilestone(id: String, value: Int) {
        if let index = milestones.firstIndex(where: { $0.id == id }) {
            milestones[index] = Milestone(
                id: milestones[index].id,
                name: milestones[index].name,
                description: milestones[index].description,
                icon: milestones[index].icon,
                category: milestones[index].category,
                targetValue: milestones[index].targetValue,
                currentValue: min(value, milestones[index].targetValue),
                isCompleted: value >= milestones[index].targetValue,
                completedAt: value >= milestones[index].targetValue ? Date() : nil
            )
            if milestones[index].isCompleted {
                addXP(50, reason: String(localized: "gamification.milestone.completed: \(milestones[index].name)"))
                logActivity(type: .milestoneCompleted, details: milestones[index].name)
            }
            save()
        }
    }

    public func checkMilestones() {
        for i in milestones.indices {
            if milestones[i].isCompleted { continue }
            if milestones[i].currentValue >= milestones[i].targetValue {
                milestones[i] = Milestone(
                    id: milestones[i].id,
                    name: milestones[i].name,
                    description: milestones[i].description,
                    icon: milestones[i].icon,
                    category: milestones[i].category,
                    targetValue: milestones[i].targetValue,
                    currentValue: milestones[i].currentValue,
                    isCompleted: true,
                    completedAt: Date()
                )
                addXP(50, reason: String(localized: "gamification.milestone.completed: \(milestones[i].name)"))
            }
        }
        save()
    }

    // MARK: - Activity

    private func logActivity(type: GamificationActivityType, details: String) {
        let activity = GamificationActivity(
            id: UUID().uuidString,
            type: type,
            details: details,
            timestamp: Date()
        )
        recentActivity.insert(activity, at: 0)
        if recentActivity.count > maxActivityCount {
            recentActivity = Array(recentActivity.prefix(maxActivityCount))
        }
        PersistenceHelper.save(recentActivity, forKey: activityKey)
    }

    // MARK: - Computed

    public var completedMilestoneCount: Int { milestones.filter(\.isCompleted).count }
    public var totalMilestones: Int { milestones.count }
    public var streakDays: Int { currentStreak(type: .daily) }
    public var bestStreakDays: Int { bestStreak(type: .daily) }

    public func milestones(for category: MilestoneCategory) -> [Milestone] {
        milestones.filter { $0.category == category }
    }

    // MARK: - Reset

    public func resetAll() {
        userProfile = UserProfile()
        milestones.removeAll()
        badges.removeAll()
        streaks.removeAll()
        achievements.removeAll()
        recentActivity.removeAll()
        PersistenceHelper.remove(forKey: profileKey)
        PersistenceHelper.remove(forKey: milestonesKey)
        PersistenceHelper.remove(forKey: badgesKey)
        PersistenceHelper.remove(forKey: streaksKey)
        PersistenceHelper.remove(forKey: achievementsKey)
        PersistenceHelper.remove(forKey: activityKey)
        loadDefaultMilestones()
        loadDefaultBadges()
    }

    // MARK: - Private

    private func save() {
        PersistenceHelper.save(userProfile, forKey: profileKey)
        PersistenceHelper.save(milestones, forKey: milestonesKey)
        PersistenceHelper.save(badges, forKey: badgesKey)
        PersistenceHelper.save(streaks, forKey: streaksKey)
        PersistenceHelper.save(achievements, forKey: achievementsKey)
    }
}


