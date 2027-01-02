// Navigation.h's older calls in the 32-bit NavigationServices on Linux: the
// ones that show a dialog and come back with a reply, the defaults for a
// dialog's options, and a reply's upkeep. The alerts are shown, and so are
// the file dialogs, in FilePanel.swift's window, whose events a call's
// event procedure hears of.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteNavigation

private let parameterError: Int16 = -50
/// userCanceledErr.
private let userCanceled: Int16 = -128
/// kNavDefaultNavDlogOptions: no automatic translation or translation items, stationery, previews and several
/// files allowed.
private let defaultOptionFlags: UInt32 = 0x0000_00E4

// Core Foundation's and the Apple Event Manager's, for what a reply holds.
@_silgen_name("CFRelease")
private func releaseObject(_ object: UnsafeMutableRawPointer)
@_silgen_name("AEDisposeDesc")
private func disposeDescriptor(_ descriptor: UnsafeMutableRawPointer) -> Int16

/// Fills a NavReplyRecord, 256 bytes, in as what a canceled dialog leaves: its version, 2, not valid, and an
/// empty selection, a descriptor of type 'null' at 6.
func fillCanceledReply(_ reply: UnsafeMutableRawPointer) {
    reply.initializeMemory(as: UInt8.self, repeating: 0, count: 256)
    reply.storeBytes(of: 2, as: UInt16.self)
    reply.storeBytes(of: 0x6E75_6C6C, toByteOffset: 6, as: UInt32.self)
}

/// A name or a message of a NavDialogOptions, a Str255 at an offset; empty with no options.
private func text(_ dialogOptions: UnsafeMutableRawPointer?, at offset: Int) -> String {
    dialogOptions.map { pascalText($0 + offset) } ?? ""
}

/// NavDialogOptions' savedFileName and message.
private let savedFileNameOffset = 1034, messageOffset = 1290
/// kNavDontResolveAliases, which a Save dialog can't be asked for.
private let dontResolveAliases: UInt32 = 0x0000_0200
/// typeNull, the type of a descriptor that holds nothing.
private let nullType: UInt32 = 0x6E75_6C6C

/// A NavDialogOptions record as Graphite's options: the flags at 2, the place at 6, then six Str255s from 10 and
/// the preference key at 1546. The defaults with no record.
private func options(_ record: UnsafeMutableRawPointer?) -> NavDialogOptions {
    guard let record else { return NavDialogOptions() }
    return NavDialogOptions(
        version: record.load(as: UInt16.self),
        flags: NavDialogOptionFlags(rawValue: record.loadUnaligned(fromByteOffset: 2, as: UInt32.self)),
        location: Point(v: record.loadUnaligned(fromByteOffset: 6, as: Int16.self),
                        h: record.loadUnaligned(fromByteOffset: 8, as: Int16.self)),
        clientName: pascalText(record + 10), windowTitle: pascalText(record + 266), actionButtonLabel: pascalText(record + 522),
        cancelButtonLabel: pascalText(record + 778), savedFileName: pascalText(record + savedFileNameOffset),
        message: pascalText(record + messageOffset), preferenceKey: record.loadUnaligned(fromByteOffset: 1546, as: UInt32.self)
    )
}

/// The types of the NavTypeList a handle leads to: a count at 6, then that many types from 8. nil, for every
/// file, with no list or an empty one.
func types(ofList handle: UnsafeMutableRawPointer?) -> [FourCharCode]? {
    guard let list = handle?.load(as: UnsafeMutableRawPointer?.self) else { return nil }
    let count = Int(list.loadUnaligned(fromByteOffset: 6, as: Int16.self))
    guard count > 0 else { return nil }
    return (0 ..< count).map { FourCharCode(list.loadUnaligned(fromByteOffset: 8 + 4 * $0, as: UInt32.self)) }
}

/// Where a dialog starts: nil, for the place the last one was in, with no descriptor or an empty one; else the
/// folder the descriptor names, or a path that is no folder's, which shows the desktop.
private func startFolder(_ location: UnsafeMutableRawPointer?) -> String? {
    guard let location, location.loadUnaligned(as: UInt32.self) != nullType else { return nil }
    return folderPath(ofDescriptor: location) ?? ""
}

