import AppIntents
import WidgetKit
import UIKit

// MARK: - Widget Open Dashboard Intent

public struct WidgetOpenDashboardIntent: AppIntent {
    public static var title: LocalizedStringResource = String(localized: "intent.widget.dashboard.title")
    public static var description = IntentDescription(String(localized: "intent.widget.dashboard.description"))
    public static var openAppWhenRun: Bool = true

    public init() {}

    public func perform() async -> some IntentResult {
        let url = URL(string: "aegis://dashboard")!
        await openURL(url)
        return .result()
    }

    @MainActor
    private func openURL(_ url: URL) async {
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            let window = scene.keyWindow
            window?.rootViewController?.open(url, options: [:], completionHandler: nil)
        }
    }
}

// MARK: - Widget Quick Export Intent

public struct WidgetQuickExportIntent: AppIntent {
    public static var title: LocalizedStringResource = String(localized: "intent.widget.export.title")
    public static var description = IntentDescription(String(localized: "intent.widget.export.description"))
    public static var openAppWhenRun: Bool = true

    @Parameter(title: "Format")
    public var format: ExportFormatIntent

    public init() {}

    public init(format: ExportFormatIntent) {
        self.format = format
    }

    public func perform() async -> some IntentResult {
        let notification = Notification.Name("AEGISExportData")
        NotificationCenter.default.post(notification, object: format.rawValue)
        let url = URL(string: "aegis://settings")!
        await openURL(url)
        return .result()
    }

    @MainActor
    private func openURL(_ url: URL) async {
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            let window = scene.keyWindow
            window?.rootViewController?.open(url, options: [:], completionHandler: nil)
        }
    }
}

// MARK: - Widget Toggle Task Intent

public struct WidgetToggleTaskIntent: AppIntent {
    public static var title: LocalizedStringResource = String(localized: "intent.widget.task.title")
    public static var description = IntentDescription(String(localized: "intent.widget.task.description"))
    public static var openAppWhenRun: Bool = false

    public init() {}

    public func perform() async -> some IntentResult & ReturnsValue<String> {
        let notification = Notification.Name("AEGISToggleNextTask")
        NotificationCenter.default.post(notification, object: nil)
        return .result(value: String(localized: "intent.widget.task.result"))
    }
}
