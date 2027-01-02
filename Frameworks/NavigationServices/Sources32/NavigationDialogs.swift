// Navigation.h's dialog references in the 32-bit NavigationServices on Linux:
// the dialogs a program makes, configures, runs and reads the outcome of.
// Running an alert shows it, and running a file dialog shows that, in
// FilePanel.swift's window. Either way the event
// procedure hears that the dialog started, what the user did, and that it
// ended, in that order, before NavDialogRun returns.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteNavigation

private let parameterError: Int32 = -50
/// kNavWrongDialogStateErr: the dialog must be running and isn't, or the other way round.
private let wrongState: Int32 = -5694
/// kNavWrongDialogClassErr: not a call for this kind of dialog.
private let wrongClass: Int32 = -5695
/// fnfErr: what the user chose isn't there any more.
private let fileNotFound: Int32 = -43
/// kNavCustomControlMessageFailedErr: a control message that wasn't taken.
private let messageFailed: Int32 = -5697

/// kNavUserActionNone and kNavUserActionCancel.
private let noAction: UInt32 = 0, cancelAction: UInt32 = 1
/// kNavCBStart, kNavCBTerminate and kNavCBUserAction.
private let customizeMessage: Int32 = 1, startMessage: Int32 = 2, terminateMessage: Int32 = 3, userActionMessage: Int32 = 12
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
    /// What a file dialog that has a window is asked for; nil for an alert and for one with none.
    var request: FilePanelRequest?
    /// How the file dialog's last run ended.
    var result: FilePanelResult?
    /// The name in a Save dialog's field, a CFString the dialog holds a reference to.
    var saveFileName: UnsafeMutableRawPointer?
    var isExtensionHidden = false
    var userAction = noAction
    var isRunning = false
    /// Whether the program ended the run itself, with kNavCtlTerminate.
    var isTerminated = false
    /// Whether the program canceled the run itself, with kNavCtlCancel.
    var isCanceled = false
    /// Whether NavDialogDispose came while the dialog was running.
    var isDisposed = false
    /// A running file dialog's window.
    var window: UnsafeMutableRawPointer?
    /// What the program asked of a running file dialog since its window last looked.
    var control: FilePanelControl?
    /// The customization area the program and a running file dialog last agreed on, in the window's
    /// coordinates; empty for none. Every record the event procedure is given has it.
    var customRect = GraphiteCore.Rect.zero
    /// A running file dialog's preview area, in the window's coordinates; empty for none.
    var previewRect = GraphiteCore.Rect.zero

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

    /// Takes how a file dialog's run ended. One the program ended itself leaves no result.
    func end(_ ended: FilePanelResult) {
        isTerminated = ended.action == .none
        result = isTerminated ? nil : ended
        userAction = ended.action.rawValue
        // The name a Save dialog ended with is the one NavDialogGetSaveFileName gives from now on.
        if ended.action == .saveAs, let name = makeStringReference(ended.fileName) {
            setSaveFileName(name)
            releaseObject(name)
        }
    }

    /// Calls the event procedure, if there is one and the dialog is still the program's, with a message's
    /// parameter: an event, a place or a selection.
    func send(_ message: Int32, _ parameter: UnsafeMutableRawPointer? = nil) {
        guard let eventProcedure, !isDisposed else { return }
        withRecord(parameter) { record in
            unsafeBitCast(eventProcedure, to: EventProcedure.self)(message, record, clientData)
            // kNavCBCustomize: what the program made of the rectangle is its answer.
            if message == customizeMessage {
                let sides = (0..<4).map { record.loadUnaligned(fromByteOffset: 10 + $0 * 2, as: Int16.self) }
                customRect = GraphiteCore.Rect(top: sides[0], left: sides[1], bottom: sides[2], right: sides[3])
            }
        }
    }

    /// Calls a preview procedure with the file to preview, a descriptor list, in the record; whether it drew.
    func drawPreview(_ procedure: UnsafeMutableRawPointer, _ file: UnsafeMutableRawPointer) -> Bool {
        guard !isDisposed else { return false }
        return withRecord(file) { unsafeBitCast(procedure, to: PreviewProcedure.self)($0, clientData) != 0 }
    }

    /// Runs with a NavCBRec: its version, 1, then the dialog at 2, its window at 6, the customization rectangle
    /// at 10, the preview rectangle at 18, a message's parameter at 26, and the user's action at 32.
    private func withRecord<T>(_ parameter: UnsafeMutableRawPointer?, _ body: (UnsafeMutableRawPointer) -> T) -> T {
        let record = UnsafeMutableRawPointer.allocate(byteCount: 254, alignment: 4)
        defer { record.deallocate() }
        record.initializeMemory(as: UInt8.self, repeating: 0, count: 254)
        record.storeBytes(of: 1, as: UInt16.self)
        record.storeBytes(of: UInt(bitPattern: reference), toByteOffset: 2, as: UInt.self)
        record.storeBytes(of: UInt(bitPattern: window), toByteOffset: 6, as: UInt.self)
        record.storeBytes(of: UInt(bitPattern: parameter), toByteOffset: 26, as: UInt.self)
        record.storeBytes(of: userAction, toByteOffset: 32, as: UInt32.self)
        let sides = [customRect.top, customRect.left, customRect.bottom, customRect.right,
                     previewRect.top, previewRect.left, previewRect.bottom, previewRect.right]
        for (index, side) in sides.enumerated() { record.storeBytes(of: side, toByteOffset: 10 + index * 2, as: Int16.self) }
        return body(record)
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

/// A NavDialogCreationOptions record as Graphite's options: the flags at 2, the place at 6, six CFStrings from 10
/// and the preference key at 34. The defaults with no record.
private func dialogOptions(_ record: UnsafeRawPointer?) -> NavDialogOptions {
    guard let record else { return NavDialogOptions() }
    return NavDialogOptions(
        version: record.load(as: UInt16.self),
        flags: NavDialogOptionFlags(rawValue: record.loadUnaligned(fromByteOffset: 2, as: UInt32.self)),
        location: Point(v: record.loadUnaligned(fromByteOffset: 6, as: Int16.self),
                        h: record.loadUnaligned(fromByteOffset: 8, as: Int16.self)),
        clientName: text(record, at: 10), windowTitle: text(record, at: 14), actionButtonLabel: text(record, at: 18),
        cancelButtonLabel: text(record, at: 22), savedFileName: text(record, at: saveFileNameOffset),
        message: text(record, at: messageOffset), preferenceKey: record.loadUnaligned(fromByteOffset: 34, as: UInt32.self)
    )
}

/// Makes a dialog from creation options, of which a Save dialog keeps the save file name, an alert its text and a
/// file dialog with a window what it is asked for.
private func makeDialog(_ kind: NavigationDialog.Kind, _ options: UnsafeRawPointer?, _ eventProcedure: UnsafeMutableRawPointer?,
                        _ clientData: UnsafeMutableRawPointer?, _ outDialog: UnsafeMutableRawPointer?, alert: NavAlert? = nil,
                        request: FilePanelRequest? = nil) -> Int32 {
    guard let outDialog else { return parameterError }
    let made = NavigationDialog(kind: kind, eventProcedure: eventProcedure, clientData: clientData)
    made.alert = alert
    made.request = request
    // A dialog reference's procedures are given FSRefs.
    made.request?.givesSpecs = false
    if kind == .putFile, let options {
        made.setSaveFileName(UnsafeMutableRawPointer(bitPattern: options.loadUnaligned(fromByteOffset: saveFileNameOffset, as: UInt.self)))
    }
    dialogs[UInt(bitPattern: made.reference)] = made
    outDialog.storeBytes(of: UInt(bitPattern: made.reference), as: UInt.self)
    return 0
}

// MARK: Making a dialog

/// NavCreateGetFileDialog: an Open dialog, which lists the files of the type list's types. paramErr with nowhere
/// to put it. The filter procedure is asked about each file of those types and each folder, which it is given as
/// an FSRef, and what it refuses is dimmed. With a preview procedure, and previews allowed, the dialog has a
/// preview area the procedure draws in.
@c(NavCreateGetFileDialog)
public func navCreateGetFileDialog(_ inOptions: UnsafeRawPointer?, _ inTypeList: UnsafeMutableRawPointer?, _ inEventProc: UnsafeMutableRawPointer?,
                                   _ inPreviewProc: UnsafeMutableRawPointer?, _ inFilterProc: UnsafeMutableRawPointer?,
                                   _ inClientData: UnsafeMutableRawPointer?, _ outDialog: UnsafeMutableRawPointer?) -> Int32 {
    makeDialog(.getFile, inOptions, inEventProc, inClientData, outDialog,
               request: FilePanelRequest(kind: .open, options: dialogOptions(inOptions), types: types(ofList: inTypeList),
                                         filter: NavigationFilter(inFilterProc, clientData: inClientData, givesSpecs: false), previewProcedure: inPreviewProc))
}

/// NavCreatePutFileDialog: a Save dialog, whose file name starts as the options' save file name.
@c(NavCreatePutFileDialog)
public func navCreatePutFileDialog(_ inOptions: UnsafeRawPointer?, _ inFileType: UInt32, _ inFileCreator: UInt32,
                                   _ inEventProc: UnsafeMutableRawPointer?, _ inClientData: UnsafeMutableRawPointer?,
                                   _ outDialog: UnsafeMutableRawPointer?) -> Int32 {
    makeDialog(.putFile, inOptions, inEventProc, inClientData, outDialog,
               request: FilePanelRequest(kind: .save, options: dialogOptions(inOptions), fileType: FourCharCode(inFileType),
                                         fileCreator: FourCharCode(inFileCreator)))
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

/// NavCreateChooseFileDialog: a dialog that picks one file, of the type list's types.
@c(NavCreateChooseFileDialog)
public func navCreateChooseFileDialog(_ inOptions: UnsafeRawPointer?, _ inTypeList: UnsafeMutableRawPointer?, _ inEventProc: UnsafeMutableRawPointer?,
                                      _ inPreviewProc: UnsafeMutableRawPointer?, _ inFilterProc: UnsafeMutableRawPointer?,
                                      _ inClientData: UnsafeMutableRawPointer?, _ outDialog: UnsafeMutableRawPointer?) -> Int32 {
    makeDialog(.chooseFile, inOptions, inEventProc, inClientData, outDialog,
               request: FilePanelRequest(kind: .chooseFile, options: dialogOptions(inOptions), types: types(ofList: inTypeList),
                                         filter: NavigationFilter(inFilterProc, clientData: inClientData, givesSpecs: false), previewProcedure: inPreviewProc))
}

/// NavCreateChooseFolderDialog: a dialog that picks a folder.
@c(NavCreateChooseFolderDialog)
public func navCreateChooseFolderDialog(_ inOptions: UnsafeRawPointer?, _ inEventProc: UnsafeMutableRawPointer?,
                                        _ inFilterProc: UnsafeMutableRawPointer?, _ inClientData: UnsafeMutableRawPointer?,
                                        _ outDialog: UnsafeMutableRawPointer?) -> Int32 {
    makeDialog(.chooseFolder, inOptions, inEventProc, inClientData, outDialog,
               request: FilePanelRequest(kind: .chooseFolder, options: dialogOptions(inOptions),
                                         filter: NavigationFilter(inFilterProc, clientData: inClientData, givesSpecs: false)))
}

/// NavCreateChooseVolumeDialog: a dialog that picks a volume.
@c(NavCreateChooseVolumeDialog)
public func navCreateChooseVolumeDialog(_ inOptions: UnsafeRawPointer?, _ inEventProc: UnsafeMutableRawPointer?,
                                        _ inFilterProc: UnsafeMutableRawPointer?, _ inClientData: UnsafeMutableRawPointer?,
                                        _ outDialog: UnsafeMutableRawPointer?) -> Int32 {
    makeDialog(.chooseVolume, inOptions, inEventProc, inClientData, outDialog,
               request: FilePanelRequest(kind: .chooseVolume, options: dialogOptions(inOptions)))
}

/// NavCreateChooseObjectDialog: a dialog that picks a file, a folder or a volume.
@c(NavCreateChooseObjectDialog)
public func navCreateChooseObjectDialog(_ inOptions: UnsafeRawPointer?, _ inEventProc: UnsafeMutableRawPointer?,
                                        _ inPreviewProc: UnsafeMutableRawPointer?, _ inFilterProc: UnsafeMutableRawPointer?,
                                        _ inClientData: UnsafeMutableRawPointer?, _ outDialog: UnsafeMutableRawPointer?) -> Int32 {
    makeDialog(.chooseObject, inOptions, inEventProc, inClientData, outDialog,
               request: FilePanelRequest(kind: .chooseObject, options: dialogOptions(inOptions),
                                         filter: NavigationFilter(inFilterProc, clientData: inClientData, givesSpecs: false), previewProcedure: inPreviewProc))
}

/// NavCreateNewFolderDialog: a dialog that makes a folder, named at first as the options' save file name.
@c(NavCreateNewFolderDialog)
public func navCreateNewFolderDialog(_ inOptions: UnsafeRawPointer?, _ inEventProc: UnsafeMutableRawPointer?,
                                     _ inClientData: UnsafeMutableRawPointer?, _ outDialog: UnsafeMutableRawPointer?) -> Int32 {
    makeDialog(.newFolder, inOptions, inEventProc, inClientData, outDialog,
               request: FilePanelRequest(kind: .newFolder, options: dialogOptions(inOptions)))
}

// MARK: Running a dialog

/// NavDialogRun: runs a dialog, which is shown until a button ends it; a Save dialog starts with the name the
/// program last set. The event procedure hears kNavCBStart, kNavCBUserAction and kNavCBTerminate before this returns; a program that
/// answers the first with kNavCtlTerminate ends the run with no user action, and one that answers it with
/// kNavCtlCancel ends it as canceled, and nothing is shown either way. paramErr for what isn't a dialog,
/// kNavWrongDialogStateErr for one already running.
@c(NavDialogRun)
public func navDialogRun(_ inDialog: UnsafeMutableRawPointer?) -> Int32 {
    guard let running = dialog(inDialog) else { return parameterError }
    guard !running.isRunning else { return wrongState }
    running.isRunning = true
    running.isTerminated = false
    running.isCanceled = false
    running.result = nil
    running.userAction = noAction
    running.control = nil
    if var request = running.request {
        if running.kind == .putFile { request.options.savedFileName = stringText(UnsafeRawPointer(running.saveFileName)) }
        runPanel(running, request)
    } else {
        running.send(startMessage)
        if !running.isTerminated {
            if !running.isCanceled, let alert = running.alert {
                running.userAction = ask(alert).rawValue
            } else {
                running.userAction = cancelAction
            }
            running.send(userActionMessage)
        }
        running.send(terminateMessage)
    }
    running.isRunning = false
    if running.isDisposed { dialogs[UInt(bitPattern: running.reference)] = nil }
    return 0
}

/// Shows a file dialog's window until it ends. The event procedure hears what happens in it, with the window in
/// the record, and what the program asks with NavCustomControl meanwhile is handed to the window.
private func runPanel(_ running: NavigationDialog, _ request: FilePanelRequest) {
    var request = request
    request.tell = { message, window, parameter, ended in
        running.window = window
        if let ended, message == userActionMessage || running.result == nil { running.end(ended) }
        running.send(message, parameter)
        defer { running.control = nil }
        return running.control
    }
    // kNavCBCustomize, before there is a window: the program completes the rectangle it is offered. What it
    // asks of the dialog meanwhile is not acted on.
    if running.eventProcedure != nil {
        request.customize = { offered in
            running.customRect = offered
            running.send(customizeMessage)
            running.control = nil
            return running.customRect
        }
    }
    running.customRect = .zero
    running.previewRect = .zero
    request.settled = { custom, preview in
        running.customRect = custom ?? .zero
        running.previewRect = preview ?? .zero
    }
    if let procedure = request.previewProcedure {
        request.preview = { window, file in
            running.window = window
            return running.drawPreview(procedure, file)
        }
    }
    _ = FilePanel(request).run()
    running.window = nil
    running.customRect = .zero
    running.previewRect = .zero
}

/// Shows a file dialog for one of Navigation's older calls and answers how it ended. The call's event procedure
/// hears what a dialog reference's does, and the record's context is a dialog for NavCustomControl while the
/// window is up.
func runFileDialog(_ request: FilePanelRequest, eventProcedure: UnsafeMutableRawPointer?,
                   clientData: UnsafeMutableRawPointer?) -> FilePanelResult {
    let kind: NavigationDialog.Kind
    switch request.kind {
    case .open: kind = .getFile
    case .chooseFile: kind = .chooseFile
    case .save: kind = .putFile
    case .chooseFolder: kind = .chooseFolder
    case .chooseObject: kind = .chooseObject
    case .chooseVolume: kind = .chooseVolume
    case .newFolder: kind = .newFolder
    }
    let running = NavigationDialog(kind: kind, eventProcedure: eventProcedure, clientData: clientData)
    let key = UInt(bitPattern: running.reference)
    dialogs[key] = running
    running.isRunning = true
    runPanel(running, request)
    running.isRunning = false
    dialogs[key] = nil
    return running.result ?? FilePanelResult()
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

/// NavDialogGetWindow: a file dialog's window while it runs; none before and after, for an alert, and for what
/// isn't a dialog.
@c(NavDialogGetWindow)
public func navDialogGetWindow(_ inDialog: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { dialog(inDialog)?.window }

/// NavDialogGetUserAction: how a dialog ended: the button of an alert; kNavUserActionOpen, kNavUserActionSaveAs,
/// kNavUserActionChoose or kNavUserActionNewFolder for a file dialog's default button, and kNavUserActionCancel for its Cancel button;
/// kNavUserActionNone before it has run, after a program's own kNavCtlTerminate, and for what isn't a dialog.
@c(NavDialogGetUserAction)
public func navDialogGetUserAction(_ inDialog: UnsafeMutableRawPointer?) -> UInt32 {
    dialog(inDialog)?.userAction ?? noAction
}

/// NavDialogGetReply: a dialog's reply, which is only there after the user accepts. A file dialog's selection is
/// FSRefs: the files or the folder chosen, or the folder to save in, with the name to save as a CFString the
/// reply holds; fnfErr if what was chosen is there no more. An alert that ended with a button other than Cancel
/// leaves a valid record with an empty selection. Before the run, and after a cancel, this answers
/// kNavWrongDialogStateErr and fills the record in as a canceled one. paramErr for what isn't a dialog or no
/// record.
@c(NavDialogGetReply)
public func navDialogGetReply(_ inDialog: UnsafeMutableRawPointer?, _ outReply: UnsafeMutableRawPointer?) -> Int32 {
    guard let outReply, let asked = dialog(inDialog) else { return parameterError }
    fillCanceledReply(outReply)
    guard asked.userAction != noAction, asked.userAction != cancelAction else { return wrongState }
    if let result = asked.result { return fillReply(outReply, with: result, asSpecs: false) ? 0 : fileNotFound }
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

/// NavCustomControl: a message to a running dialog, from its event procedure. kNavCtlTerminate ends the run with
/// no user action and kNavCtlCancel ends it as canceled: from kNavCBStart, before anything is shown. kNavCtlAccept
/// does what a file dialog's default button does; an alert takes it and changes nothing. A file dialog whose
/// window is up also takes the messages that read or change its place, its selection and its name field, make a
/// folder, block its default button's action, and add the program's own items to its customization area. Any other message, and one the dialog can't act on, answers
/// kNavCustomControlMessageFailedErr. kNavWrongDialogStateErr for a dialog that isn't running, paramErr
/// for what isn't a dialog.
@c(NavCustomControl)
public func navCustomControl(_ dialogReference: UnsafeMutableRawPointer?, _ selector: Int32, _ parms: UnsafeMutableRawPointer?) -> Int16 {
    guard let controlled = dialog(dialogReference) else { return Int16(parameterError) }
    guard controlled.isRunning else { return Int16(wrongState) }
    switch selector {
    case terminateControl:
        controlled.isTerminated = true
        controlled.control = .terminate
        return 0
    case cancelControl:
        controlled.isCanceled = true
        controlled.control = .cancel
        return 0
    case acceptControl:
        controlled.control = .accept
        return 0
    default:
        // The rest read or change what a file dialog's window shows.
        guard let window = controlled.window, let panel = filePanel(showing: window), panel.control(selector, parms) else {
            return Int16(messageFailed)
        }
        return 0
    }
}
#endif
