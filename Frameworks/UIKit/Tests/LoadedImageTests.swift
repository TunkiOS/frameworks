import Foundation
import MachO
import UIKit

// Which UIKit the test program runs over. Every other test here means this repository's framework, so a run
// that the loader gave the system's instead (in a simulator the system's is where a program's other libraries
// look for it) would pass or fail for the wrong library. The framework is built beside the test program, so
// that is where its image must come from, and no second UIKit may be loaded with it. That is checked twice:
// as the program starts, and again when every test but the last has run, since a test can make UIKit load a
// system library that brings the system's UIKit with it. The last test does exactly that (Link Presentation,
// for a document's metadata), so nothing may run after it but the check that UIView is still this framework's.

/// The file a class was loaded from, with links resolved.
private func imagePath(of type: AnyClass) -> String? {
    guard let name = class_getImageName(type) else { return nil }
    return URL(fileURLWithPath: String(cString: name)).resolvingSymlinksInPath().path
}

/// Whether a loaded file is a framework's binary, in either bundle layout.
private func isBinary(_ path: String, ofFramework name: String) -> Bool {
    path.hasSuffix("/\(name).framework/\(name)") || path.hasSuffix("/\(name).framework/Versions/A/\(name)")
}

/// The UIKit and UIKitCore binaries that are loaded now.
private func loadedUIKits() -> [String] {
    var loaded: [String] = []
    for index in 0 ..< _dyld_image_count() {
        guard let name = _dyld_get_image_name(index) else { continue }
        let path = String(cString: name)
        if isBinary(path, ofFramework: "UIKit") || isBinary(path, ofFramework: "UIKitCore") { loaded.append(path) }
    }
    return loaded
}

/// The directory the test program is in, where the framework under test is built.
private func buildDirectory() -> String? {
    Bundle.main.executableURL?.resolvingSymlinksInPath().deletingLastPathComponent().path
}

/// Checks that a class named UIView, found both ways a program finds it, comes from the UIKit built beside
/// the tests.
private func checkBuiltUIView(_ moment: String) {
    guard let built = buildDirectory() else {
        check(false, "the test program knows its own path")
        return
    }
    let classes: [(String, AnyClass?)] = [("the UIView the tests are linked with", UIView.self), ("the class named UIView", NSClassFromString("UIView"))]
    for (what, type) in classes {
        guard let type, let image = imagePath(of: type) else {
            check(false, "\(moment), \(what) belongs to a loaded image")
            continue
        }
        check(isBinary(image, ofFramework: "UIKit"), "\(moment), \(what) comes from a UIKit.framework, not from \(image)")
        check(image.hasPrefix(built + "/UIKit.framework/"), "\(moment), \(what) comes from the UIKit built beside the tests (\(built)), not from \(image)")
    }
}

/// Run as the program starts, and again after every test that is meant to run over one UIKit.
func runLoadedImageTests(_ moment: String) {
    checkBuiltUIView(moment)
    let loaded = loadedUIKits()
    check(loaded.count == 1, "\(moment), one UIKit is loaded, and not the system's beside it: \(loaded)")
}

/// Whether the loader was told to give every library the frameworks built beside the tests, as the simulator
/// run does. The system's libraries that need UIKit are then bound to this one.
var loaderSubstitutesBuiltFrameworks: Bool {
    guard let built = buildDirectory(), let given = ProcessInfo.processInfo.environment["DYLD_FRAMEWORK_PATH"] else { return false }
    return given.split(separator: ":").contains { URL(fileURLWithPath: String($0)).resolvingSymlinksInPath().path == built }
}

// QUIRK: the system's Link Presentation links the system's UIKit, so loading it by its path puts a second
// UIKit and UIKitCore in the process, and the classes of the first one loaded stay the ones a name finds;
// observed with DYLD_PRINT_LIBRARIES on Mac Catalyst 27.0, pinned by runLoadedImageTestsAfterLinkPresentation.
// Whether the simulator's Link Presentation does the same has not been seen, so only Mac Catalyst expects
// the second one.
/// Run after the test that loads Link Presentation, the last one.
func runLoadedImageTestsAfterLinkPresentation() {
    checkBuiltUIView("after Link Presentation is loaded")
    #if targetEnvironment(macCatalyst)
    let system = loadedUIKits().filter { path in buildDirectory().map { !path.hasPrefix($0 + "/") } ?? true }
    check(!system.isEmpty, "Link Presentation brings the system's UIKit with it on Mac Catalyst: \(loadedUIKits())")
    #endif
}
