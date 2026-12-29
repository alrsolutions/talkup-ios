import SwiftUI
import WebKit
import Contacts

// TalkUp iOS native wrapper.
// Loads the live TalkUp web app and adds the native pieces a PWA cannot do
// on iPhone: real contacts access (CNContactStore) plus camera/mic
// permission handling for WebRTC calls inside WKWebView.
//
// Push notifications: PLACEHOLDER ONLY. APNs push needs the Push
// Notifications capability + an APNs key, which requires a paid Apple
// Developer account ($99/year). A free Apple ID sideload cannot receive
// APNs push, so no push entitlement is included here. TalkUp web push
// still works in the Home Screen PWA; in this wrapper, messages/calls
// arrive while the app is open. Add APNs later with a paid account.

private let talkUpURL = URL(string: "https://talkup-cwn.pages.dev/")!

struct ContentView: View {
    @State private var progress: Double = 0
    @State private var loadFailed = false
    @State private var reloadToken = 0

    var body: some View {
        ZStack(alignment: .top) {
            Color(red: 0, green: 0.40, blue: 0.23).ignoresSafeArea()
            TalkUpWebView(progress: $progress, loadFailed: $loadFailed, reloadToken: reloadToken)
            if progress > 0 && progress < 1 {
                ProgressView(value: progress)
                    .progressViewStyle(.linear)
                    .tint(.green)
            }
            if loadFailed {
                VStack(spacing: 14) {
                    Text("TalkUp").font(.largeTitle).bold().foregroundColor(.white)
                    Text("Internet connection check cheythu veendum try cheyyu.")
                        .foregroundColor(.white.opacity(0.85))
                        .multilineTextAlignment(.center)
                    Button("Retry") {
                        loadFailed = false
                        reloadToken += 1
                    }
                    .padding(.horizontal, 28).padding(.vertical, 12)
                    .background(Color.green).foregroundColor(.black)
                    .cornerRadius(24).font(.headline)
                }
                .padding(32)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 0, green: 0.40, blue: 0.23))
            }
        }
    }
}

struct TalkUpWebView: UIViewRepresentable {
    @Binding var progress: Double
    @Binding var loadFailed: Bool
    var reloadToken: Int

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.websiteDataStore = .default() // persistent login, like the PWA

        // JS bridge: window.TalkUpIOS.getContacts() -> native permission ->
        // window.onTalkUpContacts(jsonString) / onTalkUpContactsDenied(),
        // the same callback contract the Android APK uses.
        // TalkUpAndroid alias + isIOSDevice override make the current web
        // frontend show the automatic Import Contacts button in this app
        // (it hides it on iOS Safari/PWA, where contacts are blocked).
        let bridgeJS = """
        (function(){
          function getContacts(){
            window.webkit.messageHandlers.talkupContacts.postMessage({action:'getContacts'});
            return '';
          }
          window.TalkUpIOS = { getContacts: getContacts };
          window.TalkUpAndroid = { getContacts: getContacts };
          window.__talkUpNativeIOS = true;
        })();
        """
        let script = WKUserScript(source: bridgeJS, injectionTime: .atDocumentStart, forMainFrameOnly: true)
        config.userContentController.addUserScript(script)
        config.userContentController.add(context.coordinator, name: "talkupContacts")

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.customUserAgent = (webView.value(forKey: "userAgent") as? String ?? "") + " TalkUpIOS/1.0"
        webView.backgroundColor = UIColor(red: 0, green: 0.40, blue: 0.23, alpha: 1)
        webView.isOpaque = false

