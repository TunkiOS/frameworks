// PMApplication.h in the 32-bit Print on Linux: the printing dialogs and the
// print loop's calls that show status. There is no printing system here to
// make a printing session, a page format or print settings with, so a call
// given a session answers kPMInvalidPrintSession, the calls that go without
// one, which are valid only inside PMBegin and PMEnd, answer kPMOutOfScope,
// and a call given a dialog answers kPMInvalidObject. No dialog is shown,
// and what a call would give back is cleared first.
#if !canImport(Darwin) && !_pointerBitWidth(_64)

/// kPMInvalidPrintSession.
private let invalidSession: Int32 = -30879
/// kPMOutOfScope.
private let outOfScope: Int32 = -30871
/// kPMInvalidObject.
private let invalidObject: Int32 = -30896

/// PMSessionBeginDocument: kPMInvalidPrintSession.
@c(PMSessionBeginDocument)
public func pmSessionBeginDocument(_ printSession: UnsafeMutableRawPointer?, _ printSettings: UnsafeMutableRawPointer?,
        _ pageFormat: UnsafeMutableRawPointer?) -> Int32 { invalidSession }

/// PMSessionEndDocument: kPMInvalidPrintSession.
@c(PMSessionEndDocument)
public func pmSessionEndDocument(_ printSession: UnsafeMutableRawPointer?) -> Int32 { invalidSession }

/// PMSessionBeginPage: kPMInvalidPrintSession.
@c(PMSessionBeginPage)
public func pmSessionBeginPage(_ printSession: UnsafeMutableRawPointer?, _ pageFormat: UnsafeMutableRawPointer?,
        _ pageFrame: UnsafeRawPointer?) -> Int32 { invalidSession }

/// PMSessionEndPage: kPMInvalidPrintSession.
@c(PMSessionEndPage)
public func pmSessionEndPage(_ printSession: UnsafeMutableRawPointer?) -> Int32 { invalidSession }

/// PMSessionPageSetupDialog: kPMInvalidPrintSession, with nothing given back.
@c(PMSessionPageSetupDialog)
public func pmSessionPageSetupDialog(_ printSession: UnsafeMutableRawPointer?, _ pageFormat: UnsafeMutableRawPointer?,
        _ accepted: UnsafeMutableRawPointer?) -> Int32 {
    accepted?.storeBytes(of: 0, as: UInt8.self)
    return invalidSession
}

/// PMSessionPrintDialog: kPMInvalidPrintSession, with nothing given back.
@c(PMSessionPrintDialog)
public func pmSessionPrintDialog(_ printSession: UnsafeMutableRawPointer?, _ printSettings: UnsafeMutableRawPointer?,
        _ constPageFormat: UnsafeMutableRawPointer?, _ accepted: UnsafeMutableRawPointer?) -> Int32 {
    accepted?.storeBytes(of: 0, as: UInt8.self)
    return invalidSession
}

/// PMSessionPageSetupDialogInit: kPMInvalidPrintSession, with nothing given back.
@c(PMSessionPageSetupDialogInit)
public func pmSessionPageSetupDialogInit(_ printSession: UnsafeMutableRawPointer?, _ pageFormat: UnsafeMutableRawPointer?,
        _ newDialog: UnsafeMutableRawPointer?) -> Int32 {
    newDialog?.storeBytes(of: 0, as: UInt.self)
    return invalidSession
}

/// PMSessionPrintDialogInit: kPMInvalidPrintSession, with nothing given back.
@c(PMSessionPrintDialogInit)
public func pmSessionPrintDialogInit(_ printSession: UnsafeMutableRawPointer?, _ printSettings: UnsafeMutableRawPointer?,
        _ constPageFormat: UnsafeMutableRawPointer?, _ newDialog: UnsafeMutableRawPointer?) -> Int32 {
    newDialog?.storeBytes(of: 0, as: UInt.self)
    return invalidSession
}

