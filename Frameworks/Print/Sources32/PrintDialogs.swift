// PMApplication.h in the 32-bit Print on Linux: the printing dialogs and the
// print loop's calls that show status, over PrintCore's sessions, page
// formats and print settings. No dialog is shown yet: one that would be
// is dismissed at once as if the user had cancelled it, which leaves the
// object it is for unchanged, and no status is shown while a document prints.
// A call given something that isn't the object it needs answers which one
// (kPMInvalidPrintSession, kPMInvalidPrintSettings, kPMInvalidPageFormat),
// the calls that go without a session answer kPMOutOfScope outside PMBegin
// and PMEnd, and a call given a dialog answers kPMInvalidObject, as nothing
// makes one. What a call would give back is cleared first.
#if !canImport(Darwin) && !_pointerBitWidth(_64)

/// kPMInvalidPrintSession.
private let invalidSession: Int32 = -30879
/// kPMInvalidPrintSettings.
private let invalidSettings: Int32 = -30875
/// kPMInvalidPageFormat.
private let invalidPageFormat: Int32 = -30876
/// kPMOutOfScope.
private let outOfScope: Int32 = -30871
/// kPMNotImplemented.
private let notImplemented: Int32 = -30873
/// kPMInvalidObject.
private let invalidObject: Int32 = -30896
/// kPMInvalidParameter.
private let invalidParameter: Int32 = -50

// MARK: PrintCore

