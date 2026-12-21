import Foundation

/// Core Foundation arguments arrive as raw pointers, because `@c` cannot carry the types.

/// The object a reference names, without taking a count.
func foundationObject(_ reference: UnsafeRawPointer?) -> AnyObject? {
    reference.map { Unmanaged<AnyObject>.fromOpaque($0).takeUnretainedValue() }
}

/// The text of a string reference; nil for null or for something that is not a string.
func text(_ reference: UnsafeRawPointer?) -> String? {
    foundationObject(reference) as? String
}

/// A new counted reference to a value that came from a property list.
func retainedReference(toValue value: Any) -> UnsafeRawPointer {
    UnsafeRawPointer(Unmanaged.passRetained(value as AnyObject).toOpaque())
}
