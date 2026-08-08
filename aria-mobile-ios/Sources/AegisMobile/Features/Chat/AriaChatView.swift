import SwiftUI

public struct AriaChatView: View {
    @Environment(AegisImportStore.self) private var store
    @Environment(AriaChatStore.self) private var chat
    @State private var cameraManager = CameraManager()
    @State private var draft = ""
    @State private var mode: AriaQuestionMode = .free
    @State private var voice: AriaVoiceMode = .calm
    @State private var showResetConfirm = false
    @State private var showImageDetail: UIImage?
    @State private var showFieldLineEditor = false
    @State private var imageAnalysisTask: Task<Void, Never>?

    public init() {}

    public var body: some View {
        VStack(spacing: 0) {
            ChatStatusBar(
                hostCount: store.latestHosts.count,
                source: store.sourceStatus,
                openCirclebackCount: chat.openCirclebacks.count
            )

            if !chat.openCirclebacks.isEmpty {
                CirclebackStrip(
                    items: chat.openCirclebacks,
                    revisit: revisitCircleback,
                    resolve: chat.resolveCircleback
                )
            }

            ScrollView {
                LazyVStack(spacing: 10) {
                    ChatAnalyticsPanel(analytics: chat.analytics)

                    if chat.messages.count <= 1 {
                        ChatEmptyState()
                    }

                    ForEach(chat.messages) { message in
                        ChatBubble(
                            message: message,
                            onImageTap: { showImageDetail = $0 }
                        )
                    }
                }
                .padding()
            }

            ChatComposer(
                draft: $draft,
                mode: $mode,
                voice: $voice,
                send: sendDraft,
                addPrompt: addPrompt,
                onCamera: { cameraManager.showCamera = true },
                onPhotoLibrary: { cameraManager.showPhotoLibrary = true }
            )
            .padding()
            .background(.bar)
        }
        .navigationTitle(String(localized: "chat.title"))
        .toolbar {
            Menu {
                ShareLink(
                    item: chat.csvExport,
                    subject: Text(String(localized: "chat.export.csv.subject")),
                    message: Text(String(localized: "chat.export.csv.message"))
                ) {
                    Label(String(localized: "chat.export.csv"), systemImage: "square.and.arrow.up")
                }
                ShareLink(
                    item: chat.jsonExport,
                    subject: Text(String(localized: "chat.export.json.subject")),
                    message: Text(String(localized: "chat.export.json.message"))
                ) {
                    Label(String(localized: "chat.export.json"), systemImage: "square.and.arrow.up")
                }
                Button(role: .destructive) {
                    showResetConfirm = true
                } label: {
                    Label(String(localized: "chat.reset"), systemImage: "arrow.counterclockwise")
                }
            } label: {
                Label(String(localized: "chat.actions"), systemImage: "ellipsis.circle")
            }
        }
        .alert(String(localized: "chat.reset.confirm"), isPresented: $showResetConfirm) {
            Button(String(localized: "common.cancel"), role: .cancel) {}
            Button(String(localized: "common.reset"), role: .destructive) {
                chat.reset()
            }
        } message: {
            Text(String(localized: "chat.reset.message"))
        }
        .fullScreenCover(isPresented: $cameraManager.showCamera) {
            CameraPicker(image: $cameraManager.selectedImage, errorMessage: $cameraManager.cameraError)
        }
        .sheet(isPresented: $cameraManager.showPhotoLibrary) {
            PhotoLibraryPicker(image: $cameraManager.selectedImage, errorMessage: $cameraManager.cameraError)
        }
        .sheet(item: $showImageDetail) { image in
            ImageDetailView(image: image)
        }
        .alert(String(localized: "common.error"), isPresented: .init(
            get: { cameraManager.cameraError != nil },
            set: { if !$0 { cameraManager.cameraError = nil } }
        )) {
            Button("OK") { cameraManager.cameraError = nil }
        } message: {
            Text(cameraManager.cameraError ?? "")
        }
        .onChange(of: cameraManager.selectedImage) { _, newImage in
            guard let newImage else { return }
            imageAnalysisTask?.cancel()
            imageAnalysisTask = Task { @MainActor in
                await cameraManager.analyzeCurrentImage()
                guard !Task.isCancelled else { return }
                let analysis = cameraManager.analysisResult
                chat.sendImage(newImage, analysis: analysis, voice: voice)
                cameraManager.clearSelection()
            }
        }
        .onDisappear {
            imageAnalysisTask?.cancel()
        }
    }

