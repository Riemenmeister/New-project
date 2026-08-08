import SwiftUI

public struct GamificationView: View {
    @Environment(GamificationManager.self) private var gamification
    @State private var selectedTab: GamificationTab = .overview

    public init() {}

    public var body: some View {
        VStack(spacing: 0) {
            Picker(String(localized: "gamification.tab"), selection: $selectedTab) {
                Text(String(localized: "gamification.tab.overview")).tag(GamificationTab.overview)
                Text(String(localized: "gamification.tab.milestones")).tag(GamificationTab.milestones)
                Text(String(localized: "gamification.tab.badges")).tag(GamificationTab.badges)
            }
            .pickerStyle(.segmented)
            .padding()

            switch selectedTab {
            case .overview:
                OverviewTab()
            case .milestones:
                MilestonesTab()
            case .badges:
                BadgesTab()
            }
        }
        .navigationTitle(String(localized: "gamification.title"))
    }
}

// MARK: - Tabs

private enum GamificationTab {
    case overview, milestones, badges
}

// MARK: - Overview Tab

private struct OverviewTab: View {
    @Environment(GamificationManager.self) private var gamification

    var body: some View {
        List {
            Section(String(localized: "gamification.section.profile")) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 48))
                            .foregroundStyle(.blue)
                        VStack(alignment: .leading) {
                            Text(String(localized: "gamification.level: \(gamification.userProfile.level)"))
                                .font(.title2)
                                .fontWeight(.bold)
                            Text("\(gamification.userProfile.xp) XP")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(String(localized: "gamification.xp.next"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        ProgressView(value: gamification.xpProgress())
                            .tint(.blue)
                        Text("\(gamification.xpForNextLevel()) XP")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }
                .padding(.vertical, 4)
            }

            Section(String(localized: "gamification.section.stats")) {
                LabeledContent(String(localized: "gamification.stats.level"), value: "\(gamification.userProfile.level)")
                LabeledContent(String(localized: "gamification.stats.xp"), value: "\(gamification.userProfile.xp)")
                LabeledContent(String(localized: "gamification.stats.totalxp"), value: "\(gamification.userProfile.totalXP)")
                LabeledContent(String(localized: "gamification.stats.streak"), value: "\(gamification.streakDays)")
                LabeledContent(String(localized: "gamification.stats.beststreak"), value: "\(gamification.bestStreakDays)")
                LabeledContent(String(localized: "gamification.stats.badges"), value: "\(gamification.unlockedBadgeCount)/\(gamification.badges.count)")
                LabeledContent(String(localized: "gamification.stats.milestones"), value: "\(gamification.completedMilestoneCount)/\(gamification.totalMilestones)")
            }

            Section(String(localized: "gamification.section.streaks")) {
                ForEach(StreakType.allCases) { type in
                    HStack {
                        Label(type.label, systemImage: "flame")
                        Spacer()
                        Text("\(gamification.currentStreak(type: type))")
                            .fontWeight(.bold)
                        Text(String(localized: "gamification.days"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            if !gamification.recentActivity.isEmpty {
                Section(String(localized: "gamification.section.activity")) {
                    ForEach(gamification.recentActivity.prefix(10)) { activity in
                        HStack {
                            Image(systemName: activity.type.icon)
                                .foregroundStyle(.blue)
                                .frame(width: 24)
                            VStack(alignment: .leading) {
                                Text(activity.type.label)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                Text(activity.details)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(activity.timestamp.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Milestones Tab

private struct MilestonesTab: View {
    @Environment(GamificationManager.self) private var gamification

    var body: some View {
        List {
            ForEach(MilestoneCategory.allCases) { category in
                let milestones = gamification.milestones(for: category)
                if !milestones.isEmpty {
                    Section(category.label) {
                        ForEach(milestones) { milestone in
                            MilestoneRow(milestone: milestone)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Milestone Row

private struct MilestoneRow: View {
    let milestone: Milestone

    var body: some View {
        HStack {
            Image(systemName: milestone.icon)
                .foregroundStyle(milestone.isCompleted ? .green : .secondary)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 4) {
                Text(milestone.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(milestone.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                ProgressView(value: milestone.progress)
                    .tint(milestone.isCompleted ? .green : .blue)
                Text("\(milestone.currentValue)/\(milestone.targetValue)")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            Spacer()
            if milestone.isCompleted {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(milestone.name), \(milestone.currentValue) von \(milestone.targetValue)")
    }
}

// MARK: - Badges Tab

private struct BadgesTab: View {
    @Environment(GamificationManager.self) private var gamification

    var body: some View {
        List {
            ForEach(BadgeRarity.allCases) { rarity in
                let badges = gamification.badges.filter { $0.rarity == rarity }
                if !badges.isEmpty {
                    Section(rarity.label) {
                        ForEach(badges) { badge in
                            BadgeRow(badge: badge)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Badge Row

private struct BadgeRow: View {
    let badge: Badge

    var body: some View {
        HStack {
            Image(systemName: badge.icon)
                .font(.title2)
                .foregroundStyle(badge.isUnlocked ? badgeColor : .secondary)
                .frame(width: 32)
            VStack(alignment: .leading) {
                Text(badge.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(badge.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(badge.rarity.label)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            Spacer()
            if badge.isUnlocked {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            } else {
                Image(systemName: "lock.fill")
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(badge.name), \(badge.rarity.label)")
        .accessibilityHint(badge.isUnlocked ? String(localized: "badge.unlocked") : String(localized: "badge.locked"))
    }

    private var badgeColor: Color {
        switch badge.color {
        case .red: .red
        case .orange: .orange
        case .yellow: .yellow
        case .green: .green
        case .blue: .blue
        case .purple: .purple
        case .gray: .gray
        }
    }
}

// MARK: - Level Progress Card

public struct LevelProgressCard: View {
    @Environment(GamificationManager.self) private var gamification

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "star.fill")
                    .foregroundStyle(.yellow)
                Text(String(localized: "gamification.level: \(gamification.userProfile.level)"))
                    .font(.headline)
                Spacer()
                Text("\(gamification.userProfile.xp) XP")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            ProgressView(value: gamification.xpProgress())
                .tint(.yellow)
            Text(String(localized: "gamification.xp.nextlevel: \(gamification.xpForNextLevel())"))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Streak Card

public struct StreakCard: View {
    @Environment(GamificationManager.self) private var gamification

    public init() {}

    public var body: some View {
        HStack(spacing: 16) {
            VStack {
                Image(systemName: "flame.fill")
                    .font(.title)
                    .foregroundStyle(.orange)
                Text("\(gamification.streakDays)")
                    .font(.title2)
                    .fontWeight(.bold)
                Text(String(localized: "gamification.streak.current"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)

            Divider()

            VStack {
                Image(systemName: "flame.circle.fill")
                    .font(.title)
                    .foregroundStyle(.red)
                Text("\(gamification.bestStreakDays)")
                    .font(.title2)
                    .fontWeight(.bold)
                Text(String(localized: "gamification.streak.best"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}
