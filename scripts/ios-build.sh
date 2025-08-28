#!/bin/bash

# StoryTV.ai iOS Build Script
# Builds optimized bundle for iOS WebView integration
# Usage: ./scripts/ios-build.sh [--dev|--prod] [--analyze]

set -e  # Exit on any error

# Configuration
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_MODE="production"
ANALYZE_BUNDLE=false
TIMESTAMP=$(date '+%Y%m%d_%H%M%S')
LOG_FILE="$PROJECT_ROOT/logs/ios-build-$TIMESTAMP.log"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging function
log() {
    local level=$1
    shift
    local message="$@"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    
    case $level in
        "INFO")
            echo -e "${GREEN}[INFO]${NC} $message"
            ;;
        "WARN")
            echo -e "${YELLOW}[WARN]${NC} $message"
            ;;
        "ERROR")
            echo -e "${RED}[ERROR]${NC} $message"
            ;;
        "DEBUG")
            echo -e "${BLUE}[DEBUG]${NC} $message"
            ;;
    esac
    
    # Log to file
    mkdir -p "$PROJECT_ROOT/logs"
    echo "[$timestamp] [$level] $message" >> "$LOG_FILE"
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --dev)
            BUILD_MODE="development"
            shift
            ;;
        --prod)
            BUILD_MODE="production"
            shift
            ;;
        --analyze)
            ANALYZE_BUNDLE=true
            shift
            ;;
        -h|--help)
            echo "Usage: $0 [--dev|--prod] [--analyze]"
            echo "  --dev      Build in development mode"
            echo "  --prod     Build in production mode (default)"
            echo "  --analyze  Analyze bundle size after build"
            exit 0
            ;;
        *)
            log "ERROR" "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Ensure we're in the project root
cd "$PROJECT_ROOT"

log "INFO" "Starting iOS build process..."
log "INFO" "Build mode: $BUILD_MODE"
log "INFO" "Project root: $PROJECT_ROOT"
log "INFO" "Log file: $LOG_FILE"

# Check if required files exist
REQUIRED_FILES=(
    "tsconfig.ios.json"
    "webpack.ios.config.js"
    "package-ios.json"
    "src/types/index.ts"
)

for file in "${REQUIRED_FILES[@]}"; do
    if [[ ! -f "$file" ]]; then
        log "ERROR" "Required file not found: $file"
        exit 1
    fi
done

log "INFO" "All required files found ✓"

# Check Node.js version
NODE_VERSION=$(node --version | cut -d'v' -f2)
REQUIRED_NODE_VERSION="18.0.0"

if ! node -pe "require('semver').gte('$NODE_VERSION', '$REQUIRED_NODE_VERSION')" 2>/dev/null; then
    log "ERROR" "Node.js version $REQUIRED_NODE_VERSION or higher required. Current: v$NODE_VERSION"
    exit 1
fi

log "INFO" "Node.js version check passed ✓ (v$NODE_VERSION)"

# Install dependencies if needed
if [[ ! -d "node_modules" ]] || [[ "package-ios.json" -nt "node_modules" ]]; then
    log "INFO" "Installing dependencies..."
    npm install --production=false --no-audit --no-fund
    if [[ $? -ne 0 ]]; then
        log "ERROR" "Failed to install dependencies"
        exit 1
    fi
    log "INFO" "Dependencies installed ✓"
fi

# Clean previous builds
log "INFO" "Cleaning previous builds..."
rm -rf dist/ios dist/ios-ts dist/.tsbuildinfo-ios
mkdir -p dist/ios

# TypeScript type checking
log "INFO" "Running TypeScript type checking..."
if ! npx tsc --project tsconfig.ios.json --noEmit; then
    log "ERROR" "TypeScript type checking failed"
    exit 1
fi
log "INFO" "TypeScript type checking passed ✓"

# ESLint checking (if config exists)
if [[ -f ".eslintrc.ios.json" ]]; then
    log "INFO" "Running ESLint..."
    if ! npx eslint src/**/*.{ts,tsx} --config .eslintrc.ios.json; then
        log "WARN" "ESLint warnings found, but continuing build..."
    else
        log "INFO" "ESLint check passed ✓"
    fi
fi

# Build with Webpack
log "INFO" "Building iOS bundle with Webpack..."
log "DEBUG" "Using webpack config: webpack.ios.config.js"
log "DEBUG" "Build mode: $BUILD_MODE"

if [[ "$BUILD_MODE" == "development" ]]; then
    WEBPACK_MODE="development"
    WEBPACK_CMD="npx webpack --config webpack.ios.config.js --mode development"
else
    WEBPACK_MODE="production"
    WEBPACK_CMD="npx webpack --config webpack.ios.config.js --mode production"
fi

log "DEBUG" "Running: $WEBPACK_CMD"

if ! eval "$WEBPACK_CMD"; then
    log "ERROR" "Webpack build failed"
    exit 1
fi

log "INFO" "Webpack build completed ✓"

# Check build output
if [[ ! -f "dist/ios/index.html" ]]; then
    log "ERROR" "Build output not found: dist/ios/index.html"
    exit 1
fi

# Calculate bundle sizes
log "INFO" "Analyzing bundle sizes..."

# Main bundle size
MAIN_JS=$(find dist/ios -name "main.*.js" | head -n1)
if [[ -f "$MAIN_JS" ]]; then
    MAIN_SIZE=$(du -h "$MAIN_JS" | cut -f1)
    log "INFO" "Main bundle size: $MAIN_SIZE"
fi

# Vendor bundle size
VENDOR_JS=$(find dist/ios -name "vendors.*.js" | head -n1)
if [[ -f "$VENDOR_JS" ]]; then
    VENDOR_SIZE=$(du -h "$VENDOR_JS" | cut -f1)
    log "INFO" "Vendor bundle size: $VENDOR_SIZE"