/// PMSessionPrintDialogMain: kPMInvalidPrintSession, with nothing given back.
@c(PMSessionPrintDialogMain)
public func pmSessionPrintDialogMain(_ printSession: UnsafeMutableRawPointer?, _ printSettings: UnsafeMutableRawPointer?,
        _ constPageFormat: UnsafeMutableRawPointer?,
        _ accepted: UnsafeMutableRawPointer?, _ myInitProc: UnsafeMutableRawPointer?) -> Int32 {
    accepted?.storeBytes(of: 0, as: UInt8.self)
    return invalidSession
}

/// PMSessionPageSetupDialogMain: kPMInvalidPrintSession, with nothing given back.
@c(PMSessionPageSetupDialogMain)
public func pmSessionPageSetupDialogMain(_ printSession: UnsafeMutableRawPointer?, _ pageFormat: UnsafeMutableRawPointer?,
        _ accepted: UnsafeMutableRawPointer?, _ myInitProc: UnsafeMutableRawPointer?) -> Int32 {
    accepted?.storeBytes(of: 0, as: UInt8.self)
    return invalidSession
}

/// PMSessionUseSheets: kPMInvalidPrintSession.
@c(PMSessionUseSheets)
public func pmSessionUseSheets(_ printSession: UnsafeMutableRawPointer?, _ documentWindow: UnsafeMutableRawPointer?,
        _ sheetDoneProc: UnsafeMutableRawPointer?) -> Int32 { invalidSession }

/// PMBeginDocument: kPMOutOfScope, with nothing given back.
@c(PMBeginDocument)
public func pmBeginDocument(_ printSettings: UnsafeMutableRawPointer?, _ pageFormat: UnsafeMutableRawPointer?,
        _ printContext: UnsafeMutableRawPointer?) -> Int32 {
    printContext?.storeBytes(of: 0, as: UInt.self)
    return outOfScope
}

/// PMEndDocument: kPMOutOfScope.
@c(PMEndDocument)
public func pmEndDocument(_ printContext: UnsafeMutableRawPointer?) -> Int32 { outOfScope }

/// PMBeginPage: kPMOutOfScope.
@c(PMBeginPage)
public func pmBeginPage(_ printContext: UnsafeMutableRawPointer?, _ pageFrame: UnsafeRawPointer?) -> Int32 { outOfScope }

/// PMEndPage: kPMOutOfScope.
@c(PMEndPage)
public func pmEndPage(_ printContext: UnsafeMutableRawPointer?) -> Int32 { outOfScope }

/// PMPageSetupDialog: kPMOutOfScope, with nothing given back.
@c(PMPageSetupDialog)
public func pmPageSetupDialog(_ pageFormat: UnsafeMutableRawPointer?, _ accepted: UnsafeMutableRawPointer?) -> Int32 {
    accepted?.storeBytes(of: 0, as: UInt8.self)
    return outOfScope
}

/// PMPrintDialog: kPMOutOfScope, with nothing given back.
@c(PMPrintDialog)
public func pmPrintDialog(_ printSettings: UnsafeMutableRawPointer?, _ constPageFormat: UnsafeMutableRawPointer?,
        _ accepted: UnsafeMutableRawPointer?) -> Int32 {
    accepted?.storeBytes(of: 0, as: UInt8.self)
    return outOfScope
}

/// PMPageSetupDialogInit: kPMOutOfScope, with nothing given back.
@c(PMPageSetupDialogInit)
public func pmPageSetupDialogInit(_ pageFormat: UnsafeMutableRawPointer?, _ newDialog: UnsafeMutableRawPointer?) -> Int32 {
    newDialog?.storeBytes(of: 0, as: UInt.self)
    return outOfScope
}

/// PMPrintDialogInit: kPMOutOfScope, with nothing given back.
@c(PMPrintDialogInit)
public func pmPrintDialogInit(_ printSettings: UnsafeMutableRawPointer?, _ newDialog: UnsafeMutableRawPointer?) -> Int32 {
    newDialog?.storeBytes(of: 0, as: UInt.self)
    return outOfScope
}

