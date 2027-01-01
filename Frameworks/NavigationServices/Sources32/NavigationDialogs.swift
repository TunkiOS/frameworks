// Navigation.h's dialog references in the 32-bit NavigationServices on Linux:
// the dialogs a program makes, configures, runs and reads the outcome of.
// Running an alert shows it. A file dialog has no window yet, so running
// one ends at once as though the user had canceled it. Either way the event
// procedure hears that the dialog started, what the user did, and that it
// ended, in that order, before NavDialogRun returns.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteNavigation

private let parameterError: Int32 = -50
/// kNavWrongDialogStateErr: the dialog must be running and isn't, or the other way round.
private let wrongState: Int32 = -5694
/// kNavWrongDialogClassErr: not a call for this kind of dialog.
private let wrongClass: Int32 = -5695
/// kNavCustomControlMessageFailedErr: a control message that wasn't taken.
private let messageFailed: Int32 = -5697

/// kNavUserActionNone and kNavUserActionCancel.
private let noAction: UInt32 = 0, cancelAction: UInt32 = 1
/// kNavCBStart, kNavCBTerminate and kNavCBUserAction.
private let startMessage: Int32 = 2, terminateMessage: Int32 = 3, userActionMessage: Int32 = 12
/// kNavCtlCancel, kNavCtlAccept and kNavCtlTerminate.
private let cancelControl: Int32 = 15, acceptControl: Int32 = 16, terminateControl: Int32 = 30