fi

# Services bundle size
SERVICES_JS=$(find dist/ios -name "services.*.js" | head -n1)
if [[ -f "$SERVICES_JS" ]]; then
    SERVICES_SIZE=$(du -h "$SERVICES_JS" | cut -f1)
    log "INFO" "Services bundle size: $SERVICES_SIZE"
fi

# Total build size
TOTAL_SIZE=$(du -sh dist/ios | cut -f1)
log "INFO" "Total build size: $TOTAL_SIZE"

# Bundle size analysis
if [[ "$ANALYZE_BUNDLE" == true ]]; then
    log "INFO" "Running bundle analyzer..."
    if [[ -f "$MAIN_JS" ]]; then
        npx webpack-bundle-analyzer "$MAIN_JS" --mode static --report dist/ios/bundle-report.html --no-open
        log "INFO" "Bundle analysis report generated: dist/ios/bundle-report.html"
    fi
fi

# Copy iOS-specific assets
log "INFO" "Copying iOS-specific assets..."

# Create iOS assets directory structure
mkdir -p dist/ios/assets/icons
mkdir -p dist/ios/assets/splash

# Copy icons if they exist
if [[ -d "assets/icons" ]]; then
    cp -r assets/icons/* dist/ios/assets/icons/ 2>/dev/null || true
    log "INFO" "Icons copied ✓"
fi

# Copy splash screens if they exist
if [[ -d "assets/splash" ]]; then
    cp -r assets/splash/* dist/ios/assets/splash/ 2>/dev/null || true
    log "INFO" "Splash screens copied ✓"
fi

# Create iOS manifest
log "INFO" "Generating iOS-specific manifest..."
cat > dist/ios/ios-manifest.json << EOF
{
  "name": "StoryTV",
  "version": "1.0.0",
  "build": "$TIMESTAMP",
  "mode": "$BUILD_MODE",
  "bundles": {
    "main": "$(basename "$MAIN_JS" 2>/dev/null || echo "main.js")",
    "vendors": "$(basename "$VENDOR_JS" 2>/dev/null || echo "vendors.js")",
    "services": "$(basename "$SERVICES_JS" 2>/dev/null || echo "services.js")"
  },
  "sizes": {
    "main": "$MAIN_SIZE",
    "vendors": "$VENDOR_SIZE", 
    "services": "$SERVICES_SIZE",
    "total": "$TOTAL_SIZE"
  },
  "features": [
    "offline-support",
    "ios-bridge",
    "video-generation",
    "performance-optimization"
  ]
}
EOF

# Validate HTML output
log "INFO" "Validating HTML output..."
if ! grep -q "viewport" dist/ios/index.html; then
    log "WARN" "Viewport meta tag not found in HTML output"
fi

if ! grep -q "apple-mobile-web-app" dist/ios/index.html; then
    log "WARN" "iOS-specific meta tags not found in HTML output"
fi

# Create deployment archive
log "INFO" "Creating deployment archive..."
cd dist
tar -czf "storytv-ios-$BUILD_MODE-$TIMESTAMP.tar.gz" ios/
cd ..

ARCHIVE_SIZE=$(du -sh "dist/storytv-ios-$BUILD_MODE-$TIMESTAMP.tar.gz" | cut -f1)
log "INFO" "Deployment archive created: $ARCHIVE_SIZE"
log "INFO" "Archive location: dist/storytv-ios-$BUILD_MODE-$TIMESTAMP.tar.gz"

# Generate build summary
log "INFO" "Generating build summary..."
cat > "dist/ios/BUILD_SUMMARY.md" << EOF
# StoryTV.ai iOS Build Summary

**Build Date:** $(date)  
**Build Mode:** $BUILD_MODE  
**Build ID:** $TIMESTAMP  

## Bundle Sizes
- **Main Bundle:** $MAIN_SIZE  
- **Vendor Bundle:** $VENDOR_SIZE  
- **Services Bundle:** $SERVICES_SIZE  
- **Total Size:** $TOTAL_SIZE  

## Files Generated
- HTML: index.html
- JavaScript: main.*.js, vendors.*.js, services.*.js
- Assets: icons/, splash/
- Manifest: ios-manifest.json

## iOS Integration Features
✅ TypeScript with strict mode  
✅ iOS WebView compatibility (ES2018)  
✅ Service layer architecture  
✅ Performance optimization  
✅ Offline capabilities  
✅ Error handling with iOS logging  
✅ iOS bridge for native communication  

## Deployment Ready
Archive: storytv-ios-$BUILD_MODE-$TIMESTAMP.tar.gz  
Size: $ARCHIVE_SIZE  

## Next Steps
1. Extract archive in iOS Xcode project
2. Add WebView integration code
3. Test on iOS device/simulator
4. Deploy to App Store
EOF

# Success message
log "INFO" "🎉 iOS build completed successfully!"
log "INFO" "📦 Build output: dist/ios/"
log "INFO" "📋 Build summary: dist/ios/BUILD_SUMMARY.md"
log "INFO" "🗜️  Deployment archive: dist/storytv-ios-$BUILD_MODE-$TIMESTAMP.tar.gz"
log "INFO" "📄 Full log: $LOG_FILE"

# Performance recommendations
if [[ "$BUILD_MODE" == "production" ]]; then
    log "INFO" ""
    log "INFO" "🚀 Performance Recommendations:"
    log "INFO" "   • Test on physical iOS device"
    log "INFO" "   • Monitor memory usage with iOS instruments"
    log "INFO" "   • Verify video generation performance"
    log "INFO" "   • Test offline capabilities"
    log "INFO" "   • Validate iOS bridge communication"
fi

exit 0