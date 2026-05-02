#!/bin/bash
# ABIDANT Flutter App - Build Quick Start Script
# This script automates the build preparation process

echo "╔════════════════════════════════════════════════════════════╗"
echo "║  🚀 ABIDANT Flutter App - Build Quick Start                ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Step 1: Check Flutter Installation
echo -e "${BLUE}[1/6]${NC} Checking Flutter Installation..."
if ! command -v flutter &> /dev/null; then
    echo -e "${YELLOW}⚠️  Flutter not found. Please install Flutter from https://flutter.dev${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Flutter installed${NC}"
flutter --version
echo ""

# Step 2: Check Backend Server
echo -e "${BLUE}[2/6]${NC} Checking Backend Server..."
read -p "Is your backend server running on port 5000? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}⚠️  Please start the backend server:${NC}"
    echo "   cd abident_backend/abidant-backend"
    echo "   npm install"
    echo "   npm start"
    read -p "Press enter when backend is running..."
fi
echo -e "${GREEN}✓ Backend check complete${NC}"
echo ""

# Step 3: Clean and Get Dependencies
echo -e "${BLUE}[3/6]${NC} Cleaning and Getting Dependencies..."
cd "$(dirname "$0")"
flutter clean
flutter pub get
echo -e "${GREEN}✓ Dependencies installed${NC}"
echo ""

# Step 4: Analyze Code
echo -e "${BLUE}[4/6]${NC} Analyzing Code..."
if flutter analyze; then
    echo -e "${GREEN}✓ No errors found${NC}"
else
    echo -e "${YELLOW}⚠️  Some issues found in code analysis${NC}"
fi
echo ""

# Step 5: Select Build Target
echo -e "${BLUE}[5/6]${NC} Select Build Target:"
echo "  1) Run in Debug Mode (fastest for testing)"
echo "  2) Build Android APK (for testing on real device)"
echo "  3) Build Android App Bundle (for Play Store)"
echo "  4) Build Web"
echo "  5) Skip build"
read -p "Select option (1-5): " build_choice

case $build_choice in
    1)
        echo -e "${BLUE}Running app in debug mode...${NC}"
        flutter run
        ;;
    2)
        echo -e "${BLUE}Building Android APK...${NC}"
        flutter build apk --release
        echo -e "${GREEN}✓ APK built: build/app/outputs/flutter-apk/app-release.apk${NC}"
        ;;
    3)
        echo -e "${BLUE}Building Android App Bundle...${NC}"
        flutter build appbundle --release
        echo -e "${GREEN}✓ AAB built: build/app/outputs/bundle/release/app-release.aab${NC}"
        ;;
    4)
        echo -e "${BLUE}Building Web...${NC}"
        flutter build web --release
        echo -e "${GREEN}✓ Web build complete: build/web/${NC}"
        ;;
    5)
        echo -e "${YELLOW}Skipping build${NC}"
        ;;
    *)
        echo -e "${YELLOW}Invalid option${NC}"
        ;;
esac
echo ""

# Step 6: Summary
echo -e "${BLUE}[6/6]${NC} Build Summary"
echo "╔════════════════════════════════════════════════════════════╗"
echo -e "${GREEN}✓ Environment setup complete!${NC}"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
echo "📱 Current Configuration:"
flutter pub get 2>/dev/null && echo "   Backend: See console output for app configuration"
echo ""
echo "📝 Next Steps:"
echo "   1. Review: cat ENVIRONMENT_SETUP.md"
echo "   2. Build:  cat BUILD_GUIDE.md"
echo "   3. Run:    flutter run"
echo ""
echo "💡 Quick Commands:"
echo "   flutter run              # Run in debug mode"
echo "   flutter build apk        # Build APK"
echo "   flutter build appbundle  # Build for Play Store"
echo "   flutter build web        # Build for web"
echo "   flutter analyze          # Check code quality"
echo ""
echo "🔗 Resources:"
echo "   Flutter Docs: https://flutter.dev/docs"
echo "   Backend Logs: npm start (in backend folder)"
echo ""
