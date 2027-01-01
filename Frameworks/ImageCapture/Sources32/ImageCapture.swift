// ICAApplication.h and ICADevice.h in the 32-bit ImageCapture on Linux, where
// there is no Image Capture service to reach a camera or a scanner through:
// each call answers kICACommunicationErr, in its result and in the parameter
// block's header, makes no object and starts nothing, so a completion
// routine is never called. paramErr with no parameter block.
#if !canImport(Darwin) && !_pointerBitWidth(_64)

private let parameterError: Int16 = -50
/// kICACommunicationErr.
private let communicationError: Int16 = -9900

/// Fails a call: the error goes in the header's err, the block's first field, and is the result.
private func fail(_ pb: UnsafeMutableRawPointer?) -> Int16 {
    guard let pb else { return parameterError }
    pb.storeBytes(of: communicationError, as: Int16.self)
    return communicationError
}

/// ICAGetChildCount: kICACommunicationErr; paramErr with no parameter block.
@c(ICAGetChildCount)
public func icaGetChildCount(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAGetNthChild: kICACommunicationErr; paramErr with no parameter block.
@c(ICAGetNthChild)
public func icaGetNthChild(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAGetObjectInfo: kICACommunicationErr; paramErr with no parameter block.
@c(ICAGetObjectInfo)
public func icaGetObjectInfo(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAGetParentOfObject: kICACommunicationErr; paramErr with no parameter block.
@c(ICAGetParentOfObject)
public func icaGetParentOfObject(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAGetRootOfObject: kICACommunicationErr; paramErr with no parameter block.
@c(ICAGetRootOfObject)
public func icaGetRootOfObject(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAGetObjectRefCon: kICACommunicationErr; paramErr with no parameter block.
@c(ICAGetObjectRefCon)
public func icaGetObjectRefCon(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICASetObjectRefCon: kICACommunicationErr; paramErr with no parameter block.
@c(ICASetObjectRefCon)
public func icaSetObjectRefCon(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAGetPropertyCount: kICACommunicationErr; paramErr with no parameter block.
@c(ICAGetPropertyCount)
public func icaGetPropertyCount(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAGetNthProperty: kICACommunicationErr; paramErr with no parameter block.
@c(ICAGetNthProperty)
public func icaGetNthProperty(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAGetPropertyByType: kICACommunicationErr; paramErr with no parameter block.
@c(ICAGetPropertyByType)
public func icaGetPropertyByType(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAGetPropertyInfo: kICACommunicationErr; paramErr with no parameter block.
@c(ICAGetPropertyInfo)
public func icaGetPropertyInfo(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAGetPropertyData: kICACommunicationErr; paramErr with no parameter block.
@c(ICAGetPropertyData)
public func icaGetPropertyData(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICASetPropertyData: kICACommunicationErr; paramErr with no parameter block.
@c(ICASetPropertyData)
public func icaSetPropertyData(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAGetParentOfProperty: kICACommunicationErr; paramErr with no parameter block.
@c(ICAGetParentOfProperty)
public func icaGetParentOfProperty(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAGetRootOfProperty: kICACommunicationErr; paramErr with no parameter block.
@c(ICAGetRootOfProperty)
public func icaGetRootOfProperty(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAGetPropertyRefCon: kICACommunicationErr; paramErr with no parameter block.
@c(ICAGetPropertyRefCon)
public func icaGetPropertyRefCon(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICASetPropertyRefCon: kICACommunicationErr; paramErr with no parameter block.
@c(ICASetPropertyRefCon)
public func icaSetPropertyRefCon(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAGetDeviceList: kICACommunicationErr; paramErr with no parameter block.
@c(ICAGetDeviceList)
public func icaGetDeviceList(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAObjectSendMessage: kICACommunicationErr; paramErr with no parameter block.
@c(ICAObjectSendMessage)
public func icaObjectSendMessage(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICARegisterEventNotification: kICACommunicationErr; paramErr with no parameter block.
@c(ICARegisterEventNotification)
public func icaRegisterEventNotification(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICADownloadFile: kICACommunicationErr; paramErr with no parameter block.
@c(ICADownloadFile)
public func icaDownloadFile(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICACopyObjectPropertyDictionary: kICACommunicationErr; paramErr with no parameter block.
@c(ICACopyObjectPropertyDictionary)
public func icaCopyObjectPropertyDictionary(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAScannerOpenSession: kICACommunicationErr; paramErr with no parameter block.
@c(ICAScannerOpenSession)
public func icaScannerOpenSession(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAScannerCloseSession: kICACommunicationErr; paramErr with no parameter block.
@c(ICAScannerCloseSession)
public func icaScannerCloseSession(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAScannerInitialize: kICACommunicationErr; paramErr with no parameter block.
@c(ICAScannerInitialize)
public func icaScannerInitialize(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAScannerGetParameters: kICACommunicationErr; paramErr with no parameter block.
@c(ICAScannerGetParameters)
public func icaScannerGetParameters(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAScannerSetParameters: kICACommunicationErr; paramErr with no parameter block.
@c(ICAScannerSetParameters)
public func icaScannerSetParameters(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAScannerStatus: kICACommunicationErr; paramErr with no parameter block.
@c(ICAScannerStatus)
public func icaScannerStatus(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAScannerStart: kICACommunicationErr; paramErr with no parameter block.
@c(ICAScannerStart)
public func icaScannerStart(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICAImportImage: kICACommunicationErr; paramErr with no parameter block.
@c(ICAImportImage)
public func icaImportImage(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICACopyObjectThumbnail: kICACommunicationErr; paramErr with no parameter block.
@c(ICACopyObjectThumbnail)
public func icaCopyObjectThumbnail(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICDNewObject: kICACommunicationErr; paramErr with no parameter block.
@c(ICDNewObject)
public func icdNewObject(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICDDisposeObject: kICACommunicationErr; paramErr with no parameter block.
@c(ICDDisposeObject)
public func icdDisposeObject(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICDNewProperty: kICACommunicationErr; paramErr with no parameter block.
@c(ICDNewProperty)
public func icdNewProperty(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

/// ICDDisposeProperty: kICACommunicationErr; paramErr with no parameter block.
@c(ICDDisposeProperty)
public func icdDisposeProperty(_ pb: UnsafeMutableRawPointer?, _ completion: UnsafeMutableRawPointer?) -> Int16 { fail(pb) }

#endif
