import Foundation
import ObjectiveC

/// Raises for `init` of a class that needs what only its own initializers take, saying which one to use.
func raiseForInit(_ className: String, _ name: NSExceptionName, use initializer: String) {
    NSException(name: name, reason: "\(className) cannot be made with init; use \(initializer).", userInfo: nil).raise()
}

/// Marks a subclass through which this library makes objects of a class whose `init` raises for programs. It adds
/// nothing of its own, and what it makes is handed over as an object of the class itself.
protocol MadeByOwner: NSObject {}

/// Turns an object of such a subclass into one of the class programs know.
func handOver<Object: NSObject>(_ object: Object, as type: Object.Type) -> Object {
    object_setClass(object, type)
    return object
}

/// Raises for a view of a configuration that an Objective-C program gave nil, though it is declared as never nil.
/// QUIRK: NSInternalInconsistencyException; observed on Mac Catalyst 27.0, pinned by runMadeRaiseTests.
@inline(never) func requireConfiguration(_ configuration: AnyObject, of className: String) {
    guard unsafeBitCast(configuration, to: UInt.self) == 0 else { return }
    NSException(name: .internalInconsistencyException, reason: "A \(className) needs a configuration; it was given nil.", userInfo: nil).raise()
}

/// An object's address, as descriptions have it.
func addressText(_ object: AnyObject) -> String {
    "0x" + String(UInt(bitPattern: ObjectIdentifier(object)), radix: 16)
}
