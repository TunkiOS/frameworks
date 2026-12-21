#!/bin/bash
# Exercises the public products through a dependency from another package.
set -eu
cd "$(dirname "$0")/.."

work=$(mktemp -d "${TMPDIR:-/tmp}/frameworks-package.XXXXXX")
trap 'rm -rf "$work"' EXIT
revision=$(git rev-parse HEAD)
git clone --quiet --shared --no-checkout "$PWD" "$work/frameworks"
# The package depends on engine packages that are still tracked by branch, so a
# release version could not resolve them; the exact commit is requested instead.
mkdir -p "$work/consumer/Sources" "$work/consumer/UIKitSources"
cat > "$work/consumer/Package.swift" <<MANIFEST
// swift-tools-version: 6.1
import PackageDescription
let package = Package(
    name: "Consumer",
    platforms: [.macOS(.v15), .iOS(.v18)],
    dependencies: [.package(url: "file://$work/frameworks", revision: "$revision")],
    targets: [.executableTarget(
        name: "Consumer",
        dependencies: [
            .product(name: "AppKit", package: "frameworks"),
            .product(name: "CoreBluetooth", package: "frameworks"),
            .product(name: "CoreMIDI", package: "frameworks"),
            .product(name: "CoreWLAN", package: "frameworks"),
            .product(name: "MobileWiFi", package: "frameworks"),
            .product(name: "QuartzCore", package: "frameworks"),
            .product(name: "UIKit", package: "frameworks"),
        ],
        path: "Sources"
    ), .executableTarget(
        name: "UIKitConsumer",
        dependencies: [.product(name: "UIKit", package: "frameworks")],
        path: "UIKitSources"
    )]
)
MANIFEST
cat > "$work/consumer/Sources/main.swift" <<'SWIFT'
import AppKitKit
import CoreBluetoothKit
import CoreMIDIKit
import CoreWLANKit
import MobileWiFiKit
import QuartzCoreKit
import UIKitKit

let span = Autoresizing.resize(leading: 0, length: 10, trailing: 0, by: 5,
                               leadingFlexible: false, lengthFlexible: true, trailingFlexible: false)
precondition(span.start == 0 && span.length == 15)
let _ = NSView.self
let _ = CWInterface.self
let _ = WiFiBackend.self
let _ = CABasicAnimation.self
let _ = CBUUID.self
let _ = MIDIClientRef.self
let _ = WiFiManagerClientRef.self
print("Swift package products are usable")
SWIFT
cat > "$work/consumer/UIKitSources/main.swift" <<'SWIFT'
import UIKitKit

let view = UIView(frame: .zero)
precondition(view.frame == .zero)
SWIFT
swift run --package-path "$work/consumer" Consumer

# UIKit's Objective-C interface is available on iOS and Catalyst.
swift build --package-path "$work/consumer" \
    --triple arm64-apple-ios18.0-simulator --sdk "$(xcrun --sdk iphonesimulator --show-sdk-path)" \
    --product UIKitConsumer

# The trait-disabled product needs no Objective-C implementation.
swift build --product CoreWLAN --disable-default-traits