/// Shows a file dialog for one of the older calls and fills the reply in, its selection as FSSpecs: noErr, or
/// userCanceledErr with a reply that isn't valid. paramErr with no reply.
private func run(_ request: FilePanelRequest, _ reply: UnsafeMutableRawPointer?, _ eventProcedure: UnsafeMutableRawPointer?,
                 _ clientData: UnsafeMutableRawPointer?) -> Int16 {
    guard let reply else { return parameterError }
    let ended = runFileDialog(request, eventProcedure: eventProcedure, clientData: clientData)
    return fillReply(reply, with: ended, asSpecs: true) ? 0 : userCanceled
}

// MARK: Versions and defaults

/// NavLibraryVersion: Navigation Services' version as a binary-coded decimal: 3.0.
@c(NavLibraryVersion)
public func navLibraryVersion() -> UInt32 { 0x0300_8000 }

/// NavGetDefaultDialogOptions: fills a NavDialogOptions, 2048 bytes, in with the defaults: the default flags at 2,
/// the place at 6 left for the dialog to choose, (-1, -1), and no names, labels, message or pop-up items.
@c(NavGetDefaultDialogOptions)
public func navGetDefaultDialogOptions(_ dialogOptions: UnsafeMutableRawPointer?) -> Int16 {
    guard let dialogOptions else { return parameterError }
    dialogOptions.initializeMemory(as: UInt8.self, repeating: 0, count: 2048)
    dialogOptions.storeBytes(of: defaultOptionFlags, toByteOffset: 2, as: UInt32.self)
    dialogOptions.storeBytes(of: UInt32.max, toByteOffset: 6, as: UInt32.self)
    return 0
}

/// NavGetDefaultDialogCreationOptions: fills a NavDialogCreationOptions, 66 bytes, in with the defaults: the
/// default flags at 2, the place at 6 left for the dialog to choose, no strings, no parent window, and at 42
/// kWindowModalityAppModal.
@c(NavGetDefaultDialogCreationOptions)
public func navGetDefaultDialogCreationOptions(_ outOptions: UnsafeMutableRawPointer?) -> Int32 {
    guard let outOptions else { return Int32(parameterError) }
    outOptions.initializeMemory(as: UInt8.self, repeating: 0, count: 66)
    outOptions.storeBytes(of: defaultOptionFlags, toByteOffset: 2, as: UInt32.self)
    outOptions.storeBytes(of: UInt32.max, toByteOffset: 6, as: UInt32.self)
    outOptions.storeBytes(of: 2, toByteOffset: 42, as: UInt32.self)
    return 0
}

// MARK: Dialogs that give a reply

/// NavGetFile: shows the Open dialog, which lists the files of the type list's types, starting in the folder
/// the default location names, or where the last file dialog was. The reply's selection is the FSSpecs of the
/// files opened; userCanceledErr, with a reply that isn't valid, when the dialog is canceled. paramErr with no
/// reply. The filter procedure is asked about each file of those types and each folder, and what it refuses is
/// dimmed. With a preview procedure, and previews allowed, the dialog has a preview area the procedure draws in.
@c(NavGetFile)
public func navGetFile(_ defaultLocation: UnsafeMutableRawPointer?, _ reply: UnsafeMutableRawPointer?, _ dialogOptions: UnsafeMutableRawPointer?,
                       _ eventProc: UnsafeMutableRawPointer?, _ previewProc: UnsafeMutableRawPointer?, _ filterProc: UnsafeMutableRawPointer?,
                       _ typeList: UnsafeMutableRawPointer?, _ callBackUD: UnsafeMutableRawPointer?) -> Int16 {
    run(FilePanelRequest(kind: .open, options: options(dialogOptions), types: types(ofList: typeList),
                         folder: startFolder(defaultLocation),
                         filter: NavigationFilter(filterProc, clientData: callBackUD, givesSpecs: true), previewProcedure: previewProc), reply, eventProc, callBackUD)
}

