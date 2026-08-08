import SwiftUI

public struct FieldLineOverlayView: View {
    let image: UIImage
    let lines: [FieldLine]
    let onLineAdded: (FieldLine) -> Void
    let onLineRemoved: (UUID) -> Void

    @State private var startDrag: CGPoint?
    @State private var currentDrag: CGPoint?
    @State private var selectedLineStyle: FieldLine.LineStyle = .solid
    @State private var selectedLineColor: Color = .blue
    @State private var lineWidth: CGFloat = 2

    public init(
        image: UIImage,
        lines: [FieldLine],
        onLineAdded: @escaping (FieldLine) -> Void,
        onLineRemoved: @escaping (UUID) -> Void
    ) {
        self.image = image
        self.lines = lines
        self.onLineAdded = onLineAdded
        self.onLineRemoved = onLineRemoved
    }

    public var body: some View {
        VStack(spacing: 0) {
            GeometryReader { geometry in
                ZStack {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(width: geometry.size.width, height: geometry.size.height)

                    Canvas { context, size in
                        for line in lines {
                            drawLine(context: &context, line: line, size: size)
                        }

                        if let start = startDrag, let current = currentDrag {
                            var tempPath = Path()
                            tempPath.move(to: start)
                            tempPath.addLine(to: current)
                            context.stroke(tempPath, with: .color(selectedLineColor), lineWidth: lineWidth)
                        }
                    }
                    .gesture(
                        DragGesture(minimumDistance: 10)
                            .onChanged { value in
                                startDrag = value.startLocation
                                currentDrag = value.location
                            }
                            .onEnded { value in
                                let line = FieldLine(
                                    start: value.startLocation,
                                    end: value.location,
                                    color: selectedLineColor,
                                    lineWidth: lineWidth,
                                    style: selectedLineStyle
                                )
                                onLineAdded(line)
                                startDrag = nil
                                currentDrag = nil
                            }
                    )
                }
                .frame(width: geometry.size.width, height: geometry.size.height)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }

            FieldLineToolbar(
                selectedLineStyle: $selectedLineStyle,
                selectedLineColor: $selectedLineColor,
                lineWidth: $lineWidth,
                lineCount: lines.count,
                onClear: {
                    for line in lines {
                        onLineRemoved(line.id)
                    }
                }
            )
        }
    }

    private func drawLine(context: inout GraphicsContext, line: FieldLine, size: CGSize) {
        var path = Path()
        path.move(to: line.startPoint)
        path.addLine(to: line.endPoint)

        var style = StrokeStyle(lineWidth: line.lineWidth, lineCap: .round)

        switch line.style {
        case .solid:
            break
        case .dashed:
            style = StrokeStyle(lineWidth: line.lineWidth, dash: [10, 5])
        case .dotted:
            style = StrokeStyle(lineWidth: line.lineWidth, dash: [2, 4])
        }

        context.stroke(path, with: .color(line.color), style: style)
    }
}

private struct FieldLineToolbar: View {
    @Binding var selectedLineStyle: FieldLine.LineStyle
    @Binding var selectedLineColor: Color
    @Binding var lineWidth: CGFloat
    let lineCount: Int
    let onClear: () -> Void

    private let colors: [Color] = [.blue, .red, .green, .orange, .purple, .yellow, .white]

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Label("\(lineCount) \(String(localized: "fieldlines.count"))", systemImage: "line.3.horizontal")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                if lineCount > 0 {
                    Button(String(localized: "fieldlines.clearall"), role: .destructive, action: onClear)
                        .font(.caption)
                }
            }

            HStack(spacing: 12) {
                Picker(String(localized: "fieldlines.style"), selection: $selectedLineStyle) {
                    ForEach(FieldLine.LineStyle.allCases, id: \.self) { style in
                        Text(style.rawValue).tag(style)
                    }
                }
                .pickerStyle(.segmented)

                HStack(spacing: 4) {
                    ForEach(colors, id: \.self) { color in
                        Circle()
                            .fill(color)
                            .frame(width: 20, height: 20)
                            .overlay {
                                if selectedLineColor == color {
                                    Circle()
                                        .stroke(.white, lineWidth: 2)
                                }
                            }
                            .onTapGesture {
                                selectedLineColor = color
                            }
                    }
                }
            }

            HStack {
                Text(String(localized: "fieldlines.thickness"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Slider(value: $lineWidth, in: 1...8, step: 1)
                Text("\(Int(lineWidth))")
                    .font(.caption.monospacedDigit())
                    .frame(width: 20)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
    }
}

#Preview {
    FieldLineOverlayView(
        image: UIImage(systemName: "photo")!,
        lines: [],
        onLineAdded: { _ in },
        onLineRemoved: { _ in }
    )
}