/// PMPrintDialogInitWithPageFormat: kPMOutOfScope, with nothing given back.
@c(PMPrintDialogInitWithPageFormat)
public func pmPrintDialogInitWithPageFormat(_ printSettings: UnsafeMutableRawPointer?, _ constPageFormat: UnsafeMutableRawPointer?,
        _ newDialog: UnsafeMutableRawPointer?) -> Int32 {
    newDialog?.storeBytes(of: 0, as: UInt.self)
    return outOfScope
}

/// PMPrintDialogMain: kPMOutOfScope, with nothing given back.
@c(PMPrintDialogMain)
public func pmPrintDialogMain(_ printSettings: UnsafeMutableRawPointer?, _ constPageFormat: UnsafeMutableRawPointer?,
        _ accepted: UnsafeMutableRawPointer?, _ myInitProc: UnsafeMutableRawPointer?) -> Int32 {
    accepted?.storeBytes(of: 0, as: UInt8.self)
    return outOfScope
}

/// PMPageSetupDialogMain: kPMOutOfScope, with nothing given back.
@c(PMPageSetupDialogMain)
public func pmPageSetupDialogMain(_ pageFormat: UnsafeMutableRawPointer?, _ accepted: UnsafeMutableRawPointer?,
        _ myInitProc: UnsafeMutableRawPointer?) -> Int32 {
    accepted?.storeBytes(of: 0, as: UInt8.self)
    return outOfScope
}

/// PMGetDialogPtr: kPMInvalidObject, with nothing given back.
@c(PMGetDialogPtr)
public func pmGetDialogPtr(_ pmDialog: UnsafeMutableRawPointer?, _ theDialog: UnsafeMutableRawPointer?) -> Int32 {
    theDialog?.storeBytes(of: 0, as: UInt.self)
    return invalidObject
}

/// PMGetModalFilterProc: kPMInvalidObject, with nothing given back.
@c(PMGetModalFilterProc)
public func pmGetModalFilterProc(_ pmDialog: UnsafeMutableRawPointer?, _ filterProc: UnsafeMutableRawPointer?) -> Int32 {
    filterProc?.storeBytes(of: 0, as: UInt.self)
    return invalidObject
}

/// PMSetModalFilterProc: kPMInvalidObject.
@c(PMSetModalFilterProc)
public func pmSetModalFilterProc(_ pmDialog: UnsafeMutableRawPointer?, _ filterProc: UnsafeMutableRawPointer?) -> Int32 { invalidObject }

/// PMGetItemProc: kPMInvalidObject, with nothing given back.
@c(PMGetItemProc)
public func pmGetItemProc(_ pmDialog: UnsafeMutableRawPointer?, _ itemProc: UnsafeMutableRawPointer?) -> Int32 {
    itemProc?.storeBytes(of: 0, as: UInt.self)
    return invalidObject
}

/// PMSetItemProc: kPMInvalidObject.
@c(PMSetItemProc)
public func pmSetItemProc(_ pmDialog: UnsafeMutableRawPointer?, _ itemProc: UnsafeMutableRawPointer?) -> Int32 { invalidObject }

/// PMGetDialogAccepted: kPMInvalidObject, with nothing given back.
@c(PMGetDialogAccepted)
public func pmGetDialogAccepted(_ pmDialog: UnsafeMutableRawPointer?, _ process: UnsafeMutableRawPointer?) -> Int32 {
    process?.storeBytes(of: 0, as: UInt8.self)
    return invalidObject
}

/// PMSetDialogAccepted: kPMInvalidObject.
@c(PMSetDialogAccepted)
public func pmSetDialogAccepted(_ pmDialog: UnsafeMutableRawPointer?, _ process: UInt8) -> Int32 { invalidObject }

/// PMGetDialogDone: kPMInvalidObject, with nothing given back.
@c(PMGetDialogDone)
public func pmGetDialogDone(_ pmDialog: UnsafeMutableRawPointer?, _ done: UnsafeMutableRawPointer?) -> Int32 {
    done?.storeBytes(of: 0, as: UInt8.self)
    return invalidObject
}

/// PMSetDialogDone: kPMInvalidObject.
@c(PMSetDialogDone)
public func pmSetDialogDone(_ pmDialog: UnsafeMutableRawPointer?, _ done: UInt8) -> Int32 { invalidObject }