// Core Foundation's, for the save file name a dialog keeps.
@_silgen_name("CFRetain")
private func retainObject(_ object: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer
@_silgen_name("CFRelease")
private func releaseObject(_ object: UnsafeMutableRawPointer)

/// An event procedure: the message, the callback record, and the program's own data.
private typealias EventProcedure = @convention(c) (Int32, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void

/// What a NavDialogRef points to.
private final class NavigationDialog {

    enum Kind {
        case getFile, putFile, askReviewDocuments, askSaveChanges, askDiscardChanges
        case chooseFile, chooseFolder, chooseVolume, chooseObject, newFolder
    }

    let kind: Kind
    let eventProcedure: UnsafeMutableRawPointer?
    let clientData: UnsafeMutableRawPointer?
    /// What one of the three alerts asks; nil for a file dialog.
    var alert: NavAlert?
    /// The name in a Save dialog's field, a CFString the dialog holds a reference to.
    var saveFileName: UnsafeMutableRawPointer?
    var isExtensionHidden = false
    var userAction = noAction
    var isRunning = false
    /// Whether the program ended the run itself, with kNavCtlTerminate.
    var isTerminated = false
    /// Whether NavDialogDispose came while the dialog was running.
    var isDisposed = false

    init(kind: Kind, eventProcedure: UnsafeMutableRawPointer?, clientData: UnsafeMutableRawPointer?) {
        self.kind = kind
        self.eventProcedure = eventProcedure
        self.clientData = clientData
    }

    deinit {
        saveFileName.map(releaseObject)
    }

    var reference: UnsafeMutableRawPointer { Unmanaged.passUnretained(self).toOpaque() }

    func setSaveFileName(_ name: UnsafeMutableRawPointer?) {
        let kept = name.map(retainObject)
        saveFileName.map(releaseObject)
        saveFileName = kept
    }

    /// Calls the event procedure, if there is one and the dialog is still the program's.
    func send(_ message: Int32) {
        guard let eventProcedure, !isDisposed else { return }
        // A NavCBRec: its version, 1, then the dialog at 2, no window, empty rectangles, no event, and the user's
        // action at 32.
        let record = UnsafeMutableRawPointer.allocate(byteCount: 254, alignment: 4)
        defer { record.deallocate() }
        record.initializeMemory(as: UInt8.self, repeating: 0, count: 254)
        record.storeBytes(of: 1, as: UInt16.self)
        record.storeBytes(of: UInt(bitPattern: reference), toByteOffset: 2, as: UInt.self)
        record.storeBytes(of: userAction, toByteOffset: 32, as: UInt32.self)
        unsafeBitCast(eventProcedure, to: EventProcedure.self)(message, record, clientData)
    }
}

/// The dialogs made and not yet disposed of, by their references.
private var dialogs: [UInt: NavigationDialog] = [:]

private func dialog(_ reference: UnsafeMutableRawPointer?) -> NavigationDialog? {
    reference.flatMap { dialogs[UInt(bitPattern: $0)] }
}

/// One of the creation options' CFStrings, as text; empty with no options or no string.
private func text(_ options: UnsafeRawPointer?, at offset: Int) -> String {
    stringText(options.flatMap { UnsafeRawPointer(bitPattern: $0.loadUnaligned(fromByteOffset: offset, as: UInt.self)) })
}

/// NavDialogCreationOptions' saveFileName and message.
private let saveFileNameOffset = 26, messageOffset = 30

/// Makes a dialog from creation options, of which a Save dialog keeps the save file name and an alert its text.
private func makeDialog(_ kind: NavigationDialog.Kind, _ options: UnsafeRawPointer?, _ eventProcedure: UnsafeMutableRawPointer?,
                        _ clientData: UnsafeMutableRawPointer?, _ outDialog: UnsafeMutableRawPointer?, alert: NavAlert? = nil) -> Int32 {
    guard let outDialog else { return parameterError }
    let made = NavigationDialog(kind: kind, eventProcedure: eventProcedure, clientData: clientData)
    made.alert = alert
    if kind == .putFile, let options {
        made.setSaveFileName(UnsafeMutableRawPointer(bitPattern: options.loadUnaligned(fromByteOffset: saveFileNameOffset, as: UInt.self)))
    }
    dialogs[UInt(bitPattern: made.reference)] = made
    outDialog.storeBytes(of: UInt(bitPattern: made.reference), as: UInt.self)
    return 0
}

// MARK: Making a dialog

/// NavCreateGetFileDialog: an Open dialog. paramErr with nowhere to put it.
@c(NavCreateGetFileDialog)
public func navCreateGetFileDialog(_ inOptions: UnsafeRawPointer?, _ inTypeList: UnsafeMutableRawPointer?, _ inEventProc: UnsafeMutableRawPointer?,
                                   _ inPreviewProc: UnsafeMutableRawPointer?, _ inFilterProc: UnsafeMutableRawPointer?,
                                   _ inClientData: UnsafeMutableRawPointer?, _ outDialog: UnsafeMutableRawPointer?) -> Int32 {
    makeDialog(.getFile, inOptions, inEventProc, inClientData, outDialog)
}

/// NavCreatePutFileDialog: a Save dialog, whose file name starts as the options' save file name.
@c(NavCreatePutFileDialog)
public func navCreatePutFileDialog(_ inOptions: UnsafeRawPointer?, _ inFileType: UInt32, _ inFileCreator: UInt32,
                                   _ inEventProc: UnsafeMutableRawPointer?, _ inClientData: UnsafeMutableRawPointer?,
                                   _ outDialog: UnsafeMutableRawPointer?) -> Int32 {
    makeDialog(.putFile, inOptions, inEventProc, inClientData, outDialog)
}

/// NavCreateAskReviewDocumentsDialog: the alert that asks whether to review that many unsaved documents before
/// quitting; zero is for a program that doesn't know how many.
@c(NavCreateAskReviewDocumentsDialog)
public func navCreateAskReviewDocumentsDialog(_ inOptions: UnsafeRawPointer?, _ inDocumentCount: UInt32, _ inEventProc: UnsafeMutableRawPointer?,
                                              _ inClientData: UnsafeMutableRawPointer?, _ outDialog: UnsafeMutableRawPointer?) -> Int32 {
    makeDialog(.askReviewDocuments, inOptions, inEventProc, inClientData, outDialog,
               alert: .reviewDocuments(count: Int(inDocumentCount)))
}

/// NavCreateAskSaveChangesDialog: the alert that asks whether to save the changes to the options' save file, for
/// the reason given, or the options' message in place of that question.
@c(NavCreateAskSaveChangesDialog)
public func navCreateAskSaveChangesDialog(_ inOptions: UnsafeRawPointer?, _ inAction: UInt32, _ inEventProc: UnsafeMutableRawPointer?,
                                          _ inClientData: UnsafeMutableRawPointer?, _ outDialog: UnsafeMutableRawPointer?) -> Int32 {
    makeDialog(.askSaveChanges, inOptions, inEventProc, inClientData, outDialog,
               alert: .saveChanges(action: NavAskSaveChangesAction(rawValue: inAction) ?? .other,
                                   documentName: text(inOptions, at: saveFileNameOffset),
                                   customMessage: text(inOptions, at: messageOffset)))
}

/// NavCreateAskDiscardChangesDialog: the alert that asks whether to go back to the saved document, which the
/// options must name: paramErr with no save file name in them.
@c(NavCreateAskDiscardChangesDialog)
public func navCreateAskDiscardChangesDialog(_ inOptions: UnsafeRawPointer?, _ inEventProc: UnsafeMutableRawPointer?,
                                             _ inClientData: UnsafeMutableRawPointer?, _ outDialog: UnsafeMutableRawPointer?) -> Int32 {
    guard let inOptions, inOptions.loadUnaligned(fromByteOffset: saveFileNameOffset, as: UInt.self) != 0 else { return parameterError }
    return makeDialog(.askDiscardChanges, inOptions, inEventProc, inClientData, outDialog,
                      alert: .discardChanges(documentName: text(inOptions, at: saveFileNameOffset)))
}

/// NavCreateChooseFileDialog: a dialog that picks one file.
@c(NavCreateChooseFileDialog)
public func navCreateChooseFileDialog(_ inOptions: UnsafeRawPointer?, _ inTypeList: UnsafeMutableRawPointer?, _ inEventProc: UnsafeMutableRawPointer?,
                                      _ inPreviewProc: UnsafeMutableRawPointer?, _ inFilterProc: UnsafeMutableRawPointer?,
                                      _ inClientData: UnsafeMutableRawPointer?, _ outDialog: UnsafeMutableRawPointer?) -> Int32 {
    makeDialog(.chooseFile, inOptions, inEventProc, inClientData, outDialog)
}

/// NavCreateChooseFolderDialog: a dialog that picks a folder.
@c(NavCreateChooseFolderDialog)
public func navCreateChooseFolderDialog(_ inOptions: UnsafeRawPointer?, _ inEventProc: UnsafeMutableRawPointer?,
                                        _ inFilterProc: UnsafeMutableRawPointer?, _ inClientData: UnsafeMutableRawPointer?,
                                        _ outDialog: UnsafeMutableRawPointer?) -> Int32 {
    makeDialog(.chooseFolder, inOptions, inEventProc, inClientData, outDialog)
}

/// NavCreateChooseVolumeDialog: a dialog that picks a volume.
@c(NavCreateChooseVolumeDialog)
public func navCreateChooseVolumeDialog(_ inOptions: UnsafeRawPointer?, _ inEventProc: UnsafeMutableRawPointer?,
                                        _ inFilterProc: UnsafeMutableRawPointer?, _ inClientData: UnsafeMutableRawPointer?,
                                        _ outDialog: UnsafeMutableRawPointer?) -> Int32 {
    makeDialog(.chooseVolume, inOptions, inEventProc, inClientData, outDialog)
}

/// NavCreateChooseObjectDialog: a dialog that picks a file, a folder or a volume.
@c(NavCreateChooseObjectDialog)
public func navCreateChooseObjectDialog(_ inOptions: UnsafeRawPointer?, _ inEventProc: UnsafeMutableRawPointer?,
                                        _ inPreviewProc: UnsafeMutableRawPointer?, _ inFilterProc: UnsafeMutableRawPointer?,
                                        _ inClientData: UnsafeMutableRawPointer?, _ outDialog: UnsafeMutableRawPointer?) -> Int32 {
    makeDialog(.chooseObject, inOptions, inEventProc, inClientData, outDialog)
}

/// NavCreateNewFolderDialog: a dialog that makes a folder.
@c(NavCreateNewFolderDialog)
public func navCreateNewFolderDialog(_ inOptions: UnsafeRawPointer?, _ inEventProc: UnsafeMutableRawPointer?,
                                     _ inClientData: UnsafeMutableRawPointer?, _ outDialog: UnsafeMutableRawPointer?) -> Int32 {
    makeDialog(.newFolder, inOptions, inEventProc, inClientData, outDialog)
}

// MARK: Running a dialog

/// NavDialogRun: runs a dialog. An alert is shown until a button ends it; a file dialog ends as canceled. The
/// event procedure hears kNavCBStart, kNavCBUserAction and kNavCBTerminate before this returns; a program that
/// answers the first with kNavCtlTerminate ends the run with no user action, and no alert is shown. paramErr for
/// what isn't a dialog, kNavWrongDialogStateErr for one already running.
@c(NavDialogRun)
public func navDialogRun(_ inDialog: UnsafeMutableRawPointer?) -> Int32 {
    guard let running = dialog(inDialog) else { return parameterError }
    guard !running.isRunning else { return wrongState }
    running.isRunning = true
    running.isTerminated = false
    running.userAction = noAction
    running.send(startMessage)
    if !running.isTerminated {
        running.userAction = running.alert.map { ask($0).rawValue } ?? cancelAction
        running.send(userActionMessage)
    }
    running.send(terminateMessage)
    running.isRunning = false
    if running.isDisposed { dialogs[UInt(bitPattern: running.reference)] = nil }
    return 0
}

/// NavDialogDispose: lets go of a dialog. One that is running, disposed of from its event procedure, hears no more
/// and goes when the run ends.
@c(NavDialogDispose)
public func navDialogDispose(_ inDialog: UnsafeMutableRawPointer?) {
    guard let disposed = dialog(inDialog) else { return }
    if disposed.isRunning {
        disposed.isDisposed = true
    } else {
        dialogs[UInt(bitPattern: disposed.reference)] = nil
    }
}

/// NavDialogGetWindow: a dialog's window, of which there is none.
@c(NavDialogGetWindow)
public func navDialogGetWindow(_ inDialog: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { nil }

/// NavDialogGetUserAction: how a dialog ended: the button of an alert, kNavUserActionCancel for a file dialog, and
/// kNavUserActionNone before it has run, after a program's own kNavCtlTerminate, and for what isn't a dialog.
@c(NavDialogGetUserAction)
public func navDialogGetUserAction(_ inDialog: UnsafeMutableRawPointer?) -> UInt32 {
    dialog(inDialog)?.userAction ?? noAction
}

/// NavDialogGetReply: a dialog's reply, which is only there after the user accepts: a valid record with an empty
/// selection once an alert has ended with a button other than Cancel. Before that, and after a cancel, this
/// answers kNavWrongDialogStateErr and fills the record in as a canceled one. paramErr for what isn't a dialog or
/// no record.
@c(NavDialogGetReply)
public func navDialogGetReply(_ inDialog: UnsafeMutableRawPointer?, _ outReply: UnsafeMutableRawPointer?) -> Int32 {
    guard let outReply, let asked = dialog(inDialog) else { return parameterError }
    fillCanceledReply(outReply)
    guard asked.userAction != noAction, asked.userAction != cancelAction else { return wrongState }
    outReply.storeBytes(of: 1, toByteOffset: 2, as: UInt8.self)
    return 0
}

/// NavDialogGetSaveFileName: the name in a Save dialog's field, not retained for the caller; NULL for another kind
/// of dialog or with no name set.
@c(NavDialogGetSaveFileName)
public func navDialogGetSaveFileName(_ inPutFileDialog: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? {
    dialog(inPutFileDialog)?.saveFileName
}

/// NavDialogSetSaveFileName: sets the name in a Save dialog's field. kNavWrongDialogClassErr for another kind of
/// dialog, paramErr for what isn't one.
@c(NavDialogSetSaveFileName)
public func navDialogSetSaveFileName(_ inPutFileDialog: UnsafeMutableRawPointer?, _ inFileName: UnsafeMutableRawPointer?) -> Int32 {
    guard let saving = dialog(inPutFileDialog) else { return parameterError }
    guard saving.kind == .putFile else { return wrongClass }
    saving.setSaveFileName(inFileName)
    return 0
}

/// NavDialogGetSaveFileExtensionHidden: whether a Save dialog hides the name's extension.
@c(NavDialogGetSaveFileExtensionHidden)
public func navDialogGetSaveFileExtensionHidden(_ inPutFileDialog: UnsafeMutableRawPointer?) -> UInt8 {
    dialog(inPutFileDialog)?.isExtensionHidden == true ? 1 : 0
}

/// NavDialogSetSaveFileExtensionHidden: sets whether a Save dialog hides the name's extension.
/// kNavWrongDialogClassErr for another kind of dialog, paramErr for what isn't one.
@c(NavDialogSetSaveFileExtensionHidden)
public func navDialogSetSaveFileExtensionHidden(_ inPutFileDialog: UnsafeMutableRawPointer?, _ inHidden: UInt8) -> Int32 {
    guard let saving = dialog(inPutFileDialog) else { return parameterError }
    guard saving.kind == .putFile else { return wrongClass }
    saving.isExtensionHidden = inHidden != 0
    return 0
}

/// NavCustomControl: a message to a running dialog. From the event procedure, kNavCtlTerminate ends the run with
/// no user action, and kNavCtlCancel and kNavCtlAccept are taken, the dialog ending as canceled either way; any
/// other message finds nothing to act on and answers kNavCustomControlMessageFailedErr. kNavWrongDialogStateErr
/// for a dialog that isn't running, paramErr for what isn't a dialog.
@c(NavCustomControl)
public func navCustomControl(_ dialogReference: UnsafeMutableRawPointer?, _ selector: Int32, _ parms: UnsafeMutableRawPointer?) -> Int16 {
    guard let controlled = dialog(dialogReference) else { return Int16(parameterError) }
    guard controlled.isRunning else { return Int16(wrongState) }
    switch selector {
    case terminateControl:
        controlled.isTerminated = true
        return 0
    case cancelControl, acceptControl:
        return 0
    default:
        return Int16(messageFailed)
    }
}
#endif
