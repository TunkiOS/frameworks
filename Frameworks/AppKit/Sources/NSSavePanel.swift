#if os(macOS)
import AppKitPrivate
import Foundation
import ObjectiveC
import UniformTypeIdentifiers

/// What a file panel keeps. A null-resettable text is nil until it is set,
/// which reads as the panel's default, and `.some(nil)` once it is reset.
private final class SavePanelState {
    var directoryURL: URL?
    var fileTypes: [String]?
    var allowsOtherFileTypes = false
    var currentContentType: UTType?
    var accessoryView: NSView?
    var canCreateDirectories: Bool?
    var canSelectHiddenExtension = false
    var extensionHidden = true
    var treatsFilePackagesAsDirectories = false
    var prompt: String??
    var nameFieldLabel: String??
    var nameFieldStringValue = "Untitled"
    var message = ""
    var showsHiddenFiles = false
    var showsTagField = true
    var tagNames: [String]? = []
    var showsContentTypes = false
    var chosen: [URL] = []
}

@objc @implementation
extension NSSavePanel {
    @nonobjc private var savePanel = SavePanelState()

    /// Makes a panel around the content rectangle.
    @objc(initWithContentRect:styleMask:backing:defer:)
    override init(contentRect: NSRect, styleMask style: NSWindow.StyleMask, backing backingStoreType: NSWindow.BackingStoreType, `defer` flag: Bool) {
        super.init(contentRect: contentRect, styleMask: style, backing: backingStoreType, defer: flag)
    }

    /// Makes a panel around the content rectangle, on the screen.
    @objc(initWithContentRect:styleMask:backing:defer:screen:)
    override init(contentRect: NSRect, styleMask style: NSWindow.StyleMask, backing backingStoreType: NSWindow.BackingStoreType, `defer` flag: Bool, screen: NSScreen?) {
        super.init(contentRect: contentRect, styleMask: style, backing: backingStoreType, defer: flag, screen: screen)
    }

    @nonobjc private final var isOpenPanel: Bool { self is NSOpenPanel }

    /// The file chosen; before a run, the name in the folder for a save panel.
    /// QUIRK: an unrun save panel answers its folder with the name field's
    /// name, as the system did on macOS 27.0.1; pinned by FilePanelTests.
    @objc(URL) var url: URL? {
        if let first = savePanel.chosen.first { return first }
        guard !isOpenPanel, let directory = directoryURL else { return nil }
        return directory.appendingPathComponent(nameFieldStringValue)
    }

    /// The folder shown: the one set, else the user's documents folder.
    @objc var directoryURL: URL? {
        get { savePanel.directoryURL ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first }
        set { savePanel.directoryURL = newValue }
    }

    /// The types allowed, from the file types set: an identifier names its
    /// type, an extension the type it stands for.
    @objc var allowedContentTypes: [UTType] {
        get { (savePanel.fileTypes ?? []).compactMap(Self.contentType(for:)) }
        set { savePanel.fileTypes = newValue.isEmpty ? nil : newValue.map(\.identifier) }
    }

    @nonobjc private static func contentType(for fileType: String) -> UTType? {
        if fileType.contains("."), !fileType.hasPrefix("."), let type = UTType(fileType) { return type }
        let pathExtension = fileType.hasPrefix(".") ? String(fileType.dropFirst()) : fileType
        return UTType(filenameExtension: pathExtension)
    }

    /// Whether a name with an extension not allowed is kept.
    @objc var allowsOtherFileTypes: Bool {
        get { savePanel.allowsOtherFileTypes }
        set { savePanel.allowsOtherFileTypes = newValue }
    }

    /// The type chosen among those allowed.
    @objc var currentContentType: UTType? {
        get { savePanel.currentContentType }
        set { savePanel.currentContentType = newValue }
    }

    /// The view the program adds; it is kept but not shown.
    @objc var accessoryView: NSView? {
        get { savePanel.accessoryView }
        set { savePanel.accessoryView = newValue }
    }

    /// Nothing is shown, so the panel is never expanded.
    @objc(expanded) var isExpanded: Bool {
        @objc(isExpanded) get { false }
    }

    /// Whether folders may be made: yes for a save panel, no for an open panel, until set.
    @objc var canCreateDirectories: Bool {
        get { savePanel.canCreateDirectories ?? !isOpenPanel }
        set { savePanel.canCreateDirectories = newValue }
    }

    /// Whether the user may hide the extension.
    @objc var canSelectHiddenExtension: Bool {
        get { savePanel.canSelectHiddenExtension }
        set { savePanel.canSelectHiddenExtension = newValue }
    }

