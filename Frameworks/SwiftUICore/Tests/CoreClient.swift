import Foundation
import MachO
import SwiftUICore

// A program linked to SwiftUICore and to nothing over it, as UIKit is on the
// system. It starts with neither SwiftUI nor UIKit nor AppKit loaded, and uses
// texts, colors and environment keys so. On Mac Catalyst making an environment
// then loads SwiftUI, which has the environment's defaults.
// Scripts/test-swiftuicore.sh runs it with the system's SwiftUICore too, which
// does the same on Mac Catalyst 27.0. On macOS 27.0 the system's makes an
// environment without SwiftUI; this repository's loads it there as well, which
// is not checked.

struct Level: EnvironmentKey {
    static var defaultValue: Int { 1 }
}

var failures = 0
func check(_ isTrue: Bool, _ what: String) {
    if !isTrue { failures += 1; print("FAIL: \(what)") }
}

/// The images of the process that belong to one of the frameworks.
func loaded(_ names: Set<String>) -> [String] {
    (0 ..< _dyld_image_count()).compactMap { index in
        let path = String(cString: _dyld_get_image_name(index))
        return names.contains((path as NSString).lastPathComponent) ? path : nil
    }
}

let over: Set = ["SwiftUI", "UIKit", "UIKitCore", "AppKit"]
check(loaded(over).isEmpty, "nothing over SwiftUICore is loaded at the start: \(loaded(over))")
check(Text("a") == Text("a"), "equal texts are equal")
check(Color.red != Color.blue, "two colors differ")
check(Level.defaultValue == 1, "a key has its default value")
check(loaded(over).isEmpty, "nor for a text, a color or a key: \(loaded(over))")

var values = EnvironmentValues()
values[Level.self] = 3
check(values[Level.self] == 3, "a value set for a key is kept")
#if targetEnvironment(macCatalyst)
check(loaded(["SwiftUI"]).count == 1, "an environment loads SwiftUI: \(loaded(["SwiftUI"]))")
#endif
let core = loaded(["SwiftUICore"])
check(core.count == 1, "one SwiftUICore is loaded: \(core)")
if CommandLine.arguments.count > 1 {
    let directory = CommandLine.arguments[1]
    check((core + loaded(["SwiftUI"])).allSatisfy { $0.hasPrefix(directory) }, "both are the ones built here: \(core + loaded(["SwiftUI"]))")

    // A text's encapsulation is looked up, not linked: there is one, and a name for its attribute, where the process
    // has the class, which is private to the system and neither kit's to load.
    typealias Lookup = @convention(c) () -> Unmanaged<AnyObject>?
    let exists = NSClassFromString("NSTextEncapsulation") != nil
    let handle = dlopen(core.first, RTLD_NOLOAD)
    let found = ["_SwiftUIMakeTextEncapsulation", "_SwiftUITextEncapsulationAttributeName"].map { (name: String) -> Bool in
        guard let address = dlsym(handle, name) else { return !exists }
        return unsafeBitCast(address, to: Lookup.self)() != nil
    }
    check(found == [exists, exists], "the encapsulation is found where it exists (\(exists)): \(found)")
}
if failures == 0 { print("ok") }
exit(failures == 0 ? 0 : 1)
