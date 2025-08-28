#!/bin/bash

# Fix Xcode Build Error: Multiple Info.plist outputs
# Resolves duplicate Info.plist processing issue

set -e

PROJECT_DIR="/Users/nathaniel/Desktop/StoryTV-iOS/xcode"
PROJECT_FILE="$PROJECT_DIR/StoryTV.xcodeproj/project.pbxproj"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log() {
    echo -e "${GREEN}[XCODE-FIX]${NC} $1"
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

log "🔧 Fixing Xcode build configuration..."

# Check if project exists
if [[ ! -f "$PROJECT_FILE" ]]; then
    error "Xcode project file not found: $PROJECT_FILE"
    exit 1
fi

# Backup the original project file
log "💾 Creating backup of project.pbxproj..."
cp "$PROJECT_FILE" "$PROJECT_FILE.backup"

# Method 1: Remove Info.plist from Copy Bundle Resources phase
log "🗂️ Checking Copy Bundle Resources phase..."

# Create a temp file with Info.plist references removed from Copy Bundle Resources
grep -v "Info.plist.*PBXBuildFile" "$PROJECT_FILE" > "$PROJECT_FILE.temp1" || cp "$PROJECT_FILE" "$PROJECT_FILE.temp1"

# Method 2: Ensure INFOPLIST_FILE setting is correct
log "⚙️ Checking INFOPLIST_FILE build setting..."

# The Info.plist should only be referenced in build settings, not in build phases
sed 's|INFOPLIST_FILE = StoryTV/Info.plist;|INFOPLIST_FILE = "$(SRCROOT)/StoryTV/Info.plist";|g' "$PROJECT_FILE.temp1" > "$PROJECT_FILE.temp2"

# Method 3: Clean up any duplicate Info.plist references
log "🧹 Removing duplicate Info.plist references..."

# Remove any Info.plist from bundle resources while keeping the build setting
awk '
BEGIN { in_resources = 0; skip_next = 0 }
/PBXResourcesBuildPhase/ { in_resources = 1 }
/PBXSourcesBuildPhase|PBXFrameworksBuildPhase|PBXShellScriptBuildPhase/ { in_resources = 0 }
/Info\.plist/ && in_resources { 
    # Skip this line and the next few lines that reference Info.plist in resources
    skip_next = 3
    next 
}
skip_next > 0 { 
    skip_next--
    if ($0 ~ /^[[:space:]]*[A-F0-9]{24}/) next
}
{ print }
' "$PROJECT_FILE.temp2" > "$PROJECT_FILE.temp3"

# Apply the fixed version
mv "$PROJECT_FILE.temp3" "$PROJECT_FILE"
rm -f "$PROJECT_FILE.temp1" "$PROJECT_FILE.temp2"

# Method 4: Alternative approach - recreate Info.plist with different name temporarily
log "📄 Creating build-safe Info.plist configuration..."

# Create a minimal Info.plist that won't conflict
cat > "$PROJECT_DIR/StoryTV/StoryTV-Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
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
    
    <!-- Required iOS keys -->
    <key>CFBundleDisplayName</key>
    <string>StoryTV</string>
    
    <key>CFBundleExecutable</key>
    <string>$(EXECUTABLE_NAME)</string>
    
    <key>CFBundleIdentifier</key>
    <string>$(PRODUCT_BUNDLE_IDENTIFIER)</string>
    
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    
    <key>CFBundleName</key>
    <string>$(PRODUCT_NAME)</string>
    
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    
    <key>CFBundleVersion</key>
    <string>1</string>
    
    <!-- iOS Requirements -->
    <key>LSRequiresIPhoneOS</key>
    <true/>
    
    <key>UILaunchStoryboardName</key>
    <string>LaunchScreen</string>
    
    <!-- Supported Interface Orientations -->
    <key>UISupportedInterfaceOrientations</key>
    <array>
        <string>UIInterfaceOrientationPortrait</string>
        <string>UIInterfaceOrientationLandscapeLeft</string>
        <string>UIInterfaceOrientationLandscapeRight</string>
    </array>
    
    <key>UISupportedInterfaceOrientations~ipad</key>
    <array>
        <string>UIInterfaceOrientationPortrait</string>
        <string>UIInterfaceOrientationPortraitUpsideDown</string>
        <string>UIInterfaceOrientationLandscapeLeft</string>
        <string>UIInterfaceOrientationLandscapeRight</string>
    </array>
    
    <!-- SwiftUI Scene Delegate -->
    <key>UISceneDelegate</key>
    <dict>
        <key>UISceneStoryboardFile</key>
        <string>Main</string>
    </dict>
</dict>
</plist>
EOF

# Update the build settings to use the new Info.plist
log "🔄 Updating INFOPLIST_FILE build setting..."
sed -i '' 's|INFOPLIST_FILE = .*Info.plist.*;|INFOPLIST_FILE = "StoryTV/StoryTV-Info.plist";|g' "$PROJECT_FILE"

# Clean Xcode derived data to force fresh build
log "🧽 Cleaning Xcode derived data..."
rm -rf ~/Library/Developer/Xcode/DerivedData/StoryTV-*

# Alternative: Use xcrun to clean
if command -v xcrun >/dev/null 2>&1; then
    info "Using xcrun to clean project..."
    cd "$PROJECT_DIR"
    xcrun xcodebuild clean -project StoryTV.xcodeproj -scheme StoryTV >/dev/null 2>&1 || true
fi

log "✅ Xcode configuration fixed!"
echo ""
info "📋 Changes made:"
info "   • Removed Info.plist from Copy Bundle Resources"
info "   • Created StoryTV-Info.plist with proper configuration"
info "   • Updated INFOPLIST_FILE build setting"
info "   • Cleaned derived data"
echo ""
warn "⚠️  Next steps:"
warn "   1. Open Xcode project"
warn "   2. Clean build folder (Product → Clean Build Folder)"
warn "   3. Build and run (⌘R)"
echo ""
log "🚀 Project should now build without errors!"