// AppleHelp.h in the 32-bit Help on Linux, where there is no Help Viewer to
// show a page, a search or a table of contents in: each call answers
// kAHInternalErr, that what was asked couldn't be done, after checking that
// it was given what it needs.
#if !canImport(Darwin) && !_pointerBitWidth(_64)

private let parameterError: Int32 = -50
/// kAHInternalErr.
private let couldNotComplete: Int32 = -10790

/// AHRegisterHelpBook: kAHInternalErr, as no book can be registered with a
/// viewer that isn't there; paramErr with no bundle.
@c(AHRegisterHelpBook)
public func ahRegisterHelpBook(_ appBundleRef: UnsafeRawPointer?) -> Int32 {
    appBundleRef == nil ? parameterError : couldNotComplete
}

/// AHGotoPage: kAHInternalErr; paramErr with neither a book nor a path,
/// which leaves no page to name.
@c(AHGotoPage)
public func ahGotoPage(_ bookname: UnsafeRawPointer?, _ path: UnsafeRawPointer?, _ anchor: UnsafeRawPointer?) -> Int32 {
    bookname == nil && path == nil ? parameterError : couldNotComplete
}

/// AHSearch: kAHInternalErr; paramErr with nothing to search for. No book
/// means every book.
@c(AHSearch)
public func ahSearch(_ bookname: UnsafeRawPointer?, _ query: UnsafeRawPointer?) -> Int32 {
    query == nil ? parameterError : couldNotComplete
}

/// AHLookupAnchor: kAHInternalErr; paramErr with no anchor. No book means
/// every book.
@c(AHLookupAnchor)
public func ahLookupAnchor(_ bookname: UnsafeRawPointer?, _ anchor: UnsafeRawPointer?) -> Int32 {
    anchor == nil ? parameterError : couldNotComplete
}

/// AHGotoMainTOC: kAHInternalErr.
@c(AHGotoMainTOC)
public func ahGotoMainTOC(_ toctype: Int16) -> Int32 { couldNotComplete }
#endif
