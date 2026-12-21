#if os(macOS)
import AppKitPrivate
import Foundation
import ObjectiveC
import UniformTypeIdentifiers

/// The document types the main bundle declares.
var applicationDocumentTypes: DocumentTypeList { DocumentTypeList(infoDictionary: Bundle.main.infoDictionary) }

/// Sends `selector` to `target` with an object, a flag and a context
/// pointer, as the did-end and should-close callbacks of the document
/// architecture take them.
func sendDocumentCallback(_ target: Any?, _ selector: Selector?, _ object: AnyObject, _ flag: Bool, _ context: UnsafeMutableRawPointer?) {
    guard let target = target as AnyObject?, let selector, target.responds(to: selector),
          let implementation = class_getMethodImplementation(object_getClass(target), selector) else { return }
    typealias Callback = @convention(c) (AnyObject, Selector, AnyObject, Bool, UnsafeMutableRawPointer?) -> Void
    unsafeBitCast(implementation, to: Callback.self)(target, selector, object, flag, context)
}

/// A Cocoa error of the code.
func documentError(_ code: CocoaError.Code, _ url: URL? = nil) -> NSError {
    NSError(domain: NSCocoaErrorDomain, code: code.rawValue, userInfo: url.map { [NSURLErrorKey: $0] })
}

private final class DocumentState {
    var fileType: String?
    var fileURL: URL?
    var modificationDate: Date?
    var draft = false
    var displayName: String?
    var changes = DocumentChangeCount()
    var undoManager: UndoManager?
    var undoObservers: [NSObjectProtocol] = []
    var hasUndoManager = true
    var printInfo: NSPrintInfo?
    var controllers: [NSWindowController] = []
    var autosavedURL: URL?
    var closed = false
}

/// A change count recorded before a save.
private final class ChangeCountToken: NSObject {
    let changes: DocumentChangeCount
    init(_ changes: DocumentChangeCount) { self.changes = changes }
}

@objc @implementation
extension NSDocument {
    @nonobjc private var state = DocumentState()

    /// Makes an untitled document with no type.
    @objc override init() { super.init() }

    /// No document type is read on another thread unless a subclass says so.
    @objc(canConcurrentlyReadDocumentsOfType:) class func canConcurrentlyReadDocuments(ofType typeName: String) -> Bool { false }

    /// Whether the document's class has its own method for one of the
    /// selectors documents had before they were kept by URL.
    @nonobjc private final func overridesLegacy(_ name: String) -> Bool {
        let selector = NSSelectorFromString(name)
        return class_getMethodImplementation(type(of: self), selector) != class_getMethodImplementation(NSDocument.self, selector)
    }

    @nonobjc private final func legacyFlag(_ name: String, _ first: AnyObject, _ second: AnyObject) -> Bool {
        let selector = NSSelectorFromString(name)
        typealias Method = @convention(c) (AnyObject, Selector, AnyObject, AnyObject) -> Bool
        guard let implementation = class_getMethodImplementation(type(of: self), selector) else { return false }
        return unsafeBitCast(implementation, to: Method.self)(self, selector, first, second)
    }

    @nonobjc private final func legacyObject(_ name: String, _ argument: AnyObject) -> AnyObject? {
        let selector = NSSelectorFromString(name)
        typealias Method = @convention(c) (AnyObject, Selector, AnyObject) -> Unmanaged<AnyObject>?
        guard let implementation = class_getMethodImplementation(type(of: self), selector) else { return nil }
        return unsafeBitCast(implementation, to: Method.self)(self, selector, argument)?.takeUnretainedValue()
    }

