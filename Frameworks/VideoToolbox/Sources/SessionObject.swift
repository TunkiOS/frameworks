import CoreFoundation
import Foundation
import VideoToolboxPrivate

/// An object behind one of the framework's Core Foundation references.
class ReferenceObject: NSObject {
    /// The type's identifier, different for each class of these.
    class var typeID: CFTypeID { fatalError("each reference type has an identifier") }

    // QUIRK: CFGetTypeID asks an Objective-C object for its _cfTypeID. Observed by passing a
    // custom NSObject to CFGetTypeID on macOS 27.0.1; the public tests' type checks pin it.
    @objc(_cfTypeID) final func cfTypeID() -> UInt { type(of: self).typeID }
}

// C passes references as raw pointers here: Swift's `@c` takes no Core Foundation types, and
// a raw pointer may be NULL where the header says otherwise.

/// The object behind a reference; nil for NULL and for another kind of object.
func object<Object: ReferenceObject>(_ reference: UnsafeRawPointer?, as type: Object.Type = Object.self) -> Object? {
    cfValue(reference) as? Object
}

/// The Core Foundation value behind a reference.
func cfValue(_ reference: UnsafeRawPointer?) -> AnyObject? {
    reference.map { Unmanaged<AnyObject>.fromOpaque($0).takeUnretainedValue() }
}

/// A reference that its receiver releases, as Create and Copy functions give.
func retained(_ value: AnyObject?) -> UnsafeRawPointer? {
    value.map { UnsafeRawPointer(Unmanaged.passRetained($0).toOpaque()) }
}

/// A session whose properties the `VTSession` functions read and set.
protocol PropertySession: ReferenceObject {
    func supportedProperties() throws(Status) -> [String: PropertyDescription]
    /// A property's value: nil for one that has none yet.
    func property(_ key: String) throws(Status) -> AnyObject?
    func setProperty(_ key: String, to value: AnyObject?) throws(Status)
}

/// Runs a function's body, and gives its result as the status the caller reads.
func status(_ body: () throws(Status) -> Void) -> OSStatus {
    do {
        try body()
        return noErr
    } catch {
        return error.rawValue
    }
}