    /// Whether the extension is hidden.
    @objc(extensionHidden) var isExtensionHidden: Bool {
        @objc(isExtensionHidden) get { savePanel.extensionHidden }
        @objc(setExtensionHidden:) set { savePanel.extensionHidden = newValue }
    }

    /// Whether packages are browsed as folders.
    @objc var treatsFilePackagesAsDirectories: Bool {
        get { savePanel.treatsFilePackagesAsDirectories }
        set { savePanel.treatsFilePackagesAsDirectories = newValue }
    }

    /// The accepting button's text: Save or Open until set.
    @objc var prompt: String! {
        get { savePanel.prompt ?? (isOpenPanel ? "Open" : "Save") }
        set { savePanel.prompt = .some(newValue) }
    }

    /// The name field's label: Save As: until set.
    @objc var nameFieldLabel: String! {
        get { savePanel.nameFieldLabel ?? "Save As:" }
        set { savePanel.nameFieldLabel = .some(newValue) }
    }

    /// The name in the name field, Untitled at first.
    @objc var nameFieldStringValue: String {
        get { savePanel.nameFieldStringValue }
        set { savePanel.nameFieldStringValue = newValue }
    }

    /// The text above the files; empty when reset.
    @objc var message: String! {
        get { savePanel.message }
        set { savePanel.message = newValue ?? "" }
    }

    /// Whether hidden files are shown.
    @objc var showsHiddenFiles: Bool {
        get { savePanel.showsHiddenFiles }
        set { savePanel.showsHiddenFiles = newValue }
    }

    /// Whether the tag field is shown.
    @objc var showsTagField: Bool {
        get { savePanel.showsTagField }
        set { savePanel.showsTagField = newValue }
    }

    /// The file's tags.
    @objc var tagNames: [String]? {
        get { savePanel.tagNames }
        set { savePanel.tagNames = newValue }
    }

    /// Whether a menu of the types is shown.
    @objc var showsContentTypes: Bool {
        get { savePanel.showsContentTypes }
        set { savePanel.showsContentTypes = newValue }
    }

    /// The title: Save or Open until one is set.
    @objc public override var title: String {
        get {
            let title = super.title
            return title.isEmpty ? (isOpenPanel ? "Open" : "Save") : title
        }
        set { super.title = newValue }
    }

    /// There are no columns to validate.
    @objc func validateVisibleColumns() {}

    /// Nothing is shown, so there is no button to press.
    @objc(ok:) func ok(_ sender: Any?) {}

    /// Nothing is shown, so there is no button to press.
    @objc(cancel:) func cancel(_ sender: Any?) {}

    /// Asks the chooser and gives the handler its answer.
    @objc(beginSheetModalForWindow:completionHandler:)
    func beginSheetModal(for window: NSWindow, completionHandler handler: @escaping (NSApplication.ModalResponse) -> Void) {
        present(handler)
    }

    /// Asks the chooser and gives the handler its answer.
    @objc(beginWithCompletionHandler:) func begin(completionHandler handler: @escaping (NSApplication.ModalResponse) -> Void) {
        present(handler)
    }

    /// Asks the chooser and handles events until it answers. Cancelled
    /// at once when there is no chooser.
    @objc func runModal() -> NSApplication.ModalResponse {
        var answer: NSApplication.ModalResponse?
        present { answer = $0 }
        let application = NSApplication.shared
        while answer == nil {
            autoreleasepool {
                if let event = application.nextEvent(matching: .any, until: Date(timeIntervalSinceNow: 0.05), inMode: .default, dequeue: true) {
                    application.sendEvent(event)
                }
            }
        }
        return answer ?? .cancel
    }

    // MARK: Asking the chooser

    /// The extensions of the types set, identifiers turned into their extensions.
    @nonobjc private final var allowedExtensions: [String] {
        (savePanel.fileTypes ?? []).flatMap { fileType -> [String] in
            if fileType.contains("."), !fileType.hasPrefix("."), let type = UTType(fileType) {
                return type.tags[.filenameExtension] ?? []
            }
            return [fileType.hasPrefix(".") ? String(fileType.dropFirst()) : fileType]
        }
    }

    /// The extensions of packages: the application's package document types and the package types allowed.
    @nonobjc private final var packageExtensions: Set<String> {
        let declared = DocumentTypeList(infoDictionary: Bundle.main.infoDictionary).types.filter(\.isPackage).flatMap(\.extensions)
        let allowed = (savePanel.fileTypes ?? []).compactMap(Self.contentType(for:)).filter { $0.conforms(to: .package) }
            .flatMap { $0.tags[.filenameExtension] ?? [] }
        return Set(declared + allowed)
    }