    @nonobjc private static func modificationDate(of url: URL) -> Date? {
        (try? url.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate
    }

    // MARK: File

    /// The type of the contents.
    @objc var fileType: String? {
        get { state.fileType }
        set { state.fileType = newValue }
    }

    /// The file of the document, nil while it is untitled; setting it renames the windows.
    @objc var fileURL: URL? {
        get { state.fileURL }
        set {
            state.fileURL = newValue
            synchronizeWindowTitles()
        }
    }

    /// When the file was last known to be changed.
    @objc var fileModificationDate: Date? {
        get { state.modificationDate }
        set { state.modificationDate = newValue }
    }

    /// Whether the document is a draft.
    @objc(draft) var isDraft: Bool {
        @objc(isDraft) get { state.draft }
        @objc(setDraft:) set { state.draft = newValue }
    }

    // MARK: Reading and writing

    /// Reads the saved file again, if there is one.
    @objc(revertDocumentToSaved:) func revertToSaved(_ sender: Any?) {
        guard let url = fileURL, let type = fileType else { return }
        _ = try? revert(toContentsOf: url, ofType: type)
    }

    /// Replaces the contents with those of a file and forgets the changes.
    @objc(revertToContentsOfURL:ofType:error:) func revert(toContentsOf url: URL, ofType typeName: String) throws {
        undoManager?.removeAllActions()
        try read(from: url, ofType: typeName)
        fileModificationDate = Self.modificationDate(of: url)
        updateChangeCount(.changeCleared)
    }

    /// Reads a file through a file wrapper of it, or through `readFromFile:ofType:` when a subclass reads files by path.
    @objc(readFromURL:ofType:error:) func read(from url: URL, ofType typeName: String) throws {
        if overridesLegacy("readFromFile:ofType:") {
            guard legacyFlag("readFromFile:ofType:", url.path as NSString, typeName as NSString) else { throw documentError(.fileReadUnknown, url) }
            return
        }
        let wrapper: FileWrapper
        do {
            wrapper = try FileWrapper(url: url, options: .immediate)
        } catch {
            throw documentError(.fileReadNoSuchFile, url)
        }
        try read(from: wrapper, ofType: typeName)
    }

    /// Reads a regular file's data; other wrappers cannot be read without an override.
    @objc(readFromFileWrapper:ofType:error:) func read(from fileWrapper: FileWrapper, ofType typeName: String) throws {
        if overridesLegacy("loadFileWrapperRepresentation:ofType:") {
            guard legacyFlag("loadFileWrapperRepresentation:ofType:", fileWrapper, typeName as NSString) else { throw documentError(.fileReadUnknown) }
            return
        }
        guard fileWrapper.isRegularFile, let data = fileWrapper.regularFileContents else { throw documentError(.fileReadUnknown) }
        try read(from: data, ofType: typeName)
    }

    /// Must be overridden by a document that reads data; this one raises, as documented.
    @objc(readFromData:ofType:error:) func read(from data: Data, ofType typeName: String) throws {
        if overridesLegacy("loadDataRepresentation:ofType:") {
            guard legacyFlag("loadDataRepresentation:ofType:", data as NSData, typeName as NSString) else { throw documentError(.fileReadUnknown) }
            return
        }
        NSException(name: .internalInconsistencyException,
                    reason: "readFromData:ofType:error: is a subclass responsibility but has not been overridden.").raise()
    }

    /// The whole file is read when the document is made.
    @objc(entireFileLoaded) var isEntireFileLoaded: Bool {
        @objc(isEntireFileLoaded) get { true }
    }

    /// Writes the file wrapper of the type to the file, or through `writeToFile:ofType:` when a subclass writes files by path.
    @objc(writeToURL:ofType:error:) func write(to url: URL, ofType typeName: String) throws {
        if overridesLegacy("writeToFile:ofType:") {
            guard legacyFlag("writeToFile:ofType:", url.path as NSString, typeName as NSString) else { throw documentError(.fileWriteUnknown, url) }
            return
        }
        let wrapper = try fileWrapper(ofType: typeName)
        do {
            try wrapper.write(to: url, options: .atomic, originalContentsURL: nil)
        } catch {
            throw documentError(.fileWriteUnknown, url)
        }
    }

    /// A regular file of the data of the type.
    @objc(fileWrapperOfType:error:) func fileWrapper(ofType typeName: String) throws -> FileWrapper {
        if overridesLegacy("fileWrapperRepresentationOfType:") {
            guard let wrapper = legacyObject("fileWrapperRepresentationOfType:", typeName as NSString) as? FileWrapper else {
                throw documentError(.fileWriteUnknown)
            }
            return wrapper
        }
        return FileWrapper(regularFileWithContents: try data(ofType: typeName))
    }

    /// Must be overridden by a document that writes data; this one raises, as documented.
    @objc(dataOfType:error:) func data(ofType typeName: String) throws -> Data {
        if overridesLegacy("dataRepresentationOfType:") {
            guard let data = legacyObject("dataRepresentationOfType:", typeName as NSString) as? Data else { throw documentError(.fileWriteUnknown) }
            return data
        }
        NSException(name: .internalInconsistencyException,
                    reason: "dataOfType:error: is a subclass responsibility but has not been overridden.").raise()
        return Data()
    }

    /// Writes to a file beside the destination, then puts it in place, so a failed write leaves the old file.
    @objc(writeSafelyToURL:ofType:forSaveOperation:error:)
    func writeSafely(to url: URL, ofType typeName: String, for saveOperation: NSDocument.SaveOperationType) throws {
        let manager = FileManager.default
        let exists = manager.fileExists(atPath: url.path)
        guard exists else {
            try write(to: url, ofType: typeName, for: saveOperation, originalContentsURL: nil)
            return
        }
        let folder = try manager.url(for: .itemReplacementDirectory, in: .userDomainMask, appropriateFor: url, create: true)
        defer { try? manager.removeItem(at: folder) }
        let temporary = folder.appendingPathComponent(url.lastPathComponent)
        try write(to: temporary, ofType: typeName, for: saveOperation, originalContentsURL: url)
        do {
            _ = try manager.replaceItemAt(url, withItemAt: temporary)
        } catch {
            throw documentError(.fileWriteUnknown, url)
        }
    }

    /// Writes the contents; the kind of save and the old file make no difference here.
    @objc(writeToURL:ofType:forSaveOperation:originalContentsURL:error:)
    func write(to url: URL, ofType typeName: String, for saveOperation: NSDocument.SaveOperationType, originalContentsURL absoluteOriginalContentsURL: URL?) throws {
        try write(to: url, ofType: typeName)
    }

    /// No attributes are set on the file.
    @objc(fileAttributesToWriteToURL:ofType:forSaveOperation:originalContentsURL:error:)
    func fileAttributesToWrite(to url: URL, ofType typeName: String, for saveOperation: NSDocument.SaveOperationType, originalContentsURL absoluteOriginalContentsURL: URL?) throws -> [String: Any] {
        [:]
    }

    /// No backup is kept.
    @objc var keepBackupFile: Bool { false }

    /// No backup is kept, so there is none.
    @objc var backupFileURL: URL? { nil }

    // MARK: Saving

    /// Saves to the document's file, or runs a save panel when it has none.
    @objc(saveDocument:) func save(_ sender: Any?) {
        save(withDelegate: nil, didSave: nil, contextInfo: nil)
    }

    /// Runs a save panel and saves where it chose.
    @objc(saveDocumentAs:) func saveAs(_ sender: Any?) {
        runModalSavePanel(for: .saveAsOperation, delegate: nil, didSave: nil, contextInfo: nil)
    }

    /// Runs a save panel and saves a copy where it chose.
    @objc(saveDocumentTo:) func saveTo(_ sender: Any?) {
        runModalSavePanel(for: .saveToOperation, delegate: nil, didSave: nil, contextInfo: nil)
    }

    /// Saves to the file it has, else asks for one; the delegate is sent `document:didSave:contextInfo:`.
    @objc(saveDocumentWithDelegate:didSaveSelector:contextInfo:)
    func save(withDelegate delegate: Any?, didSave didSaveSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) {
        if let url = fileURL, let type = fileType {
            save(to: url, ofType: type, for: .saveOperation, delegate: delegate, didSave: didSaveSelector, contextInfo: contextInfo)
        } else {
            runModalSavePanel(for: .saveAsOperation, delegate: delegate, didSave: didSaveSelector, contextInfo: contextInfo)
        }
    }

    /// Runs a save panel; when it is not cancelled, saves at the file chosen.
    @objc(runModalSavePanelForSaveOperation:delegate:didSaveSelector:contextInfo:)
    func runModalSavePanel(for saveOperation: NSDocument.SaveOperationType, delegate: Any?, didSave didSaveSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) {
        let panel = NSSavePanel.savePanel()
        panel.nameFieldStringValue = displayName
        if let directory = fileURL?.deletingLastPathComponent() { panel.directoryURL = directory }
        guard prepareSavePanel(panel), panel.runModal() == .OK, let url = panel.url,
              let type = fileType ?? Self.writableTypes.first else {
            sendDocumentCallback(delegate, didSaveSelector, self, false, contextInfo)
            return
        }
        save(to: url, ofType: type, for: saveOperation, delegate: delegate, didSave: didSaveSelector, contextInfo: contextInfo)
    }

    /// Lets the panel run as it is.
    @objc(prepareSavePanel:) func prepareSavePanel(_ savePanel: NSSavePanel) -> Bool { true }

    /// No save panel hides the extension here.
    @objc var fileNameExtensionWasHiddenInLastRunSavePanel: Bool { false }

    /// No save panel chooses a type here.
    @objc var fileTypeFromLastRunSavePanel: String? { nil }

    /// Saves, then sends the delegate `document:didSave:contextInfo:`.
    @objc(saveToURL:ofType:forSaveOperation:delegate:didSaveSelector:contextInfo:)
    func save(to url: URL, ofType typeName: String, for saveOperation: NSDocument.SaveOperationType, delegate: Any?, didSave didSaveSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) {
        save(to: url, ofType: typeName, for: saveOperation) { error in
            sendDocumentCallback(delegate, didSaveSelector, self, error == nil, contextInfo)
        }
    }

    /// Writes safely; unless it saves a copy, the file becomes the document's and the changes are counted as saved.
    @objc(saveToURL:ofType:forSaveOperation:completionHandler:)
    func save(to url: URL, ofType typeName: String, for saveOperation: NSDocument.SaveOperationType, completionHandler: @escaping (Error?) -> Void) {
        var failure: NSError?
        do {
            try performSave(to: url, ofType: typeName, for: saveOperation)
        } catch {
            failure = error as NSError
        }
        completionHandler(failure)
    }

    @nonobjc final func performSave(to url: URL, ofType typeName: String, for saveOperation: NSDocument.SaveOperationType) throws {
        let token = changeCountToken(for: saveOperation)
        try writeSafely(to: url, ofType: typeName, for: saveOperation)
        switch saveOperation {
        case .saveToOperation:
            break
        case .autosaveElsewhereOperation:
            autosavedContentsFileURL = url
        default:
            fileURL = url
            fileType = typeName
            fileModificationDate = Self.modificationDate(of: url)
            isDraft = false
        }
        updateChangeCount(withToken: token, for: saveOperation)
    }

    /// Writing is done on the calling thread.
    @objc(canAsynchronouslyWriteToURL:ofType:forSaveOperation:)
    func canAsynchronouslyWrite(to url: URL, ofType typeName: String, for saveOperation: NSDocument.SaveOperationType) -> Bool { false }

    // MARK: Autosaving

    /// Autosaving is always safe here.
    @objc func checkAutosavingSafety() throws {}

    /// Autosaving is not scheduled; it happens when asked for.
    @objc func scheduleAutosaving() {}

    /// Whether there are changes since the last autosave.
    @objc var hasUnautosavedChanges: Bool { state.changes.hasUnautosavedChanges }

    /// Autosaves, then sends the delegate `document:didAutosave:contextInfo:`.
    @objc(autosaveDocumentWithDelegate:didAutosaveSelector:contextInfo:)
    func autosave(withDelegate delegate: Any?, didAutosave didAutosaveSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) {
        autosave(withImplicitCancellability: false) { error in
            sendDocumentCallback(delegate, didAutosaveSelector, self, error == nil, contextInfo)
        }
    }

    /// Writes the changes to the autosave file, in place when the class autosaves in place and the document has a file.
    @objc(autosaveWithImplicitCancellability:completionHandler:)
    func autosave(withImplicitCancellability autosavingIsImplicitlyCancellable: Bool, completionHandler: @escaping (Error?) -> Void) {
        guard hasUnautosavedChanges, let type = autosavingFileType else {
            completionHandler(nil)
            return
        }
        if Self.autosavesInPlace, let url = fileURL {
            save(to: url, ofType: type, for: .autosaveInPlaceOperation, completionHandler: completionHandler)
            return
        }
        let url = autosavedContentsFileURL ?? FileManager.default.temporaryDirectory
            .appendingPathComponent("Autosave-\(UUID().uuidString)")
            .appendingPathExtension(fileNameExtension(forType: type, saveOperation: .autosaveElsewhereOperation) ?? "")
        save(to: url, ofType: type, for: .autosaveElsewhereOperation, completionHandler: completionHandler)
    }

    /// Documents are not autosaved in place unless a subclass says so.
    @objc class var autosavesInPlace: Bool { false }

    /// Versions are not kept unless a subclass says so.
    @objc class var preservesVersions: Bool { false }

    /// Drafts are not autosaved unless a subclass says so.
    @objc class var autosavesDrafts: Bool { false }

    /// The document's own type.
    @objc var autosavingFileType: String? { fileType }

    /// Where the last autosave was written.
    @objc var autosavedContentsFileURL: URL? {
        get { state.autosavedURL }
        set { state.autosavedURL = newValue }
    }

    // MARK: Closing

    /// An unedited document may close; an edited one may not, as nobody can be asked here. The delegate is sent `document:shouldClose:contextInfo:`.
    @objc(canCloseDocumentWithDelegate:shouldCloseSelector:contextInfo:)
    func canClose(withDelegate delegate: Any, shouldClose shouldCloseSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) {
        sendDocumentCallback(delegate, shouldCloseSelector, self, !isDocumentEdited, contextInfo)
    }

    /// Lets the window controllers go, stops counting the undo manager's changes and leaves the document controller.
    @objc func close() {
        guard !state.closed else { return }
        state.closed = true
        let controllers = state.controllers
        state.controllers = []
        for controller in controllers where controller.document as AnyObject? === self { controller.document = nil }
        undoManager = nil
        NSDocumentController.shared.removeDocument(self)
    }

    // MARK: Printing

    /// The document's print settings: the shared ones until it is given its own.
    @objc var printInfo: NSPrintInfo {
        get { state.printInfo ?? NSPrintInfo.shared }
        set { state.printInfo = newValue.copy() as? NSPrintInfo ?? newValue }
    }

    /// New print settings are always taken.
    @objc(shouldChangePrintInfo:) func shouldChangePrintInfo(_ newPrintInfo: NSPrintInfo) -> Bool { true }

    // MARK: Changes

    /// Whether there are changes that are not saved.
    @objc(documentEdited) var isDocumentEdited: Bool {
        @objc(isDocumentEdited) get { state.changes.isEdited }
    }

    /// Documents are not shown as old versions here.
    @objc(inViewingMode) var isInViewingMode: Bool {
        @objc(isInViewingMode) get { false }
    }

    /// Counts a change and marks the windows edited or not.
    @objc(updateChangeCount:) func updateChangeCount(_ change: NSDocument.ChangeType) {
        let wasEdited = state.changes.isEdited
        state.changes.apply(change.rawValue)
        guard wasEdited != state.changes.isEdited else { return }
        let edited = state.changes.isEdited
        for controller in state.controllers where controller.responds(to: #selector(NSWindowController.setDocumentEdited(_:))) {
            if controller.window != nil { controller.setDocumentEdited(edited) }
        }
    }

    /// A record of the change count now.
    @objc(changeCountTokenForSaveOperation:) func changeCountToken(for saveOperation: NSDocument.SaveOperationType) -> Any {
        ChangeCountToken(state.changes)
    }

    /// Counts a save: the changes made since the token was taken stay unsaved.
    @objc(updateChangeCountWithToken:forSaveOperation:)
    func updateChangeCount(withToken changeCountToken: Any, for saveOperation: NSDocument.SaveOperationType) {
        let before = (changeCountToken as? ChangeCountToken)?.changes ?? state.changes
        let since = state.changes.sinceSave - before.sinceSave
        switch saveOperation {
        case .saveToOperation:
            return
        case .autosaveElsewhereOperation, .autosaveAsOperation:
            updateChangeCount(.changeAutosaved)
            return
        default:
            updateChangeCount(.changeCleared)
            for _ in 0..<max(since, 0) { updateChangeCount(.changeDone) }
        }
    }

    /// The undo manager, made when first asked for while the document has one.
    @objc var undoManager: UndoManager? {
        get {
            if state.undoManager == nil, state.hasUndoManager { setUndoManagerObserved(UndoManager()) }
            return state.undoManager
        }
        set {
            setUndoManagerObserved(newValue)
            if newValue != nil { state.hasUndoManager = true }
        }
    }

    @nonobjc private final func setUndoManagerObserved(_ manager: UndoManager?) {
        guard manager !== state.undoManager else { return }
        let center = NotificationCenter.default
        state.undoObservers.forEach(center.removeObserver)
        state.undoObservers = []
        state.undoManager = manager
        guard let manager else { return }
        // A group closed at the top level is a change, unless it is the
        // group an undo or redo makes; an undo or a redo counts back or
        // forward.
        state.undoObservers = [
            center.addObserver(forName: .NSUndoManagerWillCloseUndoGroup, object: manager, queue: nil) { [weak self] _ in
                guard manager.groupingLevel == 1, !manager.isUndoing, !manager.isRedoing else { return }
                self?.updateChangeCount(.changeDone)
            },
            center.addObserver(forName: .NSUndoManagerDidUndoChange, object: manager, queue: nil) { [weak self] _ in
                self?.updateChangeCount(.changeUndone)
            },
            center.addObserver(forName: .NSUndoManagerDidRedoChange, object: manager, queue: nil) { [weak self] _ in
                self?.updateChangeCount(.changeRedone)
            },
        ]
    }

    /// Whether the document makes an undo manager; turning it off lets the one it has go.
    @objc var hasUndoManager: Bool {
        get { state.hasUndoManager }
        set {
            state.hasUndoManager = newValue
            if !newValue { setUndoManagerObserved(nil) }
        }
    }

    // MARK: Errors

    /// Errors are not shown here.
    @objc(presentError:) func presentError(_ error: Error) -> Bool { false }

    /// The error as it is.
    @objc(willPresentError:) func willPresentError(_ error: Error) -> Error { error }

    /// Nothing is done.
    @objc(willNotPresentError:) func willNotPresentError(_ error: Error) {}

    // MARK: Windows

    /// One window controller for the window nib, when the document names one.
    @objc func makeWindowControllers() {
        guard let name = windowNibName else { return }
        addWindowController(NSWindowController(windowNibName: name, owner: self))
    }

    /// No nib unless a subclass names one.
    @objc var windowNibName: NSNib.Name? { nil }

    /// Nothing is done before a nib loads.
    @objc(windowControllerWillLoadNib:) func windowControllerWillLoadNib(_ windowController: NSWindowController) {}

    /// Nothing is done after a nib loads.
    @objc(windowControllerDidLoadNib:) func windowControllerDidLoadNib(_ windowController: NSWindowController) {}

    /// Nothing is done with a window a nib connects.
    @objc(setWindow:) func setWindow(_ window: NSWindow?) {}

    /// Adds a window controller once and makes the document its document.
    @objc(addWindowController:) func addWindowController(_ windowController: NSWindowController) {
        guard !state.controllers.contains(where: { $0 === windowController }) else { return }
        state.controllers.append(windowController)
        if windowController.document as AnyObject? !== self { windowController.document = self }
    }

    /// Removes a window controller and, if the document is its document, clears that.
    @objc(removeWindowController:) func removeWindowController(_ windowController: NSWindowController) {
        state.controllers.removeAll { $0 === windowController }
        if windowController.document as AnyObject? === self { windowController.document = nil }
    }

    /// Shows each controller's window.
    @objc func showWindows() {
        for controller in state.controllers { controller.showWindow(self) }
    }

    /// The window controllers, in the order they were added.
    @objc var windowControllers: [NSWindowController] { state.controllers }

    @nonobjc private final func synchronizeWindowTitles() {
        for controller in state.controllers where controller.window != nil { controller.synchronizeWindowTitleWithDocumentName() }
    }

    /// The name set, else the file's name, else "Untitled"; setting nil goes back to the file's name.
    @objc var displayName: String! {
        get { state.displayName ?? fileURL?.lastPathComponent ?? defaultDraftName() }
        set {
            state.displayName = newValue
            synchronizeWindowTitles()
        }
    }

    /// "Untitled".
    @objc func defaultDraftName() -> String { "Untitled" }

    /// The first window controller's window.
    @objc var windowForSheet: NSWindow? { state.controllers.first?.window }

    // MARK: Types

    /// The types the application declares for the class.
    @objc class var readableTypes: [String] { applicationDocumentTypes.readableTypes(ofClass: NSStringFromClass(self)) }

    /// The types the application edits with the class.
    @objc class var writableTypes: [String] { applicationDocumentTypes.writableTypes(ofClass: NSStringFromClass(self)) }

    /// Whether the class writes the type.
    @objc(isNativeType:) class func isNativeType(_ type: String) -> Bool { writableTypes.contains(type) }

    /// The class's writable types; an autosave elsewhere writes the document's own type.
    @objc(writableTypesForSaveOperation:) func writableTypes(for saveOperation: NSDocument.SaveOperationType) -> [String] {
        let types = Self.writableTypes
        if saveOperation == .autosaveElsewhereOperation, let type = fileType, !types.contains(type) { return types + [type] }
        return types
    }

    /// The extension the application declares for the type, else the system's preferred one.
    @objc(fileNameExtensionForType:saveOperation:) func fileNameExtension(forType typeName: String, saveOperation: NSDocument.SaveOperationType) -> String? {
        applicationDocumentTypes.extensions(forType: typeName).first { $0 != "*" } ?? UTType(typeName)?.preferredFilenameExtension
    }

    /// Reverting needs a file and changes; saving copies needs nothing; the rest are enabled.
    @objc(validateUserInterfaceItem:) func validate(_ item: any NSValidatedUserInterfaceItem) -> Bool {
        if item.action == #selector(revertToSaved(_:)) { return fileURL != nil && isDocumentEdited }
        return true
    }

    /// Documents are kept locally.
    @objc class var usesUbiquitousStorage: Bool { false }
}
#endif