/// NavPutFile: shows the Save dialog, whose name field starts as the options' saved file name. The reply's
/// selection is the FSSpec of the file to save, and its replacing field says whether there is one already.
/// userCanceledErr, with a reply that isn't valid, when the dialog is canceled; paramErr with no reply, and for
/// options that ask for aliases not to be resolved.
@c(NavPutFile)
public func navPutFile(_ defaultLocation: UnsafeMutableRawPointer?, _ reply: UnsafeMutableRawPointer?, _ dialogOptions: UnsafeMutableRawPointer?,
                       _ eventProc: UnsafeMutableRawPointer?, _ fileType: UInt32, _ fileCreator: UInt32,
                       _ callBackUD: UnsafeMutableRawPointer?) -> Int16 {
    let asked = options(dialogOptions)
    guard asked.flags.rawValue & dontResolveAliases == 0 else { return parameterError }
    return run(FilePanelRequest(kind: .save, options: asked, folder: startFolder(defaultLocation),
                                fileType: FourCharCode(fileType), fileCreator: FourCharCode(fileCreator)), reply, eventProc, callBackUD)
}

/// NavChooseFile: shows the dialog that picks one file, an Open dialog whose button is Choose and whose list
/// takes one row: the reply's selection is the file's FSSpec.
@c(NavChooseFile)
public func navChooseFile(_ defaultLocation: UnsafeMutableRawPointer?, _ reply: UnsafeMutableRawPointer?, _ dialogOptions: UnsafeMutableRawPointer?,
                          _ eventProc: UnsafeMutableRawPointer?, _ previewProc: UnsafeMutableRawPointer?, _ filterProc: UnsafeMutableRawPointer?,
                          _ typeList: UnsafeMutableRawPointer?, _ callBackUD: UnsafeMutableRawPointer?) -> Int16 {
    run(FilePanelRequest(kind: .chooseFile, options: options(dialogOptions), types: types(ofList: typeList),
                         folder: startFolder(defaultLocation),
                         filter: NavigationFilter(filterProc, clientData: callBackUD, givesSpecs: true), previewProcedure: previewProc), reply, eventProc, callBackUD)
}

/// NavChooseFolder: shows the dialog that picks a folder: the reply's selection is the FSSpec of the folder
/// selected in the list, or of the one being looked at with none selected.
@c(NavChooseFolder)
public func navChooseFolder(_ defaultLocation: UnsafeMutableRawPointer?, _ reply: UnsafeMutableRawPointer?,
                            _ dialogOptions: UnsafeMutableRawPointer?, _ eventProc: UnsafeMutableRawPointer?,
                            _ filterProc: UnsafeMutableRawPointer?, _ callBackUD: UnsafeMutableRawPointer?) -> Int16 {
    run(FilePanelRequest(kind: .chooseFolder, options: options(dialogOptions), folder: startFolder(defaultLocation),
                         filter: NavigationFilter(filterProc, clientData: callBackUD, givesSpecs: true)), reply, eventProc, callBackUD)
}

/// NavChooseVolume: shows the dialog that picks a volume, which lists the volumes alone, the one the default
/// selection is on selected: the reply's selection is the volume's FSSpec. The filter procedure isn't asked,
/// volumes being always listed.
@c(NavChooseVolume)
public func navChooseVolume(_ defaultSelection: UnsafeMutableRawPointer?, _ reply: UnsafeMutableRawPointer?,
                            _ dialogOptions: UnsafeMutableRawPointer?, _ eventProc: UnsafeMutableRawPointer?,
                            _ filterProc: UnsafeMutableRawPointer?, _ callBackUD: UnsafeMutableRawPointer?) -> Int16 {
    run(FilePanelRequest(kind: .chooseVolume, options: options(dialogOptions), folder: startFolder(defaultSelection)), reply, eventProc, callBackUD)
}

/// NavChooseObject: shows the dialog that picks a file, a folder or a volume: the reply's selection is the
/// FSSpec of the row selected in the list. The filter procedure is asked about each file and folder.
@c(NavChooseObject)
public func navChooseObject(_ defaultLocation: UnsafeMutableRawPointer?, _ reply: UnsafeMutableRawPointer?,
                            _ dialogOptions: UnsafeMutableRawPointer?, _ eventProc: UnsafeMutableRawPointer?,
                            _ filterProc: UnsafeMutableRawPointer?, _ callBackUD: UnsafeMutableRawPointer?) -> Int16 {
    run(FilePanelRequest(kind: .chooseObject, options: options(dialogOptions), folder: startFolder(defaultLocation),
                         filter: NavigationFilter(filterProc, clientData: callBackUD, givesSpecs: true)), reply, eventProc, callBackUD)
}

