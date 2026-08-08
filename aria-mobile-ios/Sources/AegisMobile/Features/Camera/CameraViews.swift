import SwiftUI
import AVFoundation

struct CameraPicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Binding var errorMessage: String?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        picker.allowsEditing = true

        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            break
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                if !granted {
                    DispatchQueue.main.async {
                        errorMessage = String(localized: "camera.denied")
                        dismiss()
                    }
                }
            }
        case .denied, .restricted:
            errorMessage = String(localized: "camera.restricted")
            DispatchQueue.main.async { dismiss() }
        @unknown default:
            break
        }

        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPicker

        init(_ parent: CameraPicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            let picked: UIImage?
            if let edited = info[.editedImage] as? UIImage {
                picked = edited
            } else {
                picked = info[.originalImage] as? UIImage
            }
            parent.image = picked
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

struct PhotoLibraryPicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Binding var errorMessage: String?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.delegate = context.coordinator
        picker.allowsEditing = true
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: PhotoLibraryPicker

        init(_ parent: PhotoLibraryPicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            let picked: UIImage?
            if let edited = info[.editedImage] as? UIImage {
                picked = edited
            } else {
                picked = info[.originalImage] as? UIImage
            }
            parent.image = picked
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

struct ImageDetailView: View {
    let image: UIImage
    @State private var fieldLines: [FieldLine] = []
    @Environment(\.dismiss) private var dismiss
    @State private var showFieldLineEditor = false
    @State private var renderedImage: UIImage?
    @State private var renderTask: Task<Void, Never>?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if showFieldLineEditor {
                    FieldLineOverlayView(
                        image: image,
                        lines: fieldLines,
                        onLineAdded: { line in
                            fieldLines.append(line)
                            rerenderImage()
                        },
                        onLineRemoved: { id in
                            fieldLines.removeAll { $0.id == id }
                            rerenderImage()
                        }
                    )
                } else {
                    Image(uiImage: renderedImage ?? image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle(String(localized: "camera.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(String(localized: "common.close")) {
                        renderTask?.cancel()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showFieldLineEditor.toggle()
                    } label: {
                        Label(
                            showFieldLineEditor ? String(localized: "camera.image") : String(localized: "camera.lines"),
                            systemImage: showFieldLineEditor ? "photo" : "pencil.and.ruler"
                        )
                    }
                }
            }
            .onAppear { rerenderImage() }
            .onDisappear { renderTask?.cancel() }
        }
    }

    private func rerenderImage() {
        renderTask?.cancel()
        guard !fieldLines.isEmpty else {
            renderedImage = nil
            return
        }
        let img = image
        let lines = fieldLines
        renderTask = Task.detached {
            let analyzer = ImageAnalysisEngine()
            let result = analyzer.applyFieldLines(to: img, lines: lines)
            guard !Task.isCancelled else { return }
            await MainActor.run {
                renderedImage = result
            }
        }
    }
}

extension UIImage: @retroactive Identifiable {
    public var id: String {
        "\(Unmanaged.passUnretained(self).toOpaque())-\(size.width)x\(size.height)"
    }
}