    @nonobjc private final func request() -> FileChooserRequest {
        let directory = directoryURL?.path
        guard let open = self as? NSOpenPanel else {
            let location = (directory ?? ".") + "/" + nameFieldStringValue
            return FileChooserRequest(kind: .save, location: location, extensions: allowedExtensions, allowsMultiple: false,
                                      prompt: prompt ?? "", message: message ?? "")
        }
        let packages = packageExtensions
        let extensions = allowedExtensions
        let onlyPackages = !extensions.isEmpty && packages.isSuperset(of: extensions)
        let kind = FilePanelRules.openKind(canChooseFiles: open.canChooseFiles, canChooseDirectories: open.canChooseDirectories, onlyPackages: onlyPackages)
        return FileChooserRequest(kind: kind, location: directory, extensions: FilePanelRules.filterExtensions(extensions, kind: kind, packageExtensions: packages),
                                  allowsMultiple: open.allowsMultipleSelection, prompt: prompt ?? "", message: message ?? "")
    }

    /// The panel's delegate, read through the window's accessor.
    @nonobjc private final var panelDelegate: NSObject? {
        perform(NSSelectorFromString("delegate"))?.takeUnretainedValue() as? NSObject
    }

    /// Asks the chooser, checks the answer with the delegate and records
    /// it; asks again when the delegate turns it down.
    @nonobjc private final func present(_ done: @escaping (NSApplication.ModalResponse) -> Void) {
        guard let chooser = FileChoosers.current else {
            done(.cancel)
            return
        }
        chooser.choose(request()) { [self] paths in
            guard let paths, let first = paths.first else {
                done(.cancel)
                return
            }
            let selection: [String]
            if isOpenPanel {
                selection = paths.map { FilePanelRules.package(of: $0, packageExtensions: packageExtensions) }
            } else {
                let parts = FilePanelRules.split(first)
                let name = enteredName(parts.name) ?? parts.name
                let separator = parts.directory.hasSuffix("/") ? "" : "/"
                let path = FilePanelRules.savePath(parts.directory + separator + name, allowedExtensions: allowedExtensions,
                                                   allowsOtherTypes: allowsOtherFileTypes)
                nameFieldStringValue = FilePanelRules.split(path).name
                selection = [path]
            }
            let urls = selection.map { URL(fileURLWithPath: $0) }
            savePanel.directoryURL = urls[0].deletingLastPathComponent()
            guard urls.allSatisfy(isValid) else {
                present(done)
                return
            }
            savePanel.chosen = urls
            done(.OK)
        }
    }

    /// The delegate's say on the name typed, from panel:userEnteredFilename:confirmed:.
    @nonobjc private final func enteredName(_ name: String) -> String? {
        let selector = NSSelectorFromString("panel:userEnteredFilename:confirmed:")
        guard let delegate = panelDelegate, delegate.responds(to: selector),
              let method = class_getMethodImplementation(type(of: delegate), selector) else { return nil }
        typealias Entered = @convention(c) (AnyObject, Selector, AnyObject, NSString, Bool) -> Unmanaged<NSString>?
        return unsafeBitCast(method, to: Entered.self)(delegate, selector, self, name as NSString, true)?.takeUnretainedValue() as String?
    }

    /// Whether the delegate accepts a file, from panel:validateURL:error:
    /// or, for an older delegate, panel:isValidFilename:.
    @nonobjc private final func isValid(_ url: URL) -> Bool {
        guard let delegate = panelDelegate else { return true }
        let modern = NSSelectorFromString("panel:validateURL:error:")
        if delegate.responds(to: modern), let method = class_getMethodImplementation(type(of: delegate), modern) {
            typealias Validate = @convention(c) (AnyObject, Selector, AnyObject, NSURL, AutoreleasingUnsafeMutablePointer<NSError?>?) -> Bool
            return unsafeBitCast(method, to: Validate.self)(delegate, modern, self, url as NSURL, nil)
        }
        let legacy = NSSelectorFromString("panel:isValidFilename:")
        if delegate.responds(to: legacy), let method = class_getMethodImplementation(type(of: delegate), legacy) {
            typealias Valid = @convention(c) (AnyObject, Selector, AnyObject, NSString) -> Bool
            return unsafeBitCast(method, to: Valid.self)(delegate, legacy, self, url.path as NSString)
        }
        return true
    }

    /// What the open panel answers as its URLs.
    @nonobjc final var chosenURLs: [URL] { savePanel.chosen }
}

/// The entries the Objective-C methods of NSSavePanelDeprecated.m use.
extension NSSavePanel {
    /// The file types as they were set, extensions or identifiers.
    @objc var _appKitAllowedFileTypes: [String]? {
        get { savePanel.fileTypes }
        set { savePanel.fileTypes = newValue?.isEmpty == true ? nil : newValue }
    }
}
#endif
