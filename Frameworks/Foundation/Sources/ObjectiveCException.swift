import ObjectiveC

/// Raises Foundation's invalid-argument exception when its Objective-C
/// exception class is available, and terminates if no runtime implements it.
func raiseInvalidArgument(_ reason: String) -> Never {
    raiseFoundationException("NSInvalidArgumentException", reason)
}

/// Raises a named Foundation exception through the Objective-C runtime.
func raiseFoundationException(_ exceptionName: String, _ reason: String) -> Never {
    let create = sel_registerName("exceptionWithName:reason:userInfo:")
    let raise = sel_registerName("raise")
    if let cls = objc_lookUpClass("NSException"), let method = class_getClassMethod(cls, create),
       let name = makeNSString(exceptionName), let reasonObject = makeNSString(reason) {
        typealias Create = @convention(c) (AnyClass, Selector, UnsafeMutableRawPointer, UnsafeMutableRawPointer, UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?
        if let exception = unsafeBitCast(method_getImplementation(method), to: Create.self)(cls, create, name, reasonObject, nil),
           let method = class_getInstanceMethod(cls, raise) {
            typealias Raise = @convention(c) (UnsafeMutableRawPointer, Selector) -> Void
            unsafeBitCast(method_getImplementation(method), to: Raise.self)(exception, raise)
        }
    }
    fatalError(reason)
}
