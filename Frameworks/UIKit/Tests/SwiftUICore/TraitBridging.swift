import Foundation
import MachO
import UIKit

// UITraitBridgedEnvironmentKey, over a trait of the program's own, in a program that has UIKit and no SwiftUI.
// The protocol refines SwiftUICore's EnvironmentKey, so what conforms to it is linked to that library, which the
// SDK lets only the system's frameworks do: Scripts/test-uikit-headers.sh links this as one of them, and runs it
// over the system's UIKit, which checks the expectations, then over this repository's.
// Frameworks/SwiftUI/Tests/BridgedTrait.swift is the same by way of SwiftUI, as a program does it.

private var failures = 0
private func check(_ isTrue: Bool, _ what: String) {
    if !isTrue { failures += 1; print("FAIL: \(what)") }
}

private struct TideTrait: UITraitDefinition {
    static let defaultValue = 2.5
}

private struct TideKey: UITraitBridgedEnvironmentKey {
    static let defaultValue = 2.5
    static func read(from traitCollection: UITraitCollection) -> Double { traitCollection[TideTrait.self] }
    static func write(to mutableTraits: inout any UIMutableTraits, value: Double) { mutableTraits[TideTrait.self] = value }
}

/// Writes a value and reads it back knowing only that the key is bridged, which goes through the protocol's
/// requirements.
private func written<K: UITraitBridgedEnvironmentKey>(_ key: K.Type, _ value: K.Value, to traits: UITraitCollection) -> UITraitCollection {
    traits.modifyingTraits { K.write(to: &$0, value: value) }
}

private func read<K: UITraitBridgedEnvironmentKey>(_ key: K.Type, from traits: UITraitCollection) -> K.Value {
    K.read(from: traits)
}

MainActor.assumeIsolated {
    let plain = UITraitCollection()
    check(read(TideKey.self, from: plain) == TideKey.defaultValue, "a collection without the trait gives the key its default")
    let high = written(TideKey.self, 6, to: plain)
    check(high[TideTrait.self] == 6, "the key writes the trait: \(high[TideTrait.self])")
    check(read(TideKey.self, from: high) == 6, "and reads it: \(read(TideKey.self, from: high))")
    check(read(TideKey.self, from: plain) == 2.5, "the collection it started from is as it was")
    check(high.changedTraits(from: plain).contains { $0 == TideTrait.self }, "the trait is among those that differ")

    let view = UIView()
    var overrides: any UIMutableTraits = view.traitOverrides
    TideKey.write(to: &overrides, value: 4)
    if let overrides = overrides as? UITraitOverrides { view.traitOverrides = overrides }
    view.updateTraitsIfNeeded()
    check(read(TideKey.self, from: view.traitCollection) == 4, "a view's overrides take the key's value: \(view.traitCollection[TideTrait.self])")

    // A key of any type is found to be bridged at run time, and one that only a trait is is not.
    let types: [Any.Type] = [TideKey.self, TideTrait.self]
    check(types.map { $0 is any UITraitBridgedEnvironmentKey.Type } == [true, false], "the conformance is found at run time")

    // The library the protocol under it is in.
    let images = (0 ..< _dyld_image_count()).map { (String(cString: _dyld_get_image_name($0)) as NSString).lastPathComponent }
    check(images.contains("SwiftUICore"), "SwiftUICore is loaded with UIKit")
}

if failures == 0 { print("ok") }
exit(failures == 0 ? 0 : 1)
