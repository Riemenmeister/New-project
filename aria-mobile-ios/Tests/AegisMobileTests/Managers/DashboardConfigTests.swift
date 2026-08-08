import Testing
import Foundation
@testable import AegisMobile

@Suite("DashboardWidgetID Tests")
struct DashboardWidgetIDTests {

    @Test("All cases have labels")
    func labels() {
        for id in DashboardWidgetID.allCases {
            #expect(!id.label.isEmpty)
        }
    }

    @Test("All cases have system images")
    func systemImages() {
        for id in DashboardWidgetID.allCases {
            #expect(!id.systemImage.isEmpty)
        }
    }

    @Test("All cases have descriptions")
    func descriptions() {
        for id in DashboardWidgetID.allCases {
            #expect(!id.description.isEmpty)
        }
    }

    @Test("IDs are unique")
    func uniqueIDs() {
        let ids = DashboardWidgetID.allCases.map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    @Test("7 total widgets")
    func totalWidgets() {
        #expect(DashboardWidgetID.allCases.count == 7)
    }
}

@Suite("DashboardWidgetConfig Tests")
struct DashboardWidgetConfigTests {

    @Test("Default config is visible")
    func defaultVisible() {
        let config = DashboardWidgetConfig(id: .safety)
        #expect(config.isVisible)
    }

    @Test("Config can be hidden")
    func canHide() {
        var config = DashboardWidgetConfig(id: .imports, isVisible: false)
        #expect(!config.isVisible)
    }

    @Test("Config codable roundtrip")
    func codableRoundtrip() throws {
        let config = DashboardWidgetConfig(id: .training, isVisible: false)
        let data = try JSONEncoder().encode(config)
        let decoded = try JSONDecoder().decode(DashboardWidgetConfig.self, from: data)
        #expect(decoded.id == .training)
        #expect(!decoded.isVisible)
    }
}

@Suite("DashboardConfig Tests")
struct DashboardConfigTests {

    @Test("Default config has 7 widgets")
    @MainActor
    func defaultWidgets() {
        let config = DashboardConfig()
        #expect(config.widgets.count == 7)
    }

    @Test("All widgets visible by default")
    @MainActor
    func allVisibleByDefault() {
        let config = DashboardConfig()
        #expect(config.visibleCount == 7)
    }

    @Test("Toggle widget hides it")
    @MainActor
    func toggleHide() {
        let config = DashboardConfig()
        config.toggleWidget(.safety)
        #expect(config.visibleCount == 6)
        #expect(!config.widgets.first { $0.id == .safety }!.isVisible)
    }

    @Test("Toggle widget shows it")
    @MainActor
    func toggleShow() {
        let config = DashboardConfig()
        config.toggleWidget(.safety)
        config.toggleWidget(.safety)
        #expect(config.visibleCount == 7)
        #expect(config.widgets.first { $0.id == .safety }!.isVisible)
    }

    @Test("Show all makes all visible")
    @MainActor
    func showAll() {
        let config = DashboardConfig()
        config.hideAll()
        config.showAll()
        #expect(config.visibleCount == 7)
    }

    @Test("Hide all hides all")
    @MainActor
    func hideAll() {
        let config = DashboardConfig()
        config.hideAll()
        #expect(config.visibleCount == 0)
    }

    @Test("Reset to default restores")
    @MainActor
    func resetToDefault() {
        let config = DashboardConfig()
        config.hideAll()
        config.resetToDefault()
        #expect(config.visibleCount == 7)
    }

    @Test("Move widget changes order")
    @MainActor
    func moveWidget() {
        let config = DashboardConfig()
        let firstID = config.widgets[0].id
        let secondID = config.widgets[1].id
        config.moveWidget(from: IndexSet(integer: 0), to: 2)
        #expect(config.widgets[1].id == firstID)
        #expect(config.widgets[0].id == secondID)
    }

    @Test("Visible widgets only contains visible")
    @MainActor
    func visibleWidgets() {
        let config = DashboardConfig()
        config.toggleWidget(.safety)
        config.toggleWidget(.chat)
        let visible = config.visibleWidgets
        #expect(visible.count == 5)
        #expect(!visible.contains { $0.id == .safety })
        #expect(!visible.contains { $0.id == .chat })
    }

    @Test("Total count is always 7")
    @MainActor
    func totalCount() {
        let config = DashboardConfig()
        config.hideAll()
        #expect(config.totalCount == 7)
    }

    @Test("Codable roundtrip")
    @MainActor
    func codableRoundtrip() throws {
        let config = DashboardConfig()
        config.toggleWidget(.safety)
        config.toggleWidget(.training)

        let data = try JSONEncoder().encode(config.widgets)
        let decoded = try JSONDecoder().decode([DashboardWidgetConfig].self, from: data)
        #expect(decoded.count == 7)
        #expect(!decoded.first { $0.id == .safety }!.isVisible)
        #expect(!decoded.first { $0.id == .training }!.isVisible)
    }
}
