import Foundation

// What the classes share whose plain `init` a program is not to call. The headers of most of them leave `init` out, yet
// Objective-C reaches it through `new` or a class looked up by name, and a subclass inherits it, so it has to answer.
// Which of them raise, and the names of the exceptions, were observed on Mac Catalyst 27.0 and are pinned by
// runRefusedInitTests.

/// Raises for an object that cannot be made without values, saying what to call instead.
func refuseInit(_ type: AnyClass, _ advice: String, _ name: NSExceptionName = .internalInconsistencyException) -> Never {
    NSException(name: name, reason: "\(NSStringFromClass(type)) cannot be made with init. \(advice)").raise()
    fatalError(advice)
}

/// An object of a class whose `init` refuses, or of a program's subclass of it, set up by the initializer UIKit keeps for
/// itself. The initializer takes nothing, and the subclass's `init` is not called.
func made<Object: NSObject>(_ type: Object.Type, by initializer: Selector) -> Object {
    typealias Initializer = @convention(c) (Unmanaged<NSObject>, Selector) -> Unmanaged<NSObject>
    guard let object = class_createInstance(type, 0) as? NSObject, let code = class_getMethodImplementation(type, initializer) else {
        fatalError("\(NSStringFromClass(type)) has no \(NSStringFromSelector(initializer))")
    }
    // An initializer takes over the reference it is given and hands one back.
    let result = unsafeBitCast(code, to: Initializer.self)(Unmanaged.passRetained(object), initializer)
    return unsafeDowncast(result.takeRetainedValue(), to: type)
}
