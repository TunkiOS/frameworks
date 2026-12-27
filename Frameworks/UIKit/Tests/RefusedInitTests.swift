import Foundation
import UIKit

// Classes a plain `init` makes no object of: the exception each raises, by name, observed on Mac Catalyst 27.0. The headers
// leave `init` out, so the classes are asked through NSObject, as Objective-C's `new` would.

/// An object made with `init`, whatever the header says of it.
func plainlyMade<Object: NSObject>(_ type: Object.Type) -> Object { (type as NSObject.Type).init() as! Object }

/// Whether work raises an exception of the name. It runs in a child process, as nothing here can catch one.
private func raises(_ name: String, _ work: () -> Void) -> Bool {
    typealias Fork = @convention(c) () -> pid_t
    raisedName = name
    let child = unsafeBitCast(dlsym(UnsafeMutableRawPointer(bitPattern: -2), "fork"), to: Fork.self)()
    if child == 0 {
        dup2(open("/dev/null", O_WRONLY), STDERR_FILENO)
        NSSetUncaughtExceptionHandler { _exit($0.name.rawValue == raisedName ? 42 : 43) }
        work()
        _exit(0)
    }
    var status: Int32 = 0
    waitpid(child, &status, 0)
    return (status >> 8) & 0xff == 42
}
private nonisolated(unsafe) var raisedName = ""

private final class PlainProposal: UIDropProposal {}
private nonisolated(unsafe) var fieldSetUps = 0
/// A field that makes another in its `init`, before the class's own. Swift may not override that `init`, so the runtime does,
/// as an Objective-C program would.
private let fieldOfFields: UIFieldBehavior.Type = {
    typealias Initializer = @convention(c) (Unmanaged<NSObject>, Selector) -> Unmanaged<NSObject>
    let type = objc_allocateClassPair(UIFieldBehavior.self, "UIKitTestsFieldOfFields", 0) as! UIFieldBehavior.Type, name = Selector(("init"))
    let above = unsafeBitCast(class_getMethodImplementation(UIFieldBehavior.self, name), to: Initializer.self)
    let own: @convention(block) (Unmanaged<NSObject>) -> Unmanaged<NSObject> = {
        fieldSetUps += 1
        _ = UIFieldBehavior.springField()
        return above($0, name)
    }
    class_addMethod(type, name, imp_implementationWithBlock(own), "@@:")
    objc_registerClassPair(type)
    return type
}()

@MainActor func runRefusedInitTests() {
    let inconsistent = "NSInternalInconsistencyException", argument = "NSInvalidArgumentException"
    let refused: [(NSObject.Type, String)] = [
        (UIAttachmentBehavior.self, argument), (UISnapBehavior.self, argument), (UIFieldBehavior.self, "Invalid initialization"),
        (UIPreviewTarget.self, inconsistent), (UIDragPreviewTarget.self, inconsistent), (UITargetedPreview.self, inconsistent),
        (UITargetedDragPreview.self, inconsistent), (UIDropProposal.self, inconsistent), (UITextDropProposal.self, inconsistent),
        (UICollectionViewDropProposal.self, inconsistent), (UITableViewDropProposal.self, inconsistent),
        (UIFocusSystem.self, inconsistent), (UIFocusUpdateContext.self, inconsistent), (UITableViewFocusUpdateContext.self, inconsistent),
        (UICollectionViewFocusUpdateContext.self, inconsistent), (PlainProposal.self, inconsistent),
    ]
    for (type, name) in refused {
        check(raises(name) { _ = type.init() }, "\(type) made with init raises \(name)")
    }
    // What the classes offer instead still makes them.
    check(UIFieldBehavior.dragField().strength == 1 && UIDropProposal(operation: .copy).operation == .copy && PlainProposal(operation: .move).operation == .move,
          "the initializers and factories make what init does not")
    // The factories make a subclass without its init, which raises as the class's does, whatever it makes first.
    weak var gone: UIFieldBehavior?
    autoreleasepool {
        let own = fieldOfFields.radialGravityField(position: CGPoint(x: 1, y: 2)), item = UIView()
        gone = own
        own.addItem(item)
        check(type(of: own) == fieldOfFields && fieldSetUps == 0 && own.falloff == 2 && own.position == CGPoint(x: 1, y: 2) && own.items.count == 1,
              "a field factory makes the subclass it is sent to")
    }
    check(gone == nil, "which goes when it is let go")
    check(raises("Invalid initialization") { _ = plainlyMade(fieldOfFields) }, "a field made in a subclass's init does not let that init make one")

    check(raises(inconsistent) { plainlyMade(UITextSelectionDisplayInteraction.self).handleViews = [] }, "a selection display takes two handles and no other number")
    let same = [UICommandAlternate(title: "a", action: Selector(("copy:")), modifierFlags: .shift),
                UICommandAlternate(title: "b", action: Selector(("cut:")), modifierFlags: .shift)]
    let none = [UICommandAlternate(title: "a", action: Selector(("copy:")), modifierFlags: [])]
    for alternates in [same, none] {
        check(raises(inconsistent) { _ = UICommand(title: "c", action: Selector(("paste:")), alternates: alternates) },
              "a command's alternates need modifier flags, each its own")
        check(raises(inconsistent) { _ = UIKeyCommand(title: "c", action: Selector(("paste:")), input: "v", modifierFlags: .command, alternates: alternates) },
              "and so do a key command's")
    }
    check(!raises(inconsistent) { _ = UICommand(title: "c", action: Selector(("paste:")), alternates: [same[0]]) }, "and one with flags is taken")
    check(!raises(inconsistent) { _ = UIKeyCommand(title: "c", action: Selector(("paste:")), input: "v", modifierFlags: .command, alternates: [same[0]]) }, "by a key command too")
}
