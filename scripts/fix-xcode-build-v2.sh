#!/bin/bash

# Fix Xcode Build Error V2: Disable GENERATE_INFOPLIST_FILE
# The real issue is that Xcode is trying to auto-generate Info.plist while we provide custom ones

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
    echo -e "${GREEN}[XCODE-FIX-V2]${NC} $1"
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

log "🔧 Applying definitive fix for Info.plist conflict..."

# Check if project exists
if [[ ! -f "$PROJECT_FILE" ]]; then
    error "Xcode project file not found: $PROJECT_FILE"
    exit 1
fi

# Backup the current project file
log "💾 Creating backup of project.pbxproj..."
cp "$PROJECT_FILE" "$PROJECT_FILE.v2backup"

# The core issue: GENERATE_INFOPLIST_FILE = YES conflicts with custom Info.plist
# Solution: Disable auto-generation and specify our custom Info.plist

log "🎯 Disabling GENERATE_INFOPLIST_FILE and setting custom Info.plist..."

# Replace GENERATE_INFOPLIST_FILE = YES with NO and add INFOPLIST_FILE setting
sed -i '' '
    s/GENERATE_INFOPLIST_FILE = YES;/GENERATE_INFOPLIST_FILE = NO;/g
    /GENERATE_INFOPLIST_FILE = NO;/a\
				INFOPLIST_FILE = "StoryTV/StoryTV-Info.plist";
' "$PROJECT_FILE"

# Clean up any potential duplicates
log "🧹 Cleaning up duplicate INFOPLIST_FILE entries..."
awk '!seen[$0]++' "$PROJECT_FILE" > "$PROJECT_FILE.tmp" && mv "$PROJECT_FILE.tmp" "$PROJECT_FILE"

# Verify the Info.plist file exists
INFOPLIST_PATH="$PROJECT_DIR/StoryTV/StoryTV-Info.plist"
if [[ ! -f "$INFOPLIST_PATH" ]]; then
    log "📄 Creating StoryTV-Info.plist..."
    cat > "$INFOPLIST_PATH" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>$(DEVELOPMENT_LANGUAGE)</string>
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
    <key>LSRequiresIPhoneOS</key>
    <true/>
    <key>UIApplicationSceneManifest</key>
    <dict>
        <key>UIApplicationSupportsMultipleScenes</key>
        <false/>
        <key>UISceneConfigurations</key>
        <dict>
            <key>UIWindowSceneSessionRoleApplication</key>
            <array>
                <dict>
                    <key>UISceneConfigurationName</key>
                    <string>Default Configuration</string>
                    <key>UISceneDelegateClassName</key>
                    <string>$(PRODUCT_MODULE_NAME).SceneDelegate</string>
                </dict>
            </array>
        </dict>
    </dict>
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
    <key>NSCameraUsageDescription</key>
    <string>StoryTV needs camera access to create videos from photos</string>
    <key>NSPhotoLibraryUsageDescription</key>
    <string>StoryTV needs photo library access to use your images in videos</string>
    <key>NSMicrophoneUsageDescription</key>
    <string>StoryTV needs microphone access for video recording</string>
    <key>NSAppTransportSecurity</key>
    <dict>
        <key>NSAllowsArbitraryLoads</key>
        <true/>
    </dict>
    <key>LSSupportsOpeningDocumentsInPlace</key>
    <true/>
</dict>
</plist>
EOF
fi

# Remove the old Info.plist if it exists to avoid confusion
OLD_INFOPLIST="$PROJECT_DIR/StoryTV/Info.plist"
if [[ -f "$OLD_INFOPLIST" ]]; then
    log "🗑️ Removing old Info.plist to prevent conflicts..."
    mv "$OLD_INFOPLIST" "$OLD_INFOPLIST.old"
fi

# Clean derived data completely
log "🧽 Cleaning all derived data..."
rm -rf ~/Library/Developer/Xcode/DerivedData/StoryTV-*

# Also clean the project's build folder
cd "$PROJECT_DIR"
if command -v xcrun >/dev/null 2>&1; then
    log "🧹 Deep cleaning with xcodebuild..."
    xcrun xcodebuild clean -project StoryTV.xcodeproj -alltargets >/dev/null 2>&1 || true
fi

log "✅ Definitive fix applied!"
echo ""
info "📋 Changes made:"
info "   • GENERATE_INFOPLIST_FILE = YES → NO (all targets)"
info "   • Added INFOPLIST_FILE = StoryTV/StoryTV-Info.plist"
info "   • Created proper StoryTV-Info.plist with all permissions"
info "   • Removed old Info.plist to prevent conflicts"
info "   • Cleaned all derived data and build artifacts"
echo ""
warn "⚠️ Important next steps:"
warn "   1. Quit Xcode completely if it's open"
warn "   2. Open Xcode project fresh"
warn "   3. Product → Clean Build Folder (⌘⇧K)"
warn "   4. Build and run (⌘R)"
echo ""
log "🚀 This should permanently resolve the duplicate Info.plist error!"