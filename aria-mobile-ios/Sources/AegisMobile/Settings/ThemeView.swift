import SwiftUI

public struct ThemeView: View {
    @Environment(ThemeManager.self) private var theme

    public init() {}

    public var body: some View {
        List {
            // MARK: - Color Scheme
            Section(String(localized: "theme.section.colorscheme")) {
                ForEach(AppColorScheme.allCases) { scheme in
                    Button {
                        theme.setColorScheme(scheme)
                    } label: {
                        HStack {
                            Label(scheme.label, systemImage: scheme.systemImage)
                            Spacer()
                            if theme.colorScheme == scheme {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.blue)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(scheme.label)
                    .accessibilityAddTraits(theme.colorScheme == scheme ? .isSelected : [])
                }
            }

            // MARK: - Accent Color
            Section(String(localized: "theme.section.accent")) {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 16) {
                    ForEach(AppAccentColor.allCases) { color in
                        Button {
                            theme.setAccentColor(color)
                        } label: {
                            Circle()
                                .fill(color.color)
                                .frame(width: 36, height: 36)
                                .overlay {
                                    if theme.accentColor == color {
                                        Image(systemName: "checkmark")
                                            .font(.caption)
                                            .fontWeight(.bold)
                                            .foregroundStyle(.white)
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(color.label)
                        .accessibilityAddTraits(theme.accentColor == color ? .isSelected : [])
                    }
                }
                .padding(.vertical, 8)
            }

            // MARK: - High Contrast
            Section(String(localized: "theme.section.contrast")) {
                Toggle(String(localized: "theme.highcontrast"), isOn: Binding(
                    get: { theme.isHighContrast },
                    set: { _ in theme.toggleHighContrast() }
                ))
                .accessibilityHint(String(localized: "theme.highcontrast.hint"))

                Text(String(localized: "theme.highcontrast.description"))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            // MARK: - Font Scale
            Section(String(localized: "theme.section.font")) {
                ForEach(FontScale.allCases) { scale in
                    Button {
                        theme.setFontScale(scale)
                    } label: {
                        HStack {
                            Text(scale.label)
                                .scaleEffect(scale.multiplier)
                            Spacer()
                            if theme.fontScale == scale {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.blue)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(scale.label)
                    .accessibilityAddTraits(theme.fontScale == scale ? .isSelected : [])
                }
            }

            // MARK: - Preview
            Section(String(localized: "theme.section.preview")) {
                VStack(alignment: .leading, spacing: 12) {
                    Text(String(localized: "theme.preview.title"))
                        .font(.headline)
                    Text(String(localized: "theme.preview.subtitle"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    HStack {
                        Label(String(localized: "theme.preview.status"), systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        Spacer()
                        Text(String(localized: "theme.preview.value"))
                            .foregroundStyle(.secondary)
                    }
                    .font(.caption)
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle(String(localized: "theme.title"))
        .accessibilityElement(children: .contain)
    }
}
