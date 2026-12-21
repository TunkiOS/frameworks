#if os(macOS)
import AppKitPrivate
import Foundation
import ObjectiveC
import UniformTypeIdentifiers

private final class DocumentControllerState {
    var documents: [NSDocument] = []
    var recent = RecentDocumentList<URL>(maximumCount: 10)
    var autosavingDelay: TimeInterval = 0
}

/// Allocates an instance of a document class and sends it an initializer
/// that takes objects and ends with an error, so that the subclass's own
/// initializer runs.
private func makeDocumentObject(_ documentClass: NSDocument.Type, _ name: String, _ arguments: [AnyObject?]) throws -> NSDocument {
    typealias Alloc = @convention(c) (AnyClass, Selector) -> UnsafeMutableRawPointer
    typealias Init1 = @convention(c) (UnsafeMutableRawPointer, Selector, AnyObject?, AutoreleasingUnsafeMutablePointer<NSError?>) -> UnsafeMutableRawPointer?
    typealias Init2 = @convention(c) (UnsafeMutableRawPointer, Selector, AnyObject?, AnyObject?, AutoreleasingUnsafeMutablePointer<NSError?>) -> UnsafeMutableRawPointer?
    typealias Init3 = @convention(c) (UnsafeMutableRawPointer, Selector, AnyObject?, AnyObject?, AnyObject?, AutoreleasingUnsafeMutablePointer<NSError?>) -> UnsafeMutableRawPointer?
    let allocSelector = NSSelectorFromString("alloc"), selector = NSSelectorFromString(name)
    guard let meta = object_getClass(documentClass), let allocate = class_getMethodImplementation(meta, allocSelector),
          let initialize = class_getMethodImplementation(documentClass, selector) else { throw documentError(.fileReadUnknown) }
    let allocated = unsafeBitCast(allocate, to: Alloc.self)(documentClass, allocSelector)
    var error: NSError?
    let made: UnsafeMutableRawPointer?
    switch arguments.count {
    case 1: made = unsafeBitCast(initialize, to: Init1.self)(allocated, selector, arguments[0], &error)
    case 2: made = unsafeBitCast(initialize, to: Init2.self)(allocated, selector, arguments[0], arguments[1], &error)
    default: made = unsafeBitCast(initialize, to: Init3.self)(allocated, selector, arguments[0], arguments[1], arguments[2], &error)
    }
    guard let made, let document = Unmanaged<AnyObject>.fromOpaque(made).takeRetainedValue() as? NSDocument else {
        throw error ?? documentError(.fileReadUnknown)
    }
    return document
}

nonisolated(unsafe) private weak var sharedController: NSDocumentController?
nonisolated(unsafe) private var madeController: NSDocumentController?

@objc @implementation
extension NSDocumentController {
    @nonobjc private var state = DocumentControllerState()

    /// The first controller made, which a nib may make of a subclass; a new one otherwise.
    @objc(sharedDocumentController) class var shared: NSDocumentController {
        if let sharedController { return sharedController }
        let made = NSDocumentController()
        madeController = made
        return made
    }

    /// Makes a controller; the first one becomes the shared one and stays.
    @objc override init() {
        super.init()
        if sharedController == nil {
            sharedController = self
            madeController = self
        }
    }

    // MARK: Documents

    /// The open documents.
    @objc var documents: [NSDocument] { state.documents }

    /// The document of the main window.
    @objc var currentDocument: NSDocument? {
        NSApplication.shared.mainWindow.flatMap { document(for: $0) }
    }

    /// The folder of the current document's file.
    @objc var currentDirectory: String? { currentDocument?.fileURL?.deletingLastPathComponent().path }

    /// The open document whose file is the URL.
    @objc(documentForURL:) func document(for url: URL) -> NSDocument? {
        let wanted = url.standardizedFileURL
        return state.documents.first { $0.fileURL?.standardizedFileURL == wanted }
    }

