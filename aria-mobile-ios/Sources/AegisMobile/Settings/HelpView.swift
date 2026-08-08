import SwiftUI

public struct HelpView: View {
    @Environment(HelpManager.self) private var helpManager
    @State private var searchText = ""
    @State private var selectedTopic: HelpTopic?
    @State private var selectedTip: HelpTip?

    public init() {}

    private var filteredTopics: [HelpTopic] {
        helpManager.searchTopics(query: searchText)
    }

    private var filteredTips: [HelpTip] {
        helpManager.searchTips(query: searchText)
    }

    public var body: some View {
        List {
            // MARK: - Tip of the Day
            Section(String(localized: "help.section.tips")) {
                Button {
                    selectedTip = helpManager.todayTip
                } label: {
                    HStack {
                        Image(systemName: helpManager.todayTip.icon)
                            .foregroundStyle(.blue)
                            .frame(width: 24)
                        VStack(alignment: .leading) {
                            Text(helpManager.todayTip.title)
                                .font(.headline)
                            Text(helpManager.todayTip.body)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityHint(String(localized: "help.tip.hint"))
            }

            // MARK: - Topics
            Section(String(localized: "help.section.topics")) {
                ForEach(filteredTopics) { topic in
                    Button {
                        selectedTopic = topic
                    } label: {
                        HStack {
                            Image(systemName: topic.icon)
                                .foregroundStyle(.blue)
                                .frame(width: 24)
                            VStack(alignment: .leading) {
                                Text(topic.title)
                                    .font(.headline)
                                Text("\(topic.sections.count) \(String(localized: "help.sections"))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(String(localized: "help.topic.hint"))
                }
            }

            // MARK: - Quick Tips
            if searchText.isEmpty {
                Section(String(localized: "help.section.quicktips")) {
                    ForEach(helpManager.tips.prefix(5)) { tip in
                        Button {
                            selectedTip = tip
                        } label: {
                            HStack {
                                Image(systemName: tip.icon)
                                    .foregroundStyle(.orange)
                                    .frame(width: 24)
                                Text(tip.title)
                                    .font(.subheadline)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .navigationTitle(String(localized: "help.title"))
        .searchable(text: $searchText, prompt: String(localized: "help.search"))
        .sheet(item: $selectedTopic) { topic in
            NavigationStack {
                TopicDetailView(topic: topic)
            }
        }
        .sheet(item: $selectedTip) { tip in
            NavigationStack {
                TipDetailView(tip: tip)
            }
        }
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Topic Detail

private struct TopicDetailView: View {
    let topic: HelpTopic

    var body: some View {
        List {
            ForEach(topic.sections) { section in
                Section(section.title) {
                    Text(section.content)
                        .font(.body)
                }
            }
        }
        .navigationTitle(topic.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Tip Detail

private struct TipDetailView: View {
    let tip: HelpTip

    var body: some View {
        List {
            Section {
                HStack {
                    Image(systemName: tip.icon)
                        .font(.largeTitle)
                        .foregroundStyle(.blue)
                    VStack(alignment: .leading) {
                        Text(tip.title)
                            .font(.title2)
                            .fontWeight(.bold)
                        Text(tip.category.label)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section(String(localized: "help.tip.details")) {
                Text(tip.body)
                    .font(.body)
            }
        }
        .navigationTitle(String(localized: "help.tip.title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
