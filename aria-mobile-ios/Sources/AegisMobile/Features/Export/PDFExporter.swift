import UIKit

public enum PDFExporter {
    private static let pageWidth: CGFloat = 595.28
    private static let pageHeight: CGFloat = 841.89
    private static let margin: CGFloat = 40
    private static let contentWidth = pageWidth - margin * 2

    public static func generateReport(
        module: ExportModule,
        importStore: AegisImportStore,
        chatStore: AriaChatStore,
        interfaceStore: InterfaceShutdownStore,
        coreStore: AriaCoreStore,
        rpgStore: NodeRPGStore,
        tagManager: TagManager
    ) -> Data {
        let renderer = UIGraphicsPDFRenderer(
            bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        )

        var state = RenderState()

        let data = renderer.pdfData { context in
            switch module {
            case .chat:
                renderChatSection(context: &state, chatStore: chatStore)
            case .imports:
                renderImportsSection(context: &state, importStore: importStore)
            case .interfaces:
                renderInterfacesSection(context: &state, interfaceStore: interfaceStore)
            case .core:
                renderCoreSection(context: &state, coreStore: coreStore)
            case .training:
                renderTrainingSection(context: &state, rpgStore: rpgStore)
            case .tags:
                renderTagsSection(context: &state, tagManager: tagManager)
            case .all:
                renderImportsSection(context: &state, importStore: importStore)
                renderChatSection(context: &state, chatStore: chatStore)
                renderInterfacesSection(context: &state, interfaceStore: interfaceStore)
                renderCoreSection(context: &state, coreStore: coreStore)
                renderTrainingSection(context: &state, rpgStore: rpgStore)
                renderTagsSection(context: &state, tagManager: tagManager)
                renderSummarySection(
                    context: &state,
                    importStore: importStore,
                    chatStore: chatStore,
                    interfaceStore: interfaceStore,
                    coreStore: coreStore,
                    rpgStore: rpgStore,
                    tagManager: tagManager
                )
            }
        }

        return data
    }

    // MARK: - Render State

    private final class RenderState {
        var currentPage = 0
        var yPosition: CGFloat = 0

        func newPage(context: inout UIGraphicsPDFRenderingContext) {
            context.beginPage()
            currentPage += 1
            yPosition = margin
            renderHeader(context: &context)
            yPosition = margin + 60
        }

        func ensureSpace(_ needed: CGFloat, context: inout UIGraphicsPDFRenderingContext) {
            if yPosition + needed > pageHeight - margin {
                newPage(context: &context)
            }
        }

        func renderHeader(context: inout UIGraphicsPDFRenderingContext) {
            let title = String(localized: "pdf.title")
            let dateStr = Date().formatted(date: .long, time: .shortened)
            let pageStr = String(localized: "pdf.page \(currentPage)")

            (title as NSString).draw(at: CGPoint(x: margin, y: margin), withAttributes: [
                .font: UIFont.boldSystemFont(ofSize: 10),
                .foregroundColor: UIColor.secondaryLabel,
            ])
            (dateStr as NSString).draw(at: CGPoint(x: pageWidth - margin - 150, y: margin), withAttributes: [
                .font: UIFont.systemFont(ofSize: 10),
                .foregroundColor: UIColor.secondaryLabel,
            ])
            (pageStr as NSString).draw(at: CGPoint(x: pageWidth - margin - 50, y: margin), withAttributes: [
                .font: UIFont.systemFont(ofSize: 10),
                .foregroundColor: UIColor.secondaryLabel,
            ])
        }
    }

    // MARK: - Drawing Helpers

    private static func drawTitle(_ text: String, state: inout RenderState, context: inout UIGraphicsPDFRenderingContext) {
        state.ensureSpace(40, context: &context)
        (text as NSString).draw(
            at: CGPoint(x: margin, y: state.yPosition),
            withAttributes: [
                .font: UIFont.boldSystemFont(ofSize: 22),
                .foregroundColor: UIColor.label,
            ]
        )
        state.yPosition += 30
        drawSeparator(state: &state, context: &context)
    }

