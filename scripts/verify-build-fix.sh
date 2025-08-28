#!/bin/bash

# Verify Xcode Build Fix
# Tests that the Info.plist duplicate issue has been resolved

PROJECT_DIR="/Users/nathaniel/Desktop/StoryTV-iOS/xcode"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "🔍 Verifying Xcode build fix..."
echo ""

# Check if backup exists
if [[ -f "$PROJECT_DIR/StoryTV.xcodeproj/project.pbxproj.backup" ]]; then
    echo -e "${GREEN}✅ Backup created successfully${NC}"
else
    echo -e "${RED}❌ No backup found${NC}"
fi

# Check if new Info.plist exists
if [[ -f "$PROJECT_DIR/StoryTV/StoryTV-Info.plist" ]]; then
    echo -e "${GREEN}✅ StoryTV-Info.plist created${NC}"
else
    echo -e "${RED}❌ StoryTV-Info.plist missing${NC}"
fi

# Check build settings
if grep -q "StoryTV-Info.plist" "$PROJECT_DIR/StoryTV.xcodeproj/project.pbxproj"; then
    echo -e "${GREEN}✅ Build settings updated${NC}"
else
    echo -e "${YELLOW}⚠️ Build settings may need manual verification${NC}"
fi

# Check that derived data was cleaned
if [[ ! -d ~/Library/Developer/Xcode/DerivedData/StoryTV-* ]]; then
    echo -e "${GREEN}✅ Derived data cleaned${NC}"
else
    echo -e "${YELLOW}⚠️ Some derived data may remain${NC}"
fi

echo ""
echo "🎯 Ready to test in Xcode:"
echo "1. open /Users/nathaniel/Desktop/StoryTV-iOS/xcode/StoryTV.xcodeproj"
echo "2. Product → Clean Build Folder (⌘⇧K)"
echo "3. Build and Run (⌘R)"
echo ""
echo "Expected result: App builds successfully without duplicate Info.plist errors"