/// PMSessionEnablePrinterPresets: kPMInvalidPrintSession.
@c(PMSessionEnablePrinterPresets)
public func pmSessionEnablePrinterPresets(_ session: UnsafeMutableRawPointer?, _ graphicsType: UnsafeMutableRawPointer?) -> Int32 { invalidSession }

/// PMSessionDisablePrinterPresets: kPMInvalidPrintSession.
@c(PMSessionDisablePrinterPresets)
public func pmSessionDisablePrinterPresets(_ session: UnsafeMutableRawPointer?) -> Int32 { invalidSession }

// MARK: Universal procedure pointers, each of which is its procedure

/// A dialog item procedure: the dialog and the item hit.
private typealias Item = @convention(c) (UnsafeMutableRawPointer?, Int16) -> Void
/// A dialog initialization procedure: the print settings or the page format, and where the dialog is.
private typealias DialogInit = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void
/// A sheet's completion procedure: the session, the document's window, and whether the user accepted.
private typealias SheetDone = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, UInt8) -> Void

/// NewPMItemUPP: the procedure itself.
@c(NewPMItemUPP)
public func newPMItemUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// DisposePMItemUPP: nothing to free.
@c(DisposePMItemUPP)
public func disposePMItemUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// NewPMPrintDialogInitUPP: the procedure itself.
@c(NewPMPrintDialogInitUPP)
public func newPMPrintDialogInitUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// DisposePMPrintDialogInitUPP: nothing to free.
@c(DisposePMPrintDialogInitUPP)
public func disposePMPrintDialogInitUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// NewPMPageSetupDialogInitUPP: the procedure itself.
@c(NewPMPageSetupDialogInitUPP)
public func newPMPageSetupDialogInitUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// DisposePMPageSetupDialogInitUPP: nothing to free.
@c(DisposePMPageSetupDialogInitUPP)
public func disposePMPageSetupDialogInitUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// NewPMSheetDoneUPP: the procedure itself.
@c(NewPMSheetDoneUPP)
public func newPMSheetDoneUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// DisposePMSheetDoneUPP: nothing to free.
@c(DisposePMSheetDoneUPP)
public func disposePMSheetDoneUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// InvokePMItemUPP: calls the procedure, if there is one.
@c(InvokePMItemUPP)
public func invokePMItemUPP(_ theDialog: UnsafeMutableRawPointer?, _ item: Int16, _ userUPP: UnsafeMutableRawPointer?) {
    userUPP.map { unsafeBitCast($0, to: Item.self)(theDialog, item) }
}

/// InvokePMPrintDialogInitUPP: calls the procedure, if there is one.
@c(InvokePMPrintDialogInitUPP)
public func invokePMPrintDialogInitUPP(_ printSettings: UnsafeMutableRawPointer?, _ theDialog: UnsafeMutableRawPointer?,
                                       _ userUPP: UnsafeMutableRawPointer?) {
    userUPP.map { unsafeBitCast($0, to: DialogInit.self)(printSettings, theDialog) }
}

/// InvokePMPageSetupDialogInitUPP: calls the procedure, if there is one.
@c(InvokePMPageSetupDialogInitUPP)
public func invokePMPageSetupDialogInitUPP(_ pageFormat: UnsafeMutableRawPointer?, _ theDialog: UnsafeMutableRawPointer?,
                                           _ userUPP: UnsafeMutableRawPointer?) {
    userUPP.map { unsafeBitCast($0, to: DialogInit.self)(pageFormat, theDialog) }
}

/// InvokePMSheetDoneUPP: calls the procedure, if there is one.
@c(InvokePMSheetDoneUPP)
public func invokePMSheetDoneUPP(_ printSession: UnsafeMutableRawPointer?, _ documentWindow: UnsafeMutableRawPointer?, _ accepted: UInt8,
                                 _ userUPP: UnsafeMutableRawPointer?) {
    userUPP.map { unsafeBitCast($0, to: SheetDone.self)(printSession, documentWindow, accepted) }
}
#endif