    private static func drawSectionHeader(_ text: String, state: inout RenderState, context: inout UIGraphicsPDFRenderingContext) {
        state.ensureSpace(30, context: &context)
        state.yPosition += 10
        (text as NSString).draw(
            at: CGPoint(x: margin, y: state.yPosition),
            withAttributes: [
                .font: UIFont.boldSystemFont(ofSize: 16),
                .foregroundColor: UIColor.label,
            ]
        )
        state.yPosition += 24
    }

    private static func drawText(_ text: String, state: inout RenderState, context: inout UIGraphicsPDFRenderingContext) {
        let paragraphs = text.components(separatedBy: "\n")
        for paragraph in paragraphs {
            state.ensureSpace(18, context: &context)
            let attributed = NSAttributedString(string: paragraph, attributes: [
                .font: UIFont.systemFont(ofSize: 12),
                .foregroundColor: UIColor.label,
            ])
            let boundingRect = attributed.boundingRect(
                with: CGSize(width: contentWidth, height: .greatestFiniteMagnitude),
                options: .usesLineFragmentOrigin,
                context: nil
            )
            attributed.draw(with: CGRect(x: margin, y: state.yPosition, width: contentWidth, height: boundingRect.height + 4), options: .usesLineFragmentOrigin, context: nil)
            state.yPosition += boundingRect.height + 4
        }
    }

    private static func drawKeyValue(_ key: String, _ value: String, state: inout RenderState, context: inout UIGraphicsPDFRenderingContext) {
        state.ensureSpace(18, context: &context)
        let text = "\(key): \(value)"
        (text as NSString).draw(
            at: CGPoint(x: margin + 8, y: state.yPosition),
            withAttributes: [
                .font: UIFont.systemFont(ofSize: 12),
                .foregroundColor: UIColor.label,
            ]
        )
        state.yPosition += 16
    }

    private static func drawSeparator(state: inout RenderState, context: inout UIGraphicsPDFRenderingContext) {
        state.ensureSpace(8, context: &context)
        let path = UIBezierPath()
        path.move(to: CGPoint(x: margin, y: state.yPosition))
        path.addLine(to: CGPoint(x: pageWidth - margin, y: state.yPosition))
        UIColor.separator.setStroke()
        path.lineWidth = 0.5
        path.stroke()
        state.yPosition += 6
    }

    private static func drawTableHeader(_ columns: [String], state: inout RenderState, context: inout UIGraphicsPDFRenderingContext) {
        state.ensureSpace(20, context: &context)
        let colWidth = contentWidth / CGFloat(columns.count)
        for (i, col) in columns.enumerated() {
            let x = margin + colWidth * CGFloat(i) + 4
            (col as NSString).draw(
                at: CGPoint(x: x, y: state.yPosition),
                withAttributes: [
                    .font: UIFont.boldSystemFont(ofSize: 11),
                    .foregroundColor: UIColor.label,
                ]
            )
        }
        state.yPosition += 16
        drawSeparator(state: &state, context: &context)
    }

    private static func drawTableRow(_ values: [String], state: inout RenderState, context: inout UIGraphicsPDFRenderingContext) {
        state.ensureSpace(16, context: &context)
        let colWidth = contentWidth / CGFloat(values.count)
        for (i, val) in values.enumerated() {
            let truncated = (val as NSString).drawing(
                with: CGSize(width: colWidth - 8, height: 20),
                options: .usesLineFragmentOrigin,
                attributes: [.font: UIFont.systemFont(ofSize: 10)],
                context: nil
            )
            let displayText = truncated.height > 16 ? String(val.prefix(30)) + "..." : val
            (displayText as NSString).draw(
                at: CGPoint(x: margin + colWidth * CGFloat(i) + 4, y: state.yPosition),
                withAttributes: [
                    .font: UIFont.systemFont(ofSize: 10),
                    .foregroundColor: UIColor.label,
                ]
            )
        }
        state.yPosition += 14
    }

    // MARK: - Sections

