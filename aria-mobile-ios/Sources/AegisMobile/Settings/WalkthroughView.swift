import SwiftUI

public struct WalkthroughView: View {
    @Environment(OnboardingManager.self) private var onboarding
    @Environment(\.dismiss) private var dismiss

    public init() {}

    public var body: some View {
        if let walkthrough = onboarding.currentWalkthrough,
           let step = onboarding.currentStep {
            VStack(spacing: 24) {
                HStack {
                    Text(walkthrough.title)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(onboarding.currentStepIndex + 1)/\(walkthrough.steps.count)")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }

                Spacer()

                VStack(spacing: 16) {
                    Image(systemName: step.icon)
                        .font(.system(size: 60))
                        .foregroundStyle(.blue)
                        .accessibilityHidden(true)

                    Text(step.title)
                        .font(.title2)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)

                    Text(step.message)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                Spacer()

                ProgressIndicator(current: onboarding.currentStepIndex + 1, total: walkthrough.steps.count)

                HStack {
                    if onboarding.currentStepIndex > 0 {
                        Button(String(localized: "walkthrough.previous")) {
                            onboarding.previousStep()
                        }
                        .buttonStyle(.bordered)
                    }

                    Spacer()

                    Button(String(localized: "walkthrough.skip")) {
                        onboarding.dismissWalkthrough()
                        dismiss()
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)

                    Button(onboarding.isLastStep ? String(localized: "walkthrough.done") : String(localized: "walkthrough.next")) {
                        if onboarding.isLastStep {
                            onboarding.completeWalkthrough()
                            dismiss()
                        } else {
                            onboarding.nextStep()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding()
            .interactiveDismissDisabled()
        }
    }
}

// MARK: - Progress Indicator

private struct ProgressIndicator: View {
    let current: Int
    let total: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<total, id: \.self) { index in
                Circle()
                    .fill(index < current ? Color.blue : Color.gray.opacity(0.3))
                    .frame(width: 8, height: 8)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityLabel(String(localized: "walkthrough.progress: \(current)/\(total)"))
    }
}

// MARK: - Walkthrough List

public struct WalkthroughListView: View {
    @Environment(OnboardingManager.self) private var onboarding
    @State private var selectedWalkthrough: Walkthrough?

    public init() {}

    public var body: some View {
        List {
            Section(String(localized: "walkthrough.section.available")) {
                ForEach(onboarding.availableWalkthroughs) { walkthrough in
                    Button {
                        selectedWalkthrough = walkthrough
                    } label: {
                        HStack {
                            Label(walkthrough.title, systemImage: walkthrough.icon)
                            Spacer()
                            Image(systemName: "play.circle.fill")
                                .foregroundStyle(.blue)
                        }
                    }
                    .accessibilityHint(walkthrough.description)
                }
            }

            if !onboarding.completedWalkthroughs.isEmpty {
                Section(String(localized: "walkthrough.section.completed")) {
                    ForEach(Walkthrough.allCases.filter { onboarding.completedWalkthroughs.contains($0.id) }) { walkthrough in
                        Label(walkthrough.title, systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    }
                }
            }

            Section {
                Button(String(localized: "walkthrough.reset")) {
                    onboarding.resetAll()
                }
                .foregroundStyle(.red)
            }
        }
        .navigationTitle(String(localized: "walkthrough.title"))
        .sheet(item: $selectedWalkthrough) { walkthrough in
            onboarding.startWalkthrough(walkthrough)
        } content: {
            NavigationStack {
                WalkthroughView()
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button(String(localized: "walkthrough.close")) {
                                onboarding.dismissWalkthrough()
                                selectedWalkthrough = nil
                            }
                        }
                    }
            }
        }
    }
}

// MARK: - Tooltip Overlay

public struct TooltipOverlay: View {
    @Environment(OnboardingManager.self) private var onboarding

    public init() {}

    public var body: some View {
        ForEach(onboarding.activeTooltips) { tooltip in
            TooltipView(tooltip: tooltip) {
                onboarding.dismissTooltip(id: tooltip.id)
            }
        }
    }
}

// MARK: - Tooltip View

private struct TooltipView: View {
    let tooltip: TooltipItem
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: tooltip.icon)
                    .foregroundStyle(.blue)
                Text(tooltip.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Spacer()
                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .accessibilityLabel(String(localized: "tooltip.dismiss"))
            }
            Text(tooltip.message)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
        .padding(.horizontal)
    }
}

// MARK: - Feature Tip Card

public struct FeatureTipCard: View {
    let tip: FeatureTip
    let onDismiss: (() -> Void)?

    public init(tip: FeatureTip, onDismiss: (() -> Void)? = nil) {
        self.tip = tip
        self.onDismiss = onDismiss
    }

    public var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: tip.icon)
                .font(.title2)
                .foregroundStyle(.blue)
                .frame(width: 32)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(tip.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text(tip.message)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if let onDismiss {
                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .accessibilityLabel(String(localized: "tooltip.dismiss"))
            }
        }
        .padding()
        .background(.blue.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Onboarding Welcome View

public struct OnboardingWelcomeView: View {
    @Environment(OnboardingManager.self) private var onboarding
    @State private var showWalkthrough = false

    public init() {}

    public var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "shield.checkered")
                .font(.system(size: 80))
                .foregroundStyle(.blue)
                .accessibilityHidden(true)

            Text(String(localized: "walkthrough.welcome.title"))
                .font(.largeTitle)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)

            Text(String(localized: "walkthrough.welcome.message"))
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Spacer()

            VStack(spacing: 12) {
                Button(String(localized: "walkthrough.welcome.start")) {
                    showWalkthrough = true
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                Button(String(localized: "walkthrough.welcome.explore")) {
                    onboarding.resetAll()
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
            }
            .padding(.bottom, 32)
        }
        .padding()
        .sheet(isPresented: $showWalkthrough) {
            NavigationStack {
                WalkthroughListView()
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button(String(localized: "walkthrough.close")) {
                                showWalkthrough = false
                            }
                        }
                    }
            }
        }
    }
}