    /// The open document one of whose window controllers has the window.
    @objc(documentForWindow:) func document(for window: NSWindow) -> NSDocument? {
        state.documents.first { $0.windowControllers.contains { $0.window === window } }
    }

    /// Adds a document once.
    @objc(addDocument:) func addDocument(_ document: NSDocument) {
        guard !state.documents.contains(where: { $0 === document }) else { return }
        state.documents.append(document)
    }

    /// Removes a document.
    @objc(removeDocument:) func removeDocument(_ document: NSDocument) {
        state.documents.removeAll { $0 === document }
    }

    // MARK: Making and opening

    /// Opens an untitled document of the default type.
    @objc(newDocument:) func newDocument(_ sender: Any?) {
        _ = try? openUntitledDocumentAndDisplay(true)
    }

    /// Makes an untitled document of the default type, adds it and, if asked, makes and shows its windows.
    @objc(openUntitledDocumentAndDisplay:error:) func openUntitledDocumentAndDisplay(_ displayDocument: Bool) throws -> NSDocument {
        guard let type = defaultType else { throw documentError(.fileReadUnknown) }
        let document = try makeUntitledDocument(ofType: type)
        present(document, display: displayDocument)
        return document
    }

    /// An untitled document of the class the type names.
    @objc(makeUntitledDocumentOfType:error:) func makeUntitledDocument(ofType typeName: String) throws -> NSDocument {
        guard let documentClass = documentClass(forType: typeName) as? NSDocument.Type else { throw documentError(.fileReadUnknown) }
        return try makeDocumentObject(documentClass, "initWithType:error:", [typeName as NSString])
    }

    @nonobjc private final func present(_ document: NSDocument, display: Bool) {
        addDocument(document)
        guard display else { return }
        document.makeWindowControllers()
        document.showWindows()
    }

    /// Opens each file the open panel chose.
    @objc(openDocument:) func openDocument(_ sender: Any?) {
        for url in urlsFromRunningOpenPanel() ?? [] {
            openDocument(withContentsOf: url, display: true) { _, _, _ in }
        }
    }

    /// Runs an open panel that chooses several files; nil if it was cancelled.
    @objc(URLsFromRunningOpenPanel) func urlsFromRunningOpenPanel() -> [URL]? {
        let panel = NSOpenPanel.openPanel()
        panel.allowsMultipleSelection = true
        return runModalOpenPanel(panel, forTypes: nil) == NSApplication.ModalResponse.OK.rawValue ? panel.urls : nil
    }

    /// Runs the panel for the types, or for every type the application reads.
    @objc(runModalOpenPanel:forTypes:) func runModalOpenPanel(_ openPanel: NSOpenPanel, forTypes types: [String]?) -> Int {
        let allowed = types ?? applicationDocumentTypes.types.flatMap(\.names)
        if !allowed.isEmpty { openPanel.allowedFileTypes = allowed }
        return openPanel.runModal().rawValue
    }

    /// Runs an open panel and gives the handler the files chosen.
    @objc(beginOpenPanelWithCompletionHandler:) func beginOpenPanel(completionHandler: @escaping ([URL]?) -> Void) {
        let panel = NSOpenPanel.openPanel()
        panel.allowsMultipleSelection = true
        beginOpenPanel(panel, forTypes: nil) { result in
            completionHandler(result == NSApplication.ModalResponse.OK.rawValue ? panel.urls : nil)
        }
    }

    /// Runs the panel for the types and gives the handler its answer.
    @objc(beginOpenPanel:forTypes:completionHandler:)
    func beginOpenPanel(_ openPanel: NSOpenPanel, forTypes inTypes: [String]?, completionHandler: @escaping (Int) -> Void) {
        completionHandler(runModalOpenPanel(openPanel, forTypes: inTypes))
    }

