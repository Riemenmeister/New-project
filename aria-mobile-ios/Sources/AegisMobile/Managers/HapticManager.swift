import Foundation
import UIKit

@MainActor
@Observable
public final class HapticManager {
    public static let shared = HapticManager()
    
    public var isEnabled: Bool
    
    private let enabledKey = "aegis_haptic_enabled_v1"
    
    public init() {
        isEnabled = PersistenceHelper.bool(forKey: enabledKey) ? true : true // default true
    }
    
    public func toggle() {
        isEnabled.toggle()
        PersistenceHelper.set(isEnabled, forKey: enabledKey)
    }
    
    // MARK: - Haptic Types
    
    public func impact(_ style: ImpactStyle) {
        guard isEnabled else { return }
        let generator = UIImpactFeedbackGenerator(style: style.uiStyle)
        generator.impactOccurred()
    }
    
    public func selection() {
        guard isEnabled else { return }
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }
    
    public func notification(_ type: NotificationType) {
        guard isEnabled else { return }
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(type.uiType)
    }
    
    // MARK: - Convenience
    
    public func buttonTap() { impact(.light) }
    public func itemSelect() { selection() }
    public func success() { notification(.success) }
    public func warning() { notification(.warning) }
    public func error() { notification(.error) }
    public func heavyImpact() { impact(.heavy) }
    public func mediumImpact() { impact(.medium) }
    public func softImpact() { impact(.soft) }
    public func rigidImpact() { impact(.rigid) }
    
    // MARK: - Types
    
    public enum ImpactStyle: Sendable {
        case light, medium, heavy, soft, rigid
        
        var uiStyle: UIImpactFeedbackGenerator.FeedbackStyle {
            switch self {
            case .light: .light
            case .medium: .medium
            case .heavy: .heavy
            case .soft: .soft
            case .rigid: .rigid
            }
        }
    }
    
    public enum NotificationType: Sendable {
        case success, warning, error
        
        var uiType: UINotificationFeedbackGenerator.FeedbackType {
            switch self {
            case .success: .success
            case .warning: .warning
            case .error: .error
            }
        }
    }
}
