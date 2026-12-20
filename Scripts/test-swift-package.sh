#!/bin/bash
# Exercises the public products through a versioned dependency in another package.
set -eu
cd "$(dirname "$0")/.."

work=$(mktemp -d "${TMPDIR:-/tmp}/frameworks-package.XXXXXX")
trap 'rm -rf "$work"' EXIT
revision=$(git rev-parse HEAD)
git clone --quiet --shared --no-checkout "$PWD" "$work/frameworks"
# A local tag exercises release resolution without publishing a release.
git -C "$work/frameworks" tag 999.0.0 "$revision"
mkdir -p "$work/consumer/Sources"
cat > "$work/consumer/Package.swift" <<MANIFEST
// swift-tools-version: 6.1
import PackageDescription
let package = Package(
    name: "Consumer",
    platforms: [.macOS(.v15)],
    dependencies: [.package(url: "file://$work/frameworks", exact: "999.0.0")],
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

let view = UIView(frame: .zero)
precondition(view.frame == .zero)
let _ = NSView.self
let _ = CWInterface.self
let _ = WiFiBackend.self
let _ = CABasicAnimation.self
let _ = CBUUID.self
let _ = MIDIClientRef.self
let _ = WiFiManagerClientRef.self
print("Swift package products are usable")
SWIFT
swift run --package-path "$work/consumer"

# The trait-disabled product needs no Objective-C implementation.
swift build --product CoreWLAN --disable-default-traits
