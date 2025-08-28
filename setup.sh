#!/bin/bash

# StoryTV.ai iOS Project Setup Script
# Initializes the iOS development environment

set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_ROOT"

echo "🚀 Setting up StoryTV.ai iOS project..."
echo "📁 Project location: $PROJECT_ROOT"

# Check Node.js version
if ! command -v node &> /dev/null; then
    echo "❌ Node.js is required but not installed"
    echo "   Please install Node.js 18+ from https://nodejs.org"
    exit 1
fi

NODE_VERSION=$(node --version | cut -d'v' -f2)
echo "✅ Node.js version: v$NODE_VERSION"

# Install dependencies
echo "📦 Installing dependencies..."
npm install

# Make scripts executable
chmod +x scripts/ios-build.sh

# Create required directories
mkdir -p dist
mkdir -p logs
mkdir -p xcode

# Run initial type check
echo "🔍 Running TypeScript type check..."
npm run type-check

echo ""
echo "✅ Setup complete!"
echo ""
echo "🎯 Next Steps:"
echo "   1. Build iOS bundle:     npm run build"
echo "   2. Development build:    npm run build:dev"  
echo "   3. Watch for changes:    npm run watch"
echo "   4. Deploy production:    npm run deploy"
echo ""
echo "📱 For Xcode integration, see: iOS-Integration-Guide.md"
echo "📄 Project documentation: README.md"