    /// Finds the document open, or makes it, adds it and notes it as recent; the handler is told which.
    @objc(openDocumentWithContentsOfURL:display:completionHandler:)
    func openDocument(withContentsOf url: URL, display displayDocument: Bool, completionHandler: @escaping (NSDocument?, Bool, Error?) -> Void) {
        if let open = document(for: url) {
            if displayDocument { open.showWindows() }
            completionHandler(open, true, nil)
            return
        }
        do {
            let type = try typeForContents(of: url)
            let document = try makeDocument(withContentsOf: url, ofType: type)
            present(document, display: displayDocument)
            noteNewRecentDocumentURL(url)
            completionHandler(document, false, nil)
        } catch {
            completionHandler(nil, false, error)
        }
    }

    /// A document of the class the type names, read from the file.
    @objc(makeDocumentWithContentsOfURL:ofType:error:) func makeDocument(withContentsOf url: URL, ofType typeName: String) throws -> NSDocument {
        guard let documentClass = documentClass(forType: typeName) as? NSDocument.Type else { throw documentError(.fileReadUnknown) }
        return try makeDocumentObject(documentClass, "initWithContentsOfURL:ofType:error:", [url as NSURL, typeName as NSString])
    }

    /// Makes the document of one file from the contents of another, adds it and gives it to the handler.
    @objc(reopenDocumentForURL:withContentsOfURL:display:completionHandler:)
    func reopenDocument(for urlOrNil: URL?, withContentsOf contentsURL: URL, display displayDocument: Bool,
                        completionHandler: @escaping (NSDocument?, Bool, Error?) -> Void) {
        if let url = urlOrNil, let open = document(for: url) {
            completionHandler(open, true, nil)
            return
        }
        do {
            let type = try typeForContents(of: contentsURL)
            let document = try makeDocument(for: urlOrNil, withContentsOf: contentsURL, ofType: type)
            present(document, display: displayDocument)
            completionHandler(document, false, nil)
        } catch {
            completionHandler(nil, false, error)
        }
    }

    /// A document of the class the type names, for one file and read from another.
    @objc(makeDocumentForURL:withContentsOfURL:ofType:error:)
    func makeDocument(for urlOrNil: URL?, withContentsOf contentsURL: URL, ofType typeName: String) throws -> NSDocument {
        guard let documentClass = documentClass(forType: typeName) as? NSDocument.Type else { throw documentError(.fileReadUnknown) }
        return try makeDocumentObject(documentClass, "initForURL:withContentsOfURL:ofType:error:",
                                      [urlOrNil as NSURL?, contentsURL as NSURL, typeName as NSString])
    }

    /// Seconds between autosaves.
    @objc var autosavingDelay: TimeInterval {
        get { state.autosavingDelay }
        set { state.autosavingDelay = newValue }
    }

    /// Saves each document that has a file and changes.
    @objc(saveAllDocuments:) func saveAllDocuments(_ sender: Any?) {
        for document in state.documents where document.isDocumentEdited && document.fileURL != nil { document.save(sender) }
    }

    /// Whether any document has unsaved changes.
    @objc var hasEditedDocuments: Bool { state.documents.contains { $0.isDocumentEdited } }

    /// Nobody can be asked here: the delegate is sent `documentController:didReviewAll:contextInfo:` with whether no document has unsaved changes.
    @objc(reviewUnsavedDocumentsWithAlertTitle:cancellable:delegate:didReviewAllSelector:contextInfo:)
    func reviewUnsavedDocuments(withAlertTitle title: String?, cancellable: Bool, delegate: Any?, didReviewAllSelector: Selector?,
                                contextInfo: UnsafeMutableRawPointer?) {
        sendDocumentCallback(delegate, didReviewAllSelector, self, !hasEditedDocuments, contextInfo)
    }

