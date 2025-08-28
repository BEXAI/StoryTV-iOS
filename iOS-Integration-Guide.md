# iOS Integration Guide for StoryTV.ai

## Overview
This guide explains how to integrate the built TypeScript web application into an iOS app using WKWebView.

## 1. Xcode Project Setup

### Create New iOS Project
1. Open Xcode
2. Create new iOS project: "StoryTV"
3. Choose Swift as the language
4. Enable Core Data if needed for offline storage

### Add WKWebView Dependencies
```swift
import WebKit
import AVFoundation
import Photos
import UIKit
```

## 2. WebView Configuration

### ViewController Setup
```swift
class ViewController: UIViewController, WKNavigationDelegate, WKUIDelegate {
    @IBOutlet weak var webView: WKWebView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupWebView()
        loadStoryTVApp()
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
        
        webView = WKWebView(frame: view.bounds, configuration: config)
        webView.navigationDelegate = self
        webView.uiDelegate = self
        view.addSubview(webView)
    }
    
    private func loadStoryTVApp() {
        guard let bundlePath = Bundle.main.path(forResource: "ios", ofType: nil),
              let indexPath = Bundle.main.path(forResource: "index", ofType: "html", inDirectory: "ios") else {
            print("❌ StoryTV web app not found in bundle")
            return
        }
        
        let indexUrl = URL(fileURLWithPath: indexPath)
        let bundleUrl = URL(fileURLWithPath: bundlePath)
        
        webView.loadFileURL(indexUrl, allowingReadAccessTo: bundleUrl)
    }
}
```

## 3. iOS Bridge Implementation

### Message Handler Protocol
```swift
extension ViewController: WKScriptMessageHandler {
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        
        guard let body = message.body as? [String: Any],
              let callbackId = body["callbackId"] as? String else {
            return
        }
        
        switch message.name {
        case "iosCamera":
            handleCameraAccess(body: body, callbackId: callbackId)
        case "iosPhotos":
            handlePhotosAccess(body: body, callbackId: callbackId)
        case "iosHaptics":
            handleHapticFeedback(body: body, callbackId: callbackId)
        case "iosMemory":
            handleMemoryManagement(body: body, callbackId: callbackId)
        case "iosSharing":
            handleNativeSharing(body: body, callbackId: callbackId)
        case "iosNotifications":
            handleNotifications(body: body, callbackId: callbackId)
        case "iosStorage":
            handleStorage(body: body, callbackId: callbackId)
        default:
            print("⚠️ Unknown message: \\(message.name)")
        }
    }
    
    // Send response back to JavaScript
    private func sendResponse(callbackId: String, data: [String: Any]) {
        let jsonData = try! JSONSerialization.data(withJSONObject: data)
        let jsonString = String(data: jsonData, encoding: .utf8)!
        let script = "window.iOSBridge.handleResponse('\\(callbackId)', \\(jsonString));"
        
        DispatchQueue.main.async {
            self.webView.evaluateJavaScript(script) { result, error in
                if let error = error {
                    print("❌ JavaScript callback error: \\(error)")
                }
            }
        }
    }
}
```

### Camera Access Implementation
```swift
private func handleCameraAccess(body: [String: Any], callbackId: String) {
    guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
        sendResponse(callbackId: callbackId, data: ["error": "Camera not available"])
        return
    }
    
    let imagePicker = UIImagePickerController()
    imagePicker.delegate = self
    imagePicker.sourceType = .camera
    imagePicker.mediaTypes = ["public.movie", "public.image"]
    imagePicker.videoQuality = .typeMedium
    imagePicker.videoMaximumDuration = 30
    
    present(imagePicker, animated: true)
    
    // Store callback for later use
    self.currentCallbackId = callbackId
}

extension ViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        
        picker.dismiss(animated: true)
        
        if let videoURL = info[.mediaURL] as? URL {
            // Handle video capture
            let videoData = try! Data(contentsOf: videoURL)
            let base64Video = videoData.base64EncodedString()
            
            sendResponse(callbackId: currentCallbackId!, data: [
                "success": true,
                "type": "video",
                "data": base64Video
            ])
        } else if let image = info[.originalImage] as? UIImage {
            // Handle image capture  
            let imageData = image.jpegData(compressionQuality: 0.8)!
            let base64Image = imageData.base64EncodedString()
            
            sendResponse(callbackId: currentCallbackId!, data: [
                "success": true,
                "type": "image", 
                "data": base64Image
            ])
        }
        
        currentCallbackId = nil
    }
}
```

### Haptic Feedback Implementation
```swift
private func handleHapticFeedback(body: [String: Any], callbackId: String) {
    guard let type = body["type"] as? String else {
        sendResponse(callbackId: callbackId, data: ["error": "Missing haptic type"])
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
        sendResponse(callbackId: callbackId, data: ["error": "Unknown haptic type"])
        return
    }
    
    sendResponse(callbackId: callbackId, data: ["success": true])
}
```