    private func sendDraft() {
        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        draft = ""
        chat.send(trimmed, mode: mode, voice: voice, hostCount: store.latestHosts.count, source: store.sourceStatus)
    }

    private func addPrompt(_ text: String, mode: AriaQuestionMode) {
        self.mode = mode
        draft = text
    }

    private func revisitCircleback(_ message: AriaChatMessage) {
        mode = .free
        draft = "Circleback: \(message.text)"
    }
}

private struct ChatAnalyticsPanel: View {
    let analytics: AriaChatAnalytics

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(String(localized: "chat.analytics.pulse"), systemImage: "chart.bar.xaxis")
                    .font(.headline)
                Spacer()
                Text(analytics.dominantMode.label)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            HStack {
                AnalyticsTile(label: String(localized: "chat.analytics.questions"), value: "\(analytics.totalQuestions)")
                AnalyticsTile(label: String(localized: "chat.analytics.open"), value: "\(analytics.openQuestions)")
                AnalyticsTile(label: String(localized: "chat.analytics.resolved"), value: "\(analytics.resolvedQuestions)")
            }

            VStack(spacing: 6) {
                ForEach(AriaQuestionMode.allCases) { mode in
                    ModeBar(
                        label: mode.label,
                        count: analytics.modeCounts[mode, default: 0],
                        total: max(analytics.totalQuestions, 1)
                    )
                }
            }

            Text(analytics.nextLocalAction)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.green.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
    }
}

private struct AnalyticsTile: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline.monospacedDigit())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value)")
    }
}

private struct ModeBar: View {
    let label: String
    let count: Int
    let total: Int

    private var fraction: Double {
        Double(count) / Double(total)
    }

    var body: some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.caption2)
                .frame(width: 54, alignment: .leading)

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.secondary.opacity(0.12))
                    Capsule()
                        .fill(Color.green.opacity(0.42))
                        .frame(width: max(4, proxy.size.width * fraction))
                }
            }
            .frame(height: 7)

            Text("\(count)")
                .font(.caption2.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(width: 20, alignment: .trailing)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(count)")
    }
}

private struct ChatStatusBar: View {
    let hostCount: Int
    let source: AegisSource
    let openCirclebackCount: Int

    var body: some View {
        HStack {
            Label(String(localized: "chat.status.local"), systemImage: "lock")
            Spacer()
            Text("\(openCirclebackCount) " + String(localized: "chat.status.open"))
            Text("\(hostCount) " + String(localized: "chat.status.hosts"))
            Text(source.rawValue)
                .foregroundStyle(source == .unclear ? .orange : .green)
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.thinMaterial)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(String(localized: "accessibility.chat.status")), \(openCirclebackCount) \(String(localized: "chat.status.open")), \(hostCount) \(String(localized: "chat.status.hosts"))")
    }
}

private struct CirclebackStrip: View {
    let items: [AriaChatMessage]
    let revisit: (AriaChatMessage) -> Void
    let resolve: (UUID) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label(String(localized: "chat.circleback"), systemImage: "arrow.triangle.2.circlepath")
                    .font(.caption.weight(.semibold))
                Spacer()
                Text("\(items.count) " + String(localized: "chat.circleback.openquestions"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(items) { item in
                        CirclebackCard(
                            message: item,
                            revisit: { revisit(item) },
                            resolve: { resolve(item.id) }
                        )
                    }
                }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(.thinMaterial)
    }
}

private struct CirclebackCard: View {
    let message: AriaChatMessage
    let revisit: () -> Void
    let resolve: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(message.text)
                .font(.caption)
                .lineLimit(2)
                .frame(width: 180, alignment: .leading)

            HStack {
                Button(String(localized: "chat.circleback.revisit"), action: revisit)
                    .accessibilityHint(String(localized: "accessibility.circleback.revisit.hint"))
                Button(String(localized: "chat.circleback.resolved"), action: resolve)
                    .accessibilityHint(String(localized: "accessibility.circleback.resolve.hint"))
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
        .padding(10)
        .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
        .accessibilityElement(children: .combine)
    }
}

private struct ChatBubble: View {
    let message: AriaChatMessage
    let onImageTap: (UIImage) -> Void

