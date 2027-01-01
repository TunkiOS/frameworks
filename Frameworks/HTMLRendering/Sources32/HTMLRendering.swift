// HTMLRendering.h in the 32-bit HTMLRendering on Linux, where there is no
// HTML renderer: a reference to one can't be made, and each call that
// answers a result code answers hrHTMLRenderingLibNotInstalledErr, that the
// library isn't available. A call that gives a reference, a string, a size
// or a version back clears it first, for a program that reads it without
// looking at the result.
#if !canImport(Darwin) && !_pointerBitWidth(_64)

/// hrHTMLRenderingLibNotInstalledErr.
private let notInstalled: Int32 = -5360

/// HRGetHTMLRenderingLibVersion: hrHTMLRenderingLibNotInstalledErr, with nothing given back.
@c(HRGetHTMLRenderingLibVersion)
public func hrGetHTMLRenderingLibVersion(_ returnVers: UnsafeMutableRawPointer?) -> Int32 {
    returnVers?.storeBytes(of: 0, as: UInt32.self)
    return notInstalled
}

/// HRNewReference: hrHTMLRenderingLibNotInstalledErr, with nothing given back.
@c(HRNewReference)
public func hrNewReference(_ hrRef: UnsafeMutableRawPointer?, _ rendererType: UInt32, _ grafPtr: UnsafeMutableRawPointer?) -> Int32 {
    hrRef?.storeBytes(of: 0, as: UInt.self)
    return notInstalled
}

/// HRNewReferenceInWindow: hrHTMLRenderingLibNotInstalledErr, with nothing given back.
@c(HRNewReferenceInWindow)
public func hrNewReferenceInWindow(_ hrRef: UnsafeMutableRawPointer?, _ rendererType: UInt32, _ inWindowRef: UnsafeMutableRawPointer?) -> Int32 {
    hrRef?.storeBytes(of: 0, as: UInt.self)
    return notInstalled
}

/// HRDisposeReference: hrHTMLRenderingLibNotInstalledErr.
@c(HRDisposeReference)
public func hrDisposeReference(_ hrRef: UnsafeMutableRawPointer?) -> Int32 { notInstalled }

/// HRFreeMemory: 0 bytes made available, as there is no cache.
@c(HRFreeMemory)
public func hrFreeMemory(_ inBytesNeeded: Int) -> Int32 { 0 }

/// HRScreenConfigurationChanged: nothing, as nothing is drawn.
@c(HRScreenConfigurationChanged)
public func hrScreenConfigurationChanged() {}

/// HRIsHREvent: false, as no event is the renderer's.
@c(HRIsHREvent)
public func hrIsHREvent(_ eventRecord: UnsafeRawPointer?) -> UInt8 { 0 }

/// HRSetGrafPtr: hrHTMLRenderingLibNotInstalledErr.
@c(HRSetGrafPtr)
public func hrSetGrafPtr(_ hrRef: UnsafeMutableRawPointer?, _ grafPtr: UnsafeMutableRawPointer?) -> Int32 { notInstalled }

/// HRSetWindowRef: hrHTMLRenderingLibNotInstalledErr.
@c(HRSetWindowRef)
public func hrSetWindowRef(_ hrRef: UnsafeMutableRawPointer?, _ windowRef: UnsafeMutableRawPointer?) -> Int32 { notInstalled }

/// HRSetEmbeddingControl: hrHTMLRenderingLibNotInstalledErr.
@c(HRSetEmbeddingControl)
public func hrSetEmbeddingControl(_ hrRef: UnsafeMutableRawPointer?, _ controlRef: UnsafeMutableRawPointer?) -> Int32 { notInstalled }

/// HRActivate: hrHTMLRenderingLibNotInstalledErr.
@c(HRActivate)
public func hrActivate(_ hrRef: UnsafeMutableRawPointer?) -> Int32 { notInstalled }

/// HRDeactivate: hrHTMLRenderingLibNotInstalledErr.
@c(HRDeactivate)
public func hrDeactivate(_ hrRef: UnsafeMutableRawPointer?) -> Int32 { notInstalled }

/// HRDraw: hrHTMLRenderingLibNotInstalledErr.
@c(HRDraw)
public func hrDraw(_ hrRef: UnsafeMutableRawPointer?, _ updateRgnH: UnsafeMutableRawPointer?) -> Int32 { notInstalled }

