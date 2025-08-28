# Exact Steps: Create StoryTV.ai iOS App in Xcode

## 📱 **Step-by-Step Xcode Setup**

### **Step 1: Create New iOS Project**

1. **Open Xcode**
   ```bash
   open -a Xcode
   ```

2. **Create New Project**
   - Click "Create a new Xcode project"
   - Or: File → New → Project (⌘⇧N)

3. **Choose Template**
   - Select **iOS** tab
   - Choose **App** template
   - Click **Next**

4. **Configure Project**
   ```
   Product Name: StoryTV
   Team: [Your Apple Developer Team]
   Organization Identifier: com.yourname.storytv
   Bundle Identifier: com.yourname.storytv
   Language: Swift
   Interface: Storyboard
   Use Core Data: ✓ (checked)
   Include Tests: ✓ (checked)
   ```
   - Click **Next**

5. **Save Project**
   - Navigate to: `/Users/nathaniel/Desktop/StoryTV-iOS/`
   - Create folder: `xcode`
   - Save in: `/Users/nathaniel/Desktop/StoryTV-iOS/xcode/`
   - Click **Create**

### **Step 2: Add Web Bundle to Xcode**

1. **Copy Web Files**
   ```bash
   # In Terminal
   cd /Users/nathaniel/Desktop/StoryTV-iOS
   cp -r dist/ios xcode/StoryTV/WebApp
   ```

2. **Add to Xcode Project**
   - In Xcode Project Navigator (left panel)
   - Right-click on **StoryTV** folder
   - Select **Add Files to "StoryTV"**
   - Navigate to: `xcode/StoryTV/WebApp`
   - Select **WebApp** folder
   - Choose **Create folder references** (important!)
   - Click **Add**

### **Step 3: Configure Info.plist**

1. **Open Info.plist**
   - In Project Navigator → StoryTV → Info.plist
   - Right-click → Open As → Source Code

2. **Add Permissions** (paste before closing `</dict>`)
   ```xml
   <!-- Camera Permission -->
   <key>NSCameraUsageDescription</key>
   <string>StoryTV needs camera access to create videos from photos</string>

   <!-- Photo Library Permission -->
   <key>NSPhotoLibraryUsageDescription</key>
   <string>StoryTV needs photo library access to use your images in videos</string>

   <!-- Microphone Permission -->
   <key>NSMicrophoneUsageDescription</key>
   <string>StoryTV needs microphone access for video recording</string>

   <!-- Network Security -->
   <key>NSAppTransportSecurity</key>
   <dict>
       <key>NSAllowsArbitraryLoads</key>
       <true/>
   </dict>

   <!-- File Access -->
   <key>LSSupportsOpeningDocumentsInPlace</key>
   <true/>
   ```

### **Step 4: Create WebView Controller**

1. **Delete Default ViewController**
   - Select `ViewController.swift` → Delete
   - Select `Main.storyboard` → Delete (Move to Trash)

2. **Create New WebView Controller**
   - Right-click StoryTV folder → New File
   - Choose **iOS** → **Cocoa Touch Class**
   - Class: `WebViewController`
   - Subclass of: `UIViewController`
   - Language: Swift
   - Click **Next** → **Create**