@_silgen_name("PrintCoreObjectKind") private func objectKind(_ object: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("PrintCoreCurrentSession") private func currentSession() -> UnsafeMutableRawPointer?
@_silgen_name("PrintCoreSessionSetSheet")
private func setSheet(_ session: UnsafeMutableRawPointer?, _ window: UnsafeMutableRawPointer?, _ done: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("PrintCoreSessionGetSheet")
private func getSheet(_ session: UnsafeMutableRawPointer?, _ window: UnsafeMutablePointer<UnsafeMutableRawPointer?>,
                      _ done: UnsafeMutablePointer<UnsafeMutableRawPointer?>) -> UInt8
@_silgen_name("PMSessionBeginDocumentNoDialog")
private func beginDocument(_ session: UnsafeMutableRawPointer?, _ settings: UnsafeMutableRawPointer?, _ format: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("PMSessionEndDocumentNoDialog") private func endDocument(_ session: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("PMSessionBeginPageNoDialog")
private func beginPage(_ session: UnsafeMutableRawPointer?, _ format: UnsafeMutableRawPointer?, _ frame: UnsafeRawPointer?) -> Int32
@_silgen_name("PMSessionEndPageNoDialog") private func endPage(_ session: UnsafeMutableRawPointer?) -> Int32

/// The kinds of reference PrintCore tells apart.
private enum Kind: Int32 { case session = 1, settings, pageFormat }

/// Why a reference isn't what a call needs, or nothing when it is. Print settings and a page format may be left
/// out where a call says so.
private func fault(_ object: UnsafeMutableRawPointer?, _ kind: Kind, optional: Bool = false) -> Int32? {
    if object == nil, optional { return nil }
    if object != nil, objectKind(object) == kind.rawValue { return nil }
    switch kind {
    case .session: return invalidSession
    case .settings: return invalidSettings
    case .pageFormat: return invalidPageFormat
    }
}

/// A dialog of a session: there is none to show, so it is dismissed as cancelled. A session whose dialogs are
/// sheets has its procedure called, as it would be when the user dismissed one.
private func dismissed(_ session: UnsafeMutableRawPointer?, _ accepted: UnsafeMutableRawPointer?, _ faults: Int32?...) -> Int32 {
    accepted?.storeBytes(of: 0, as: UInt8.self)
    if let fault = fault(session, .session) { return fault }
    for case let fault? in faults { return fault }
    var window: UnsafeMutableRawPointer?, done: UnsafeMutableRawPointer?
    if getSheet(session, &window, &done) != 0, let done { unsafeBitCast(done, to: SheetDone.self)(session, window, 0) }
    return 0
}

/// A dialog object for a program to add its own items to. Nothing makes one.
private func noDialog(_ session: UnsafeMutableRawPointer?, _ newDialog: UnsafeMutableRawPointer?, _ faults: Int32?...) -> Int32 {
    newDialog?.storeBytes(of: 0, as: UInt.self)
    if let fault = fault(session, .session) { return fault }
    for case let fault? in faults { return fault }
    return notImplemented
}

// MARK: With a session

/// PMSessionBeginDocument: starts the document, with no status shown.
@c(PMSessionBeginDocument)
public func pmSessionBeginDocument(_ printSession: UnsafeMutableRawPointer?, _ printSettings: UnsafeMutableRawPointer?,
        _ pageFormat: UnsafeMutableRawPointer?) -> Int32 {
    fault(printSession, .session) ?? fault(printSettings, .settings) ?? fault(pageFormat, .pageFormat)
        ?? beginDocument(printSession, printSettings, pageFormat)
}

/// PMSessionEndDocument: ends the document.
@c(PMSessionEndDocument)
public func pmSessionEndDocument(_ printSession: UnsafeMutableRawPointer?) -> Int32 {
    fault(printSession, .session) ?? endDocument(printSession)
}

/// PMSessionBeginPage: starts a page, in the document's format when none is given.
@c(PMSessionBeginPage)
public func pmSessionBeginPage(_ printSession: UnsafeMutableRawPointer?, _ pageFormat: UnsafeMutableRawPointer?,
        _ pageFrame: UnsafeRawPointer?) -> Int32 {
    fault(printSession, .session) ?? fault(pageFormat, .pageFormat, optional: true) ?? beginPage(printSession, pageFormat, pageFrame)
}

/// PMSessionEndPage: ends the page.
@c(PMSessionEndPage)
public func pmSessionEndPage(_ printSession: UnsafeMutableRawPointer?) -> Int32 {
    fault(printSession, .session) ?? endPage(printSession)
}

/// PMSessionPageSetupDialog: the Page Setup dialog, dismissed as cancelled.
@c(PMSessionPageSetupDialog)
public func pmSessionPageSetupDialog(_ printSession: UnsafeMutableRawPointer?, _ pageFormat: UnsafeMutableRawPointer?,
        _ accepted: UnsafeMutableRawPointer?) -> Int32 {
    dismissed(printSession, accepted, fault(pageFormat, .pageFormat))
}

/// PMSessionPrintDialog: the Print dialog, dismissed as cancelled. The page format may be left out.
@c(PMSessionPrintDialog)
public func pmSessionPrintDialog(_ printSession: UnsafeMutableRawPointer?, _ printSettings: UnsafeMutableRawPointer?,
        _ constPageFormat: UnsafeMutableRawPointer?, _ accepted: UnsafeMutableRawPointer?) -> Int32 {
    dismissed(printSession, accepted, fault(printSettings, .settings), fault(constPageFormat, .pageFormat, optional: true))
}

/// PMSessionPageSetupDialogInit: no dialog object is made.
@c(PMSessionPageSetupDialogInit)
public func pmSessionPageSetupDialogInit(_ printSession: UnsafeMutableRawPointer?, _ pageFormat: UnsafeMutableRawPointer?,
        _ newDialog: UnsafeMutableRawPointer?) -> Int32 {
    noDialog(printSession, newDialog, fault(pageFormat, .pageFormat))
}

/// PMSessionPrintDialogInit: no dialog object is made.
@c(PMSessionPrintDialogInit)
public func pmSessionPrintDialogInit(_ printSession: UnsafeMutableRawPointer?, _ printSettings: UnsafeMutableRawPointer?,
        _ constPageFormat: UnsafeMutableRawPointer?, _ newDialog: UnsafeMutableRawPointer?) -> Int32 {
    noDialog(printSession, newDialog, fault(printSettings, .settings), fault(constPageFormat, .pageFormat, optional: true))
}

/// PMSessionPrintDialogMain: the Print dialog, dismissed as cancelled. There is no dialog for the procedure to set up.
@c(PMSessionPrintDialogMain)
public func pmSessionPrintDialogMain(_ printSession: UnsafeMutableRawPointer?, _ printSettings: UnsafeMutableRawPointer?,
        _ constPageFormat: UnsafeMutableRawPointer?,
        _ accepted: UnsafeMutableRawPointer?, _ myInitProc: UnsafeMutableRawPointer?) -> Int32 {
    dismissed(printSession, accepted, fault(printSettings, .settings), fault(constPageFormat, .pageFormat, optional: true))
}

/// PMSessionPageSetupDialogMain: the Page Setup dialog, dismissed as cancelled. There is no dialog for the procedure to set up.
@c(PMSessionPageSetupDialogMain)
public func pmSessionPageSetupDialogMain(_ printSession: UnsafeMutableRawPointer?, _ pageFormat: UnsafeMutableRawPointer?,
        _ accepted: UnsafeMutableRawPointer?, _ myInitProc: UnsafeMutableRawPointer?) -> Int32 {
    dismissed(printSession, accepted, fault(pageFormat, .pageFormat))
}

/// PMSessionUseSheets: makes the session's dialogs sheets of a window, or with no window, dialogs of their own again.
@c(PMSessionUseSheets)
public func pmSessionUseSheets(_ printSession: UnsafeMutableRawPointer?, _ documentWindow: UnsafeMutableRawPointer?,
        _ sheetDoneProc: UnsafeMutableRawPointer?) -> Int32 {
    fault(printSession, .session) ?? setSheet(printSession, documentWindow, sheetDoneProc)
}

// MARK: Between PMBegin and PMEnd

/// PMBeginDocument: starts the document of PMBegin's session. The printing context is that session.
@c(PMBeginDocument)
public func pmBeginDocument(_ printSettings: UnsafeMutableRawPointer?, _ pageFormat: UnsafeMutableRawPointer?,
        _ printContext: UnsafeMutableRawPointer?) -> Int32 {
    printContext?.storeBytes(of: 0, as: UInt.self)
    guard let session = currentSession() else { return outOfScope }
    let result = pmSessionBeginDocument(session, printSettings, pageFormat)
    if result == 0 { printContext?.storeBytes(of: UInt(bitPattern: session), as: UInt.self) }
    return result
}

/// The session of PMBegin when a printing context is the one PMBeginDocument gave, or why not.
private func session(ofContext context: UnsafeMutableRawPointer?) -> (UnsafeMutableRawPointer?, Int32) {
    guard let session = currentSession() else { return (nil, outOfScope) }
    return context == session ? (session, 0) : (nil, invalidParameter)
}

/// PMEndDocument: ends the document.
@c(PMEndDocument)
public func pmEndDocument(_ printContext: UnsafeMutableRawPointer?) -> Int32 {
    let (session, fault) = session(ofContext: printContext)
    return session == nil ? fault : endDocument(session)
}

/// PMBeginPage: starts a page of the document.
@c(PMBeginPage)
public func pmBeginPage(_ printContext: UnsafeMutableRawPointer?, _ pageFrame: UnsafeRawPointer?) -> Int32 {
    let (session, fault) = session(ofContext: printContext)
    return session == nil ? fault : beginPage(session, nil, pageFrame)
}

/// PMEndPage: ends the page.
@c(PMEndPage)
public func pmEndPage(_ printContext: UnsafeMutableRawPointer?) -> Int32 {
    let (session, fault) = session(ofContext: printContext)
    return session == nil ? fault : endPage(session)
}

/// PMPageSetupDialog: the Page Setup dialog, dismissed as cancelled.
@c(PMPageSetupDialog)
public func pmPageSetupDialog(_ pageFormat: UnsafeMutableRawPointer?, _ accepted: UnsafeMutableRawPointer?) -> Int32 {
    accepted?.storeBytes(of: 0, as: UInt8.self)
    guard let session = currentSession() else { return outOfScope }
    return pmSessionPageSetupDialog(session, pageFormat, accepted)
}

/// PMPrintDialog: the Print dialog, dismissed as cancelled.
@c(PMPrintDialog)
public func pmPrintDialog(_ printSettings: UnsafeMutableRawPointer?, _ constPageFormat: UnsafeMutableRawPointer?,
        _ accepted: UnsafeMutableRawPointer?) -> Int32 {
    accepted?.storeBytes(of: 0, as: UInt8.self)
    guard let session = currentSession() else { return outOfScope }
    return pmSessionPrintDialog(session, printSettings, constPageFormat, accepted)
}

/// PMPageSetupDialogInit: no dialog object is made.
@c(PMPageSetupDialogInit)
public func pmPageSetupDialogInit(_ pageFormat: UnsafeMutableRawPointer?, _ newDialog: UnsafeMutableRawPointer?) -> Int32 {
    newDialog?.storeBytes(of: 0, as: UInt.self)
    guard let session = currentSession() else { return outOfScope }
    return pmSessionPageSetupDialogInit(session, pageFormat, newDialog)
}

/// PMPrintDialogInit: no dialog object is made.
@c(PMPrintDialogInit)
public func pmPrintDialogInit(_ printSettings: UnsafeMutableRawPointer?, _ newDialog: UnsafeMutableRawPointer?) -> Int32 {
    newDialog?.storeBytes(of: 0, as: UInt.self)
    guard let session = currentSession() else { return outOfScope }
    return pmSessionPrintDialogInit(session, printSettings, nil, newDialog)
}

/// PMPrintDialogInitWithPageFormat: no dialog object is made.
@c(PMPrintDialogInitWithPageFormat)
public func pmPrintDialogInitWithPageFormat(_ printSettings: UnsafeMutableRawPointer?, _ constPageFormat: UnsafeMutableRawPointer?,
        _ newDialog: UnsafeMutableRawPointer?) -> Int32 {
    newDialog?.storeBytes(of: 0, as: UInt.self)
    guard let session = currentSession() else { return outOfScope }
    return pmSessionPrintDialogInit(session, printSettings, constPageFormat, newDialog)
}

/// PMPrintDialogMain: the Print dialog, dismissed as cancelled.
@c(PMPrintDialogMain)
public func pmPrintDialogMain(_ printSettings: UnsafeMutableRawPointer?, _ constPageFormat: UnsafeMutableRawPointer?,
        _ accepted: UnsafeMutableRawPointer?, _ myInitProc: UnsafeMutableRawPointer?) -> Int32 {
    accepted?.storeBytes(of: 0, as: UInt8.self)
    guard let session = currentSession() else { return outOfScope }
    return pmSessionPrintDialogMain(session, printSettings, constPageFormat, accepted, myInitProc)
}

/// PMPageSetupDialogMain: the Page Setup dialog, dismissed as cancelled.
@c(PMPageSetupDialogMain)
public func pmPageSetupDialogMain(_ pageFormat: UnsafeMutableRawPointer?, _ accepted: UnsafeMutableRawPointer?,
        _ myInitProc: UnsafeMutableRawPointer?) -> Int32 {
    accepted?.storeBytes(of: 0, as: UInt8.self)
    guard let session = currentSession() else { return outOfScope }
    return pmSessionPageSetupDialogMain(session, pageFormat, accepted, myInitProc)
}

// MARK: Dialog objects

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

/// PMSessionEnablePrinterPresets: the Print dialog would show presets for a kind of graphics; there are none to show.
@c(PMSessionEnablePrinterPresets)
public func pmSessionEnablePrinterPresets(_ session: UnsafeMutableRawPointer?, _ graphicsType: UnsafeMutableRawPointer?) -> Int32 {
    fault(session, .session) ?? 0
}

/// PMSessionDisablePrinterPresets: the Print dialog shows no presets, as it does to begin with.
@c(PMSessionDisablePrinterPresets)
public func pmSessionDisablePrinterPresets(_ session: UnsafeMutableRawPointer?) -> Int32 { fault(session, .session) ?? 0 }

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