/// HRDrawInPort: hrHTMLRenderingLibNotInstalledErr.
@c(HRDrawInPort)
public func hrDrawInPort(_ hrRef: UnsafeMutableRawPointer?, _ updateRgnH: UnsafeMutableRawPointer?,
        _ grafPtr: UnsafeMutableRawPointer?) -> Int32 { notInstalled }

/// HRSetRenderingRect: hrHTMLRenderingLibNotInstalledErr.
@c(HRSetRenderingRect)
public func hrSetRenderingRect(_ hrRef: UnsafeMutableRawPointer?, _ renderingRect: UnsafeRawPointer?) -> Int32 { notInstalled }

/// HRGetRenderedImageSize: hrHTMLRenderingLibNotInstalledErr, with nothing given back.
@c(HRGetRenderedImageSize)
public func hrGetRenderedImageSize(_ hrRef: UnsafeMutableRawPointer?, _ renderingSize: UnsafeMutableRawPointer?) -> Int32 {
    renderingSize?.storeBytes(of: 0, as: UInt32.self)
    return notInstalled
}

/// HRGetRenderedImageSize32: hrHTMLRenderingLibNotInstalledErr, with nothing given back.
@c(HRGetRenderedImageSize32)
public func hrGetRenderedImageSize32(_ hrRef: UnsafeMutableRawPointer?, _ height: UnsafeMutableRawPointer?,
        _ width: UnsafeMutableRawPointer?) -> Int32 {
    height?.storeBytes(of: 0, as: UInt32.self)
    width?.storeBytes(of: 0, as: UInt32.self)
    return notInstalled
}

/// HRScrollToLocation: hrHTMLRenderingLibNotInstalledErr.
@c(HRScrollToLocation)
public func hrScrollToLocation(_ hrRef: UnsafeMutableRawPointer?, _ location: UnsafeMutableRawPointer?) -> Int32 { notInstalled }

/// HRScrollToImageLocation32: hrHTMLRenderingLibNotInstalledErr.
@c(HRScrollToImageLocation32)
public func hrScrollToImageLocation32(_ hrRef: UnsafeMutableRawPointer?, _ h: Int32, _ v: Int32) -> Int32 { notInstalled }

/// HRForceQuickdraw: hrHTMLRenderingLibNotInstalledErr.
@c(HRForceQuickdraw)
public func hrForceQuickdraw(_ hrRef: UnsafeMutableRawPointer?, _ forceQuickdraw: UInt8) -> Int32 { notInstalled }

/// HRSetScrollbarState: hrHTMLRenderingLibNotInstalledErr.
@c(HRSetScrollbarState)
public func hrSetScrollbarState(_ hrRef: UnsafeMutableRawPointer?, _ hScrollbarState: Int16, _ vScrollbarState: Int16) -> Int32 { notInstalled }

/// HRSetDrawBorder: hrHTMLRenderingLibNotInstalledErr.
@c(HRSetDrawBorder)
public func hrSetDrawBorder(_ hrRef: UnsafeMutableRawPointer?, _ drawBorder: UInt8) -> Int32 { notInstalled }

/// HRSetGrowboxCutout: hrHTMLRenderingLibNotInstalledErr.
@c(HRSetGrowboxCutout)
public func hrSetGrowboxCutout(_ hrRef: UnsafeMutableRawPointer?, _ allowCutout: UInt8) -> Int32 { notInstalled }

/// HRGoToFile: hrHTMLRenderingLibNotInstalledErr.
@c(HRGoToFile)
public func hrGoToFile(_ hrRef: UnsafeMutableRawPointer?, _ fsspec: UnsafeRawPointer?,
        _ addToHistory: UInt8, _ forceRefresh: UInt8) -> Int32 { notInstalled }

/// HRGoToURL: hrHTMLRenderingLibNotInstalledErr.
@c(HRGoToURL)
public func hrGoToURL(_ hrRef: UnsafeMutableRawPointer?, _ url: UnsafeRawPointer?,
        _ addToHistory: UInt8, _ forceRefresh: UInt8) -> Int32 { notInstalled }

/// HRGoToAnchor: hrHTMLRenderingLibNotInstalledErr.
@c(HRGoToAnchor)
public func hrGoToAnchor(_ hrRef: UnsafeMutableRawPointer?, _ anchorName: UnsafeRawPointer?) -> Int32 { notInstalled }