    private static func renderImportsSection(context: inout UIGraphicsPDFRenderingContext, importStore: AegisImportStore) {
        context.beginPage()
        var state = RenderState()
        state.currentPage = 1
        state.yPosition = margin + 60
        state.renderHeader(context: &context)

        drawTitle(String(localized: "pdf.imports.title \(importStore.bundles.count) \(importStore.totalHosts)"), state: &state, context: &context)

        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short

        drawTableHeader([String(localized: "pdf.imports.col.source"), String(localized: "pdf.imports.col.hosts"), String(localized: "pdf.imports.col.baselines"), String(localized: "pdf.imports.col.alerts"), String(localized: "pdf.imports.col.date")], state: &state, context: &context)
        for bundle in importStore.bundles {
            drawTableRow([
                bundle.sourceName,
                "\(bundle.hosts.count)",
                "\(bundle.baselines.count)",
                "\(bundle.predictiveAlerts.count)",
                formatter.string(from: bundle.importedAt),
            ], state: &state, context: &context)
        }
    }

    private static func renderChatSection(context: inout UIGraphicsPDFRenderingContext, chatStore: AriaChatStore) {
        context.beginPage()
        var state = RenderState()
        state.currentPage = 1
        state.yPosition = margin + 60
        state.renderHeader(context: &context)

        drawTitle(String(localized: "pdf.chat.title \(chatStore.messages.count)"), state: &state, context: &context)

        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short

        drawTableHeader([String(localized: "pdf.chat.col.role"), String(localized: "pdf.chat.col.message"), String(localized: "pdf.chat.col.mode"), String(localized: "pdf.chat.col.date")], state: &state, context: &context)
        for message in chatStore.messages.suffix(50) {
            let truncated = String(message.text.prefix(60))
            drawTableRow([
                message.role.label,
                truncated,
                message.questionMode.rawValue,
                formatter.string(from: message.createdAt),
            ], state: &state, context: &context)
        }
    }

    private static func renderInterfacesSection(context: inout UIGraphicsPDFRenderingContext, interfaceStore: InterfaceShutdownStore) {
        context.beginPage()
        var state = RenderState()
        state.currentPage = 1
        state.yPosition = margin + 60
        state.renderHeader(context: &context)

        drawTitle(String(localized: "pdf.interfaces.title \(interfaceStore.entries.count)"), state: &state, context: &context)

        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short

        drawTableHeader([String(localized: "pdf.interfaces.col.tool"), String(localized: "pdf.interfaces.col.type"), String(localized: "pdf.interfaces.col.status"), String(localized: "pdf.interfaces.col.notes"), String(localized: "pdf.interfaces.col.date")], state: &state, context: &context)
        for entry in interfaceStore.entries {
            drawTableRow([
                entry.toolName,
                entry.kind.rawValue,
                entry.status.label,
                String(entry.notes.prefix(40)),
                formatter.string(from: entry.createdAt),
            ], state: &state, context: &context)
        }
    }

    private static func renderCoreSection(context: inout UIGraphicsPDFRenderingContext, coreStore: AriaCoreStore) {
        context.beginPage()
        var state = RenderState()
        state.currentPage = 1
        state.yPosition = margin + 60
        state.renderHeader(context: &context)

        drawTitle(String(localized: "pdf.core.title \(coreStore.interfaceEreignisse.count)"), state: &state, context: &context)

        drawTableHeader([String(localized: "pdf.core.col.tool"), String(localized: "pdf.core.col.connection"), String(localized: "pdf.core.col.status"), String(localized: "pdf.core.col.note"), String(localized: "pdf.core.col.timestamp")], state: &state, context: &context)
        for event in coreStore.interfaceEreignisse {
            drawTableRow([
                event.tool,
                event.verbindung.rawValue,
                event.status,
                String(event.notiz.prefix(40)),
                event.zeitstempel,
            ], state: &state, context: &context)
        }

        if let autonomy = coreStore.lastAutonomyResult {
            drawSectionHeader(String(localized: "pdf.core.lastcheck"), state: &state, context: &context)
            drawKeyValue(String(localized: "pdf.core.decision"), autonomy.entscheidung.label, state: &state, context: &context)
            drawKeyValue(String(localized: "pdf.core.reason"), autonomy.grund, state: &state, context: &context)
            drawKeyValue(String(localized: "pdf.core.rule"), autonomy.regel, state: &state, context: &context)
        }
    }

