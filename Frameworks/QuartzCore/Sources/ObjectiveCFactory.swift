import ObjectiveC

/// Allocates an instance of the dynamic Objective-C class so an instancetype
/// factory can invoke its overridable initializer.
func allocateForFactory(_ type: AnyClass) -> UnsafeRawPointer {
    typealias Allocate = @convention(c) (AnyClass, Selector) -> UnsafeRawPointer
    let selector = sel_registerName("alloc")
    let metaclass: AnyClass = object_getClass(type)!
    let method = class_getMethodImplementation(metaclass, selector)!
    return unsafeBitCast(method, to: Allocate.self)(type, selector)
}