/// NavNewFolder: shows the dialog that makes a folder, whose name field starts as the options' saved file name:
/// the folder is made in the place being looked at, and the reply's selection is its FSSpec. userCanceledErr,
/// with a reply that isn't valid and no folder made, when the dialog is canceled.
@c(NavNewFolder)
public func navNewFolder(_ defaultLocation: UnsafeMutableRawPointer?, _ reply: UnsafeMutableRawPointer?, _ dialogOptions: UnsafeMutableRawPointer?,
                         _ eventProc: UnsafeMutableRawPointer?, _ callBackUD: UnsafeMutableRawPointer?) -> Int16 {
    run(FilePanelRequest(kind: .newFolder, options: options(dialogOptions), folder: startFolder(defaultLocation)), reply, eventProc, callBackUD)
}

// MARK: Alerts

/// NavAskSaveChanges: shows the alert that asks whether to save the changes to the options' saved file, for the
/// reason given, and answers with the button that ended it: Save, Cancel or Don't Save. paramErr with no reply.
@c(NavAskSaveChanges)
public func navAskSaveChanges(_ dialogOptions: UnsafeMutableRawPointer?, _ action: UInt32, _ reply: UnsafeMutableRawPointer?,
                              _ eventProc: UnsafeMutableRawPointer?, _ callBackUD: UnsafeMutableRawPointer?) -> Int16 {
    guard let reply else { return parameterError }
    let asked = NavAlert.saveChanges(action: NavAskSaveChangesAction(rawValue: action) ?? .other,
                                     documentName: text(dialogOptions, at: savedFileNameOffset))
    reply.storeBytes(of: (ask(asked).saveChangesResult ?? .cancel).rawValue, as: UInt32.self)
    return 0
}

/// NavCustomAskSaveChanges: the same alert with the options' message in place of the question about the document.
@c(NavCustomAskSaveChanges)
public func navCustomAskSaveChanges(_ dialogOptions: UnsafeMutableRawPointer?, _ reply: UnsafeMutableRawPointer?,
                                    _ eventProc: UnsafeMutableRawPointer?, _ callBackUD: UnsafeMutableRawPointer?) -> Int16 {
    guard let reply else { return parameterError }
    let asked = NavAlert.saveChanges(action: .other, documentName: text(dialogOptions, at: savedFileNameOffset),
                                     customMessage: text(dialogOptions, at: messageOffset))
    reply.storeBytes(of: (ask(asked).saveChangesResult ?? .cancel).rawValue, as: UInt32.self)
    return 0
}

/// NavAskDiscardChanges: shows the alert that asks whether to go back to the saved version of the options' saved
/// file, and answers with the button that ended it: Discard or Cancel. paramErr with no reply.
@c(NavAskDiscardChanges)
public func navAskDiscardChanges(_ dialogOptions: UnsafeMutableRawPointer?, _ reply: UnsafeMutableRawPointer?,
                                 _ eventProc: UnsafeMutableRawPointer?, _ callBackUD: UnsafeMutableRawPointer?) -> Int16 {
    guard let reply else { return parameterError }
    let asked = NavAlert.discardChanges(documentName: text(dialogOptions, at: savedFileNameOffset))
    reply.storeBytes(of: (ask(asked).discardChangesResult ?? .cancel).rawValue, as: UInt32.self)
    return 0
}

// MARK: A reply's upkeep

/// NavDisposeReply: lets go of what a reply holds, its selection and its save file name, and leaves it an empty,
/// invalid record. paramErr with no reply.
@c(NavDisposeReply)
public func navDisposeReply(_ reply: UnsafeMutableRawPointer?) -> Int16 {
    guard let reply else { return parameterError }
    _ = disposeDescriptor(reply + 6)
    UnsafeMutableRawPointer(bitPattern: reply.loadUnaligned(fromByteOffset: 24, as: UInt.self)).map(releaseObject)
    reply.storeBytes(of: 0, toByteOffset: 24, as: UInt.self)
    reply.storeBytes(of: 0, toByteOffset: 2, as: UInt8.self)
    return 0
}