        let refresh = UIRefreshControl()
        refresh.addTarget(context.coordinator, action: #selector(Coordinator.pullToRefresh(_:)), for: .valueChanged)
        webView.scrollView.refreshControl = refresh
        context.coordinator.webView = webView

        webView.load(URLRequest(url: talkUpURL))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        if context.coordinator.lastReloadToken != reloadToken {
            context.coordinator.lastReloadToken = reloadToken
            webView.load(URLRequest(url: talkUpURL))
        }
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler {
        var parent: TalkUpWebView
        weak var webView: WKWebView?
        var lastReloadToken = 0
        private var progressObservation: NSKeyValueObservation?

        init(_ parent: TalkUpWebView) { self.parent = parent }

        @objc func pullToRefresh(_ sender: UIRefreshControl) {
            webView?.reload()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { sender.endRefreshing() }
        }

        // MARK: Contacts bridge

        func userContentController(_ userContentController: WKUserContentController,
                                   didReceive message: WKScriptMessage) {
            guard message.name == "talkupContacts" else { return }
            requestContacts()
        }

        private func requestContacts() {
            let store = CNContactStore()
            store.requestAccess(for: .contacts) { [weak self] granted, _ in
                DispatchQueue.main.async {
                    guard let self = self else { return }
                    if granted {
                        self.sendContacts(from: store)
                    } else {
                        self.webView?.evaluateJavaScript(
                            "if(window.toast){toast('Contacts permission denied. iPhone Settings \\u2192 TalkUp \\u2192 Contacts ON aakku.')}else if(window.onTalkUpContactsDenied){window.onTalkUpContactsDenied()}",
                            completionHandler: nil)
                    }
                }
            }
        }

        private func sendContacts(from store: CNContactStore) {
            let keys = [CNContactGivenNameKey, CNContactFamilyNameKey,
                        CNContactPhoneNumbersKey] as [CNKeyDescriptor]
            let request = CNContactFetchRequest(keysToFetch: keys)
            var list: [[String: String]] = []
            do {
                try store.enumerateContacts(with: request) { contact, stop in
                    let name = [contact.givenName, contact.familyName]
                        .filter { !$0.isEmpty }.joined(separator: " ")
                    for number in contact.phoneNumbers {
                        list.append(["name": name, "phone": number.value.stringValue])
                        if list.count >= 2000 { stop.pointee = true; return }
                    }
                }
            } catch {
                // Fall through with whatever was collected (possibly empty);
                // the web side shows its own "No contacts found" toast.
            }
            guard let jsonData = try? JSONSerialization.data(withJSONObject: list),
                  let jsonString = String(data: jsonData, encoding: .utf8),
                  let literalData = try? JSONSerialization.data(withJSONObject: [jsonString]),
                  let literal = String(data: literalData, encoding: .utf8) else { return }
            // literal is ["<json>"]; slice off the brackets to get a safely
            // escaped JS string literal for onTalkUpContacts(jsonString).
            let arg = String(literal.dropFirst().dropLast())
            webView?.evaluateJavaScript("window.onTalkUpContacts && window.onTalkUpContacts(\(arg))",
                                        completionHandler: nil)
        }

        // MARK: Navigation

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            progressObservation = webView.observe(\.estimatedProgress, options: [.new]) { [weak self] view, _ in
                DispatchQueue.main.async { self?.parent.progress = view.estimatedProgress }
            }
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.progress = 1
            parent.loadFailed = false
            // Current frontend hides automatic import on iOS (Safari/PWA has
            // no contacts API). Inside this native app contacts DO work, so
            // tell the page and refresh its contacts UI.
            let fixJS = """
            (function(){
              try {
                window.isIOSDevice = function(){ return false; };
                if (typeof updateContactsUI === 'function') updateContactsUI();
                if (typeof renderContacts === 'function') renderContacts();
              } catch(e) {}
            })();
            """
            webView.evaluateJavaScript(fixJS, completionHandler: nil)
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            if (error as NSError).code != NSURLErrorCancelled { parent.loadFailed = true }
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            if (error as NSError).code != NSURLErrorCancelled { parent.loadFailed = true }
        }

        func webView(_ webView: WKWebView,
                     decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = navigationAction.request.url else { decisionHandler(.allow); return }
            // External links (WhatsApp, tel:, mailto:, other sites) open in
            // the right app; TalkUp itself stays inside the wrapper.
            let isTalkUp = url.host == "talkup-cwn.pages.dev"
            if navigationAction.navigationType == .linkActivated && !isTalkUp {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
                return
            }
            if let scheme = url.scheme, scheme != "http" && scheme != "https" && scheme != "about" && scheme != "blob" && scheme != "data" {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
                return
            }
            decisionHandler(.allow)
        }

        // MARK: Camera / microphone for WebRTC calls (iOS 15+)

        @available(iOS 15.0, *)
        func webView(_ webView: WKWebView,
                     requestMediaCapturePermissionFor origin: WKSecurityOrigin,
                     initiatedByFrame frame: WKFrameInfo,
                     type: WKMediaCaptureType,
                     decisionHandler: @escaping (WKPermissionDecision) -> Void) {
            // Only the TalkUp origin may use camera/mic; iOS still shows its
            // own system permission prompt using the Info.plist descriptions.
            decisionHandler(origin.host == "talkup-cwn.pages.dev" ? .grant : .deny)
        }
    }
}
