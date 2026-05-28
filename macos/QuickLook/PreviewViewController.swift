import AppKit
import QuickLookUI
import WebKit

final class PreviewViewController: NSViewController, QLPreviewingController, WKNavigationDelegate {
    private var webView: WKWebView!
    private var pendingFileName: String?
    private var pendingBase64: String?
    private var didFinishNavigation = false

    override func loadView() {
        view = NSView(frame: NSRect(x: 0, y: 0, width: 1280, height: 720))
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        let configuration = WKWebViewConfiguration()
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = false

        webView = WKWebView(frame: view.bounds, configuration: configuration)
        webView.autoresizingMask = [.width, .height]
        webView.navigationDelegate = self
        view.addSubview(webView)

        guard let htmlURL = Bundle.main.url(forResource: "bvhview", withExtension: "html", subdirectory: "Web"),
              let webRoot = Bundle.main.url(forResource: "Web", withExtension: nil) else {
            showError("BVHView Quick Look assets are missing.")
            return
        }

        webView.loadFileURL(htmlURL, allowingReadAccessTo: webRoot)
    }

    func preparePreviewOfFile(at url: URL) async throws {
        let data = try Data(contentsOf: url)
        pendingFileName = url.lastPathComponent
        pendingBase64 = data.base64EncodedString()

        await MainActor.run {
            injectPendingFileIfReady()
        }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        didFinishNavigation = true
        injectPendingFileIfReady()
    }

    private func injectPendingFileIfReady() {
        guard didFinishNavigation,
              let fileName = pendingFileName,
              let base64 = pendingBase64 else {
            return
        }

        let script = "window.BVHViewQuickLook.loadFile(\(jsString(fileName)), \(jsString(base64)));"
        webView.evaluateJavaScript(script) { [weak self] _, error in
            if let error {
                self?.showError("Could not load BVH file: \(error.localizedDescription)")
            }
        }
    }

    private func jsString(_ value: String) -> String {
        let data = try! JSONSerialization.data(withJSONObject: [value])
        let json = String(data: data, encoding: .utf8)!
        return String(json.dropFirst().dropLast())
    }

    private func showError(_ message: String) {
        let label = NSTextField(labelWithString: message)
        label.alignment = .center
        label.textColor = .secondaryLabelColor
        label.frame = view.bounds.insetBy(dx: 24, dy: 24)
        label.autoresizingMask = [.width, .height]

        view.subviews.forEach { $0.removeFromSuperview() }
        view.addSubview(label)
    }
}
