// Pocket Ledger for iPhone: a full-screen native app that runs the Pocket Ledger web app (index.html) offline.
// Entries are also kept in the app's own ledger.json, so clearing Safari data never touches them,
// and they are included in your normal iPhone / iCloud backups.
import UIKit
@preconcurrency import WebKit

private let storageKey = "pocket-ledger-v1"
private let cream = UIColor(red: 1.0, green: 0.953, blue: 0.875, alpha: 1)   // #fff3df

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.backgroundColor = cream
        window.rootViewController = LedgerViewController()
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}

final class LedgerViewController: UIViewController, WKNavigationDelegate, WKUIDelegate, WKDownloadDelegate, WKScriptMessageHandler {
    private var webView: WKWebView!
    private var pendingDownload: URL?

    private lazy var dataURL: URL = {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        return base.appendingPathComponent("ledger.json")
    }()

    override var preferredStatusBarStyle: UIStatusBarStyle { .darkContent }

    override func loadView() {
        let contentController = WKUserContentController()
        contentController.add(self, name: "save")
        contentController.addUserScript(WKUserScript(source: storageBridgeScript(),
                                                     injectionTime: .atDocumentStart,
                                                     forMainFrameOnly: true))
        let config = WKWebViewConfiguration()
        config.userContentController = contentController
        config.websiteDataStore = .default()
        config.dataDetectorTypes = []

        webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.isOpaque = false
        webView.backgroundColor = cream
        webView.scrollView.backgroundColor = cream
        webView.scrollView.contentInsetAdjustmentBehavior = .never   // the page handles the notch itself
        webView.allowsLinkPreview = false
        #if DEBUG
        if #available(iOS 16.4, *) { webView.isInspectable = true }   // Safari Web Inspector, development builds only
        #endif
        view = webView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        let web = webFolder
        webView.loadFileURL(web.appendingPathComponent("index.html"), allowingReadAccessTo: web)
    }

    // MARK: Saving entries to a file

    /// Runs before the page's own code: restores the saved ledger into the page's storage,
    /// and sends every later save back to the app so it is written to ledger.json.
    private func storageBridgeScript() -> String {
        var saved = "null"
        if let data = try? Data(contentsOf: dataURL),
           (try? JSONSerialization.jsonObject(with: data)) != nil,
           let text = String(data: data, encoding: .utf8),
           let literal = try? String(data: JSONEncoder().encode(text), encoding: .utf8) {
            saved = literal
        }
        return """
        (function () {
          var KEY = "\(storageKey)";
          var saved = \(saved);
          try { if (saved !== null) localStorage.setItem(KEY, saved); } catch (e) {}
          var setItem = Storage.prototype.setItem;
          Storage.prototype.setItem = function (k, v) {
            setItem.call(this, k, v);
            if (k === KEY) { try { window.webkit.messageHandlers.save.postMessage(String(v)); } catch (e) {} }
          };
        })();
        """
    }

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        // Only the app's own bundled page may save; anything else loaded in the web view is ignored.
        guard message.name == "save", message.frameInfo.isMainFrame,
              let sender = message.frameInfo.request.url, isBundledPage(sender),
              let text = message.body as? String,
              let data = text.data(using: .utf8),
              (try? JSONSerialization.jsonObject(with: data)) != nil else { return }
        try? data.write(to: dataURL, options: [.atomic, .completeFileProtection])
        // Keep the start-up copy current, so a reload never brings back older data.
        controller.removeAllUserScripts()
        controller.addUserScript(WKUserScript(source: storageBridgeScript(), injectionTime: .atDocumentStart, forMainFrameOnly: true))
    }

    private var webFolder: URL { Bundle.main.resourceURL!.appendingPathComponent("web", isDirectory: true) }

    /// True only for files inside the app's own bundled web folder.
    private func isBundledPage(_ url: URL) -> Bool {
        url.isFileURL && url.resolvingSymlinksInPath().path.hasPrefix(webFolder.resolvingSymlinksInPath().path + "/")
    }

    // MARK: Links, and "Save backup file" / "Export spreadsheet"

    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if navigationAction.shouldPerformDownload { decisionHandler(.download); return }
        guard let url = navigationAction.request.url else { decisionHandler(.cancel); return }
        // Only the app's own files (and in-page blob/about URLs) may load inside the app.
        if isBundledPage(url) || ["blob", "about"].contains(url.scheme ?? "") { decisionHandler(.allow); return }
        if ["http", "https", "mailto", "tel"].contains(url.scheme ?? ""), navigationAction.navigationType == .linkActivated {
            UIApplication.shared.open(url)          // links the user taps open in Safari
        }
        decisionHandler(.cancel)
    }

    func webView(_ webView: WKWebView, decidePolicyFor navigationResponse: WKNavigationResponse,
                 decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
        decisionHandler(navigationResponse.canShowMIMEType ? .allow : .download)
    }

    func webView(_ webView: WKWebView, navigationAction: WKNavigationAction, didBecome download: WKDownload) {
        download.delegate = self
    }

    func webView(_ webView: WKWebView, navigationResponse: WKNavigationResponse, didBecome download: WKDownload) {
        download.delegate = self
    }

    func download(_ download: WKDownload, decideDestinationUsing response: URLResponse,
                  suggestedFilename: String, completionHandler: @escaping (URL?) -> Void) {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("exports", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent(suggestedFilename)
        try? FileManager.default.removeItem(at: url)
        pendingDownload = url
        completionHandler(url)
    }

    /// The file is ready: show the share sheet so it can be saved to Files, AirDropped or sent.
    func downloadDidFinish(_ download: WKDownload) {
        guard let url = pendingDownload else { return }
        pendingDownload = nil
        let sheet = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        sheet.popoverPresentationController?.sourceView = view
        sheet.popoverPresentationController?.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 1, height: 1)
        present(sheet, animated: true)
    }

    func download(_ download: WKDownload, didFailWithError error: Error, resumeData: Data?) {
        let alert = UIAlertController(title: "Couldn't save the file", message: error.localizedDescription, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    // MARK: Pop-ups from the page (alert / confirm)

    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler() })
        present(alert, animated: true)
    }

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completionHandler(false) })
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler(true) })
        present(alert, animated: true)
    }

    // MARK: Self-test (only when started with POCKET_LEDGER_SELFTEST=1, writes selftest.txt in Documents)

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        guard ProcessInfo.processInfo.environment["POCKET_LEDGER_SELFTEST"] != nil else { return }
        let js = """
        await new Promise(r => setTimeout(r, 800));
        const $ = id => document.getElementById(id);
        const before = document.querySelectorAll('.entry').length;
        $('fAmount').value = '42'; $('fNote').value = 'Self-test entry'; $('addBtn').click();
        await new Promise(r => setTimeout(r, 400));
        return JSON.stringify({ title: document.title, before, after: document.querySelectorAll('.entry').length,
          spent: $('sSpent').textContent, width: innerWidth, height: innerHeight,
          overflowX: document.documentElement.scrollWidth > innerWidth });
        """
        webView.callAsyncJavaScript(js, arguments: [:], in: nil, in: .page) { result in
            var text: String
            switch result {
            case .success(let value): text = (value as? String) ?? "no result"
            case .failure(let error): text = "ERROR: \(error)"
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {   // let the save reach ledger.json
                let saved = (try? String(contentsOf: self.dataURL, encoding: .utf8))?.contains("Self-test entry") ?? false
                text += "\nledgerJsonHasEntry=\(saved)"
                let out = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                    .appendingPathComponent("selftest.txt")
                try? text.write(to: out, atomically: true, encoding: .utf8)
            }
        }
    }
}