/// HRGoToPtr: hrHTMLRenderingLibNotInstalledErr.
@c(HRGoToPtr)
public func hrGoToPtr(_ hrRef: UnsafeMutableRawPointer?, _ buffer: UnsafeMutableRawPointer?,
        _ bufferSize: UInt32, _ addToHistory: UInt8, _ forceRefresh: UInt8) -> Int32 { notInstalled }

/// HRGoToFSRef: hrHTMLRenderingLibNotInstalledErr.
@c(HRGoToFSRef)
public func hrGoToFSRef(_ hrRef: UnsafeMutableRawPointer?, _ fref: UnsafeRawPointer?,
        _ addToHistory: UInt8, _ forceRefresh: UInt8) -> Int32 { notInstalled }

/// HRGoToCFURL: hrHTMLRenderingLibNotInstalledErr.
@c(HRGoToCFURL)
public func hrGoToCFURL(_ hrRef: UnsafeMutableRawPointer?, _ url: UnsafeMutableRawPointer?,
        _ addToHistory: UInt8, _ forceRefresh: UInt8) -> Int32 { notInstalled }

/// HRGoToAnchorCFString: hrHTMLRenderingLibNotInstalledErr.
@c(HRGoToAnchorCFString)
public func hrGoToAnchorCFString(_ hrRef: UnsafeMutableRawPointer?, _ anchorName: UnsafeMutableRawPointer?) -> Int32 { notInstalled }

/// HRGoToData: hrHTMLRenderingLibNotInstalledErr.
@c(HRGoToData)
public func hrGoToData(_ hrRef: UnsafeMutableRawPointer?, _ data: UnsafeMutableRawPointer?,
        _ addToHistory: UInt8, _ forceRefresh: UInt8) -> Int32 { notInstalled }

/// HRGetRootURL: hrHTMLRenderingLibNotInstalledErr.
@c(HRGetRootURL)
public func hrGetRootURL(_ hrRef: UnsafeMutableRawPointer?, _ rootURLH: UnsafeMutableRawPointer?) -> Int32 { notInstalled }

/// HRGetBaseURL: hrHTMLRenderingLibNotInstalledErr.
@c(HRGetBaseURL)
public func hrGetBaseURL(_ hrRef: UnsafeMutableRawPointer?, _ baseURLH: UnsafeMutableRawPointer?) -> Int32 { notInstalled }

/// HRGetHTMLURL: hrHTMLRenderingLibNotInstalledErr.
@c(HRGetHTMLURL)
public func hrGetHTMLURL(_ hrRef: UnsafeMutableRawPointer?, _ HTMLURLH: UnsafeMutableRawPointer?) -> Int32 { notInstalled }

/// HRGetTitle: hrHTMLRenderingLibNotInstalledErr, with nothing given back.
@c(HRGetTitle)
public func hrGetTitle(_ hrRef: UnsafeMutableRawPointer?, _ title: UnsafeMutableRawPointer?) -> Int32 {
    title?.storeBytes(of: 0, as: UInt8.self)
    return notInstalled
}

/// HRGetHTMLFile: hrHTMLRenderingLibNotInstalledErr.
@c(HRGetHTMLFile)
public func hrGetHTMLFile(_ hrRef: UnsafeMutableRawPointer?, _ fsspec: UnsafeMutableRawPointer?) -> Int32 { notInstalled }

/// HRGetRootURLAsCFString: hrHTMLRenderingLibNotInstalledErr, with nothing given back.
@c(HRGetRootURLAsCFString)
public func hrGetRootURLAsCFString(_ hrRef: UnsafeMutableRawPointer?, _ rootString: UnsafeMutableRawPointer?) -> Int32 {
    rootString?.storeBytes(of: 0, as: UInt.self)
    return notInstalled
}

/// HRGetBaseURLAsCFString: hrHTMLRenderingLibNotInstalledErr, with nothing given back.
@c(HRGetBaseURLAsCFString)
public func hrGetBaseURLAsCFString(_ hrRef: UnsafeMutableRawPointer?, _ baseString: UnsafeMutableRawPointer?) -> Int32 {
    baseString?.storeBytes(of: 0, as: UInt.self)
    return notInstalled
}

/// HRGetHTMLURLAsCFURL: hrHTMLRenderingLibNotInstalledErr, with nothing given back.
@c(HRGetHTMLURLAsCFURL)
public func hrGetHTMLURLAsCFURL(_ hrRef: UnsafeMutableRawPointer?, _ theURL: UnsafeMutableRawPointer?) -> Int32 {
    theURL?.storeBytes(of: 0, as: UInt.self)
    return notInstalled
}

