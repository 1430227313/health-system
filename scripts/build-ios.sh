#!/usr/bin/env bash
# iOS build script (macOS + Xcode required)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

cd "$PROJECT_ROOT"

echo ">> flutter pub get"
flutter pub get

if [[ ! -d ios ]]; then
  echo ">> flutter create ."
  flutter create .
fi

echo ">> cd ios && pod install"
(cd ios && pod install)

echo ">> flutter build ios --release"
flutter build ios --release

DIST_DIR="$PROJECT_ROOT/dist/ios-release"
mkdir -p "$DIST_DIR"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"

echo ""
echo "========================================"
echo " iOS build completed"
echo "========================================"
echo "Next steps on macOS:"
echo "  1. open ios/Runner.xcworkspace"
echo "  2. Product -> Archive"
echo "  3. Export IPA or upload to App Store Connect"
echo ""
echo "Build output: build/ios/iphoneos/Runner.app"
echo "Archive guide saved to: $DIST_DIR/build-notes-$TIMESTAMP.txt"

cat > "$DIST_DIR/build-notes-$TIMESTAMP.txt" <<EOF
Health System iOS Build Notes
Generated: $TIMESTAMP

1. Open Xcode workspace:
   open ios/Runner.xcworkspace

2. Select a real device or Any iOS Device (arm64)

3. Configure Signing & Capabilities (Team + Bundle ID)

4. Product -> Archive -> Distribute App -> export IPA

Flutter build folder:
  $PROJECT_ROOT/build/ios/iphoneos/
EOF
