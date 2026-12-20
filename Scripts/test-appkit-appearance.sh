#!/bin/bash
# Validate the Objective-C AppKit appearance interface against SDK clients.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-macos15.0
sdk=$(darwin_sdk macosx)
out=.build/appkit-appearance-tests
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/AppKit.framework/AppKit \
    Scripts/build-implemented-framework.sh AppKit "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" -fobjc-arc \
    -c Frameworks/AppKit/Tests/AppearanceABI.m -o "$out/AppearanceABI.o"
darwin_clang macosx -target "$target" -isysroot "$sdk" "$out/AppearanceABI.o" \
    -framework AppKit -framework Foundation -o "$out/AppearanceSDK"
"$out/AppearanceSDK"
darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" "$out/AppearanceABI.o" \
    -framework AppKit -framework Foundation -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/AppearanceABI"
"$out/AppearanceABI"

# A bundled app and an unbundled executable have different resource lookup
# behavior for missing named appearance files.
for executable in AppearanceSDK AppearanceABI; do
    bundle="$out/$executable.app"
    mkdir -p "$bundle/Contents/MacOS"
    cp "$out/$executable" "$bundle/Contents/MacOS/$executable"
    cat > "$bundle/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key><string>$executable</string>
    <key>CFBundleIdentifier</key><string>org.tunki.tests.$executable</string>
    <key>CFBundlePackageType</key><string>APPL</string>
</dict>
</plist>
PLIST
    "$bundle/Contents/MacOS/$executable"
done