/// HRGetTitleAsCFString: hrHTMLRenderingLibNotInstalledErr, with nothing given back.
@c(HRGetTitleAsCFString)
public func hrGetTitleAsCFString(_ hrRef: UnsafeMutableRawPointer?, _ title: UnsafeMutableRawPointer?) -> Int32 {
    title?.storeBytes(of: 0, as: UInt.self)
    return notInstalled
}

/// HRGetHTMLFileAsFSRef: hrHTMLRenderingLibNotInstalledErr.
@c(HRGetHTMLFileAsFSRef)
public func hrGetHTMLFileAsFSRef(_ hrRef: UnsafeMutableRawPointer?, _ fref: UnsafeMutableRawPointer?) -> Int32 { notInstalled }

/// HRUtilCreateFullURL: hrHTMLRenderingLibNotInstalledErr.
@c(HRUtilCreateFullURL)
public func hrUtilCreateFullURL(_ rootURL: UnsafeRawPointer?, _ linkURL: UnsafeRawPointer?,
        _ fullURLH: UnsafeMutableRawPointer?) -> Int32 { notInstalled }

/// HRUtilGetFSSpecFromURL: hrHTMLRenderingLibNotInstalledErr.
@c(HRUtilGetFSSpecFromURL)
public func hrUtilGetFSSpecFromURL(_ rootURL: UnsafeRawPointer?, _ linkURL: UnsafeRawPointer?,
        _ destSpec: UnsafeMutableRawPointer?) -> Int32 { notInstalled }

/// HRUtilGetURLFromFSSpec: hrHTMLRenderingLibNotInstalledErr.
@c(HRUtilGetURLFromFSSpec)
public func hrUtilGetURLFromFSSpec(_ fsspec: UnsafeRawPointer?, _ urlHandle: UnsafeMutableRawPointer?) -> Int32 { notInstalled }

/// HRUtilCreateFullCFURL: hrHTMLRenderingLibNotInstalledErr, with nothing given back.
@c(HRUtilCreateFullCFURL)
public func hrUtilCreateFullCFURL(_ rootString: UnsafeMutableRawPointer?, _ linkString: UnsafeMutableRawPointer?,
        _ url: UnsafeMutableRawPointer?) -> Int32 {
    url?.storeBytes(of: 0, as: UInt.self)
    return notInstalled
}

/// HRUtilGetFSRefFromURL: hrHTMLRenderingLibNotInstalledErr.
@c(HRUtilGetFSRefFromURL)
public func hrUtilGetFSRefFromURL(_ rootString: UnsafeMutableRawPointer?, _ linkString: UnsafeMutableRawPointer?,
        _ destRef: UnsafeMutableRawPointer?) -> Int32 { notInstalled }

/// HRUtilGetURLFromFSRef: hrHTMLRenderingLibNotInstalledErr, with nothing given back.
@c(HRUtilGetURLFromFSRef)
public func hrUtilGetURLFromFSRef(_ fileRef: UnsafeRawPointer?, _ url: UnsafeMutableRawPointer?) -> Int32 {
    url?.storeBytes(of: 0, as: UInt.self)
    return notInstalled
}

/// HRRegisterWasURLVisitedUPP: nothing, as no reference is one to call the procedure for.
@c(HRRegisterWasURLVisitedUPP)
public func hrRegisterWasURLVisitedUPP(_ inWasURLVisitedUPP: UnsafeMutableRawPointer?,
        _ hrRef: UnsafeMutableRawPointer?, _ inRefCon: UnsafeMutableRawPointer?) {}

/// HRUnregisterWasURLVisitedUPP: nothing.
@c(HRUnregisterWasURLVisitedUPP)
public func hrUnregisterWasURLVisitedUPP(_ hrRef: UnsafeMutableRawPointer?) {}

/// HRRegisterWasCFURLVisitedUPP: nothing, as no reference is one to call the procedure for.
@c(HRRegisterWasCFURLVisitedUPP)
public func hrRegisterWasCFURLVisitedUPP(_ inWasCFURLVisitedUPP: UnsafeMutableRawPointer?,
        _ hrRef: UnsafeMutableRawPointer?, _ inRefCon: UnsafeMutableRawPointer?) {}

