import Foundation
import CoreAutoLayout

// The constraint classes AppKit and UIKit share, tested with neither loaded. What is expected was read from
// the system's classes through AppKit on macOS 27.0 and through UIKit on Mac Catalyst 27.0;
// Scripts/test-shared-framework.sh runs the same program against the system's CoreAutoLayout as well, with
// AppKit's or UIKit's views as the items. This repository's is tested with a stand-in for a view
// (CALTestView), since a constraint's items must be views or guides and it has neither.

var failures = 0
func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    if !isTrue { failures += 1; print("FAIL line \(line): \(what)") }
}

/// Whether the classes under test are this repository's: only they have what AppKit and UIKit read below their public interface.
let testsThisRepository = NSLayoutConstraint.instancesRespond(to: NSSelectorFromString("_compatFirstAttribute"))

/// Whether a block raises an Objective-C exception of a name; nil asks that it raise none.
func raises(_ name: NSExceptionName?, _ body: () -> Void) -> Bool {
    CALTestCaughtExceptionName(body) == name?.rawValue
}

/// The class of the items: the system's view where its framework is loaded, the stand-in otherwise.
let viewClass: NSObject.Type = testsThisRepository ? CALTestView.self
    : (NSClassFromString("UIView") ?? NSClassFromString("NSView")) as? NSObject.Type ?? CALTestView.self

/// A view in a parent, or alone.
func makeView(in parent: NSObject? = nil) -> NSObject {
    let view = viewClass.init()
    _ = parent?.perform(NSSelectorFromString("addSubview:"), with: view)
    return view
}

/// A view's anchor, by the name of its property. The tests never name NSLayoutAnchor itself as a type: Swift
/// finds a generic Objective-C class by its name, which in a test process is the system's.
func anchor<Kind: NSObject>(_ view: NSObject, _ name: String, as kind: Kind.Type = Kind.self) -> Kind {
    view.value(forKey: name + "Anchor") as! Kind
}

/// The constraints a view holds, as objects: a cast to an array of a class is by the class's name too.
func held(_ view: NSObject) -> [AnyObject] { view.value(forKey: "constraints") as? [AnyObject] ?? [] }

runSharedClassImageTests()
runConstraintTests()
runAnchorTests()
if failures == 0 { print("ok") }
exit(failures == 0 ? 0 : 1)
