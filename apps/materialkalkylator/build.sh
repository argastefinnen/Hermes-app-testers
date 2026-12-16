#!/usr/bin/env bash
# Simulator build of Materialkalkylator on a GitHub macOS runner.
# Run by scripts/build/ios.sh as the ios_build command, in the app checkout (src/).
# Output: build/Materialkalkylator.app (ios_app_path=build/Materialkalkylator.app)
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
command -v xcodegen >/dev/null || brew install -q xcodegen
cp "$HERE/project.yml" project.yml
xcodegen generate --spec project.yml
DD="${RUNNER_TEMP:-/tmp}/dd-mk"
# GENERATE_INFOPLIST_FILE sets the version keys from build settings: take them from the app's plist
PB=/usr/libexec/PlistBuddy
VER=$($PB -c 'Print :CFBundleShortVersionString' Resources/Info.plist)
BUILD=$($PB -c 'Print :CFBundleVersion' Resources/Info.plist)
xcodebuild -project Materialkalkylator.xcodeproj -scheme Materialkalkylator \
  -configuration Release -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath "$DD" ARCHS=arm64 ONLY_ACTIVE_ARCH=NO CODE_SIGNING_ALLOWED=NO \
  MARKETING_VERSION="$VER" CURRENT_PROJECT_VERSION="$BUILD" build
mkdir -p build
rm -rf build/Materialkalkylator.app
cp -R "$DD/Build/Products/Release-iphonesimulator/Materialkalkylator.app" build/
for k in CFBundleIdentifier CFBundleDisplayName CFBundleShortVersionString CFBundleVersion; do
  echo "$k: $($PB -c "Print :$k" build/Materialkalkylator.app/Info.plist 2>/dev/null || echo missing)"
done