/// HRUnregisterWasCFURLVisitedUPP: nothing.
@c(HRUnregisterWasCFURLVisitedUPP)
public func hrUnregisterWasCFURLVisitedUPP(_ hrRef: UnsafeMutableRawPointer?) {}

/// HRRegisterNewURLUPP: nothing, as no reference is one to call the procedure for.
@c(HRRegisterNewURLUPP)
public func hrRegisterNewURLUPP(_ inNewURLUPP: UnsafeMutableRawPointer?, _ hrRef: UnsafeMutableRawPointer?, _ inRefCon: UnsafeMutableRawPointer?) {}

/// HRUnregisterNewURLUPP: nothing.
@c(HRUnregisterNewURLUPP)
public func hrUnregisterNewURLUPP(_ hrRef: UnsafeMutableRawPointer?) {}

/// HRRegisterNewCFURLUPP: nothing, as no reference is one to call the procedure for.
@c(HRRegisterNewCFURLUPP)
public func hrRegisterNewCFURLUPP(_ inURLUPP: UnsafeMutableRawPointer?, _ hrRef: UnsafeMutableRawPointer?, _ inRefCon: UnsafeMutableRawPointer?) {}

/// HRUnregisterNewCFURLUPP: nothing.
@c(HRUnregisterNewCFURLUPP)
public func hrUnregisterNewCFURLUPP(_ hrRef: UnsafeMutableRawPointer?) {}

/// HRRegisterURLToFSSpecUPP: nothing, as no reference is one to call the procedure for.
@c(HRRegisterURLToFSSpecUPP)
public func hrRegisterURLToFSSpecUPP(_ inURLToFSSpecUPP: UnsafeMutableRawPointer?,
        _ hrRef: UnsafeMutableRawPointer?, _ inRefCon: UnsafeMutableRawPointer?) {}

/// HRUnregisterURLToFSSpecUPP: nothing.
@c(HRUnregisterURLToFSSpecUPP)
public func hrUnregisterURLToFSSpecUPP(_ hrRef: UnsafeMutableRawPointer?) {}

/// HRRegisterURLToFSRefUPP: nothing, as no reference is one to call the procedure for.
@c(HRRegisterURLToFSRefUPP)
public func hrRegisterURLToFSRefUPP(_ inURLToFSRefUPP: UnsafeMutableRawPointer?,
        _ hrRef: UnsafeMutableRawPointer?, _ inRefCon: UnsafeMutableRawPointer?) {}

/// HRUnregisterURLToFSRefUPP: nothing.
@c(HRUnregisterURLToFSRefUPP)
public func hrUnregisterURLToFSRefUPP(_ hrRef: UnsafeMutableRawPointer?) {}

// MARK: Universal procedure pointers, each of which is its procedure

/// NewHRWasURLVisitedUPP: the procedure itself.
@c(NewHRWasURLVisitedUPP)
public func newHRWasURLVisitedUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// DisposeHRWasURLVisitedUPP: nothing to free.
@c(DisposeHRWasURLVisitedUPP)
public func disposeHRWasURLVisitedUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// InvokeHRWasURLVisitedUPP: calls the procedure and gives its answer; false with none.
@c(InvokeHRWasURLVisitedUPP)
public func invokeHRWasURLVisitedUPP(_ url: UnsafeRawPointer?, _ refCon: UnsafeMutableRawPointer?,
        _ userUPP: UnsafeMutableRawPointer?) -> UInt8 {
    userUPP.map { unsafeBitCast($0, to: (@convention(c) (UnsafeRawPointer?, UnsafeMutableRawPointer?) -> UInt8).self)(url, refCon) } ?? 0
}

/// NewHRWasCFURLVisitedUPP: the procedure itself.
@c(NewHRWasCFURLVisitedUPP)
public func newHRWasCFURLVisitedUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// DisposeHRWasCFURLVisitedUPP: nothing to free.
@c(DisposeHRWasCFURLVisitedUPP)
public func disposeHRWasCFURLVisitedUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// InvokeHRWasCFURLVisitedUPP: calls the procedure and gives its answer; false with none.
@c(InvokeHRWasCFURLVisitedUPP)
public func invokeHRWasCFURLVisitedUPP(_ url: UnsafeMutableRawPointer?, _ refCon: UnsafeMutableRawPointer?,
        _ userUPP: UnsafeMutableRawPointer?) -> UInt8 {
    userUPP.map { unsafeBitCast($0, to: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> UInt8).self)(url, refCon) } ?? 0
}

