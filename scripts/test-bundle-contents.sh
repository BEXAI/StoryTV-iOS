#!/bin/bash

# Test Bundle Contents
# Helps debug what files are actually included in the iOS app bundle

echo "🔍 Testing iOS app bundle contents..."
echo ""

PROJECT_DIR="/Users/nathaniel/Desktop/StoryTV-iOS/xcode"

# Check if files exist in source
echo "📁 Source WebApp files:"
if [[ -d "$PROJECT_DIR/StoryTV/WebApp" ]]; then
    ls -la "$PROJECT_DIR/StoryTV/WebApp"
    echo ""
    echo "✅ WebApp directory exists in Xcode project"
else
    echo "❌ WebApp directory missing in Xcode project"
fi

echo ""
echo "📋 Next steps to ensure WebApp loads:"
echo ""
echo "1. Open Xcode: open $PROJECT_DIR/StoryTV.xcodeproj"
echo ""
echo "2. In Project Navigator (left panel):"
echo "   - Look for WebApp folder"
echo "   - It should be BLUE (folder reference)"
echo "   - If it's yellow/orange (group), delete it"
echo ""
echo "3. If WebApp is missing or wrong color:"
echo "   - Right-click on StoryTV folder"
echo "   - Choose 'Add Files to StoryTV'"
echo "   - Navigate to WebApp folder"
echo "   - Select WebApp folder"
echo "   - Choose 'Create folder references' (NOT Create groups)"
echo "   - Click Add"
echo ""
echo "4. Clean and rebuild:"
echo "   - Product → Clean Build Folder (⌘⇧K)"
echo "   - Build and Run (⌘R)"
echo ""
echo "🎯 The WebApp should now load without 'not found in bundle' errors!"