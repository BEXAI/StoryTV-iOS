#!/bin/bash

# Fix WebApp Bundle Integration
# Ensures WebApp files are properly included in the iOS app bundle

set -e

PROJECT_DIR="/Users/nathaniel/Desktop/StoryTV-iOS/xcode"
WEBAPP_SOURCE="/Users/nathaniel/Desktop/StoryTV-iOS/dist/ios"
WEBAPP_TARGET="$PROJECT_DIR/StoryTV/WebApp"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log() {
    echo -e "${GREEN}[WEBAPP-FIX]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log "🌐 Fixing WebApp bundle integration..."

# Step 1: Ensure latest WebApp build exists
if [[ ! -d "$WEBAPP_SOURCE" ]]; then
    error "WebApp build not found at: $WEBAPP_SOURCE"
    info "Please run: npm run build"
    exit 1
fi

log "📦 Found WebApp build at: $WEBAPP_SOURCE"

# Step 2: Remove existing WebApp directory if it exists
if [[ -d "$WEBAPP_TARGET" ]]; then
    log "🗑️ Removing old WebApp directory..."
    rm -rf "$WEBAPP_TARGET"
fi

# Step 3: Copy fresh WebApp files
log "📋 Copying WebApp files to Xcode project..."
cp -r "$WEBAPP_SOURCE" "$WEBAPP_TARGET"

# Step 4: Verify files were copied
if [[ -f "$WEBAPP_TARGET/index.html" ]]; then
    log "✅ index.html copied"
else
    error "❌ index.html missing after copy"
    exit 1
fi

JS_FILES=$(find "$WEBAPP_TARGET" -name "*.js" | wc -l)
log "✅ $JS_FILES JavaScript files copied"

# Step 5: Update WebViewController to handle bundle paths correctly
log "🔧 Updating WebViewController for proper bundle loading..."

cat > "$PROJECT_DIR/StoryTV/WebViewController.swift" << 'EOF'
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
        
        // Add message handlers for iOS bridge
        let contentController = WKUserContentController()
        contentController.add(self, name: "iosCamera")
        contentController.add(self, name: "iosPhotos")
        contentController.add(self, name: "iosHaptics")
        contentController.add(self, name: "iosMemory")
        contentController.add(self, name: "iosSharing")
        contentController.add(self, name: "iosNotifications")
        contentController.add(self, name: "iosStorage")
        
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
    }
    
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        print("❌ Web app failed to load: \(error)")
        showError("Failed to load web app: \(error.localizedDescription)")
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
        
        guard let body = message.body as? [String: Any],
              let callbackId = body["callbackId"] as? String else {
            print("⚠️ Invalid message format")
            return
        }
        
        switch message.name {
        case "iosHaptics":
            handleHapticFeedback(body: body, callbackId: callbackId)
        default:
            print("⚠️ Unknown message: \(message.name)")
            sendErrorResponse(callbackId: callbackId, error: "Unknown message type")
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
EOF

log "✅ WebViewController updated with improved bundle loading"

# Step 6: Clean build data
log "🧽 Cleaning build data..."
rm -rf ~/Library/Developer/Xcode/DerivedData/StoryTV-* 2>/dev/null || true

# Step 7: Instructions for Xcode
log "📋 WebApp bundle fix complete!"
echo ""
info "Next steps in Xcode:"
info "1. Open the project: open $PROJECT_DIR/StoryTV.xcodeproj"
info "2. In Project Navigator, verify WebApp folder is blue (folder reference)"
info "3. If WebApp is yellow/orange, delete it and re-add as folder reference"
info "4. Clean Build Folder: Product → Clean Build Folder (⌘⇧K)"
info "5. Build and Run: ⌘R"
echo ""
log "🚀 The WebApp should now load properly in the iOS app!"