/// NewHRNewURLUPP: the procedure itself.
@c(NewHRNewURLUPP)
public func newHRNewURLUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// DisposeHRNewURLUPP: nothing to free.
@c(DisposeHRNewURLUPP)
public func disposeHRNewURLUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// InvokeHRNewURLUPP: calls the procedure and gives its answer; paramErr with none.
@c(InvokeHRNewURLUPP)
public func invokeHRNewURLUPP(_ url: UnsafeRawPointer?, _ targetFrame: UnsafeRawPointer?, _ addToHistory: UInt8, _ refCon: UnsafeMutableRawPointer?,
        _ userUPP: UnsafeMutableRawPointer?) -> Int32 {
    typealias Procedure = @convention(c) (UnsafeRawPointer?, UnsafeRawPointer?, UInt8, UnsafeMutableRawPointer?) -> Int32
    return userUPP.map { unsafeBitCast($0, to: Procedure.self)(url, targetFrame, addToHistory, refCon) } ?? -50
}

/// NewHRNewCFURLUPP: the procedure itself.
@c(NewHRNewCFURLUPP)
public func newHRNewCFURLUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// DisposeHRNewCFURLUPP: nothing to free.
@c(DisposeHRNewCFURLUPP)
public func disposeHRNewCFURLUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// InvokeHRNewCFURLUPP: calls the procedure and gives its answer; paramErr with none.
@c(InvokeHRNewCFURLUPP)
public func invokeHRNewCFURLUPP(_ url: UnsafeMutableRawPointer?, _ targetString: UnsafeMutableRawPointer?,
        _ addToHistory: UInt8, _ refCon: UnsafeMutableRawPointer?,
        _ userUPP: UnsafeMutableRawPointer?) -> Int32 {
    typealias Procedure = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, UInt8, UnsafeMutableRawPointer?) -> Int32
    return userUPP.map { unsafeBitCast($0, to: Procedure.self)(url, targetString, addToHistory, refCon) } ?? -50
}

/// NewHRURLToFSSpecUPP: the procedure itself.
@c(NewHRURLToFSSpecUPP)
public func newHRURLToFSSpecUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// DisposeHRURLToFSSpecUPP: nothing to free.
@c(DisposeHRURLToFSSpecUPP)
public func disposeHRURLToFSSpecUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// InvokeHRURLToFSSpecUPP: calls the procedure and gives its answer; paramErr with none.
@c(InvokeHRURLToFSSpecUPP)
public func invokeHRURLToFSSpecUPP(_ rootURL: UnsafeRawPointer?, _ linkURL: UnsafeRawPointer?, _ fsspec: UnsafeMutableRawPointer?,
        _ urlSourceType: UInt16, _ refCon: UnsafeMutableRawPointer?,
        _ userUPP: UnsafeMutableRawPointer?) -> Int32 {
    typealias Procedure = @convention(c) (UnsafeRawPointer?, UnsafeRawPointer?, UnsafeMutableRawPointer?, UInt16, UnsafeMutableRawPointer?) -> Int32
    return userUPP.map { unsafeBitCast($0, to: Procedure.self)(rootURL, linkURL, fsspec, urlSourceType, refCon) } ?? -50
}

/// NewHRURLToFSRefUPP: the procedure itself.
@c(NewHRURLToFSRefUPP)
public func newHRURLToFSRefUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// DisposeHRURLToFSRefUPP: nothing to free.
@c(DisposeHRURLToFSRefUPP)
public func disposeHRURLToFSRefUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// InvokeHRURLToFSRefUPP: calls the procedure and gives its answer; paramErr with none.
@c(InvokeHRURLToFSRefUPP)
public func invokeHRURLToFSRefUPP(_ rootString: UnsafeMutableRawPointer?, _ linkString: UnsafeMutableRawPointer?, _ fref: UnsafeMutableRawPointer?,
        _ urlSourceType: UInt16, _ refCon: UnsafeMutableRawPointer?,
        _ userUPP: UnsafeMutableRawPointer?) -> Int32 {
    typealias Procedure = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, UInt16, UnsafeMutableRawPointer?) -> Int32
    return userUPP.map { unsafeBitCast($0, to: Procedure.self)(rootString, linkString, fref, urlSourceType, refCon) } ?? -50
}

#endif
