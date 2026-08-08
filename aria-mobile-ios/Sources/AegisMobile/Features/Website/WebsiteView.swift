import SwiftUI
import WebKit

public struct WebsiteView: View {
    @State private var url: URL?
    @State private var loadError: String?
    @State private var isLoading = true
    @State private var isFullscreen = false
    @State private var webView: WKWebView?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init() {}

    public var body: some View {
        Group {
            if isFullscreen {
                fullscreenView
            } else {
                normalView
            }
        }
        .navigationTitle(String(localized: "tab.website"))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button(String(localized: "website.local")) {
                        loadBundledWebsite()
                    }
                    .accessibilityHint(String(localized: "accessibility.website.load.hint"))
                    Button(String(localized: "website.reload")) {
                        reload()
                    }
                    .accessibilityHint(String(localized: "accessibility.website.reload.hint"))
                    Button(isFullscreen ? String(localized: "website.normal") : String(localized: "website.fullscreen")) {
                        withAnimation(reduceMotion ? nil : .default) {
                            isFullscreen.toggle()
                        }
                    }
                    .accessibilityHint(String(localized: "accessibility.website.fullscreen.hint"))
                } label: {
                    Label(String(localized: "website.actions"), systemImage: "ellipsis.circle")
                }
            }
        }
        .onAppear {
            if url == nil {
                loadBundledWebsite()
            }
        }
    }

    private var normalView: some View {
        VStack(spacing: 0) {
            WebsiteStatusBar(url: url, isLoading: isLoading, error: loadError)

            if let url {
                WebsiteWebView(url: url, isLoading: $isLoading, loadError: $loadError, webView: $webView)
            } else {
                ContentUnavailableView(
                    String(localized: "website.empty"),
                    systemImage: "globe",
                    description: Text(String(localized: "website.empty.description"))
                )
            }
        }
    }

    private var fullscreenView: some View {
        Group {
            if let url {
                WebsiteWebView(url: url, isLoading: $isLoading, loadError: $loadError, webView: $webView)
                    .ignoresSafeArea()
                    .overlay(alignment: .topTrailing) {
                        Button {
                            withAnimation(reduceMotion ? nil : .default) {
                                isFullscreen = false
                            }
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title2)
                                .foregroundStyle(.secondary)
                                .padding()
                        }
                        .accessibilityLabel(String(localized: "accessibility.website.exitfullscreen"))
                    }
            } else {
                Color.black.ignoresSafeArea()
            }
        }
    }

    private func loadBundledWebsite() {
        if let bundledURL = Bundle.main.url(forResource: "aria-website", withExtension: nil, subdirectory: "Website") {
            url = bundledURL.appendingPathComponent("index.html")
        } else if let indexURL = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "Website") {
            url = indexURL
        } else {
            loadError = String(localized: "website.notfound")
        }
    }

    private func reload() {
        isLoading = true
        loadError = nil
        webView?.reload()
    }
}

private struct WebsiteStatusBar: View {
    let url: URL?
    let isLoading: Bool
    let error: String?

    var body: some View {
        HStack {
            Label(String(localized: "website.local.status"), systemImage: "lock")
            Spacer()
            if isLoading {
                ProgressView()
                    .controlSize(.small)
            }
            if let error {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .lineLimit(1)
            } else if let host = url?.host {
                Text(host)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.thinMaterial)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(String(localized: "website.local.status")), \(isLoading ? "laedt" : url?.host ?? "")")
    }
}

private struct WebsiteWebView: UIViewRepresentable {
    let url: URL
    @Binding var isLoading: Bool
    @Binding var loadError: String?
    @Binding var webView: WKWebView?

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true

        let wv = WKWebView(frame: .zero, configuration: config)
        wv.navigationDelegate = context.coordinator
        wv.allowsBackForwardNavigationGestures = true
        wv.scrollView.contentInsetAdjustmentBehavior = .automatic

        wv.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())

        webView = wv
        return wv
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, WKNavigationDelegate {
        var parent: WebsiteWebView

        init(_ parent: WebsiteWebView) {
            self.parent = parent
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            parent.isLoading = true
            parent.loadError = nil
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.isLoading = false
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            parent.isLoading = false
            parent.loadError = String(localized: "website.error.load \(error.localizedDescription)")
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            parent.isLoading = false
            parent.loadError = String(localized: "website.error.connection \(error.localizedDescription)")
        }
    }
}

#Preview {
    NavigationStack {
        WebsiteView()
    }
}
