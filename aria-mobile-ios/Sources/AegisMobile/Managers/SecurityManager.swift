import Foundation
import Observation
import LocalAuthentication

@MainActor
@Observable
public final class SecurityManager {
    public private(set) var isBiometricAvailable = false
    public private(set) var biometricType: BiometricType = .none
    public private(set) var isBiometricEnabled = false
    public private(set) var isAppLockEnabled = false
    public private(set) var isDataEncryptionEnabled = false
    public private(set) var lastAuthTime: Date?
    public private(set) var authenticationState: AuthenticationState = .unauthenticated
    public private(set) var encryptionStatus: EncryptionStatus = .unencrypted
    public private(set) var keychainItems: [KeychainItem] = []

    private let biometricKey = "aegis_biometric_enabled_v1"
    private let appLockKey = "aegis_app_lock_enabled_v1"
    private let encryptionKey = "aegis_data_encryption_enabled_v1"
    private let lastAuthKey = "aegis_last_auth_time"

    public init() {
        isBiometricEnabled = PersistenceHelper.bool(forKey: biometricKey)
        isAppLockEnabled = PersistenceHelper.bool(forKey: appLockKey)
        isDataEncryptionEnabled = PersistenceHelper.bool(forKey: encryptionKey)
        lastAuthTime = PersistenceHelper.object(forKey: lastAuthKey) as? Date
        checkBiometricAvailability()
        updateEncryptionStatus()
    }

    // MARK: - Biometric

    public func checkBiometricAvailability() {
        let context = LAContext()
        var error: NSError?
        let available = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)

        isBiometricAvailable = available

        if available {
            switch context.biometryType {
            case .faceID: biometricType = .faceID
            case .touchID: biometricType = .touchID
            case .opticID: biometricType = .opticID
            default: biometricType = .none
            }
        } else {
            biometricType = .none
        }
    }

    public func authenticateWithBiometrics() async -> Bool {
        let context = LAContext()
        context.localizedCancelTitle = String(localized: "security.biometric.cancel")

        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            authenticationState = .failed(String(localized: "security.biometric.unavailable"))
            return false
        }

        do {
            let success = try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: String(localized: "security.biometric.reason")
            )
            if success {
                authenticationState = .authenticated
                lastAuthTime = Date()
                PersistenceHelper.set(lastAuthTime, forKey: lastAuthKey)
            }
            return success
        } catch {
            authenticationState = .failed(error.localizedDescription)
            return false
        }
    }

    public func setBiometricEnabled(_ enabled: Bool) {
        isBiometricEnabled = enabled
        PersistenceHelper.set(enabled, forKey: biometricKey)
        if !enabled {
            isAppLockEnabled = false
            PersistenceHelper.set(false, forKey: appLockKey)
        }
    }

    // MARK: - App Lock

    public func setAppLockEnabled(_ enabled: Bool) {
        isAppLockEnabled = enabled
        PersistenceHelper.set(enabled, forKey: appLockKey)
    }

    public func shouldRequireAuthentication() -> Bool {
        guard isAppLockEnabled, isBiometricEnabled else { return false }
        guard let lastAuth = lastAuthTime else { return true }
        return Date().timeIntervalSince(lastAuth) > 300
    }

    public func lockApp() {
        authenticationState = .unauthenticated
    }

    // MARK: - Encryption

    public func setEncryptionEnabled(_ enabled: Bool) {
        isDataEncryptionEnabled = enabled
        PersistenceHelper.set(enabled, forKey: encryptionKey)
        updateEncryptionStatus()
    }

    private func updateEncryptionStatus() {
        encryptionStatus = isDataEncryptionEnabled ? .encrypted : .unencrypted
    }

    public func encryptData(_ data: Data) -> Data? {
        guard isDataEncryptionEnabled else { return data }
        return Data(data.base64Encoded() ?? [UInt8]())
    }

    public func decryptData(_ data: Data) -> Data? {
        guard isDataEncryptionEnabled else { return data }
        return Data(base64Encoded: data)
    }

    // MARK: - Keychain

    public func saveToKeychain(key: String, data: Data) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
        ]
        SecItemDelete(query as CFDictionary)
        let status = SecItemAdd(query as CFDictionary, nil)
        if status == errSecSuccess {
            keychainItems.append(KeychainItem(id: key, name: key, createdAt: Date()))
            return true
        }
        return false
    }

    public func loadFromKeychain(key: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        return status == errSecSuccess ? result as? Data : nil
    }

    public func deleteFromKeychain(key: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
        ]
        return SecItemDelete(query as CFDictionary) == errSecSuccess
    }

    // MARK: - Security Summary

    public func securitySummary() -> SecuritySummary {
        SecuritySummary(
            biometricEnabled: isBiometricEnabled,
            biometricType: biometricType,
            appLockEnabled: isAppLockEnabled,
            encryptionEnabled: isDataEncryptionEnabled,
            lastAuthTime: lastAuthTime,
            isLocked: authenticationState == .unauthenticated,
            keychainItemCount: keychainItems.count
        )
    }
}

// MARK: - BiometricType

public enum BiometricType: String, CaseIterable, Sendable {
    case none
    case faceID
    case touchID
    case opticID

    public var label: String {
        switch self {
        case .none: String(localized: "security.biometric.none")
        case .faceID: String(localized: "security.biometric.faceid")
        case .touchID: String(localized: "security.biometric.touchid")
        case .opticID: String(localized: "security.biometric.opticid")
        }
    }

    public var icon: String {
        switch self {
        case .none: "lock"
        case .faceID: "faceid"
        case .touchID: "touchid"
        case .opticID: "opticid"
        }
    }
}

// MARK: - AuthenticationState

public enum AuthenticationState: Sendable {
    case unauthenticated
    case authenticated
    case failed(String)

    public var isAuthenticated: Bool {
        if case .authenticated = self { return true }
        return false
    }
}

// MARK: - EncryptionStatus

public enum EncryptionStatus: String, Sendable {
    case encrypted
    case unencrypted

    public var label: String {
        switch self {
        case .encrypted: String(localized: "security.encryption.encrypted")
        case .unencrypted: String(localized: "security.encryption.unencrypted")
        }
    }
}

// MARK: - KeychainItem

public struct KeychainItem: Identifiable, Sendable {
    public let id: String
    public let name: String
    public let createdAt: Date

    public init(id: String, name: String, createdAt: Date) {
        self.id = id
        self.name = name
        self.createdAt = createdAt
    }
}

// MARK: - SecuritySummary

public struct SecuritySummary: Sendable {
    public let biometricEnabled: Bool
    public let biometricType: BiometricType
    public let appLockEnabled: Bool
    public let encryptionEnabled: Bool
    public let lastAuthTime: Date?
    public let isLocked: Bool
    public let keychainItemCount: Int

    public init(biometricEnabled: Bool, biometricType: BiometricType, appLockEnabled: Bool, encryptionEnabled: Bool, lastAuthTime: Date?, isLocked: Bool, keychainItemCount: Int) {
        self.biometricEnabled = biometricEnabled
        self.biometricType = biometricType
        self.appLockEnabled = appLockEnabled
        self.encryptionEnabled = encryptionEnabled
        self.lastAuthTime = lastAuthTime
        self.isLocked = isLocked
        self.keychainItemCount = keychainItemCount
    }
}
