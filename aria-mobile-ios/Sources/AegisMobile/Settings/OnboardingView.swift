import SwiftUI

public struct OnboardingView: View {
    @AppStorage("aegis_onboarding_complete") private var onboardingComplete = false
    @State private var currentPage = 0

    public init() {}

    public var body: some View {
        TabView(selection: $currentPage) {
            OnboardingPage(
                icon: "shield.checkered",
                title: String(localized: "onboarding.welcome"),
                subtitle: String(localized: "onboarding.welcome.subtitle"),
                details: [
                    String(localized: "onboarding.welcome.localdata"),
                    String(localized: "onboarding.welcome.noremote"),
                    String(localized: "onboarding.welcome.nopolling"),
                    String(localized: "onboarding.welcome.nodevice")
                ]
            )
            .tag(0)

            OnboardingPage(
                icon: "tray.and.arrow.down",
                title: String(localized: "onboarding.import.title"),
                subtitle: String(localized: "onboarding.import.subtitle"),
                details: [
                    String(localized: "onboarding.import.manual"),
                    String(localized: "onboarding.import.secure"),
                    String(localized: "onboarding.import.history"),
                    String(localized: "onboarding.import.nosync")
                ]
            )
            .tag(1)

            OnboardingPage(
                icon: "cable.connector",
                title: String(localized: "onboarding.interfaces.title"),
                subtitle: String(localized: "onboarding.interfaces.subtitle"),
                details: [
                    String(localized: "onboarding.interfaces.passive"),
                    String(localized: "onboarding.interfaces.noportscan"),
                    String(localized: "onboarding.interfaces.export"),
                    String(localized: "onboarding.interfaces.manualsync")
                ]
            )
            .tag(2)

            OnboardingPage(
                icon: "sparkles",
                title: String(localized: "onboarding.training.title"),
                subtitle: String(localized: "onboarding.training.subtitle"),
                details: [
                    String(localized: "onboarding.training.rpg"),
                    String(localized: "onboarding.training.chat"),
                    String(localized: "onboarding.training.pulse"),
                    String(localized: "onboarding.training.nocloud")
                ]
            )
            .tag(3)

            OnboardingPage(
                icon: "brain.head.profile",
                title: String(localized: "onboarding.ariacore.title"),
                subtitle: String(localized: "onboarding.ariacore.subtitle"),
                details: [
                    String(localized: "onboarding.ariacore.interfaces"),
                    String(localized: "onboarding.ariacore.autonomy"),
                    String(localized: "onboarding.ariacore.hyperempathy"),
                    String(localized: "onboarding.ariacore.resonance")
                ]
            )
            .tag(4)

            OnboardingPage(
                icon: "checkmark.shield",
                title: String(localized: "onboarding.safety.title"),
                subtitle: String(localized: "onboarding.safety.subtitle"),
                details: [
                    String(localized: "onboarding.safety.nousb"),
                    String(localized: "onboarding.safety.nopush"),
                    String(localized: "onboarding.safety.nocloud"),
                    String(localized: "onboarding.safety.unconfirmed")
                ]
            )
            .tag(5)

            OnboardingFinalPage {
                onboardingComplete = true
            }
            .tag(6)
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        .indexViewStyle(.page(backgroundDisplayMode: .always))
    }
}

private struct OnboardingPage: View {
    let icon: String
    let title: String
    let subtitle: String
    let details: [String]

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: icon)
                .font(.system(size: 64))
                .foregroundStyle(.blue)
                .accessibilityHidden(true)

            Text(title)
                .font(.title.bold())
                .accessibilityAddTraits(.isHeader)

            Text(subtitle)
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            VStack(alignment: .leading, spacing: 12) {
                ForEach(details, id: \.self) { detail in
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .accessibilityHidden(true)
                        Text(detail)
                    }
                }
            }
            .padding()
            .background(.green.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
            .accessibilityElement(children: .combine)

            Spacer()
        }
        .padding()
    }
}

private struct OnboardingFinalPage: View {
    let onComplete: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "checkmark.shield.fill")
                .font(.system(size: 64))
                .foregroundStyle(.green)
                .accessibilityHidden(true)

            Text(String(localized: "onboarding.final.ready"))
                .font(.title.bold())
                .accessibilityAddTraits(.isHeader)

            Text(String(localized: "onboarding.final.description"))
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button {
                onComplete()
            } label: {
                Label(String(localized: "onboarding.final.start"), systemImage: "arrow.right")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.blue, in: RoundedRectangle(cornerRadius: 12))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 40)
            .accessibilityHint(String(localized: "accessibility.onboarding.start.hint"))

            Spacer()
        }
        .padding()
    }
}

#Preview {
    OnboardingView()
}
