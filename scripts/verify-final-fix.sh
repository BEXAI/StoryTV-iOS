#!/bin/bash

# Final Verification: Info.plist Duplicate Error Fix
# Confirms that the build configuration is now correct

PROJECT_DIR="/Users/nathaniel/Desktop/StoryTV-iOS/xcode"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}🔍 Final verification of Xcode build fix...${NC}"
echo ""

# Check 1: GENERATE_INFOPLIST_FILE should be NO
if grep -q "GENERATE_INFOPLIST_FILE = NO" "$PROJECT_DIR/StoryTV.xcodeproj/project.pbxproj"; then
    echo -e "${GREEN}✅ GENERATE_INFOPLIST_FILE = NO (correct)${NC}"
else
    echo -e "${RED}❌ GENERATE_INFOPLIST_FILE still set to YES${NC}"
fi

# Check 2: INFOPLIST_FILE should point to our custom plist
if grep -q 'INFOPLIST_FILE = "StoryTV/StoryTV-Info.plist"' "$PROJECT_DIR/StoryTV.xcodeproj/project.pbxproj"; then
    echo -e "${GREEN}✅ INFOPLIST_FILE points to custom plist${NC}"
else
    echo -e "${RED}❌ INFOPLIST_FILE not configured correctly${NC}"
fi

# Check 3: StoryTV-Info.plist should exist
if [[ -f "$PROJECT_DIR/StoryTV/StoryTV-Info.plist" ]]; then
    echo -e "${GREEN}✅ StoryTV-Info.plist exists${NC}"
else
    echo -e "${RED}❌ StoryTV-Info.plist missing${NC}"
fi

# Check 4: Old Info.plist should be renamed/moved
if [[ -f "$PROJECT_DIR/StoryTV/Info.plist.old" ]]; then
    echo -e "${GREEN}✅ Old Info.plist moved to .old${NC}"
elif [[ ! -f "$PROJECT_DIR/StoryTV/Info.plist" ]]; then
    echo -e "${GREEN}✅ No conflicting Info.plist files${NC}"
else
    echo -e "${YELLOW}⚠️ Old Info.plist still present${NC}"
fi

# Check 5: Derived data should be clean
if [[ ! -d ~/Library/Developer/Xcode/DerivedData/StoryTV-* ]]; then
    echo -e "${GREEN}✅ Derived data cleaned${NC}"
else
    echo -e "${YELLOW}⚠️ Some derived data remains (will be rebuilt)${NC}"
fi

# Check 6: All required files for iOS app
echo ""
echo -e "${BLUE}📱 iOS App Components:${NC}"

if [[ -f "$PROJECT_DIR/StoryTV/WebViewController.swift" ]]; then
    echo -e "${GREEN}✅ WebViewController.swift (iOS bridge)${NC}"
else
    echo -e "${RED}❌ WebViewController.swift missing${NC}"
fi

if [[ -f "$PROJECT_DIR/StoryTV/StoryTVApp.swift" ]]; then
    echo -e "${GREEN}✅ StoryTVApp.swift (SwiftUI entry point)${NC}"
else
    echo -e "${RED}❌ StoryTVApp.swift missing${NC}"
fi

if [[ -d "$PROJECT_DIR/StoryTV/WebApp" ]]; then
    WEB_FILES=$(find "$PROJECT_DIR/StoryTV/WebApp" -name "*.html" -o -name "*.js" | wc -l)
    echo -e "${GREEN}✅ WebApp directory with $WEB_FILES files${NC}"
else
    echo -e "${RED}❌ WebApp directory missing${NC}"
fi

echo ""
echo -e "${BLUE}🎯 Ready to Test:${NC}"
echo "1. Quit Xcode if it's currently open"
echo "2. Open: open $PROJECT_DIR/StoryTV.xcodeproj"
echo "3. Clean Build Folder: Product → Clean Build Folder (⌘⇧K)"
echo "4. Select iPhone Simulator"
echo "5. Build and Run: ⌘R"
echo ""
echo -e "${GREEN}Expected Result: App builds successfully without duplicate Info.plist errors!${NC}"