    /// Closes each document without unsaved changes; the delegate is sent `documentController:didCloseAll:contextInfo:` with whether all closed.
    @objc(closeAllDocumentsWithDelegate:didCloseAllSelector:contextInfo:)
    func closeAllDocuments(withDelegate delegate: Any?, didCloseAllSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) {
        for document in state.documents where !document.isDocumentEdited { document.close() }
        sendDocumentCallback(delegate, didCloseAllSelector, self, state.documents.isEmpty, contextInfo)
    }

    /// Opens the file's contents as an untitled document, named as asked.
    @objc(duplicateDocumentWithContentsOfURL:copying:displayName:error:)
    func duplicateDocument(withContentsOf url: URL, copying duplicateByCopying: Bool, displayName displayNameOrNil: String?) throws -> NSDocument {
        let type = try typeForContents(of: url)
        let document = try makeDocument(for: nil, withContentsOf: url, ofType: type)
        document.displayName = displayNameOrNil
        present(document, display: true)
        return document
    }

    /// Errors are not shown here.
    @objc(presentError:) func presentError(_ error: Error) -> Bool { false }

    /// The error as it is.
    @objc(willPresentError:) func willPresentError(_ error: Error) -> Error { error }

    // MARK: Recent documents

    /// Ten, as the system keeps by default.
    @objc var maximumRecentDocumentCount: UInt { UInt(state.recent.maximumCount) }

    /// Forgets the recent documents.
    @objc(clearRecentDocuments:) func clearRecentDocuments(_ sender: Any?) { state.recent.clear() }

    /// Notes the document's file, if it has one.
    @objc(noteNewRecentDocument:) func noteNewRecentDocument(_ document: NSDocument) {
        if let url = document.fileURL { noteNewRecentDocumentURL(url) }
    }

    /// Puts the file first among the recent documents.
    @objc(noteNewRecentDocumentURL:) func noteNewRecentDocumentURL(_ url: URL) { state.recent.note(url.standardizedFileURL) }

    /// The recent documents' files, newest first.
    @objc var recentDocumentURLs: [URL] { state.recent.items }

    // MARK: Types

    /// The first type the application edits with a class.
    @objc var defaultType: String? { applicationDocumentTypes.defaultType }

    /// The declared type whose content types the file's conforms to or whose extensions it has, else the system's type of the file.
    @objc(typeForContentsOfURL:error:) func typeForContents(of url: URL) throws -> String {
        let types = applicationDocumentTypes
        let values = try? url.resourceValues(forKeys: [.contentTypeKey, .isDirectoryKey])
        if let contentType = values?.contentType,
           let declared = types.types.first(where: { $0.contentTypes.contains { UTType($0).map(contentType.conforms(to:)) ?? false } }) {
            return declared.identifier
        }
        if !url.pathExtension.isEmpty, let declared = types.type(forExtension: url.pathExtension, isDirectory: values?.isDirectory) {
            return declared.identifier
        }
        if let contentType = values?.contentType { return contentType.identifier }
        if let guessed = UTType(filenameExtension: url.pathExtension) { return guessed.identifier }
        throw documentError(.fileReadUnknown, url)
    }

    /// The document classes the application's types name.
    @objc var documentClassNames: [String] { applicationDocumentTypes.classNames }

    /// The class the type names.
    @objc(documentClassForType:) func documentClass(forType typeName: String) -> AnyClass? {
        applicationDocumentTypes.type(named: typeName)?.className.flatMap(NSClassFromString)
    }

    /// The system's description of the type, else the declared type's name.
    @objc(displayNameForType:) func displayName(forType typeName: String) -> String? {
        UTType(typeName)?.localizedDescription ?? applicationDocumentTypes.type(named: typeName)?.name
    }

    /// Opening needs document types; the rest are enabled.
    @objc(validateUserInterfaceItem:) func validate(_ item: any NSValidatedUserInterfaceItem) -> Bool {
        if item.action == #selector(newDocument(_:)) { return defaultType != nil }
        if item.action == #selector(clearRecentDocuments(_:)) { return !state.recent.items.isEmpty }
        return true
    }

}
#endif