### Memory Management Implementation
```swift
private func handleMemoryManagement(body: [String: Any], callbackId: String) {
    guard let action = body["action"] as? String else {
        sendResponse(callbackId: callbackId, data: ["error": "Missing action"])
        return
    }
    
    switch action {
    case "getMemoryInfo":
        let memoryInfo = getMemoryUsage()
        sendResponse(callbackId: callbackId, data: [
            "success": true,
            "totalMemory": memoryInfo.total,
            "usedMemory": memoryInfo.used,
            "availableMemory": memoryInfo.available,
            "usage": memoryInfo.usage
        ])
        
    case "cleanup":
        // Force memory cleanup
        URLCache.shared.removeAllCachedResponses()
        
        // Clear web view cache
        let websiteDataTypes = NSSet(array: [
            WKWebsiteDataTypeDiskCache,
            WKWebsiteDataTypeMemoryCache
        ])
        let date = Date(timeIntervalSince1970: 0)
        
        WKWebsiteDataStore.default().removeData(
            ofTypes: websiteDataTypes as! Set<String>,
            modifiedSince: date
        ) { [weak self] in
            self?.sendResponse(callbackId: callbackId, data: ["success": true])
        }
        
    case "requestCleanup":
        // Request system memory cleanup
        DispatchQueue.global(qos: .utility).async {
            // Simulate memory pressure to trigger cleanup
            autoreleasepool {
                _ = Array(repeating: Data(count: 1024 * 1024), count: 100)
            }
            
            DispatchQueue.main.async {
                self.sendResponse(callbackId: callbackId, data: ["success": true])
            }
        }
        
    default:
        sendResponse(callbackId: callbackId, data: ["error": "Unknown action"])
    }
}

private func getMemoryUsage() -> (total: Int64, used: Int64, available: Int64, usage: Double) {
    var info = mach_task_basic_info()
    var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size)/4
    
    let kerr: kern_return_t = withUnsafeMutablePointer(to: &info) {
        $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
            task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &count)
        }
    }
    
    if kerr == KERN_SUCCESS {
        let used = Int64(info.resident_size)
        let total = Int64(ProcessInfo.processInfo.physicalMemory)
        let available = total - used
        let usage = Double(used) / Double(total) * 100.0
        
        return (total: total, used: used, available: available, usage: usage)
    } else {
        return (total: 0, used: 0, available: 0, usage: 0.0)
    }
}
```

### Native Sharing Implementation
```swift
private func handleNativeSharing(body: [String: Any], callbackId: String) {
    guard let title = body["title"] as? String,
          let text = body["text"] as? String else {
        sendResponse(callbackId: callbackId, data: ["error": "Missing share content"])
        return
    }
    
    var itemsToShare: [Any] = [text]
    
    // Add URL if provided
    if let urlString = body["url"] as? String,
       let url = URL(string: urlString) {
        itemsToShare.append(url)
    }
    
    // Add video data if provided
    if let videoBase64 = body["videoData"] as? String,
       let videoData = Data(base64Encoded: videoBase64) {
        
        // Save to temp file for sharing
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("storytv_video.mp4")
        
        try? videoData.write(to: tempURL)
        itemsToShare.append(tempURL)
    }
    
    let activityViewController = UIActivityViewController(
        activityItems: itemsToShare,
        applicationActivities: nil
    )
    
    // For iPad
    if let popover = activityViewController.popoverPresentationController {
        popover.sourceView = webView
        popover.sourceRect = CGRect(x: webView.bounds.midX, y: webView.bounds.midY, width: 0, height: 0)
    }
    
    activityViewController.completionWithItemsHandler = { [weak self] activityType, completed, returnedItems, error in
        self?.sendResponse(callbackId: callbackId, data: [
            "success": completed,
            "activityType": activityType?.rawValue ?? "",
            "error": error?.localizedDescription ?? ""
        ])
    }
    
    present(activityViewController, animated: true)
}
```

## 4. Bundle Integration

### Add Web Files to Xcode
1. Drag `dist/ios/` folder into Xcode project
2. Choose "Create folder references"
3. Ensure files are added to target

### Info.plist Configuration
```xml
<key>NSCameraUsageDescription</key>
<string>StoryTV needs camera access to create videos from photos</string>

<key>NSPhotoLibraryUsageDescription</key>
<string>StoryTV needs photo library access to use your images in videos</string>

<key>NSMicrophoneUsageDescription</key>
<string>StoryTV needs microphone access for video recording</string>

<key>LSSupportsOpeningDocumentsInPlace</key>
<true/>

<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

## 5. Testing & Validation

### Test Checklist
- [ ] WebView loads successfully
- [ ] JavaScript bridge communication works
- [ ] Camera access functions
- [ ] Photo library access works
- [ ] Haptic feedback responds
- [ ] Native sharing opens
- [ ] Memory management functions
- [ ] Video generation pipeline works
- [ ] Offline storage persists

### Performance Testing
- Monitor memory usage during video generation
- Test on older iOS devices (iPhone 8, iPad 6th gen)
- Validate battery impact
- Test offline capabilities

## 6. App Store Preparation

### Required Assets
- App icons (all sizes)
- Launch screens
- App Store screenshots
- Privacy policy
- App description

### Submission Requirements
- iOS 12.0+ deployment target
- All privacy usage descriptions
- App Store review guidelines compliance
- Performance testing complete

---

**Next Steps**: Create Xcode project and implement the Swift bridge code above.