    private static func renderTrainingSection(context: inout UIGraphicsPDFRenderingContext, rpgStore: NodeRPGStore) {
        context.beginPage()
        var state = RenderState()
        state.currentPage = 1
        state.yPosition = margin + 60
        state.renderHeader(context: &context)

        drawTitle(String(localized: "pdf.training.title \(rpgStore.nodes.count)"), state: &state, context: &context)

        drawKeyValue(String(localized: "pdf.training.energy"), "\(rpgStore.energy)/16", state: &state, context: &context)
        drawKeyValue(String(localized: "pdf.training.insight"), "\(rpgStore.insight)", state: &state, context: &context)
        drawKeyValue(String(localized: "pdf.training.actions"), "\(rpgStore.totalTrainingActions)", state: &state, context: &context)
        drawKeyValue(String(localized: "pdf.training.restcycles"), "\(rpgStore.totalRestCycles)", state: &state, context: &context)
        drawKeyValue(String(localized: "pdf.training.advanced"), "\(rpgStore.fortifiedCount)/64", state: &state, context: &context)

        drawTableHeader([String(localized: "pdf.training.col.id"), String(localized: "pdf.training.col.coordinate"), String(localized: "pdf.training.col.role"), String(localized: "pdf.training.col.strength"), String(localized: "pdf.training.col.resonance"), String(localized: "pdf.training.col.drift")], state: &state, context: &context)
        for node in rpgStore.nodes {
            drawTableRow([
                "\(node.id)",
                node.coordinate,
                node.role,
                "\(node.strength)",
                "\(node.resonance)",
                "\(node.drift)",
            ], state: &state, context: &context)
        }
    }

    private static func renderTagsSection(context: inout UIGraphicsPDFRenderingContext, tagManager: TagManager) {
        context.beginPage()
        var state = RenderState()
        state.currentPage = 1
        state.yPosition = margin + 60
        state.renderHeader(context: &context)

        drawTitle(String(localized: "pdf.tags.title \(tagManager.tags.count)"), state: &state, context: &context)

        drawTableHeader([String(localized: "pdf.tags.col.name"), String(localized: "pdf.tags.col.color"), String(localized: "pdf.tags.col.assigned")], state: &state, context: &context)
        for tag in tagManager.tags {
            let count = tagManager.itemCount(for: tag)
            drawTableRow([
                tag.name,
                tag.color.label,
                "\(count)",
            ], state: &state, context: &context)
        }
    }

    private static func renderSummarySection(
        context: inout UIGraphicsPDFRenderingContext,
        importStore: AegisImportStore,
        chatStore: AriaChatStore,
        interfaceStore: InterfaceShutdownStore,
        coreStore: AriaCoreStore,
        rpgStore: NodeRPGStore,
        tagManager: TagManager
    ) {
        context.beginPage()
        var state = RenderState()
        state.currentPage = 1
        state.yPosition = margin + 60
        state.renderHeader(context: &context)

        drawTitle(String(localized: "pdf.summary.title"), state: &state, context: &context)

        drawKeyValue(String(localized: "pdf.summary.imports"), "\(importStore.bundles.count) Bundles, \(importStore.totalHosts) Hosts, \(importStore.totalAlerts) Alerts", state: &state, context: &context)
        drawKeyValue(String(localized: "pdf.summary.chat"), "\(chatStore.messages.count) " + String(localized: "pdf.summary.messages"), state: &state, context: &context)
        drawKeyValue(String(localized: "pdf.summary.interfaces"), "\(interfaceStore.entries.count) " + String(localized: "pdf.summary.entries"), state: &state, context: &context)
        drawKeyValue(String(localized: "pdf.summary.core"), "\(coreStore.interfaceEreignisse.count) " + String(localized: "pdf.summary.events"), state: &state, context: &context)
        drawKeyValue(String(localized: "pdf.summary.training"), "\(rpgStore.nodes.count) " + String(localized: "pdf.summary.nodes") + ", \(rpgStore.fortifiedCount) " + String(localized: "pdf.summary.advanced"), state: &state, context: &context)
        drawKeyValue(String(localized: "pdf.summary.tags"), "\(tagManager.tags.count) Tags", state: &state, context: &context)

        state.yPosition += 20
        drawSeparator(state: &state, context: &context)
        drawText(String(localized: "pdf.summary.footer"), state: &state, context: &context)
    }
}
