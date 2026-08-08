import Testing
@testable import AegisMobile

@Suite("HapticManager Tests")
struct HapticManagerTests {
    @Test("Default state is enabled")
    func defaultEnabled() {
        let manager = HapticManager()
        #expect(manager.isEnabled == true)
    }
    
    @Test("Toggle disables haptics")
    func toggleDisables() {
        let manager = HapticManager()
        manager.toggle()
        #expect(manager.isEnabled == false)
    }
    
    @Test("Toggle twice re-enables haptics")
    func toggleReenables() {
        let manager = HapticManager()
        manager.toggle()
        manager.toggle()
        #expect(manager.isEnabled == true)
    }
    
    @Test("Impact styles have correct raw values")
    func impactStyles() {
        #expect(HapticManager.ImpactStyle.light.uiStyle == .light)
        #expect(HapticManager.ImpactStyle.medium.uiStyle == .medium)
        #expect(HapticManager.ImpactStyle.heavy.uiStyle == .heavy)
        #expect(HapticManager.ImpactStyle.soft.uiStyle == .soft)
        #expect(HapticManager.ImpactStyle.rigid.uiStyle == .rigid)
    }
    
    @Test("Notification types have correct raw values")
    func notificationTypes() {
        #expect(HapticManager.NotificationType.success.uiType == .success)
        #expect(HapticManager.NotificationType.warning.uiType == .warning)
        #expect(HapticManager.NotificationType.error.uiType == .error)
    }
}
