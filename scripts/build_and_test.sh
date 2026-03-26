#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PROJECT_FILE="$PROJECT_DIR/StocksMoneyBaseApp.xcodeproj"
SCHEME="StocksMoneyBaseApp"

echo "=============================="
echo " StocksMoneyBaseApp Build & Test"
echo "=============================="

# ── 1. Clear SPM package caches ──────────────────────────────────
echo ""
echo "▸ Clearing SPM package caches…"

# Global SPM cache
if [ -d "$HOME/Library/Caches/org.swift.swiftpm" ]; then
    rm -rf "$HOME/Library/Caches/org.swift.swiftpm"
    echo "  ✓ Removed global SPM cache"
fi

# Xcode derived data for this project
if [ -d "$HOME/Library/Developer/Xcode/DerivedData" ]; then
    # Remove only derived data folders that match our project
    find "$HOME/Library/Developer/Xcode/DerivedData" -maxdepth 1 -name "StocksMoneyBaseApp-*" -exec rm -rf {} + 2>/dev/null || true
    echo "  ✓ Removed project derived data"
fi

# Resolve packages fresh
echo ""
echo "▸ Resolving SPM packages from scratch…"
xcodebuild -project "$PROJECT_FILE" \
    -scheme "$SCHEME" \
    -resolvePackageDependencies 2>&1 | tail -5
echo "  ✓ Packages resolved"

# ── 2. Ensure Secrets.xcconfig exists ────────────────────────────
SECRETS_FILE="$PROJECT_DIR/Config/Secrets.xcconfig"
if [ ! -f "$SECRETS_FILE" ]; then
    echo ""
    echo "▸ Creating Config/Secrets.xcconfig from template…"
    cp "$PROJECT_DIR/Config/Secrets.example.xcconfig" "$SECRETS_FILE"
    echo "  ⚠ Secrets.xcconfig created with placeholder key."
    echo "    Replace YOUR_RAPIDAPI_KEY with your real key for API calls."
fi

# ── 3. Build ─────────────────────────────────────────────────────
echo ""
echo "▸ Building project (iOS Simulator)…"
DESTINATION="platform=iOS Simulator,name=iPhone 16,OS=latest"

xcodebuild build \
    -project "$PROJECT_FILE" \
    -scheme "$SCHEME" \
    -destination "$DESTINATION" \
    -quiet \
    2>&1

echo "  ✓ Build succeeded"

# ── 4. Run all tests (app + packages) ───────────────────────────
echo ""
echo "▸ Running tests…"
xcodebuild test \
    -project "$PROJECT_FILE" \
    -scheme "$SCHEME" \
    -destination "$DESTINATION" \
    -quiet \
    2>&1

echo "  ✓ All tests passed"

# ── 5. Run individual package tests ─────────────────────────────
echo ""
echo "▸ Running package-level tests…"

PACKAGES=("Core" "Networking" "StocksListFeature" "StockDetailFeature" "Navigation")

for pkg in "${PACKAGES[@]}"; do
    PKG_DIR="$PROJECT_DIR/Packages/$pkg"
    if [ -d "$PKG_DIR" ]; then
        echo "  ▸ Testing $pkg…"
        cd "$PKG_DIR"
        swift test --quiet 2>&1 || {
            echo "  ✗ $pkg tests failed"
            exit 1
        }
        echo "    ✓ $pkg tests passed"
    fi
done

cd "$PROJECT_DIR"

echo ""
echo "=============================="
echo " All builds and tests passed!"
echo "=============================="
