import Foundation
import Observation
import SwiftUI

@MainActor
@Observable
public final class AriaChatStore {
    public private(set) var messages: [AriaChatMessage]

    private let storageKey = "aegis_aria_chat_messages_v1"

    public init() {
        if let decoded: [AriaChatMessage] = PersistenceHelper.load([AriaChatMessage].self, forKey: storageKey),
           !decoded.isEmpty {
            messages = decoded
        } else {
            messages = AriaChatMessage.seed
        }
    }

    public func send(_ text: String, mode: AriaQuestionMode, voice: AriaVoiceMode, hostCount: Int, source: AegisSource) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        messages.append(AriaChatMessage(role: .user, text: trimmed, questionMode: mode, circlebackState: .open))
        messages.append(AriaChatMessage(role: .aria, text: localReply(to: trimmed, mode: mode, voice: voice, hostCount: hostCount, source: source)))
        persist()
    }

    public func sendImage(_ image: UIImage, analysis: ImageAnalysisResult?, text: String = "", mode: AriaQuestionMode = .free, voice: AriaVoiceMode = .calm) {
        let replyText: String
        if let analysis {
            replyText = buildImageReply(analysis: analysis, voice: voice)
        } else {
            replyText = voice.apply(to: String(localized: "chat.reply.image.received"))
        }
        let ariaMessage = AriaChatMessage(role: .aria, text: replyText)

        let img = image
        let userText = text.isEmpty ? String(localized: "chat.reply.image.requested") : text
        Task.detached { @MainActor [weak self] in
            let imageData = img.jpegData(compressionQuality: 0.8)
            let thumb = Self.createThumbnail(from: img)
            let thumbnailData = thumb?.jpegData(compressionQuality: 0.6)

            let userMessage = AriaChatMessage(
                role: .user,
                text: userText,
                questionMode: mode,
                circlebackState: .open,
                imageData: imageData,
                thumbnailData: thumbnailData
            )
            self?.messages.append(userMessage)
            self?.messages.append(ariaMessage)
            self?.persist()
        }
    }

    public var openCirclebacks: [AriaChatMessage] {
        messages.filter { $0.role == .user && $0.circlebackState == .open }
    }

    public var analytics: AriaChatAnalytics {
        AriaChatAnalytics(messages: messages)
    }

    public var isPersisted: Bool {
        PersistenceHelper.exists(forKey: storageKey)
    }

    public func resolveCircleback(_ id: UUID) {
        guard let index = messages.firstIndex(where: { $0.id == id }) else { return }
        messages[index] = messages[index].updatingCirclebackState(.resolved)
        messages.append(AriaChatMessage(role: .aria, text: String(localized: "chat.reply.circleback.closed")))
        persist()
    }

    public func reopenCircleback(_ id: UUID) {
        guard let index = messages.firstIndex(where: { $0.id == id }) else { return }
        messages[index] = messages[index].updatingCirclebackState(.open)
        persist()
    }

    public func reset() {
        messages = AriaChatMessage.seed
        persist()
    }

    public func restoreMessages(_ newMessages: [AriaChatMessage]) {
        messages = newMessages
        persist()
    }

    public var csvExport: String {
        var lines: [String] = []
        lines.append("id,role,text,createdAt,questionMode,circlebackState,hasImage")
        let formatter = ISO8601DateFormatter()
        for message in messages {
            let escapedText = message.text.replacingOccurrences(of: "\"", with: "\"\"")
            lines.append([
                message.id.uuidString,
                message.role.rawValue,
                "\"\(escapedText)\"",
                formatter.string(from: message.createdAt),
                message.questionMode.rawValue,
                message.circlebackState.rawValue,
                message.hasImage ? "true" : "false",
            ].joined(separator: ","))
        }
        return lines.joined(separator: "\n") + "\n"
    }

    public var jsonExport: String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .prettyPrinted]
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(messages),
              let json = String(data: data, encoding: .utf8) else {
            return "[]"
        }
        return json
    }

    private func persist() {
        PersistenceHelper.saveAsync(messages, forKey: storageKey)
    }

    private static func createThumbnail(from image: UIImage, maxDimension: CGFloat = 200) -> UIImage? {
        let size = image.size
        guard size.width > 0, size.height > 0 else { return nil }
        let ratio = min(maxDimension / size.width, maxDimension / size.height, 1.0)
        let newSize = CGSize(width: size.width * ratio, height: size.height * ratio)

        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }

    private func buildImageReply(analysis: ImageAnalysisResult, voice: AriaVoiceMode) -> String {
        var parts: [String] = []

        parts.append(String(localized: "chat.reply.image.analysis"))

        if !analysis.shapes.isEmpty {
            let shapeTypes = analysis.shapes.map { $0.type.rawValue }
            let grouped = Dictionary(grouping: shapeTypes) { $0 }
            for (type, count) in grouped {
                parts.append("- \(count)x \(type)")
            }
        } else {
            parts.append("- " + String(localized: "chat.reply.image.noforms"))
        }

        if !analysis.dominantColors.isEmpty {
            let colorNames = analysis.dominantColors.prefix(3).map { $0.name }
            parts.append("- " + String(localized: "chat.reply.image.colors") + " " + colorNames.joined(separator: ", "))
        }

        parts.append("- " + String(localized: "chat.reply.image.fieldlines"))
        parts.append("- " + String(localized: "chat.reply.image.local"))

        let combined = parts.joined(separator: "\n")
        return voice.apply(to: combined)
    }

    private func localReply(to question: String, mode: AriaQuestionMode, voice: AriaVoiceMode, hostCount: Int, source: AegisSource) -> String {
        let base: String
        switch mode {
        case .status:
            base = String(localized: "chat.reply.status \(hostCount) \(source.rawValue)")
        case .training:
            base = String(localized: "chat.reply.training")
        case .importData:
            base = String(localized: "chat.reply.import")
        case .safety:
            let ergebnis = pruefeAnfrage(question)
            base = String(localized: "chat.reply.safety \(ergebnis.grund) \(ergebnis.sichereAlternative)")
        case .free:
            let lowercased = question.lowercased()
            if lowercased.contains("status") || lowercased.contains("lage") {
                base = String(localized: "chat.reply.free.status \(hostCount) \(source.rawValue)")
            } else if lowercased.contains("training") || lowercased.contains("knoten") {
                base = String(localized: "chat.reply.free.training")
            } else if lowercased.contains("import") || lowercased.contains("daten") {
                base = String(localized: "chat.reply.free.import")
            } else if lowercased.contains("schutz") || lowercased.contains("sicher") {
                let ergebnis = pruefeAnfrage(question)
                base = String(localized: "chat.reply.free.safety \(ergebnis.grund)")
            } else if lowercased.contains("kamera") || lowercased.contains("bild") || lowercased.contains("foto") {
                base = String(localized: "chat.reply.free.camera")
            } else if lowercased.contains("form") || lowercased.contains("linie") || lowercased.contains("feld") {
                base = String(localized: "chat.reply.free.fieldlines")
            } else {
                let interaktion = waehleInteraktion(question)
                base = "\(interaktion.antwortprinzip). \(interaktion.naechsterSchritt)"
            }
        }

        return voice.apply(to: base)
    }
}


