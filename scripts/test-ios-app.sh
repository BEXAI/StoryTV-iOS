#!/bin/bash

# Simple iOS App Test Script
# Tests basic functionality of the iOS WebView app

echo "🧪 Testing StoryTV.ai iOS App..."
echo ""

# Check if Xcode project exists
XCODE_PROJECT="/Users/nathaniel/Desktop/StoryTV-iOS/xcode/StoryTV.xcodeproj"
if [[ -f "$XCODE_PROJECT/project.pbxproj" ]]; then
    echo "✅ Xcode project found"
else
    echo "❌ Xcode project not found"
    exit 1
fi

# Check if WebApp files exist
WEBAPP_DIR="/Users/nathaniel/Desktop/StoryTV-iOS/xcode/StoryTV/WebApp"
if [[ -d "$WEBAPP_DIR" ]]; then
    echo "✅ WebApp directory found"
    
    if [[ -f "$WEBAPP_DIR/index.html" ]]; then
        echo "✅ HTML file found"
    else
        echo "❌ HTML file missing"
    fi
    
    JS_COUNT=$(find "$WEBAPP_DIR" -name "*.js" | wc -l)
    echo "✅ Found $JS_COUNT JavaScript files"
else
    echo "❌ WebApp directory missing"
fi

# Check if WebViewController exists
WEBVIEW_CONTROLLER="/Users/nathaniel/Desktop/StoryTV-iOS/xcode/StoryTV/WebViewController.swift"
if [[ -f "$WEBVIEW_CONTROLLER" ]]; then
    echo "✅ WebViewController.swift found"
else
    echo "❌ WebViewController.swift missing"
fi

echo ""
echo "🎯 Next Steps:"
echo "1. Open Xcode: open /Users/nathaniel/Desktop/StoryTV-iOS/xcode/StoryTV.xcodeproj"
echo "2. Select iPhone simulator"
echo "3. Press ⌘R to build and run"
echo "4. Test web interface functionality"

echo ""
echo "🚀 Ready for testing!"
