import SwiftUI

public struct SecurityView: View {
    @Environment(SecurityManager.self) private var security
    @State private var showBiometricAlert = false
    @State private var biometricAlertMessage = ""

    public init() {}

    public var body: some View {
        List {
            Section(String(localized: "security.section.biometric")) {
                if security.isBiometricAvailable {
                    HStack {
                        Label(security.biometricType.label, systemImage: security.biometricType.icon)
                        Spacer()
                        Toggle("", isOn: Binding(
                            get: { security.isBiometricEnabled },
                            set: { security.setBiometricEnabled($0) }
                        ))
                        .labelsHidden()
                    }
                    .accessibilityLabel(security.biometricType.label)
                    .accessibilityHint(String(localized: "accessibility.security.biometric.hint"))

                    if security.isBiometricEnabled {
                        HStack {
                            Label(String(localized: "security.biometric.test"), systemImage: "checkmark.shield")
                            Spacer()
                            Button(String(localized: "security.biometric.test.button")) {
                                Task {
                                    let success = await security.authenticateWithBiometrics()
                                    if !success {
                                        biometricAlertMessage = String(localized: "security.biometric.failed")
                                        showBiometricAlert = true
                                    }
                                }
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                } else {
                    Label(String(localized: "security.biometric.unavailable"), systemImage: "xmark.circle")
                        .foregroundStyle(.secondary)
                }
            }

            Section(String(localized: "security.section.applock")) {
                Toggle(String(localized: "security.applock"), isOn: Binding(
                    get: { security.isAppLockEnabled },
                    set: { security.setAppLockEnabled($0) }
                ))
                .disabled(!security.isBiometricEnabled)
                .accessibilityHint(security.isBiometricEnabled ?
                    String(localized: "accessibility.security.applock.hint") :
                    String(localized: "accessibility.security.applock.disabled.hint"))

                if security.isAppLockEnabled {
                    LabeledContent(String(localized: "security.applock.timeout"), value: String(localized: "security.applock.timeout.5min"))
                }

                if let lastAuth = security.lastAuthTime {
                    LabeledContent(String(localized: "security.applock.lastauth"), value: lastAuth.formatted(date: .abbreviated, time: .shortened))
                }

                if security.shouldRequireAuthentication() && security.isAppLockEnabled {
                    Button(String(localized: "security.applock.unlock")) {
                        Task {
                            _ = await security.authenticateWithBiometrics()
                        }
                    }
                }
            }

            Section(String(localized: "security.section.encryption")) {
                Toggle(String(localized: "security.encryption"), isOn: Binding(
                    get: { security.isDataEncryptionEnabled },
                    set: { security.setEncryptionEnabled($0) }
                ))
                .accessibilityHint(String(localized: "accessibility.security.encryption.hint"))

                LabeledContent(String(localized: "security.encryption.status"), value: security.encryptionStatus.label)
                    .foregroundStyle(security.isDataEncryptionEnabled ? .green : .secondary)
            }

            Section(String(localized: "security.section.keychain")) {
                if security.keychainItems.isEmpty {
                    Text(String(localized: "security.keychain.empty"))
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(security.keychainItems) { item in
                        HStack {
                            Label(item.name, systemImage: "key")
                            Spacer()
                            Text(item.createdAt.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                LabeledContent(String(localized: "security.keychain.count"), value: "\(security.keychainItems.count)")
            }

            Section(String(localized: "security.section.summary")) {
                let summary = security.securitySummary()
                LabeledContent(String(localized: "security.summary.biometric"), value: summary.biometricEnabled ? String(localized: "common.yes") : String(localized: "common.no"))
                LabeledContent(String(localized: "security.summary.applock"), value: summary.appLockEnabled ? String(localized: "common.yes") : String(localized: "common.no"))
                LabeledContent(String(localized: "security.summary.encryption"), value: summary.encryptionEnabled ? String(localized: "common.yes") : String(localized: "common.no"))
                LabeledContent(String(localized: "security.summary.locked"), value: summary.isLocked ? String(localized: "security.summary.yes") : String(localized: "common.no"))
                LabeledContent(String(localized: "security.summary.keychain"), value: "\(summary.keychainItemCount)")
            }
        }
        .navigationTitle(String(localized: "security.title"))
        .alert(String(localized: "security.biometric.error"), isPresented: $showBiometricAlert) {
            Button(String(localized: "common.ok")) {}
        } message: {
            Text(biometricAlertMessage)
        }
    }
}

// MARK: - Lock Screen View

public struct LockScreenView: View {
    @Environment(SecurityManager.self) private var security
    @State private var isAuthenticating = false

    public init() {}

    public var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: security.biometricType.icon)
                .font(.system(size: 80))
                .foregroundStyle(.blue)
                .accessibilityHidden(true)

            Text(String(localized: "security.lock.title"))
                .font(.largeTitle)
                .fontWeight(.bold)

            Text(String(localized: "security.lock.message"))
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Spacer()

            Button {
                isAuthenticating = true
                Task {
                    _ = await security.authenticateWithBiometrics()
                    isAuthenticating = false
                }
            } label: {
                Label(security.biometricType.label, systemImage: security.biometricType.icon)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(isAuthenticating)
            .accessibilityLabel(String(localized: "security.lock.unlock"))

            if isAuthenticating {
                ProgressView()
            }
        }
        .padding()
    }
}

// MARK: - Security Badge

public struct SecurityBadge: View {
    let isSecure: Bool

    public init(isSecure: Bool) {
        self.isSecure = isSecure
    }

    public var body: some View {
        HStack(spacing: 4) {
            Image(systemName: isSecure ? "lock.fill" : "lock.open.fill")
                .font(.caption)
            Text(isSecure ? String(localized: "security.badge.secure") : String(localized: "security.badge.insecure"))
                .font(.caption2)
        }
        .foregroundStyle(isSecure ? .green : .red)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(isSecure ? Color.green.opacity(0.1) : Color.red.opacity(0.1), in: Capsule())
        .accessibilityElement(children: .combine)
        .accessibilityLabel(isSecure ? String(localized: "security.badge.secure") : String(localized: "security.badge.insecure"))
    }
}
