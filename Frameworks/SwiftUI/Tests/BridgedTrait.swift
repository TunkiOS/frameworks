import Foundation
import MachO
import SwiftUI
import UIKit

// A program built against the SDK, as an app is, with a trait of its own, an environment key of its own and
// UITraitBridgedEnvironmentKey between them, as Apple's documentation of the protocol lays them out
// (https://developer.apple.com/documentation/swiftui/uitraitbridgedenvironmentkey).
// Scripts/test-swiftuicore.sh runs it on Mac Catalyst with the system's SwiftUI first, which checks the
// expectations, then with this repository's under the system's UIKit. Given a directory, it also checks
// that SwiftUI is the one there.

var failures = 0
func check(_ isTrue: Bool, _ what: String) {
    if !isTrue { failures += 1; print("FAIL: \(what)") }
}

struct SeasonTrait: UITraitDefinition {
    static let defaultValue = "spring"
}

extension UITraitCollection {
    var season: String { self[SeasonTrait.self] }
}

extension UIMutableTraits {
    var season: String {
        get { self[SeasonTrait.self] }
        set { self[SeasonTrait.self] = newValue }
    }
}

struct SeasonKey: EnvironmentKey {
    static let defaultValue = "spring"
}

extension SeasonKey: UITraitBridgedEnvironmentKey {
    static func read(from traitCollection: UITraitCollection) -> String { traitCollection.season }
    static func write(to mutableTraits: inout any UIMutableTraits, value: String) { mutableTraits.season = value }
}

extension EnvironmentValues {
    var season: String {
        get { self[SeasonKey.self] }
        set { self[SeasonKey.self] = newValue }
    }
}

/// Reads and writes a key's trait knowing no more than that the key is bridged.
func roundTrip<K: UITraitBridgedEnvironmentKey>(_ key: K.Type, _ value: K.Value, in traits: UITraitCollection) -> (K.Value, UITraitCollection) {
    let written = traits.modifyingTraits { K.write(to: &$0, value: value) }
    return (K.read(from: written), written)
}

/// What the views below were given.
@MainActor final class Record {
    var seasons: [String] = []
}

/// A SwiftUI view that reads the key.
struct Season: View {
    let record: Record
    @Environment(\.season) private var season

    var body: some View {
        record.seasons.append(season)
        return Text(season)
    }
}

/// A UIKit view, hosted in SwiftUI, that reads the trait.
struct SeasonLabel: UIViewRepresentable {
    let record: Record

    func makeUIView(context: Context) -> UILabel { UILabel() }
    func updateUIView(_ view: UILabel, context: Context) {
        view.updateTraitsIfNeeded()
        record.seasons.append(view.traitCollection.season)
    }
}

MainActor.assumeIsolated {
    // The key by the traits.
    let plain = UITraitCollection()
    check(SeasonKey.read(from: plain) == "spring", "a collection without the trait gives its default")
    let (value, autumn) = roundTrip(SeasonKey.self, "autumn", in: plain)
    check(value == "autumn", "what the key writes is what it reads: \(value)")
    check(autumn.season == "autumn", "and the trait's value: \(autumn.season)")
    check(plain.season == "spring", "the collection it started from is as it was")
    check((SeasonKey.self as Any.Type) is any UITraitBridgedEnvironmentKey.Type, "the key is seen to conform at run time")

    // The key by the environment.
    var environment = EnvironmentValues()
    check(environment.season == "spring", "an environment without the key gives its default: \(environment.season)")
    environment.season = "winter"
    check(environment.season == "winter", "the environment keeps what is written: \(environment.season)")
    environment[SeasonKey.self] = "summer"
    check(environment[SeasonKey.self] == "summer", "by the key itself too: \(environment[SeasonKey.self])")

    // From the traits to the environment: a SwiftUI view in a hosting view whose traits have the season.
    let size = CGSize(width: 400, height: 400)
    let read = Record()
    let controller = UIHostingController(rootView: Season(record: read))
    controller.loadViewIfNeeded()
    controller.traitOverrides.season = "monsoon"
    controller.view.updateTraitsIfNeeded()
    _ = controller.sizeThatFits(in: size)
    check(read.seasons.last == "monsoon", "a view reads the trait of the view it is hosted in: \(read.seasons)")

    // From the environment to the traits: a UIKit view under a SwiftUI view that sets the season.
    let written = Record()
    let outer = UIHostingController(rootView: SeasonLabel(record: written).environment(\.season, "harvest"))
    _ = outer.sizeThatFits(in: size)
    outer.view.frame = CGRect(origin: .zero, size: size)
    outer.view.setNeedsLayout()
    outer.view.layoutIfNeeded()
    check(written.seasons.last == "harvest", "a hosted UIKit view has the trait of the environment: \(written.seasons)")
}

if CommandLine.arguments.count > 1 {
    let paths = (0 ..< _dyld_image_count()).map { String(cString: _dyld_get_image_name($0)) }
    let loaded = paths.filter { ($0 as NSString).lastPathComponent == "SwiftUI" }
    check(loaded.count == 1 && loaded[0].hasPrefix(CommandLine.arguments[1]), "SwiftUI is the one built here: \(loaded)")
}
if failures == 0 { print("ok") }
exit(failures == 0 ? 0 : 1)
