import WidgetKit
import SwiftUI

@main
public struct AegisWidgetBundle: WidgetBundle {
    public init() {}

    public var body: some Widget {
        AegisStatusWidget()
        QuickStatsWidget()
        InteractiveQuickStatsWidget()
        ShieldStatusWidget()
        AegisInlineWidget()
    }
}