    private static let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f
    }()

    private var timeString: String {
        Self.timeFormatter.string(from: message.createdAt)
    }

    var body: some View {
        HStack {
            if message.role == .user {
                Spacer(minLength: 40)
            }

            VStack(alignment: message.role == .user ? .trailing : .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(message.role.label)
                        .font(.caption2.weight(.semibold))
                    Text(timeString)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                if let thumbnail = message.uiThumbnail {
                    Button {
                        if let fullImage = message.uiImage {
                            onImageTap(fullImage)
                        }
                    } label: {
                        Image(uiImage: thumbnail)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 240, maxHeight: 180)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .overlay {
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(.blue.opacity(0.3), lineWidth: 1)
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(String(localized: "accessibility.chat.image"))
                    .accessibilityHint(String(localized: "accessibility.chat.image.hint"))
                }

                Text(message.text)
                    .font(.body)
                    .textSelection(.enabled)

                if message.circlebackState != .none {
                    HStack(spacing: 6) {
                        Text(message.questionMode.label)
                        Text(message.circlebackState.label)
                    }
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(message.circlebackState == .open ? .orange : .green)
                }
            }
            .padding(12)
            .background(message.role.color.opacity(0.16), in: RoundedRectangle(cornerRadius: 10))
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(message.role.label), \(timeString), \(message.text)")

            if message.role == .aria {
                Spacer(minLength: 40)
            }
        }
    }
}

private struct ChatEmptyState: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "bubble.left.and.bubble.right")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text(String(localized: "chat.empty.title"))
                .font(.headline)
            Text(String(localized: "chat.empty.description"))
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

private struct ChatComposer: View {
    @Binding var draft: String
    @Binding var mode: AriaQuestionMode
    @Binding var voice: AriaVoiceMode
    let send: () -> Void
    let addPrompt: (String, AriaQuestionMode) -> Void
    let onCamera: () -> Void
    let onPhotoLibrary: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            VStack(spacing: 8) {
                Picker(String(localized: "chat.composer.questiontype"), selection: $mode) {
                    ForEach(AriaQuestionMode.allCases) { mode in
                        Text(mode.label).tag(mode)
                    }
                }
                .pickerStyle(.segmented)

                HStack {
                    Text(String(localized: "chat.composer.voicemode"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Picker(String(localized: "chat.composer.voicemode"), selection: $voice) {
                        ForEach(AriaVoiceMode.allCases) { voice in
                            Text(voice.label).tag(voice)
                        }
                    }
                    .pickerStyle(.menu)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    PromptChip(title: String(localized: "chat.prompt.status"), action: { addPrompt(String(localized: "chat.prompt.status.text"), .status) })
                    PromptChip(title: String(localized: "chat.prompt.training"), action: { addPrompt(String(localized: "chat.prompt.training.text"), .training) })
                    PromptChip(title: String(localized: "chat.prompt.import"), action: { addPrompt(String(localized: "chat.prompt.import.text"), .importData) })
                    PromptChip(title: String(localized: "chat.prompt.safety"), action: { addPrompt(String(localized: "chat.prompt.safety.text"), .safety) })
                    PromptChip(title: String(localized: "chat.prompt.form"), action: { addPrompt(String(localized: "chat.prompt.form.text"), .free) })
                    PromptChip(title: String(localized: "chat.prompt.fieldlines"), action: { addPrompt(String(localized: "chat.prompt.fieldlines.text"), .free) })
                }
            }

                HStack(alignment: .bottom) {
                HStack(spacing: 12) {
                    Button(action: onCamera) {
                        Image(systemName: "camera.fill")
                            .font(.title3)
                    }
                    .accessibilityLabel(String(localized: "accessibility.chat.camera"))
                    .accessibilityHint(String(localized: "accessibility.chat.camera.hint"))
                    Button(action: onPhotoLibrary) {
                        Image(systemName: "photo.on.rectangle")
                            .font(.title3)
                    }
                    .accessibilityLabel(String(localized: "accessibility.chat.photolibrary"))
                    .accessibilityHint(String(localized: "accessibility.chat.photolibrary.hint"))
                }
                .foregroundStyle(.blue)

                TextField(String(localized: "chat.composer.placeholder"), text: $draft, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(1...4)

                Button(action: send) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title2)
                }
                .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityLabel(String(localized: "accessibility.chat.send"))
                .accessibilityHint(String(localized: "accessibility.chat.send.hint"))
            }
        }
    }
}

private struct PromptChip: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(title, action: action)
            .buttonStyle(.bordered)
            .controlSize(.small)
            .accessibilityHint(String(localized: "accessibility.chat.prompt.hint"))
    }
}

private extension AriaChatRole {
    var color: Color {
        switch self {
        case .user: .blue
        case .aria: .green
        }
    }
}

#Preview {
    NavigationStack {
        AriaChatView()
            .environment(AegisImportStore())
            .environment(AriaChatStore())
    }
}
