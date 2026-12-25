// The pointers that stand for callback functions. On the machines this runs on such a pointer is the function
// itself: making one gives the function back, letting go of one does nothing, and invoking one calls it.

/// The pointer for a function that converts a descriptor: the function itself.
@_cdecl("NewAECoerceDescUPP")
public func newAECoerceDesc(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// The pointer for a function that converts data: the function itself.
@_cdecl("NewAECoercePtrUPP")
public func newAECoercePtr(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// The pointer for a function that lets go of bytes a descriptor was made from: the function itself.
@_cdecl("NewAEDisposeExternalUPP")
public func newAEDisposeExternal(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// The pointer for a function that handles an event: the function itself.
@_cdecl("NewAEEventHandlerUPP")
public func newAEEventHandler(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Calls a function that converts a descriptor through its pointer.
@_cdecl("InvokeAECoerceDescUPP")
public func invokeAECoerceDesc(_ fromDesc: UnsafeRawPointer?, _ toType: UInt32, _ handlerRefcon: UnsafeMutableRawPointer?, _ toDesc: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) -> Int16 {
    guard let pointer else { return -50 }
    return unsafeBitCast(pointer, to: (@convention(c) (UnsafeRawPointer?, UInt32, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int16).self)(fromDesc, toType, handlerRefcon, toDesc)
}

/// Calls a function that converts data through its pointer.
@_cdecl("InvokeAECoercePtrUPP")
public func invokeAECoercePtr(_ typeCode: UInt32, _ dataPtr: UnsafeRawPointer?, _ dataSize: Int, _ toType: UInt32, _ handlerRefcon: UnsafeMutableRawPointer?, _ result: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) -> Int16 {
    guard let pointer else { return -50 }
    return unsafeBitCast(pointer, to: (@convention(c) (UInt32, UnsafeRawPointer?, Int, UInt32, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int16).self)(typeCode, dataPtr, dataSize, toType, handlerRefcon, result)
}

/// Calls a function that handles an event through its pointer.
@_cdecl("InvokeAEEventHandlerUPP")
public func invokeAEEventHandler(_ theAppleEvent: UnsafeRawPointer?, _ reply: UnsafeMutableRawPointer?, _ handlerRefcon: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) -> Int16 {
    guard let pointer else { return -50 }
    return unsafeBitCast(pointer, to: (@convention(c) (UnsafeRawPointer?, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int16).self)(theAppleEvent, reply, handlerRefcon)
}

/// Calls a function that finds an object through its pointer.
@_cdecl("InvokeOSLAccessorUPP")
public func invokeOSLAccessor(_ desiredClass: UInt32, _ container: UnsafeRawPointer?, _ containerClass: UInt32, _ form: UInt32, _ selectionData: UnsafeRawPointer?, _ value: UnsafeMutableRawPointer?, _ accessorRefcon: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) -> Int16 {
    guard let pointer else { return -50 }
    return unsafeBitCast(pointer, to: (@convention(c) (UInt32, UnsafeRawPointer?, UInt32, UInt32, UnsafeRawPointer?, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int16).self)(desiredClass, container, containerClass, form, selectionData, value, accessorRefcon)
}

/// Calls a function that adjusts marks through its pointer.
@_cdecl("InvokeOSLAdjustMarksUPP")
public func invokeOSLAdjustMarks(_ newStart: Int, _ newStop: Int, _ markToken: UnsafeRawPointer?, _ pointer: UnsafeRawPointer?) -> Int16 {
    guard let pointer else { return -50 }
    return unsafeBitCast(pointer, to: (@convention(c) (Int, Int, UnsafeRawPointer?) -> Int16).self)(newStart, newStop, markToken)
}

/// Calls a function that compares objects through its pointer.
@_cdecl("InvokeOSLCompareUPP")
public func invokeOSLCompare(_ oper: UInt32, _ obj1: UnsafeRawPointer?, _ obj2: UnsafeRawPointer?, _ result: UnsafeMutablePointer<UInt8>?, _ pointer: UnsafeRawPointer?) -> Int16 {
    guard let pointer else { return -50 }
    return unsafeBitCast(pointer, to: (@convention(c) (UInt32, UnsafeRawPointer?, UnsafeRawPointer?, UnsafeMutablePointer<UInt8>?) -> Int16).self)(oper, obj1, obj2, result)
}

/// Calls a function that counts objects through its pointer.
@_cdecl("InvokeOSLCountUPP")
public func invokeOSLCount(_ desiredType: UInt32, _ containerClass: UInt32, _ container: UnsafeRawPointer?, _ result: UnsafeMutablePointer<Int>?, _ pointer: UnsafeRawPointer?) -> Int16 {
    guard let pointer else { return -50 }
    return unsafeBitCast(pointer, to: (@convention(c) (UInt32, UInt32, UnsafeRawPointer?, UnsafeMutablePointer<Int>?) -> Int16).self)(desiredType, containerClass, container, result)
}

/// Calls a function that lets go of a token through its pointer.
@_cdecl("InvokeOSLDisposeTokenUPP")
public func invokeOSLDisposeToken(_ unneededToken: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) -> Int16 {
    guard let pointer else { return -50 }
    return unsafeBitCast(pointer, to: (@convention(c) (UnsafeMutableRawPointer?) -> Int16).self)(unneededToken)
}

/// Calls a function that gives the descriptor for errors through its pointer.
@_cdecl("InvokeOSLGetErrDescUPP")
public func invokeOSLGetErrDesc(_ appDescPtr: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) -> Int16 {
    guard let pointer else { return -50 }
    return unsafeBitCast(pointer, to: (@convention(c) (UnsafeMutableRawPointer?) -> Int16).self)(appDescPtr)
}

/// Calls a function that gives a token for marking through its pointer.
@_cdecl("InvokeOSLGetMarkTokenUPP")
public func invokeOSLGetMarkToken(_ dContainerToken: UnsafeRawPointer?, _ containerClass: UInt32, _ result: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) -> Int16 {
    guard let pointer else { return -50 }
    return unsafeBitCast(pointer, to: (@convention(c) (UnsafeRawPointer?, UInt32, UnsafeMutableRawPointer?) -> Int16).self)(dContainerToken, containerClass, result)
}

/// Calls a function that marks an object through its pointer.
@_cdecl("InvokeOSLMarkUPP")
public func invokeOSLMark(_ dToken: UnsafeRawPointer?, _ markToken: UnsafeRawPointer?, _ index: Int, _ pointer: UnsafeRawPointer?) -> Int16 {
    guard let pointer else { return -50 }
    return unsafeBitCast(pointer, to: (@convention(c) (UnsafeRawPointer?, UnsafeRawPointer?, Int) -> Int16).self)(dToken, markToken, index)
}

/// The pointer for a function that finds an object: the function itself.
@_cdecl("NewOSLAccessorUPP")
public func newOSLAccessor(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// The pointer for a function that adjusts marks: the function itself.
@_cdecl("NewOSLAdjustMarksUPP")
public func newOSLAdjustMarks(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// The pointer for a function that compares objects: the function itself.
@_cdecl("NewOSLCompareUPP")
public func newOSLCompare(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// The pointer for a function that counts objects: the function itself.
@_cdecl("NewOSLCountUPP")
public func newOSLCount(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// The pointer for a function that lets go of a token: the function itself.
@_cdecl("NewOSLDisposeTokenUPP")
public func newOSLDisposeToken(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// The pointer for a function that gives the descriptor for errors: the function itself.
@_cdecl("NewOSLGetErrDescUPP")
public func newOSLGetErrDesc(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// The pointer for a function that gives a token for marking: the function itself.
@_cdecl("NewOSLGetMarkTokenUPP")
public func newOSLGetMarkToken(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// The pointer for a function that marks an object: the function itself.
@_cdecl("NewOSLMarkUPP")
public func newOSLMark(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that converts a descriptor, which takes nothing.
@_cdecl("DisposeAECoerceDescUPP")
public func disposeAECoerceDesc(_ pointer: UnsafeRawPointer?) {}

/// Lets go of the pointer for a function that converts data, which takes nothing.
@_cdecl("DisposeAECoercePtrUPP")
public func disposeAECoercePtr(_ pointer: UnsafeRawPointer?) {}

/// Lets go of the pointer for a function that lets go of bytes a descriptor was made from, which takes nothing.
@_cdecl("DisposeAEDisposeExternalUPP")
public func disposeAEDisposeExternal(_ pointer: UnsafeRawPointer?) {}

/// Lets go of the pointer for a function that handles an event, which takes nothing.
@_cdecl("DisposeAEEventHandlerUPP")
public func disposeAEEventHandler(_ pointer: UnsafeRawPointer?) {}

/// Lets go of the pointer for a function that finds an object, which takes nothing.
@_cdecl("DisposeOSLAccessorUPP")
public func disposeOSLAccessor(_ pointer: UnsafeRawPointer?) {}

/// Lets go of the pointer for a function that adjusts marks, which takes nothing.
@_cdecl("DisposeOSLAdjustMarksUPP")
public func disposeOSLAdjustMarks(_ pointer: UnsafeRawPointer?) {}

/// Lets go of the pointer for a function that compares objects, which takes nothing.
@_cdecl("DisposeOSLCompareUPP")
public func disposeOSLCompare(_ pointer: UnsafeRawPointer?) {}

/// Lets go of the pointer for a function that counts objects, which takes nothing.
@_cdecl("DisposeOSLCountUPP")
public func disposeOSLCount(_ pointer: UnsafeRawPointer?) {}

/// Lets go of the pointer for a function that lets go of a token, which takes nothing.
@_cdecl("DisposeOSLDisposeTokenUPP")
public func disposeOSLDisposeToken(_ pointer: UnsafeRawPointer?) {}

/// Lets go of the pointer for a function that gives the descriptor for errors, which takes nothing.
@_cdecl("DisposeOSLGetErrDescUPP")
public func disposeOSLGetErrDesc(_ pointer: UnsafeRawPointer?) {}

/// Lets go of the pointer for a function that gives a token for marking, which takes nothing.
@_cdecl("DisposeOSLGetMarkTokenUPP")
public func disposeOSLGetMarkToken(_ pointer: UnsafeRawPointer?) {}

/// Lets go of the pointer for a function that marks an object, which takes nothing.
@_cdecl("DisposeOSLMarkUPP")
public func disposeOSLMark(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that lets go of bytes a descriptor was made from through its pointer.
@_cdecl("InvokeAEDisposeExternalUPP")
public func invokeAEDisposeExternal(_ dataPtr: UnsafeRawPointer?, _ dataLength: Int, _ refcon: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) {
    guard let pointer else { return }
    return unsafeBitCast(pointer, to: (@convention(c) (UnsafeRawPointer?, Int, UnsafeMutableRawPointer?) -> Void).self)(dataPtr, dataLength, refcon)
}