3. **Replace WebViewController.swift content:**
   ```swift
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
           // Hide navigation bar for fullscreen experience
           navigationController?.setNavigationBarHidden(true, animated: animated)
       }
       
       private func setupWebView() {
           // Configure WebView for optimal performance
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
           
           // Add constraints for safe area
           NSLayoutConstraint.activate([
               webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
               webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
               webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
               webView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
           ])
       }
       
       private func loadStoryTVApp() {
           guard let bundlePath = Bundle.main.path(forResource: "WebApp", ofType: nil),
                 let indexPath = Bundle.main.path(forResource: "index", ofType: "html", inDirectory: "WebApp") else {
               print("❌ StoryTV web app not found in bundle")
               showError("Web app not found in bundle")
               return
           }
           
           let indexUrl = URL(fileURLWithPath: indexPath)
           let bundleUrl = URL(fileURLWithPath: bundlePath)
           
           print("📱 Loading StoryTV from: \\(indexUrl)")
           webView.loadFileURL(indexUrl, allowingReadAccessTo: bundleUrl)
       }
       
       private func showError(_ message: String) {
           let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
           alert.addAction(UIAlertAction(title: "OK", style: .default))
           present(alert, animated: true)
       }
   }

   // MARK: - WKNavigationDelegate
   extension WebViewController: WKNavigationDelegate {
       func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
           print("✅ StoryTV web app loaded successfully")
       }
       
       func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
           print("❌ Web app failed to load: \\(error)")
           showError("Failed to load web app: \\(error.localizedDescription)")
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
           print("📱 Received message from JavaScript: \\(message.name)")
           
           guard let body = message.body as? [String: Any],
                 let callbackId = body["callbackId"] as? String else {
               print("⚠️ Invalid message format")
               return
           }
           
           switch message.name {
           case "iosHaptics":
               handleHapticFeedback(body: body, callbackId: callbackId)
           case "iosCamera":
               handleCameraAccess(body: body, callbackId: callbackId)
           case "iosPhotos":
               handlePhotosAccess(body: body, callbackId: callbackId)
           case "iosSharing":
               handleNativeSharing(body: body, callbackId: callbackId)
           case "iosMemory":
               handleMemoryManagement(body: body, callbackId: callbackId)
           case "iosNotifications":
               handleNotifications(body: body, callbackId: callbackId)
           case "iosStorage":
               handleStorage(body: body, callbackId: callbackId)
           default:
               print("⚠️ Unknown message: \\(message.name)")
               sendErrorResponse(callbackId: callbackId, error: "Unknown message type")
           }
       }
       
       // MARK: - Haptic Feedback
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
           case "warning":
               let feedback = UINotificationFeedbackGenerator()
               feedback.notificationOccurred(.warning)
           case "selection":
               let feedback = UISelectionFeedbackGenerator()
               feedback.selectionChanged()
           case "light":
               let feedback = UIImpactFeedbackGenerator(style: .light)
               feedback.impactOccurred()
           case "medium":
               let feedback = UIImpactFeedbackGenerator(style: .medium)
               feedback.impactOccurred()
           case "heavy":
               let feedback = UIImpactFeedbackGenerator(style: .heavy)
               feedback.impactOccurred()
           default:
               sendErrorResponse(callbackId: callbackId, error: "Unknown haptic type")
               return
           }
           
           sendSuccessResponse(callbackId: callbackId, data: [:])
       }
       
       // MARK: - Placeholder Methods
       private func handleCameraAccess(body: [String: Any], callbackId: String) {
           // TODO: Implement camera access
           sendSuccessResponse(callbackId: callbackId, data: ["message": "Camera access placeholder"])
       }
       
       private func handlePhotosAccess(body: [String: Any], callbackId: String) {
           // TODO: Implement photos access
           sendSuccessResponse(callbackId: callbackId, data: ["message": "Photos access placeholder"])
       }
       
       private func handleNativeSharing(body: [String: Any], callbackId: String) {
           // TODO: Implement native sharing
           sendSuccessResponse(callbackId: callbackId, data: ["message": "Sharing placeholder"])
       }
       
       private func handleMemoryManagement(body: [String: Any], callbackId: String) {
           // TODO: Implement memory management
           sendSuccessResponse(callbackId: callbackId, data: ["message": "Memory management placeholder"])
       }
       
       private func handleNotifications(body: [String: Any], callbackId: String) {
           // TODO: Implement notifications
           sendSuccessResponse(callbackId: callbackId, data: ["message": "Notifications placeholder"])
       }
       
       private func handleStorage(body: [String: Any], callbackId: String) {
           // TODO: Implement storage
           sendSuccessResponse(callbackId: callbackId, data: ["message": "Storage placeholder"])
       }
       
       // MARK: - Response Helpers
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
               let script = "if(window.iOSBridge && window.iOSBridge.handleResponse) { window.iOSBridge.handleResponse('\\(callbackId)', \\(jsonString)); }"
               
               DispatchQueue.main.async {
                   self.webView.evaluateJavaScript(script) { result, error in
                       if let error = error {
                           print("❌ JavaScript callback error: \\(error)")
                       }
                   }
               }
           } catch {
               print("❌ Failed to serialize response: \\(error)")
           }
       }
   }
   ```

### **Step 5: Configure SceneDelegate**

1. **Open SceneDelegate.swift**

2. **Replace the `scene(_:willConnectTo:options:)` method:**
   ```swift
   func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
       guard let windowScene = (scene as? UIWindowScene) else { return }
       
       window = UIWindow(windowScene: windowScene)
       let webViewController = WebViewController()
       let navigationController = UINavigationController(rootViewController: webViewController)
       
       window?.rootViewController = navigationController
       window?.makeKeyAndVisible()
   }
   ```

### **Step 6: Build and Test**

1. **Select Target Device**
   - In Xcode toolbar: Choose iOS device or simulator
   - Recommended: iPhone 14 simulator for testing

2. **Build the Project**
   - Press ⌘R or click the Play button
   - Wait for build to complete

3. **Test Basic Functionality**
   - App should launch and show StoryTV web interface
   - Test form input and button interactions
   - Verify responsive design

### **Step 7: Test on Physical Device**

1. **Connect iPhone/iPad**
   - Connect via USB cable
   - Trust the computer if prompted

2. **Configure Signing**
   - Select your project in Project Navigator
   - Go to "Signing & Capabilities" tab
   - Select your Apple Developer team
   - Ensure Bundle Identifier is unique

3. **Install on Device**
   - Select your physical device in toolbar
   - Press ⌘R to build and install
   - App will install on your device

### **Step 8: Enable Developer Mode (iOS 16+)**

If using iOS 16 or later:
1. Go to Settings → Privacy & Security → Developer Mode
2. Toggle ON "Developer Mode"
3. Restart device when prompted
4. Confirm enabling Developer Mode

### **Step 9: Verify Everything Works**

**✅ Checklist:**
- [ ] App launches without errors
- [ ] Web interface loads correctly
- [ ] Form submission works
- [ ] Haptic feedback works (on device)
- [ ] No console errors in Xcode
- [ ] Responsive design looks good
- [ ] Navigation works smoothly

## **🎉 Congratulations!**

You now have a working iOS app with StoryTV.ai web interface! 

**Next Steps:**
- Implement additional iOS bridge features
- Add video generation API integration  
- Test on different iOS devices
- Prepare for App Store submission

## **📝 Quick Reference**

**Project Structure:**
```
/Users/nathaniel/Desktop/StoryTV-iOS/xcode/StoryTV/
├── WebApp/                 # Your web bundle
├── WebViewController.swift # Main view controller
├── SceneDelegate.swift    # App scene configuration
├── Info.plist            # App permissions and settings
└── StoryTV.xcodeproj     # Xcode project file
```

**Key Files:**
- `WebViewController.swift` - Main WebView integration
- `Info.plist` - iOS permissions and settings  
- `WebApp/` - Your built web application

---

**🚀 Your iOS app is ready!** The WebView will load your StoryTV.ai interface and you can start adding native iOS features.