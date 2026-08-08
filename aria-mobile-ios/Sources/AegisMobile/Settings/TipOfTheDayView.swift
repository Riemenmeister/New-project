import SwiftUI

public struct TipOfTheDayView: View {
    @Environment(HelpManager.self) private var helpManager
    @Environment(\.dismiss) private var dismiss
    @State private var showTips = true

    public init() {}

    public var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                Image(systemName: helpManager.todayTip.icon)
                    .font(.system(size: 64))
                    .foregroundStyle(.blue)
                    .accessibilityHidden(true)

                Text(String(localized: "help.todays.tip"))
                    .font(.title)
                    .fontWeight(.bold)

                Text(helpManager.todayTip.title)
                    .font(.title2)
                    .multilineTextAlignment(.center)

                Text(helpManager.todayTip.body)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                Text(helpManager.todayTip.category.label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
                    .background(.blue.opacity(0.1))
                    .clipShape(Capsule())

                Spacer()

                VStack(spacing: 12) {
                    Toggle(String(localized: "help.showtips.tonextlaunch"), isOn: Binding(
                        get: { helpManager.showingTipOnLaunch },
                        set: { helpManager.setShowingTipOnLaunch($0) }
                    ))
                    .padding(.horizontal, 32)
                    .accessibilityHint(String(localized: "help.showtips.hint"))

                    Button(String(localized: "help.nexttip")) {
                        helpManager.showNextTip()
                    }
                    .buttonStyle(.bordered)

                    Button(String(localized: "help.start")) {
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .accessibilityHint(String(localized: "help.start.hint"))
                }
                .padding(.bottom, 32)
            }
            .navigationTitle(String(localized: "help.todays.tip"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(String(localized: "common.skip")) {
                        dismiss()
                    }
                }
            }
        }
        .accessibilityElement(children: .contain)
    }
}
