//
//  WebViewController.swift
//  StoryTV
//
//  Updated for proper bundle loading
//

import UIKit
import WebKit
import AVFoundation
import Photos

class WebViewController: UIViewController {
    private var webView: WKWebView!
    private var currentCallbackId: String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupWebView()
        loadStoryTVApp()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    private func setupWebView() {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        
        // Essential for API calls and debugging
        config.preferences.javaScriptEnabled = true
        config.preferences.javaScriptCanOpenWindowsAutomatically = true
        
        // Add message handlers for iOS bridge
        let contentController = WKUserContentController()
        contentController.add(self, name: "iosCamera")
        contentController.add(self, name: "iosPhotos")
        contentController.add(self, name: "iosHaptics")
        contentController.add(self, name: "iosMemory")
        contentController.add(self, name: "iosSharing")
        contentController.add(self, name: "iosNotifications")
        contentController.add(self, name: "iosStorage")
        
        // Add debugging script for API calls
        let debugScript = """
            console.log('🔧 iOS WebView debugging enabled');
            
            // Override console methods to capture logs
            const originalLog = console.log;
            const originalError = console.error;
            const originalWarn = console.warn;
            
            console.log = function(...args) {
                originalLog.apply(console, args);
                webkit.messageHandlers.iosDebug?.postMessage({
                    type: 'log',
                    message: args.join(' '),
                    timestamp: Date.now()
                });
            };
            
            console.error = function(...args) {
                originalError.apply(console, args);
                webkit.messageHandlers.iosDebug?.postMessage({
                    type: 'error', 
                    message: args.join(' '),
                    timestamp: Date.now()
                });
            };
            
            console.warn = function(...args) {
                originalWarn.apply(console, args);
                webkit.messageHandlers.iosDebug?.postMessage({
                    type: 'warn',
                    message: args.join(' '),
                    timestamp: Date.now()
                });
            };
            
            // Override fetch for debugging
            const originalFetch = window.fetch;
            window.fetch = function(url, options) {
                console.log('🌐 Fetch request:', url, options);
                return originalFetch.apply(this, arguments)
                    .then(response => {
                        console.log('📡 Fetch response:', url, response.status, response.ok);
                        return response;
                    })
                    .catch(error => {
                        console.error('❌ Fetch error:', url, error.message);
                        throw error;
                    });
            };
        """
        
        let userScript = WKUserScript(source: debugScript, injectionTime: .atDocumentStart, forMainFrameOnly: false)
        contentController.addUserScript(userScript)
        contentController.add(self, name: "iosDebug")
        
        config.userContentController = contentController
        
        // Create WebView
        webView = WKWebView(frame: view.bounds, configuration: config)
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(webView)
        
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func loadStoryTVApp() {
        // Try multiple bundle loading approaches
        
        // Approach 1: Look for WebApp folder in main bundle
        if let webAppPath = Bundle.main.path(forResource: "WebApp", ofType: nil),
           let indexPath = Bundle.main.path(forResource: "index", ofType: "html", inDirectory: "WebApp") {
            
            let indexUrl = URL(fileURLWithPath: indexPath)
            let bundleUrl = URL(fileURLWithPath: webAppPath)
            
            print("📱 Loading StoryTV from WebApp bundle: \(indexUrl)")
            webView.loadFileURL(indexUrl, allowingReadAccessTo: bundleUrl)
            return
        }
        
        // Approach 2: Look for individual files in main bundle
        if let indexPath = Bundle.main.path(forResource: "index", ofType: "html") {
            let indexUrl = URL(fileURLWithPath: indexPath)
            let bundleUrl = Bundle.main.bundleURL
            
            print("📱 Loading StoryTV from main bundle: \(indexUrl)")
            webView.loadFileURL(indexUrl, allowingReadAccessTo: bundleUrl)
            return
        }
        
        // Approach 3: Load from WebApp subdirectory
        if let webAppUrl = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "WebApp") {
            print("📱 Loading StoryTV from subdirectory: \(webAppUrl)")
            webView.loadFileURL(webAppUrl, allowingReadAccessTo: Bundle.main.bundleURL)
            return
        }
        
        // If all approaches fail, show detailed error
        let errorMessage = """
        StoryTV web app not found in bundle.
        
        Searched locations:
        1. WebApp/index.html in bundle root
        2. index.html in bundle root
        3. WebApp subdirectory
        
        Bundle path: \(Bundle.main.bundlePath)
        """
        
        print("❌ \(errorMessage)")
        showError(errorMessage)
        
        // List all bundle resources for debugging
        if let resourcePath = Bundle.main.resourcePath {
            print("📁 Bundle contents:")
            do {
                let contents = try FileManager.default.contentsOfDirectory(atPath: resourcePath)
                for item in contents {
                    print("  - \(item)")
                }
            } catch {
                print("❌ Could not list bundle contents: \(error)")
            }
        }
    }
    
