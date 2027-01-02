// The window of Navigation Services' file dialogs in the 32-bit
// NavigationServices on Linux: Open, Save, New Folder and the choosers of a
// file, a folder, a volume or any of them. What a dialog
// lists, what its buttons do and how its items are laid out are Graphite's;
// this puts them in a Dialog Manager dialog with a List Manager list, both
// HIToolbox's, and runs it until a button ends it.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteDialogs
import GraphiteFiles
import GraphiteNavigation

// MARK: The Toolbox

// HIToolbox's, CarbonCore's and QuickDraw's. A short integer or a Boolean is passed widened, as C passes one.
@_silgen_name("NewHandle")
private func newHandle(_ size: Int) -> UnsafeMutablePointer<UnsafeMutableRawPointer?>?
@_silgen_name("GetHandleSize")
private func handleSize(_ handle: UnsafeMutableRawPointer?) -> Int
@_silgen_name("DisposeHandle")
private func disposeHandle(_ handle: UnsafeMutableRawPointer?)
@_silgen_name("AppendDITL")
private func appendItems(_ dialog: UnsafeMutableRawPointer, _ items: UnsafeMutableRawPointer?, _ method: Int32)
@_silgen_name("GetAvailableWindowPositioningBounds")
private func availableBounds(_ device: UnsafeMutableRawPointer?, _ bounds: UnsafeMutableRawPointer) -> Int32
@_silgen_name("GetControlOwner")
private func controlOwner(_ control: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?
@_silgen_name("Draw1Control")
private func drawControl(_ control: UnsafeMutableRawPointer?)
@_silgen_name("NewDialog")
private func newDialog(_ storage: UnsafeMutableRawPointer?, _ bounds: UnsafeRawPointer, _ title: UnsafeRawPointer, _ visible: Int32,
                       _ procedure: Int32, _ behind: UnsafeMutableRawPointer?, _ goAway: Int32, _ reference: Int,
                       _ items: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?
@_silgen_name("DisposeDialog")
private func disposeDialog(_ dialog: UnsafeMutableRawPointer)
@_silgen_name("GetDialogWindow")
private func window(of dialog: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer?
@_silgen_name("ShowWindow")
private func showWindow(_ window: UnsafeMutableRawPointer?)
@_silgen_name("RepositionWindow")
private func repositionWindow(_ window: UnsafeMutableRawPointer?, _ parent: UnsafeMutableRawPointer?, _ method: UInt32) -> Int32
@_silgen_name("SetPortDialogPort")
private func setPort(toDialog dialog: UnsafeMutableRawPointer)
@_silgen_name("GetPort")
private func getPort(_ port: UnsafeMutablePointer<UnsafeMutableRawPointer?>)
@_silgen_name("SetPort")
private func setPort(_ port: UnsafeMutableRawPointer?)
@_silgen_name("SetDialogItem")
private func setDialogItem(_ dialog: UnsafeMutableRawPointer, _ item: Int32, _ type: Int32, _ handle: UnsafeMutableRawPointer?,
                           _ box: UnsafeRawPointer)
@_silgen_name("GetDialogItem")
private func getDialogItem(_ dialog: UnsafeMutableRawPointer, _ item: Int32, _ type: UnsafeMutablePointer<Int16>,
                           _ handle: UnsafeMutablePointer<UnsafeMutableRawPointer?>, _ box: UnsafeMutableRawPointer)
@_silgen_name("GetDialogItemText")
private func getDialogItemText(_ item: UnsafeMutableRawPointer?, _ text: UnsafeMutablePointer<UInt8>)
@_silgen_name("SetDialogItemText")
private func setDialogItemText(_ item: UnsafeMutableRawPointer?, _ text: UnsafePointer<UInt8>)
@_silgen_name("SelectDialogItemText")
private func selectDialogItemText(_ dialog: UnsafeMutableRawPointer, _ item: Int32, _ start: Int32, _ end: Int32)
@_silgen_name("GetDialogItemAsControl")
private func getDialogItemAsControl(_ dialog: UnsafeMutableRawPointer, _ item: Int32,
                                    _ control: UnsafeMutablePointer<UnsafeMutableRawPointer?>) -> Int16
@_silgen_name("HiliteControl")
private func hiliteControl(_ control: UnsafeMutableRawPointer, _ state: Int32)
@_silgen_name("SetControlTitle")
private func setControlTitle(_ control: UnsafeMutableRawPointer, _ title: UnsafePointer<UInt8>)
@_silgen_name("SetDialogDefaultItem")
private func setDialogDefaultItem(_ dialog: UnsafeMutableRawPointer, _ item: Int32) -> Int16
@_silgen_name("SetDialogCancelItem")
private func setDialogCancelItem(_ dialog: UnsafeMutableRawPointer, _ item: Int32) -> Int16
@_silgen_name("ModalDialog")
private func modalDialog(_ filter: UnsafeMutableRawPointer?, _ itemHit: UnsafeMutablePointer<Int16>)
@_silgen_name("LUpdate")
private func updateList(_ region: UnsafeMutableRawPointer?, _ list: UnsafeMutableRawPointer)
@_silgen_name("LAddRow")
private func addRows(_ count: Int32, _ row: Int32, _ list: UnsafeMutableRawPointer) -> Int16
@_silgen_name("LDelRow")
private func deleteRows(_ count: Int32, _ row: Int32, _ list: UnsafeMutableRawPointer)
@_silgen_name("LAutoScroll")
private func scrollToSelection(_ list: UnsafeMutableRawPointer)
@_silgen_name("LSetDrawingMode")
private func setDrawingMode(_ drawIt: Int32, _ list: UnsafeMutableRawPointer)
@_silgen_name("LDispose")
private func disposeList(_ list: UnsafeMutableRawPointer)
@_silgen_name("SetListSelectionFlags")
private func setSelectionFlags(_ list: UnsafeMutableRawPointer, _ flags: UInt32)
@_silgen_name("FrameRect")
private func frameRect(_ bounds: UnsafeRawPointer)
@_silgen_name("EraseRect")
private func eraseRect(_ bounds: UnsafeRawPointer)
@_silgen_name("MoveTo")
private func moveTo(_ h: Int32, _ v: Int32)
@_silgen_name("DrawText")
private func drawText(_ text: UnsafeRawPointer, _ first: Int32, _ count: Int32)
@_silgen_name("GlobalToLocal")
private func globalToLocal(_ point: UnsafeMutableRawPointer)
@_silgen_name("LocalToGlobal")
private func localToGlobal(_ point: UnsafeMutableRawPointer)
@_silgen_name("TickCount")
private func tickCount() -> UInt32
@_silgen_name("NewMenu")
private func newMenu(_ id: Int32, _ title: UnsafePointer<UInt8>) -> UnsafeMutableRawPointer?
@_silgen_name("AppendMenuItemText")
private func appendMenuItemText(_ menu: UnsafeMutableRawPointer, _ text: UnsafePointer<UInt8>) -> Int32
@_silgen_name("InsertMenu")
private func insertMenu(_ menu: UnsafeMutableRawPointer, _ before: Int32)
@_silgen_name("PopUpMenuSelect")
private func popUpMenuSelect(_ menu: UnsafeMutableRawPointer, _ top: Int32, _ left: Int32, _ item: Int32) -> Int32
@_silgen_name("DeleteMenu")
private func deleteMenu(_ id: Int32)
@_silgen_name("DisposeMenu")
private func disposeMenu(_ menu: UnsafeMutableRawPointer)

// FileList.c's.
@_silgen_name("NavFileListNew")
private func newFileList(_ view: UnsafeRawPointer, _ rowHeight: Int32, _ window: UnsafeMutableRawPointer?,
                         _ list: UnsafeMutablePointer<UnsafeMutableRawPointer?>) -> Int32
@_silgen_name("NavFileListClick")
private func clickFileList(_ list: UnsafeMutableRawPointer, _ place: UnsafeRawPointer, _ modifiers: Int32) -> Int32
@_silgen_name("NavFileListSetRow")
private func setFileListRow(_ list: UnsafeMutableRawPointer, _ row: Int32, _ data: UnsafeRawPointer, _ length: Int32)
@_silgen_name("NavFileListSelectRow")
private func selectFileListRow(_ list: UnsafeMutableRawPointer, _ row: Int32, _ selected: Int32)
@_silgen_name("NavFileListSelectedRow")
private func selectedFileListRow(_ list: UnsafeMutableRawPointer, _ from: Int32) -> Int32

/// movableDBoxProc, userItem, lOnlyOne, a control's inactive part, kWindowCenterOnMainScreen, and the ID a
/// pop-up menu is inserted with.
private let movableDialog: Int32 = 5, userItem: Int32 = 0, onlyOne: UInt32 = 0x80, inactive: Int32 = 255
private let centerOnMainScreen: UInt32 = 1, notInMenuBar: Int32 = -1
/// overlayDITL: a list's items go where their own rectangles say.
private let overlayItems: Int32 = 0
/// The screen a customization area has to fit when the screen can't be asked for its size.
private let fallbackScreen = (width: 640, height: 480)
/// mouseDown, keyDown and autoKey, and the Command key among an event's modifiers.
private let mouseDown: UInt16 = 1, keyDown: UInt16 = 3, autoKey: UInt16 = 5, commandKey: UInt16 = 0x0100
/// A null event, and an update and an activate event, whose message is the window.
private let nullEvent: UInt16 = 0, updateEvent: UInt16 = 6, activateEvent: UInt16 = 8
/// The ID of the path pop-up's menu while it is up, one of the system's own.
private let pathMenuID: Int32 = -20901
/// What the loop is told when a row is double-clicked: no item's number.
private let doubleClick: Int16 = 100
/// What the filter answers when the program asked for the default button with kNavCtlAccept.
private let programAccept: Int16 = 101
/// How long, in ticks, typed characters go on adding to the name being looked for.
private let typingPause: UInt32 = 60

private func withRect<T>(_ rect: GraphiteCore.Rect, _ body: (UnsafeRawPointer) -> T) -> T {
    [rect.top, rect.left, rect.bottom, rect.right].withUnsafeBytes { body($0.baseAddress!) }
}

// MARK: What a dialog is asked and answers

/// What a file dialog is for.
enum FilePanelKind {
    /// Files to open: NavGetFile, or one alone, NavChooseFile.
    case open
    case chooseFile
    /// A name and a folder to save in: NavPutFile.
    case save
    /// A folder: NavChooseFolder.
    case chooseFolder
    /// A file, a folder or a volume: NavChooseObject.
    case chooseObject
    /// A volume: NavChooseVolume.
    case chooseVolume
    /// A folder to make: NavNewFolder.
    case newFolder
}

/// What a program asks a file dialog for.
struct FilePanelRequest {
    var kind: FilePanelKind
    var options = NavDialogOptions()
    /// The types of the files to list; nil for all of them.
    var types: [FourCharCode]?
    /// The folder to start in; nil for the last one a file dialog was in.
    var folder: String?
    var fileType = FourCharCode(0), fileCreator = FourCharCode(0)
    /// The program's filter function, which a save dialog has none of.
    var filter: NavigationFilter?
    /// The program's preview function, which the dialogs that open files may have.
    var previewProcedure: UnsafeMutableRawPointer?
    /// Whether the program is given items as FSSpecs, as the older calls give them, or as FSRefs.
    var givesSpecs = true
    /// Tells the program's event function a message, with the dialog's window and the message's own parameter,
    /// and, once the dialog has ended, how. What it answers is what the program asked of the dialog meanwhile.
    var tell: ((_ message: Int32, _ window: UnsafeMutableRawPointer?, _ parameter: UnsafeMutableRawPointer?,
                _ result: FilePanelResult?) -> FilePanelControl?)?
    /// Asks the program's event function for its customization area, with kNavCBCustomize: it is given a
    /// rectangle and answers with what it made of it.
    var customize: ((GraphiteCore.Rect) -> GraphiteCore.Rect)?
    /// Says what customization area the dialog and the program settled on, and what preview area the dialog
    /// has, if any, before the dialog starts.
    var settled: ((_ custom: GraphiteCore.Rect?, _ preview: GraphiteCore.Rect?) -> Void)?
    /// Calls the preview function for a file, a descriptor list, with the dialog's window; whether it drew.
    var preview: ((UnsafeMutableRawPointer?, UnsafeMutableRawPointer) -> Bool)?
}

/// kNavCBCustomize is asked through the request's own closure, before there is a window.
/// kNavCBEvent, kNavCBStart, kNavCBTerminate, kNavCBNewLocation, kNavCBSelectEntry, kNavCBAccept, kNavCBCancel
/// and kNavCBUserAction.
enum FilePanelMessage {
    static let event: Int32 = 0, start: Int32 = 2, terminate: Int32 = 3, newLocation: Int32 = 5, selectEntry: Int32 = 7
    static let accept: Int32 = 9, cancel: Int32 = 10, userAction: Int32 = 12
}

/// What a program asks of a running file dialog: kNavCtlCancel, kNavCtlAccept and kNavCtlTerminate.
enum FilePanelControl {
    /// As the Cancel button.
    case cancel
    /// As the default button.
    case accept
    /// Ends the dialog with no user action.
    case terminate
}

/// How a file dialog ended.
struct FilePanelResult {
    /// kNavUserActionCancel, or what the default button did.
    var action = NavUserAction.cancel
    /// The items chosen; for a save, the folder to save in; for a new folder, the folder made.
    var paths: [String] = []
    /// A save's name.
    var fileName = ""
    var isReplacing = false
    var isStationery = false
}

/// The folder the last file dialog was looking at when it ended, where the next one starts.
private var lastFolder: String?

// MARK: The window

/// The file dialogs that are running, the front one last.
private var panels: [FilePanel] = []

/// A file dialog while it is on the screen.
final class FilePanel {

    private enum Model {
        case open(NavGetFileDialog)
        case save(NavPutFileDialog)
        case folder(NavChooseFolderDialog)
        case object(NavChooseObjectDialog)
        case volume(NavChooseVolumeDialog)
        case newFolder(NavNewFolderDialog)
    }

    private var model: Model
    private let kind: FilePanelKind
    private var dialog: UnsafeMutableRawPointer?
    private var list: UnsafeMutableRawPointer?
    private var rows = 0
    private var listBounds = GraphiteCore.Rect.zero, pathBounds = GraphiteCore.Rect.zero
    private var typed = "", typedAt: UInt32 = 0
    private var result: FilePanelResult?
    private let tellProgram: ((Int32, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, FilePanelResult?) -> FilePanelControl?)?
    private let customize: ((GraphiteCore.Rect) -> GraphiteCore.Rect)?
    private let settled: ((GraphiteCore.Rect?, GraphiteCore.Rect?) -> Void)?
    private let preview: ((UnsafeMutableRawPointer?, UnsafeMutableRawPointer) -> Bool)?
    /// Where the program's preview function draws, in a dialog that has a preview area.
    private var previewArea: GraphiteCore.Rect?
    /// The file the preview area was last drawn for; nil for none.
    private var previewedPath: String?
    /// The area the program has for items of its own, and how many items the dialog has of its own before them.
    private var customArea: GraphiteCore.Rect?
    private var ownItems = 0
    /// The controls the program added one by one, which the dialog draws with its own items.
    private var addedControls: [UnsafeMutableRawPointer] = []
    private let givesSpecs: Bool
    /// Whether the program has been told the dialog started, and what it was last told is shown and selected.
    private var isStarted = false
    /// Whether the program is being told how the dialog ended, and whether it asked for the default button.
    private var isEnding = false, wantsAccept = false
    /// The actions the program has blocked with kNavCtlSetActionState: NavActionState's bits.
    private var blockedActions: UInt32 = 0
    private var toldFolder: String?, toldSelection: [String] = []

    init(_ request: FilePanelRequest) {
        kind = request.kind
        tellProgram = request.tell
        customize = request.customize
        settled = request.settled
        preview = request.preview
        givesSpecs = request.givesSpecs
        var options = request.options
        if request.kind == .chooseFile { options.flags.remove(.allowMultipleFiles) }
        let browser = FileBrowser(fileSystem: FileSystem(), startingAt: request.folder ?? lastFolder)
        switch request.kind {
        case .open, .chooseFile:
            // A file of another type than those asked for is dimmed, and the program's function is asked only
            // about the rest, folders too.
            // QUIRK (ours): a file with no type, as one made on this system has none, counts as of every type,
            // since nothing says it isn't one of them.
            let wanted = request.types, asked = request.filter
            var filter: FileBrowserFilter?
            if wanted != nil || asked != nil {
                filter = { entry in
                    if entry.kind == .file, entry.type != FourCharCode(0), let wanted, !wanted.contains(entry.type) { return false }
                    return asked?.shows(entry) ?? true
                }
            }
            var made = NavGetFileDialog(browser: browser, options: options, filter: filter)
            made.browser.filtersFolders = asked != nil
            if request.kind == .chooseFile, options.actionButtonLabel.isEmpty { made.options.actionButtonLabel = "Choose" }
            model = .open(made)
        case .save:
            // A name the options give that no file can have is left out of the field; with no name the dialog
            // is always made.
            var plain = options
            plain.savedFileName = ""
            let made = (try? NavPutFileDialog(browser: browser, options: options, fileType: request.fileType,
                                              fileCreator: request.fileCreator))
                ?? (try? NavPutFileDialog(browser: browser, options: plain, fileType: request.fileType,
                                          fileCreator: request.fileCreator))
            model = made.map(Model.save) ?? .folder(NavChooseFolderDialog(browser: browser, options: options))
        case .chooseFolder, .chooseObject, .chooseVolume:
            var filter: FileBrowserFilter?
            if let asked = request.filter { filter = { asked.shows($0) } }
            switch request.kind {
            case .chooseObject: model = .object(NavChooseObjectDialog(browser: browser, options: options, filter: filter))
            case .chooseVolume: model = .volume(NavChooseVolumeDialog(browser: browser, options: options, filter: filter))
            default: model = .folder(NavChooseFolderDialog(browser: browser, options: options, filter: filter))
            }
        case .newFolder:
            model = .newFolder(NavNewFolderDialog(browser: browser, options: options))
        }
    }

    private var browser: FileBrowser {
        get {
            switch model {
            case .open(let asked): return asked.browser
            case .save(let asked): return asked.browser
            case .folder(let asked): return asked.browser
            case .object(let asked): return asked.browser
            case .volume(let asked): return asked.browser
            case .newFolder(let asked): return asked.browser
            }
        }
        set {
            switch model {
            case .open(var asked):
                asked.browser = newValue
                model = .open(asked)
            case .save(var asked):
                asked.browser = newValue
                model = .save(asked)
            case .folder(var asked):
                asked.browser = newValue
                model = .folder(asked)
            case .object(var asked):
                asked.browser = newValue
                model = .object(asked)
            case .volume(var asked):
                asked.browser = newValue
                model = .volume(asked)
            case .newFolder(var asked):
                asked.browser = newValue
                model = .newFolder(asked)
            }
        }
    }

    /// Whether the list can go to another place: not a volume chooser's, which stays on the desktop.
    private var canNavigate: Bool {
        if case .volume = model { return false }
        return true
    }

    /// Whether the dialog has a name field, which takes the keys typed.
    private var hasNameField: Bool {
        switch model {
        case .save, .newFolder: return true
        default: return false
        }
    }

    private var options: NavDialogOptions {
        switch model {
        case .open(let asked): return asked.options
        case .save(let asked): return asked.options
        case .folder(let asked): return asked.options
        case .object(let asked): return asked.options
        case .volume(let asked): return asked.options
        case .newFolder(let asked): return asked.options
        }
    }

    private var layout: NavDialogLayout {
        switch model {
        case .open(let asked): return .getFile(asked)
        case .save(let asked): return .putFile(asked)
        case .folder(let asked): return .chooseFolder(asked)
        case .object(let asked): return .chooseObject(asked)
        case .volume(let asked): return .chooseVolume(asked)
        case .newFolder(let asked): return .newFolder(asked)
        }
    }

    private var actionTitle: String {
        switch model {
        case .open(let asked): return asked.actionButtonTitle
        case .save(let asked): return asked.actionButtonTitle
        case .folder(let asked): return asked.actionButtonTitle
        case .object(let asked): return asked.actionButtonTitle
        case .volume(let asked): return asked.actionButtonTitle
        case .newFolder(let asked): return asked.actionButtonTitle
        }
    }

    private var isActionEnabled: Bool {
        switch model {
        case .open(let asked): return asked.isActionButtonEnabled
        case .save(let asked): return asked.isActionButtonEnabled
        case .folder(let asked): return asked.isActionButtonEnabled
        case .object(let asked): return asked.isActionButtonEnabled
        case .volume(let asked): return asked.isActionButtonEnabled
        case .newFolder(let asked): return asked.isActionButtonEnabled
        }
    }

    /// The folder being looked at, as a path; the desktop folder on the desktop, if there is one.
    private var folder: String? {
        switch browser.location {
        case .folder(let path): return path
        case .desktop: return browser.desktopFolder
        }
    }

    // MARK: Running

    /// Shows the dialog and runs it until a button ends it. A dialog that can't be made ends as canceled.
    func run() -> FilePanelResult {
        var layout = self.layout
        // A dialog whose program draws previews, and whose options allow them, has a preview area by its list.
        if NavDialogLayout.showsPreview(options.flags, hasPreviewFunction: preview != nil) {
            layout = layout.withPreviewArea()
            previewArea = layout.previewArea
        }
        // kNavCBCustomize: the program asks for room for items of its own, until it leaves what it is offered.
        if let customize {
            var screen = [Int16](repeating: 0, count: 4)
            let isKnown = screen.withUnsafeMutableBytes { availableBounds(nil, $0.baseAddress!) } == 0 && screen[2] > screen[0]
            let size = isKnown ? (width: Int(screen[3]) - Int(screen[1]), height: Int(screen[2]) - Int(screen[0])) : fallbackScreen
            customArea = layout.negotiateCustomization(onScreenOfWidth: size.width, height: size.height, ask: customize)
            if let customArea { layout = layout.customized(with: customArea) }
        }
        settled?(customArea, previewArea)
        ownItems = layout.items.count
        guard let made = makeDialog(layout, at: options.location) else {
            // With no window the program still hears a dialog start and end, as canceled unless it ends it.
            isStarted = true
            tell(FilePanelMessage.start)
            if result == nil { result = FilePanelResult() }
            tellEnd()
            return result ?? FilePanelResult()
        }
        dialog = made
        listBounds = layout.item(NavDialogItem.fileList)?.bounds ?? .zero
        pathBounds = layout.item(NavDialogItem.pathPopUp)?.bounds ?? .zero
        setUserItem(NavDialogItem.fileList, listBounds, drawFileListItem)
        setUserItem(NavDialogItem.pathPopUp, pathBounds, drawPathItem)
        // The list is inside the item's frame, with its scroll bar at the right.
        let view = GraphiteCore.Rect(top: listBounds.top + 1, left: listBounds.left + 1, bottom: listBounds.bottom - 1,
                                     right: listBounds.right - 1 - NavDialogLayout.scrollBarWidth)
        var madeList: UnsafeMutableRawPointer?
        if withRect(view, { newFileList($0, Int32(NavDialogLayout.rowHeight), window(of: made), &madeList) }) == 0 {
            list = madeList
        }
        if let list { setSelectionFlags(list, browser.allowsMultipleSelection ? 0 : onlyOne) }
        panels.append(self)
        reload()
        if hasNameField { selectDialogItemText(made, Int32(NavDialogItem.fileName), 0, 32767) }
        // The program hears of places and selections from here on, not of the ones the dialog starts with.
        toldFolder = folder
        toldSelection = browser.selectedEntries.map(\.path)
        isStarted = true
        tell(FilePanelMessage.start)
        // A program that ends the dialog as it starts sees no window.
        if result == nil { showWindow(window(of: made)) }
        var hit: Int16 = 0
        while result == nil {
            modalDialog(unsafeBitCast(filterEvent, to: UnsafeMutableRawPointer.self), &hit)
            handle(item: hit)
        }
        tellEnd()
        panels.removeLast()
        // The next dialog starts where this one was looking: for a folder just made, where it was made.
        if let folder {
            let wasMade = result?.action == .newFolder
            lastFolder = wasMade ? String(folder[..<(folder.lastIndex(of: "/") ?? folder.endIndex)]) : folder
            if lastFolder?.isEmpty == true { lastFolder = "/" }
        }
        if let list { disposeList(list) }
        list = nil
        dialog = nil
        disposeDialog(made)
        return result ?? FilePanelResult()
    }

    /// A dialog for a layout, not yet shown, with its default and cancel items: at a place, or in the middle of
    /// the main screen for (-1, -1).
    private func makeDialog(_ layout: NavDialogLayout, at place: GraphiteCore.Point) -> UnsafeMutableRawPointer? {
        let bytes = layout.itemList.bytes
        guard let items = newHandle(bytes.count), let data = items.pointee else { return nil }
        bytes.withUnsafeBytes { data.copyMemory(from: $0.baseAddress!, byteCount: bytes.count) }
        let isPlaced = place.v != -1 || place.h != -1
        // A place of its own is the window's top left; else anywhere on the screen, and then the middle.
        let bounds = isPlaced ? layout.bounds.offsetBy(dh: place.h, dv: place.v) : layout.bounds.offsetBy(dh: 40, dv: 60)
        let title = pascalBytes(layout.title)
        guard let made = withRect(bounds, { newDialog(nil, $0, title, 0, movableDialog, UnsafeMutableRawPointer(bitPattern: -1), 0,
                                                       0, UnsafeMutableRawPointer(items)) }) else { return nil }
        if !isPlaced { _ = repositionWindow(window(of: made), nil, centerOnMainScreen) }
        _ = setDialogDefaultItem(made, 1)
        _ = setDialogCancelItem(made, 2)
        return made
    }

    private func setUserItem(_ item: Int16, _ bounds: GraphiteCore.Rect,
                             _ draw: @convention(c) (UnsafeMutableRawPointer?, Int16) -> Void) {
        guard let dialog else { return }
        withRect(bounds) { setDialogItem(dialog, Int32(item), userItem, unsafeBitCast(draw, to: UnsafeMutableRawPointer.self), $0) }
    }

    /// Runs with the dialog's port current, and puts the program's back.
    private func inPort<T>(_ body: () -> T) -> T {
        var previous: UnsafeMutableRawPointer?
        getPort(&previous)
        if let dialog { setPort(toDialog: dialog) }
        defer { setPort(previous) }
        return body()
    }

    // MARK: Telling the program

    /// Tells the program's event function a message, if it has one and the dialog has started, and does what the
    /// program asked of the dialog meanwhile: ends it, or has the next event be the default button.
    private func tell(_ message: Int32, _ parameter: UnsafeMutableRawPointer? = nil) {
        guard isStarted, let tellProgram else { return }
        let asked = tellProgram(message, dialog.flatMap { window(of: $0) }, parameter, isEnding ? result : nil)
        guard result == nil else { return }
        switch asked {
        case .cancel:
            result = FilePanelResult()
        case .terminate:
            result = FilePanelResult(action: .none)
        case .accept:
            wantsAccept = true
        case nil:
            break
        }
    }

    /// Tells the program how the dialog ended: kNavCBUserAction, unless the program ended it itself, and then
    /// kNavCBTerminate.
    private func tellEnd() {
        isEnding = true
        if result?.action != NavUserAction.none { tell(FilePanelMessage.userAction) }
        tell(FilePanelMessage.terminate)
        isStarted = false
    }

    /// Tells the program where the list is now, if that changed: kNavCBNewLocation, with the folder. The desktop
    /// is told only where it is a folder.
    private func tellLocation() {
        guard isStarted, tellProgram != nil, folder != toldFolder else { return }
        toldFolder = folder
        if let folder { withDescriptor(ofPath: folder, asSpec: givesSpecs) { tell(FilePanelMessage.newLocation, $0) } }
    }

    /// Tells the program what is selected now, if that changed: kNavCBSelectEntry, with a list that is empty for
    /// nothing selected.
    private func tellSelection() {
        guard isStarted, tellProgram != nil else { return }
        let selected = browser.selectedEntries.map(\.path)
        guard selected != toldSelection else { return }
        toldSelection = selected
        withList(ofPaths: selected, asSpecs: givesSpecs) { tell(FilePanelMessage.selectEntry, $0) }
    }

    // MARK: What the program asks

    /// Whether the program has blocked what the dialog's default button ends it with: kNavDontOpenState for an
    /// Open dialog, kNavDontSaveState for a Save dialog, kNavDontChooseState for a chooser and
    /// kNavDontNewFolderState for the New Folder dialog.
    private var isActionBlocked: Bool {
        switch kind {
        case .open: return blockedActions & 0x1 != 0
        case .save: return blockedActions & 0x2 != 0
        case .chooseFile, .chooseFolder, .chooseObject, .chooseVolume: return blockedActions & 0x4 != 0
        case .newFolder: return blockedActions & 0x10 != 0
        }
    }

    /// Whether this is the dialog's window.
    fileprivate func shows(_ shown: UnsafeMutableRawPointer) -> Bool {
        dialog.flatMap { window(of: $0) } == shown
    }

    /// Does what a program asks with one of NavCustomControl's messages that read or change what the dialog
    /// shows, with the message's own parameter. False for a message the dialog has no answer to, and for one it
    /// can't act on as it is.
    func control(_ message: Int32, _ parameter: UnsafeMutableRawPointer?) -> Bool {
        guard isStarted, !isEnding, result == nil, let dialog else { return false }
        var browser = self.browser
        switch message {
        case 0:
            // kNavCtlShowDesktop.
            guard canNavigate else { return false }
            browser.goToDesktop()
            self.browser = browser
            reload()
        case 18:
            // kNavCtlAddControl: a control the program made in the dialog's window. The dialog draws it from now
            // on; the program places it, and tracks it from the presses of the mouse it is passed.
            guard let parameter, customArea != nil, let owner = controlOwner(parameter), owner == window(of: dialog) else { return false }
            if !addedControls.contains(parameter) { addedControls.append(parameter) }
            inPort { drawControl(parameter) }
        case 19:
            // kNavCtlAddControlList: an item list in the customization area's coordinates, added after the
            // dialog's own items. The program keeps its handle.
            guard let parameter, let area = customArea else { return false }
            let handle = parameter.assumingMemoryBound(to: UnsafeRawPointer?.self)
            guard let data = handle.pointee,
                  let given = try? DialogItemList(bytes: Array(UnsafeRawBufferPointer(start: data, count: handleSize(parameter)))) else {
                return false
            }
            let bytes = given.offsetBy(dh: area.left, dv: area.top).bytes
            guard let moved = newHandle(bytes.count), let place = moved.pointee else { return false }
            bytes.withUnsafeBytes { place.copyMemory(from: $0.baseAddress!, byteCount: bytes.count) }
            appendItems(dialog, UnsafeMutableRawPointer(moved), overlayItems)
            disposeHandle(UnsafeMutableRawPointer(moved))
        case 20:
            // kNavCtlGetFirstControlID: the number of the first item that isn't the dialog's own.
            guard let parameter else { return false }
            parameter.storeBytes(of: UInt16(ownItems + 1), as: UInt16.self)
        case 7:
            // kNavCtlGetLocation: the folder shown, a descriptor the program disposes of.
            guard let parameter, let folder else { return false }
            return makeDescriptor(parameter, ofPath: folder, asSpec: givesSpecs)
        case 8:
            // kNavCtlSetLocation.
            guard canNavigate, let parameter, let path = folderPath(ofDescriptor: parameter),
                  (try? browser.go(to: .folder(path))) != nil else { return false }
            self.browser = browser
            reload()
        case 9:
            // kNavCtlGetSelection: the rows selected, a list the program disposes of.
            guard let parameter else { return false }
            return makeList(parameter, ofPaths: browser.selectedEntries.map(\.path), asSpecs: givesSpecs)
        case 10:
            // kNavCtlSetSelection: the rows of the list that the program's list names; none with no list. The
            // program hears of the old selection going, and then of the new one.
            let wanted = parameter.map { paths(ofList: $0) } ?? []
            browser.deselectAll()
            self.browser = browser
            showSelection()
            for (row, entry) in browser.entries.enumerated() where wanted.contains(entry.path) {
                try? browser.select(row, extending: !browser.selection.isEmpty)
            }
            self.browser = browser
            showSelection()
        case 11:
            // kNavCtlShowSelection.
            if let list { scrollToSelection(list) }
        case 12:
            // kNavCtlOpenSelection.
            openSelection()
        case 14:
            // kNavCtlNewFolder: a folder of the name given, in the place shown.
            guard canNavigate, blockedActions & 0x10 == 0, let parameter,
                  (try? browser.makeFolder(named: pascalText(parameter))) != nil else { return false }
            self.browser = browser
            reload()
        case 17:
            // kNavCtlIsPreviewShowing: whether the dialog has a preview area.
            guard let parameter else { return false }
            parameter.storeBytes(of: previewArea == nil ? 0 : 1, as: UInt8.self)
        case 23:
            // kNavCtlGetEditFileName: the name in the field, into the program's Str255.
            guard hasNameField, let parameter else { return false }
            let name = pascalBytes(text(ofItem: NavDialogItem.fileName, in: dialog))
            parameter.copyMemory(from: name, byteCount: name.count)
        case 24:
            // kNavCtlSetEditFileName.
            guard hasNameField, let parameter else { return false }
            setText(pascalText(parameter), ofItem: NavDialogItem.fileName, in: dialog)
            return readFileName()
        case 25:
            // kNavCtlSelectEditFileName: a ControlEditTextSelectionRec, the first and last characters.
            guard hasNameField, let parameter else { return false }
            selectDialogItemText(dialog, Int32(NavDialogItem.fileName), Int32(parameter.loadUnaligned(as: Int16.self)),
                                 Int32(parameter.loadUnaligned(fromByteOffset: 2, as: Int16.self)))
        case 26:
            // kNavCtlBrowserSelectAll.
            guard browser.allowsMultipleSelection else { return false }
            browser.selectAll()
            self.browser = browser
            showSelection()
        case 27:
            // kNavCtlGotoParent.
            guard canNavigate, (try? browser.goToParent()) != nil else { return false }
            self.browser = browser
            reload()
        case 28:
            // kNavCtlSetActionState: the actions the default button may not take from now on.
            guard let parameter else { return false }
            blockedActions = parameter.loadUnaligned(as: UInt32.self)
        case 29:
            // kNavCtlBrowserRedraw: the place shown, read again.
            guard (try? browser.go(to: browser.location)) != nil else { return false }
            self.browser = browser
            reload()
        default:
            return false
        }
        return true
    }

    // MARK: Showing the model

    /// Fills the list from the browser's rows, and shows where it is and what the buttons do.
    private func reload() {
        typed = ""
        if let list {
            setDrawingMode(0, list)
            if rows > 0 { deleteRows(Int32(rows), 0, list) }
            let entries = browser.entries
            rows = entries.count
            if rows > 0 { _ = addRows(Int32(rows), 0, list) }
            for (row, entry) in entries.enumerated() {
                // A byte of flags, 1 for a row that can't be selected, then the name.
                let data = [entry.isEnabled ? 0 : 1] + entry.name.map { MacRoman.byte($0) ?? UInt8(ascii: "?") }.prefix(254)
                setFileListRow(list, Int32(row), data, Int32(data.count))
            }
            setDrawingMode(1, list)
        }
        showSelection()
        inPort {
            drawFileList()
            drawPath()
        }
        tellLocation()
    }

    /// Selects in the list the rows the browser has selected, and brings the buttons up to date.
    private func showSelection() {
        if let list {
            let selection = browser.selection
            for row in 0 ..< rows { selectFileListRow(list, Int32(row), selection.contains(row) ? 1 : 0) }
            scrollToSelection(list)
        }
        showButtons()
        tellSelection()
        if previewArea != nil, previewedFile != previewedPath { inPort { drawPreview() } }
    }

    /// The file to preview: the one selected row, if it is a file.
    private var previewedFile: String? {
        guard let entry = browser.selectedEntry, entry.kind == .file else { return nil }
        return entry.path
    }

    /// Clears the preview area, in a frame, and has the program's preview function draw the selected file in it.
    /// The dialog's port is current.
    fileprivate func drawPreview() {
        guard let previewArea, let preview, let dialog else { return }
        let frame = GraphiteCore.Rect(top: previewArea.top - 1, left: previewArea.left - 1, bottom: previewArea.bottom + 1,
                                      right: previewArea.right + 1)
        withRect(frame, eraseRect)
        withRect(frame, frameRect)
        previewedPath = previewedFile
        guard isStarted, let path = previewedPath else { return }
        let shown = window(of: dialog)
        withList(ofPaths: [path], asSpecs: givesSpecs) { _ = preview(shown, $0) }
    }

    /// Takes the rows selected in the list as the browser's selection; a row that can't be selected isn't.
    private func readSelection() {
        guard let list else { return }
        var chosen: [Int] = []
        var row = selectedFileListRow(list, 0)
        while row >= 0 {
            chosen.append(Int(row))
            row = selectedFileListRow(list, row + 1)
        }
        var browser = self.browser
        browser.deselectAll()
        for row in chosen { try? browser.select(row, extending: !browser.selection.isEmpty) }
        self.browser = browser
        showSelection()
    }

    private func control(_ item: Int16) -> UnsafeMutableRawPointer? {
        guard let dialog else { return nil }
        var found: UnsafeMutableRawPointer?
        return getDialogItemAsControl(dialog, Int32(item), &found) == 0 ? found : nil
    }

    private func showButtons() {
        if let action = control(NavDialogItem.actionButton) {
            setControlTitle(action, pascalBytes(actionTitle))
            hiliteControl(action, isActionEnabled ? 0 : inactive)
        }
        var isOpenEnabled: Bool?
        if case .folder(let asked) = model { isOpenEnabled = asked.isOpenButtonEnabled }
        if case .object(let asked) = model { isOpenEnabled = asked.isOpenButtonEnabled }
        if let isOpenEnabled, let open = control(NavDialogItem.openButton) { hiliteControl(open, isOpenEnabled ? 0 : inactive) }
    }

    /// Draws the list and its frame. The dialog's port is current.
    fileprivate func drawFileList() {
        withRect(listBounds, frameRect)
        if let list { updateList(nil, list) }
        drawPreview()
        // A control the program has since disposed of is no control, and isn't drawn.
        for control in addedControls { drawControl(control) }
    }

    /// Draws the path pop-up: the name of the place being looked at, in a frame. The dialog's port is current.
    fileprivate func drawPath() {
        withRect(pathBounds) {
            eraseRect($0)
            frameRect($0)
        }
        let name = (browser.pathMenu.first?.name ?? "").map { MacRoman.byte($0) ?? UInt8(ascii: "?") }
        moveTo(Int32(pathBounds.left) + 6, Int32(pathBounds.bottom) - 6)
        drawText(name, 0, Int32(min(name.count, 255)))
    }

    /// The path pop-up's menu, the place being looked at first and the desktop last; choosing a place goes there.
    private func popUpPath() {
        let places = browser.pathMenu
        guard canNavigate, places.count > 1, let menu = newMenu(pathMenuID, [0]) else { return }
        for place in places { _ = appendMenuItemText(menu, pascalBytes(place.name)) }
        insertMenu(menu, notInMenuBar)
        var corner = [pathBounds.top, pathBounds.left]
        inPort { corner.withUnsafeMutableBytes { localToGlobal($0.baseAddress!) } }
        let chosen = popUpMenuSelect(menu, Int32(corner[0]), Int32(corner[1]), 1)
        deleteMenu(pathMenuID)
        disposeMenu(menu)
        let item = Int(chosen & 0xFFFF)
        guard chosen >> 16 != 0, item > 1 else { return }
        var browser = self.browser
        guard (try? browser.choosePathMenuItem(item - 1)) != nil else { return }
        self.browser = browser
        reload()
    }

    // MARK: Events

    /// What the dialog does with an event before the Dialog Manager sees it: true, with an item, for one it took.
    fileprivate func filter(_ event: UnsafeMutableRawPointer, _ hit: inout Int16) -> Bool {
        // An EventRecord: what, the message at 2, where at 10 and the modifiers at 14.
        let what = event.load(as: UInt16.self)
        let modifiers = event.loadUnaligned(fromByteOffset: 14, as: UInt16.self)
        // kNavCBEvent: the program has the idle events, the update and activate events of its own windows, and
        // the presses of the mouse in its customization area and in the preview area.
        if what == nullEvent {
            tell(FilePanelMessage.event, event)
        } else if what == mouseDown, customArea != nil || previewArea != nil {
            var place = [event.loadUnaligned(fromByteOffset: 10, as: Int16.self), event.loadUnaligned(fromByteOffset: 12, as: Int16.self)]
            inPort { place.withUnsafeMutableBytes { globalToLocal($0.baseAddress!) } }
            let point = GraphiteCore.Point(v: place[0], h: place[1])
            if customArea?.contains(point) == true || previewArea?.contains(point) == true { tell(FilePanelMessage.event, event) }
        } else if what == updateEvent || what == activateEvent, let dialog,
                  event.loadUnaligned(fromByteOffset: 2, as: UInt.self) != UInt(bitPattern: window(of: dialog)) {
            tell(FilePanelMessage.event, event)
        }
        // What the program asked for while it was told something: the dialog ended, or the default button.
        if result != nil {
            hit = 0
            return true
        }
        if wantsAccept {
            wantsAccept = false
            hit = programAccept
            return true
        }
        switch what {
        case mouseDown:
            var place = [event.loadUnaligned(fromByteOffset: 10, as: Int16.self), event.loadUnaligned(fromByteOffset: 12, as: Int16.self)]
            inPort { place.withUnsafeMutableBytes { globalToLocal($0.baseAddress!) } }
            let point = GraphiteCore.Point(v: place[0], h: place[1])
            if listBounds.contains(point), let list {
                let isDouble = inPort { place.withUnsafeBytes { clickFileList(list, $0.baseAddress!, Int32(modifiers)) } } != 0
                readSelection()
                hit = isDouble ? doubleClick : NavDialogItem.fileList
                return true
            }
            if pathBounds.contains(point) {
                popUpPath()
                hit = NavDialogItem.pathPopUp
                return true
            }
            return false
        case keyDown, autoKey:
            let character = UInt8(truncatingIfNeeded: event.loadUnaligned(fromByteOffset: 2, as: UInt32.self))
            return key(character, command: modifiers & commandKey != 0, &hit)
        default:
            return false
        }
    }

    /// A key: Return and Enter press the default button, Escape and Command-period Cancel; the arrows move the
    /// selection, and with Command go up a folder or into the selected one; Command-D shows the desktop. Other
    /// characters look a name up in the list, except in a dialog with a name field, which takes them. A volume
    /// chooser's list goes nowhere.
    private func key(_ character: UInt8, command: Bool, _ hit: inout Int16) -> Bool {
        hit = 0
        var browser = self.browser
        switch character {
        case 0x0D, 0x03:
            hit = isActionEnabled ? NavDialogItem.actionButton : 0
            return true
        case 0x1B:
            hit = NavDialogItem.cancelButton
            return true
        case UInt8(ascii: ".") where command:
            hit = NavDialogItem.cancelButton
            return true
        case 0x1E where command:
            guard canNavigate, (try? browser.goToParent()) != nil else { return true }
            self.browser = browser
            reload()
            return true
        case 0x1F where command:
            guard canNavigate, let index = browser.selection.first, browser.selection.count == 1,
                  (try? browser.open(index)) != nil else { return true }
            self.browser = browser
            reload()
            return true
        case 0x1E, 0x1F:
            browser.selectNext(forward: character == 0x1F)
            self.browser = browser
            showSelection()
            return true
        case UInt8(ascii: "d") where command, UInt8(ascii: "D") where command:
            guard canNavigate else { return true }
            browser.goToDesktop()
            self.browser = browser
            reload()
            return true
        default:
            break
        }
        if hasNameField { return false }
        guard character >= 0x20, character != 0x7F, !command else { return false }
        let now = tickCount()
        if now &- typedAt > typingPause { typed = "" }
        typedAt = now
        typed += MacRoman.decode([character])
        browser.select(typing: typed)
        self.browser = browser
        showSelection()
        return true
    }

    /// What an item does once the modal loop gives it.
    private func handle(item: Int16) {
        // An item of the program's own is the program's to act on.
        guard item <= Int16(ownItems) || item == doubleClick || item == programAccept else { return }
        switch item {
        case NavDialogItem.actionButton:
            tell(FilePanelMessage.accept)
            if result == nil { accept() }
        case programAccept:
            accept()
        case NavDialogItem.cancelButton:
            tell(FilePanelMessage.cancel)
            result = FilePanelResult()
        case doubleClick:
            openSelection()
        case NavDialogItem.openButton:
            // The Open button of a folder or object chooser, and the New Folder button of a save dialog.
            if case .save = model { makeFolder() } else { openSelection() }
        case NavDialogItem.fileName:
            readFileName()
        default:
            break
        }
    }

    /// Sets the text of an edit text item of a dialog.
    private func setText(_ text: String, ofItem item: Int16, in dialog: UnsafeMutableRawPointer) {
        var type: Int16 = 0
        var handle: UnsafeMutableRawPointer?
        var box = [Int16](repeating: 0, count: 4)
        box.withUnsafeMutableBytes { getDialogItem(dialog, Int32(item), &type, &handle, $0.baseAddress!) }
        setDialogItemText(handle, pascalBytes(text))
    }

    /// The text of an edit text item of a dialog.
    private func text(ofItem item: Int16, in dialog: UnsafeMutableRawPointer) -> String {
        var type: Int16 = 0
        var handle: UnsafeMutableRawPointer?
        var box = [Int16](repeating: 0, count: 4)
        box.withUnsafeMutableBytes { getDialogItem(dialog, Int32(item), &type, &handle, $0.baseAddress!) }
        var text = [UInt8](repeating: 0, count: 256)
        getDialogItemText(handle, &text)
        return MacRoman.decode(text[1 ..< 1 + Int(text[0])])
    }

    /// Takes the name in a dialog's field; false, with the model's name as it was, for one no file can have.
    @discardableResult
    private func readFileName() -> Bool {
        guard let dialog else { return true }
        let typedName = text(ofItem: NavDialogItem.fileName, in: dialog)
        switch model {
        case .save(var asked):
            guard typedName != asked.fileName else { return true }
            guard (try? asked.setFileName(typedName)) != nil else { return false }
            model = .save(asked)
        case .newFolder(var asked):
            guard typedName != asked.folderName else { return true }
            guard (try? asked.setFolderName(typedName)) != nil else { return false }
            model = .newFolder(asked)
        default:
            return true
        }
        showSelection()
        return true
    }

    /// The default button.
    private func accept() {
        switch model {
        case .open(var asked):
            let step = try? asked.open()
            model = .open(asked)
            take(step)
        case .save(let before):
            // A folder selected in the list is opened; else the name in the field is what is saved.
            if before.browser.selectedEntry?.isContainer != true, !readFileName() { return }
            guard case .save(var asked) = model else { return }
            var step = try? asked.save()
            if case .confirmReplace = step {
                step = try? asked.confirmReplace(ask(.replaceFile(named: asked.fileName)) == .saveAs)
            }
            model = .save(asked)
            take(step)
        case .folder(var asked):
            let step = asked.choose()
            model = .folder(asked)
            take(step)
        case .object(var asked):
            let step = asked.choose()
            model = .object(asked)
            take(step)
        case .volume(var asked):
            let step = asked.choose()
            model = .volume(asked)
            take(step)
        case .newFolder(let before):
            // A folder selected in the list is opened; else a folder of the name in the field is made. A name
            // that is taken leaves the dialog up.
            if before.browser.selectedEntry?.isContainer != true, isActionBlocked || !readFileName() { return }
            guard case .newFolder(var asked) = model else { return }
            let step = try? asked.create()
            model = .newFolder(asked)
            take(step)
        }
    }

    /// A double click, and a chooser's Open button: shows what's in the selected folder; where the dialog has no
    /// Open button, and for a file, does what the default button does.
    private func openSelection() {
        switch model {
        case .folder(var asked):
            let step = try? asked.open()
            model = .folder(asked)
            take(step)
        case .object(var asked):
            guard asked.isOpenButtonEnabled else { return accept() }
            let step = try? asked.open()
            model = .object(asked)
            take(step)
        default:
            accept()
        }
    }

    /// A save dialog's New Folder button: asks for a name, makes the folder and shows what's in it.
    private func makeFolder() {
        guard blockedActions & 0x10 == 0, case .save(var asked) = model, let name = askFolderName(), !name.isEmpty else { return }
        let step = try? asked.newFolder(named: name)
        model = .save(asked)
        take(step)
    }

    /// The box that asks for a new folder's name; nil when it is canceled.
    private func askFolderName() -> String? {
        let layout = NavDialogLayout.newFolderName()
        guard let box = makeDialog(layout, at: GraphiteCore.Point(v: -1, h: -1)) else { return nil }
        defer { disposeDialog(box) }
        selectDialogItemText(box, Int32(NavNewFolderItem.name), 0, 32767)
        showWindow(window(of: box))
        var hit: Int16 = 0
        while hit != NavNewFolderItem.createButton, hit != NavNewFolderItem.cancelButton { modalDialog(nil, &hit) }
        return hit == NavNewFolderItem.createButton ? text(ofItem: NavNewFolderItem.name, in: box) : nil
    }

    /// What a step of the model leaves to show or to answer.
    private func take(_ step: FilePickerStep<NavReplyRecord>?) {
        switch step {
        case .navigated:
            reload()
        case .finished(let reply):
            finish(reply)
        default:
            showSelection()
        }
    }

    private func finish(_ reply: NavReplyRecord) {
        guard result == nil else { return }
        // An action the program has blocked leaves the dialog up.
        if reply.isValid, isActionBlocked {
            showSelection()
            return
        }
        guard reply.isValid else {
            result = FilePanelResult()
            return
        }
        var ended = FilePanelResult(isReplacing: reply.isReplacing, isStationery: reply.isStationery)
        switch model {
        case .open:
            ended.action = kind == .chooseFile ? .choose : .open
            ended.paths = browser.selectedEntries.map(\.path)
        case .save(let asked):
            ended.action = .saveAs
            ended.paths = folder.map { [$0] } ?? []
            ended.fileName = asked.fileName
        case .folder:
            ended.action = .choose
            ended.paths = (browser.selectedEntry?.path ?? folder).map { [$0] } ?? []
        case .object, .volume:
            ended.action = .choose
            ended.paths = browser.selectedEntry.map { [$0.path] } ?? []
        case .newFolder:
            // The browser is in the folder it made.
            ended.action = .newFolder
            ended.paths = folder.map { [$0] } ?? []
        }
        // With nowhere to name, the dialog ends as canceled.
        result = ended.paths.isEmpty ? FilePanelResult() : ended
    }
}

// MARK: The Dialog Manager's callbacks

/// The modal filter of the front file dialog.
private let filterEvent: @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, UnsafeMutablePointer<Int16>?) -> UInt8 = {
    _, event, hit in
    guard let panel = panels.last, let event, let hit else { return 0 }
    return panel.filter(event, &hit.pointee) ? 1 : 0
}

/// The file dialog whose window this is, if it is up.
func filePanel(showing shown: UnsafeMutableRawPointer) -> FilePanel? {
    panels.last { $0.shows(shown) }
}

/// The user items' draw procedures, which the Dialog Manager calls with the dialog's port current.
private let drawFileListItem: @convention(c) (UnsafeMutableRawPointer?, Int16) -> Void = { _, _ in panels.last?.drawFileList() }
private let drawPathItem: @convention(c) (UnsafeMutableRawPointer?, Int16) -> Void = { _, _ in panels.last?.drawPath() }
#endif
