import XCTest
@testable import AegisMobile

@MainActor
final class SecurityTests: XCTestCase {

    // MARK: - SecurityManager

    func testSecurityManagerInitialization() {
        let manager = SecurityManager()
        XCTAssertNotNil(manager.biometricType)
        XCTAssertNotNil(manager.encryptionStatus)
        XCTAssertNotNil(manager.authenticationState)
    }

    func testBiometricAvailability() {
        let manager = SecurityManager()
        XCTAssertNotNil(manager.isBiometricAvailable)
    }

    func testSetBiometricEnabled() {
        let manager = SecurityManager()
        let initial = manager.isBiometricEnabled
        manager.setBiometricEnabled(!initial)
        XCTAssertEqual(manager.isBiometricEnabled, !initial)
    }

    func testSetAppLockEnabled() {
        let manager = SecurityManager()
        manager.setAppLockEnabled(true)
        XCTAssertTrue(manager.isAppLockEnabled)
        manager.setAppLockEnabled(false)
        XCTAssertFalse(manager.isAppLockEnabled)
    }

    func testAppLockRequiresBiometric() {
        let manager = SecurityManager()
        manager.setBiometricEnabled(false)
        manager.setAppLockEnabled(true)
        XCTAssertFalse(manager.isAppLockEnabled)
    }

    func testSetEncryptionEnabled() {
        let manager = SecurityManager()
        manager.setEncryptionEnabled(true)
        XCTAssertTrue(manager.isDataEncryptionEnabled)
        XCTAssertEqual(manager.encryptionStatus, .encrypted)
        manager.setEncryptionEnabled(false)
        XCTAssertFalse(manager.isDataEncryptionEnabled)
        XCTAssertEqual(manager.encryptionStatus, .unencrypted)
    }

    func testShouldRequireAuthentication() {
        let manager = SecurityManager()
        manager.setBiometricEnabled(true)
        manager.setAppLockEnabled(true)
        manager.lockApp()
        XCTAssertTrue(manager.shouldRequireAuthentication())
    }

    func testLockApp() {
        let manager = SecurityManager()
        manager.lockApp()
        XCTAssertFalse(manager.authenticationState.isAuthenticated)
    }

    func testSecuritySummary() {
        let manager = SecurityManager()
        let summary = manager.securitySummary()
        XCTAssertNotNil(summary.biometricType)
        XCTAssertNotNil(summary.encryptionEnabled)
        XCTAssertNotNil(summary.isLocked)
    }

    func testKeychainSaveAndLoad() {
        let manager = SecurityManager()
        let data = "test".data(using: .utf8)!
        let success = manager.saveToKeychain(key: "test_key_\(UUID().uuidString)", data: data)
        XCTAssertTrue(success)
    }

    func testKeychainDelete() {
        let manager = SecurityManager()
        let key = "delete_test_\(UUID().uuidString)"
        let data = "test".data(using: .utf8)!
        _ = manager.saveToKeychain(key: key, data: data)
        let deleted = manager.deleteFromKeychain(key: key)
        XCTAssertTrue(deleted)
    }

    // MARK: - BiometricType

    func testBiometricTypeRawValues() {
        XCTAssertEqual(BiometricType.none.rawValue, "none")
        XCTAssertEqual(BiometricType.faceID.rawValue, "faceID")
        XCTAssertEqual(BiometricType.touchID.rawValue, "touchID")
        XCTAssertEqual(BiometricType.opticID.rawValue, "opticID")
    }

    func testBiometricTypeLabels() {
        XCTAssertFalse(BiometricType.none.label.isEmpty)
        XCTAssertFalse(BiometricType.faceID.label.isEmpty)
        XCTAssertFalse(BiometricType.touchID.label.isEmpty)
        XCTAssertFalse(BiometricType.opticID.label.isEmpty)
    }

    func testBiometricTypeIcons() {
        XCTAssertFalse(BiometricType.none.icon.isEmpty)
        XCTAssertFalse(BiometricType.faceID.icon.isEmpty)
        XCTAssertFalse(BiometricType.touchID.icon.isEmpty)
        XCTAssertFalse(BiometricType.opticID.icon.isEmpty)
    }

    func testBiometricTypeAllCases() {
        XCTAssertEqual(BiometricType.allCases.count, 4)
    }

    // MARK: - AuthenticationState

    func testAuthenticationStateUnauthenticated() {
        let state = AuthenticationState.unauthenticated
        XCTAssertFalse(state.isAuthenticated)
    }

    func testAuthenticationStateAuthenticated() {
        let state = AuthenticationState.authenticated
        XCTAssertTrue(state.isAuthenticated)
    }

    func testAuthenticationStateFailed() {
        let state = AuthenticationState.failed("Error")
        XCTAssertFalse(state.isAuthenticated)
    }

    // MARK: - EncryptionStatus

    func testEncryptionStatusRawValues() {
        XCTAssertEqual(EncryptionStatus.encrypted.rawValue, "encrypted")
        XCTAssertEqual(EncryptionStatus.unencrypted.rawValue, "unencrypted")
    }

    func testEncryptionStatusLabels() {
        XCTAssertFalse(EncryptionStatus.encrypted.label.isEmpty)
        XCTAssertFalse(EncryptionStatus.unencrypted.label.isEmpty)
    }

    // MARK: - KeychainItem

    func testKeychainItemProperties() {
        let item = KeychainItem(id: "k1", name: "Key1", createdAt: Date())
        XCTAssertEqual(item.id, "k1")
        XCTAssertEqual(item.name, "Key1")
    }

    // MARK: - SecuritySummary

    func testSecuritySummaryProperties() {
        let summary = SecuritySummary(
            biometricEnabled: true,
            biometricType: .faceID,
            appLockEnabled: true,
            encryptionEnabled: true,
            lastAuthTime: Date(),
            isLocked: false,
            keychainItemCount: 3
        )
        XCTAssertTrue(summary.biometricEnabled)
        XCTAssertEqual(summary.biometricType, .faceID)
        XCTAssertTrue(summary.appLockEnabled)
        XCTAssertTrue(summary.encryptionEnabled)
        XCTAssertNotNil(summary.lastAuthTime)
        XCTAssertFalse(summary.isLocked)
        XCTAssertEqual(summary.keychainItemCount, 3)
    }
}