    private func showError(_ message: String) {
        DispatchQueue.main.async {
            let alert = UIAlertController(title: "StoryTV Error", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            
            // Ensure we present on the correct view controller
            if let presentedVC = self.presentedViewController {
                presentedVC.present(alert, animated: true)
            } else {
                self.present(alert, animated: true)
            }
        }
    }
}

// MARK: - WKNavigationDelegate
extension WebViewController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        print("✅ StoryTV web app loaded successfully")
        
        // Inject additional debugging info
        let debugScript = """
            console.log('📱 iOS App Ready - API Key Available:', window.StoryTVApp ? 'Yes' : 'No');
            if (window.StoryTVApp) {
                console.log('🔧 StoryTV App initialized successfully');
            } else {
                console.error('❌ StoryTV App not found - check bundle');
            }
        """
        
        webView.evaluateJavaScript(debugScript) { result, error in
            if let error = error {
                print("❌ Debug script error: \(error)")
            }
        }
    }
    
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        print("❌ Web app failed to load: \(error)")
        showError("Failed to load web app: \(error.localizedDescription)")
    }
    
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        // Allow all navigation - important for API calls
        print("🌐 Navigation request: \(navigationAction.request.url?.absoluteString ?? "unknown")")
        decisionHandler(.allow)
    }
    
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        print("🚀 Starting to load web app")
    }
    
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        print("❌ Provisional navigation failed: \(error)")
        showError("Failed to start loading: \(error.localizedDescription)")
    }
}

// MARK: - WKUIDelegate  
extension WebViewController: WKUIDelegate {
    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        let alert = UIAlertController(title: "StoryTV", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            completionHandler()
        })
        present(alert, animated: true)
    }
}

// MARK: - WKScriptMessageHandler
extension WebViewController: WKScriptMessageHandler {
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        print("📱 Received message from JavaScript: \(message.name)")
        
        guard let body = message.body as? [String: Any] else {
            print("⚠️ Invalid message format")
            return
        }
        
        let callbackId = body["callbackId"] as? String ?? ""
        
        switch message.name {
        case "iosHaptics":
            handleHapticFeedback(body: body, callbackId: callbackId)
        case "iosDebug":
            handleDebugMessage(body: body)
        default:
            print("⚠️ Unknown message: \(message.name)")
            if !callbackId.isEmpty {
                sendErrorResponse(callbackId: callbackId, error: "Unknown message type")
            }
        }
    }
    
    private func handleHapticFeedback(body: [String: Any], callbackId: String) {
        guard let type = body["type"] as? String else {
            sendErrorResponse(callbackId: callbackId, error: "Missing haptic type")
            return
        }
        
        switch type {
        case "success":
            let feedback = UINotificationFeedbackGenerator()
            feedback.notificationOccurred(.success)
        case "error":
            let feedback = UINotificationFeedbackGenerator()
            feedback.notificationOccurred(.error)
        case "selection":
            let feedback = UISelectionFeedbackGenerator()
            feedback.selectionChanged()
        default:
            sendErrorResponse(callbackId: callbackId, error: "Unknown haptic type")
            return
        }
        
        sendSuccessResponse(callbackId: callbackId, data: [:])
    }
    
    private func handleDebugMessage(body: [String: Any]) {
        guard let type = body["type"] as? String,
              let message = body["message"] as? String else {
            print("⚠️ Invalid debug message format")
            return
        }
        
        let timestamp = body["timestamp"] as? TimeInterval ?? Date().timeIntervalSince1970
        let date = Date(timeIntervalSince1970: timestamp / 1000.0)
        let formatter = DateFormatter()
        formatter.timeStyle = .medium
        let timeString = formatter.string(from: date)
        
        switch type {
        case "log":
            print("🌐 WebView Log [\(timeString)]: \(message)")
        case "error":
            print("❌ WebView Error [\(timeString)]: \(message)")
        case "warn":
            print("⚠️ WebView Warning [\(timeString)]: \(message)")
        default:
            print("📱 WebView [\(type)] [\(timeString)]: \(message)")
        }
    }
    
    private func sendSuccessResponse(callbackId: String, data: [String: Any]) {
        var responseData = data
        responseData["success"] = true
        sendResponse(callbackId: callbackId, data: responseData)
    }
    
    private func sendErrorResponse(callbackId: String, error: String) {
        let data: [String: Any] = [
            "success": false,
            "error": error
        ]
        sendResponse(callbackId: callbackId, data: data)
    }
    
    private func sendResponse(callbackId: String, data: [String: Any]) {
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: data)
            let jsonString = String(data: jsonData, encoding: .utf8) ?? "{}"
            let script = "if(window.iOSBridge && window.iOSBridge.handleResponse) { window.iOSBridge.handleResponse('\(callbackId)', \(jsonString)); }"
            
            DispatchQueue.main.async {
                self.webView.evaluateJavaScript(script) { result, error in
                    if let error = error {
                        print("❌ JavaScript callback error: \(error)")
                    }
                }
            }
        } catch {
            print("❌ Failed to serialize response: \(error)")
        }
    }
}