/// NavTranslateFile: translates the files of a reply that asks for it. No reply here ever does, so there is
/// nothing to do. paramErr with no reply.
@c(NavTranslateFile)
public func navTranslateFile(_ reply: UnsafeMutableRawPointer?, _ howToTranslate: UInt32) -> Int16 {
    reply == nil ? parameterError : 0
}

/// NavCompleteSave: finishes a save, translating the file if the reply asks for it, which none here does.
/// paramErr with no reply.
@c(NavCompleteSave)
public func navCompleteSave(_ reply: UnsafeMutableRawPointer?, _ howToTranslate: UInt32) -> Int16 {
    reply == nil ? parameterError : 0
}

/// NavCreatePreview: gives a file a preview for the Open dialog to show. No dialog shows one, so none is kept.
/// paramErr with no file.
@c(NavCreatePreview)
public func navCreatePreview(_ theObject: UnsafeMutableRawPointer?, _ previewDataType: UInt32, _ previewData: UnsafeRawPointer?,
                             _ previewDataSize: Int) -> Int16 {
    theObject == nil ? parameterError : 0
}

// MARK: Universal procedure pointers, each of which is its procedure

/// An event procedure: the message, the callback record, and the program's own data.
private typealias EventProcedure = @convention(c) (Int32, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void
/// A preview procedure: the callback record and the program's own data; whether it drew the preview.
typealias PreviewProcedure = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> UInt8
/// A filter procedure: the item, what is known of it, the program's own data and where the item is to show;
/// whether to show it.
private typealias FilterProcedure = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, Int16) -> UInt8

/// NewNavEventUPP: the procedure itself.
@c(NewNavEventUPP)
public func newNavEventUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// NewNavPreviewUPP: the procedure itself.
@c(NewNavPreviewUPP)
public func newNavPreviewUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// NewNavObjectFilterUPP: the procedure itself.
@c(NewNavObjectFilterUPP)
public func newNavObjectFilterUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// DisposeNavEventUPP: nothing to free.
@c(DisposeNavEventUPP)
public func disposeNavEventUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// DisposeNavPreviewUPP: nothing to free.
@c(DisposeNavPreviewUPP)
public func disposeNavPreviewUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// DisposeNavObjectFilterUPP: nothing to free.
@c(DisposeNavObjectFilterUPP)
public func disposeNavObjectFilterUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// InvokeNavEventUPP: calls the procedure, if there is one.
@c(InvokeNavEventUPP)
public func invokeNavEventUPP(_ callBackSelector: Int32, _ callBackParms: UnsafeMutableRawPointer?, _ callBackUD: UnsafeMutableRawPointer?,
                              _ userUPP: UnsafeMutableRawPointer?) {
    userUPP.map { unsafeBitCast($0, to: EventProcedure.self)(callBackSelector, callBackParms, callBackUD) }
}

/// InvokeNavPreviewUPP: calls the procedure and gives its answer; false, that no preview was drawn, with none.
@c(InvokeNavPreviewUPP)
public func invokeNavPreviewUPP(_ callBackParms: UnsafeMutableRawPointer?, _ callBackUD: UnsafeMutableRawPointer?,
                                _ userUPP: UnsafeMutableRawPointer?) -> UInt8 {
    userUPP.map { unsafeBitCast($0, to: PreviewProcedure.self)(callBackParms, callBackUD) } ?? 0
}

/// InvokeNavObjectFilterUPP: calls the procedure and gives its answer; true, that the item shows, with none.
@c(InvokeNavObjectFilterUPP)
public func invokeNavObjectFilterUPP(_ theItem: UnsafeMutableRawPointer?, _ info: UnsafeMutableRawPointer?, _ callBackUD: UnsafeMutableRawPointer?,
                                     _ filterMode: Int16, _ userUPP: UnsafeMutableRawPointer?) -> UInt8 {
    userUPP.map { unsafeBitCast($0, to: FilterProcedure.self)(theItem, info, callBackUD, filterMode) } ?? 1
}
#endif
