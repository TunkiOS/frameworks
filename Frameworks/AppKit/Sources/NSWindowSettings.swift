#if os(macOS)
import Foundation

/// What a window keeps for its settings: flags, limits, sheets and children.
final class WindowSettings {
    var level = NSWindow.Level(rawValue: 0)
    var movable = true
    var movableByBackground = false
    var hidesOnDeactivate = false
    var canHide = true
    var collectionBehavior = NSWindow.CollectionBehavior()
    var animationBehavior = NSWindow.AnimationBehavior.default
    var titleVisibility = NSWindow.TitleVisibility.visible
    var titlebarTransparent = false
    var toolbarStyle = NSWindow.ToolbarStyle.automatic
    var subtitle = ""
    var representedURL: URL?
    var documentEdited = false
    var excludedFromWindowsMenu = false
    var backingType = NSWindow.BackingStoreType.buffered
    var sharingType = NSWindow.SharingType.readOnly
    var canBecomeVisibleWithoutLogin = false
    var allowsConcurrentViewDrawing = true
    var displaysWhenScreenProfileChanges = false
    var allowsToolTipsWhenInactive = false
    var viewsNeedDisplay = false
    var preservesContent = true
    var inLiveResize = false
    var resizeIncrements = NSSize(width: 1, height: 1)
    var aspectRatio = NSSize.zero
    var contentResizeIncrements = NSSize(width: 1, height: 1)
    var contentAspectRatio = NSSize.zero
    var children: [NSWindow] = []
    weak var parent: NSWindow?
    var sheets: [NSWindow] = []
    weak var sheetParent: NSWindow?
    var sheetHandler: ((NSApplication.ModalResponse) -> Void)?
    var autosaveName = ""
    nonisolated(unsafe) static var cascade = NSPoint.zero
}

private let unlimited = CGFloat(Float.greatestFiniteMagnitude)

@objc(NSWindowSettings) @implementation
extension NSWindow {
    @objc var level: NSWindow.Level {
        get { settings.level }
        set { settings.level = newValue }
    }
    @objc(movable) var isMovable: Bool {
        @objc(isMovable) get { settings.movable }
        set { settings.movable = newValue }
    }
    @objc(movableByWindowBackground) var isMovableByWindowBackground: Bool {
        @objc(isMovableByWindowBackground) get { settings.movableByBackground }
        set { settings.movableByBackground = newValue }
    }
    @objc var hidesOnDeactivate: Bool {
        get { settings.hidesOnDeactivate }
        set { settings.hidesOnDeactivate = newValue }
    }
    @objc var canHide: Bool {
        get { settings.canHide }
        set { settings.canHide = newValue }
    }
    @objc var collectionBehavior: NSWindow.CollectionBehavior {
        get { settings.collectionBehavior }
        set { settings.collectionBehavior = newValue }
    }
    @objc var animationBehavior: NSWindow.AnimationBehavior {
        get { settings.animationBehavior }
        set { settings.animationBehavior = newValue }
    }
    @objc var titleVisibility: NSWindow.TitleVisibility {
        get { settings.titleVisibility }
        set { settings.titleVisibility = newValue }
    }
    @objc var titlebarAppearsTransparent: Bool {
        get { settings.titlebarTransparent }
        set { settings.titlebarTransparent = newValue }
    }
    @objc var toolbarStyle: NSWindow.ToolbarStyle {
        get { settings.toolbarStyle }
        set { settings.toolbarStyle = newValue }
    }
    @objc var subtitle: String {
        get { settings.subtitle }
        set { settings.subtitle = newValue }
    }
    @objc var representedURL: URL? {
        get { settings.representedURL }
        set { settings.representedURL = newValue }
    }
    @objc var representedFilename: String {
        get { settings.representedURL?.path ?? "" }
        set { settings.representedURL = newValue.isEmpty ? nil : URL(fileURLWithPath: newValue) }
    }
    @objc(documentEdited) var isDocumentEdited: Bool {
        @objc(isDocumentEdited) get { settings.documentEdited }
        set { settings.documentEdited = newValue }
    }
    @objc(excludedFromWindowsMenu) var isExcludedFromWindowsMenu: Bool {
        @objc(isExcludedFromWindowsMenu) get { settings.excludedFromWindowsMenu }
        set { settings.excludedFromWindowsMenu = newValue }
    }
    @objc var backingType: NSWindow.BackingStoreType {
        get { settings.backingType }
        set { settings.backingType = newValue }
    }
    @objc var sharingType: NSWindow.SharingType {
        get { settings.sharingType }
        set { settings.sharingType = newValue }
    }
    @objc var canBecomeVisibleWithoutLogin: Bool {
        get { settings.canBecomeVisibleWithoutLogin }
        set { settings.canBecomeVisibleWithoutLogin = newValue }
    }
    @objc(onActiveSpace) var isOnActiveSpace: Bool { @objc(isOnActiveSpace) get { isVisible } }
    @objc var allowsConcurrentViewDrawing: Bool {
        get { settings.allowsConcurrentViewDrawing }
        set { settings.allowsConcurrentViewDrawing = newValue }
    }
    @objc var displaysWhenScreenProfileChanges: Bool {
        get { settings.displaysWhenScreenProfileChanges }
        set { settings.displaysWhenScreenProfileChanges = newValue }
    }
    @objc var allowsToolTipsWhenApplicationIsInactive: Bool {
        get { settings.allowsToolTipsWhenInactive }
        set { settings.allowsToolTipsWhenInactive = newValue }
    }
    @objc var viewsNeedDisplay: Bool {
        get { settings.viewsNeedDisplay }
        set { settings.viewsNeedDisplay = newValue }
    }
    @objc var preservesContentDuringLiveResize: Bool {
        get { settings.preservesContent }
        set { settings.preservesContent = newValue }
    }
    /// Whether a live resize was begun and not ended.
    @objc var inLiveResize: Bool { settings.inLiveResize }

    /// How much the title bar and borders add to a content size.
    @nonobjc private final var chrome: NSSize {
        let frame = frameRect(forContentRect: NSRect(x: 0, y: 0, width: 0, height: 0))
        return NSSize(width: frame.width, height: frame.height)
    }

    @objc var contentMinSize: NSSize {
        get { NSSize(width: max(0, minSize.width - chrome.width), height: max(0, minSize.height - chrome.height)) }
        set { minSize = NSSize(width: newValue.width + chrome.width, height: newValue.height + chrome.height) }
    }
    @objc var contentMaxSize: NSSize {
        get {
            NSSize(width: maxSize.width >= unlimited ? unlimited : maxSize.width - chrome.width,
                   height: maxSize.height >= unlimited ? unlimited : maxSize.height - chrome.height)
        }
        set {
            maxSize = NSSize(width: newValue.width >= unlimited ? unlimited : newValue.width + chrome.width,
                             height: newValue.height >= unlimited ? unlimited : newValue.height + chrome.height)
        }
    }
    @objc var resizeIncrements: NSSize {
        get { settings.resizeIncrements }
        set { settings.resizeIncrements = newValue }
    }
    @objc var aspectRatio: NSSize {
        get { settings.aspectRatio }
        set { settings.aspectRatio = newValue }
    }
    @objc var contentResizeIncrements: NSSize {
        get { settings.contentResizeIncrements }
        set { settings.contentResizeIncrements = newValue }
    }
    @objc var contentAspectRatio: NSSize {
        get { settings.contentAspectRatio }
        set { settings.contentAspectRatio = newValue }
    }

    // MARK: Placement

    // QUIRK: center() puts the window horizontally in the middle of the visible
    // area of the screen and three quarters of the way up the free height,
    // rounded down. Observed by centering a 400 by 332 window on a 2048 by 769
    // visible area on macOS 27.0.1; pinned by WindowTests.
    @objc func center() {
        let area = (screen ?? NSScreen.screens.first)?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1920, height: 1055)
        let size = frame.size
        let x = (area.minX + (area.width - size.width) / 2).rounded(.down)
        let y = (area.minY + (area.height - size.height) * 0.75).rounded(.down)
        setFrameOrigin(NSPoint(x: x, y: y))
    }

    // QUIRK: the point after a cascade is 29 points right of and below the one
    // given; a zero point means the one the last call returned. Observed with
    // two windows on macOS 27.0.1; pinned by WindowTests.
    @objc(cascadeTopLeftFromPoint:) func cascadeTopLeft(from topLeftPoint: NSPoint) -> NSPoint {
        var point = topLeftPoint
        if point == .zero { point = WindowSettings.cascade }
        setFrameTopLeftPoint(point)
        let next = NSPoint(x: point.x + 29, y: point.y - 29)
        WindowSettings.cascade = next
        return next
    }

    @objc(constrainFrameRect:toScreen:) func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect {
        guard let area = (screen ?? self.screen)?.visibleFrame else { return frameRect }
        var result = frameRect
        result.size.width = min(result.width, area.width)
        result.size.height = min(result.height, area.height)
        result.origin.x = min(max(result.minX, area.minX), area.maxX - result.width)
        result.origin.y = min(max(result.minY, area.minY), area.maxY - result.height)
        return result
    }

    @objc(minFrameWidthWithTitle:styleMask:) class func minFrameWidth(withTitle title: String, styleMask style: NSWindow.StyleMask) -> CGFloat {
        guard style.contains(.titled) else { return 0 }
        let width = (title as NSString).size(withAttributes: [.font: NSFont.systemFont(ofSize: 13)]).width
        let buttons: CGFloat = style.contains(.closable) || style.contains(.miniaturizable) || style.contains(.resizable) ? 70 : 0
        return (width + 2 * buttons).rounded(.up)
    }

    @objc(windowNumbersWithOptions:) class func windowNumbers(options: NSWindow.NumberListOptions) -> [NSNumber]? {
        _compatWindows().filter { $0.isVisible || options.contains(.allApplications) }.map { NSNumber(value: $0.windowNumber) }
    }

    @objc(convertRectToBacking:) func convertToBacking(_ rect: NSRect) -> NSRect {
        let scale = backingScaleFactor
        return NSRect(x: rect.minX * scale, y: rect.minY * scale, width: rect.width * scale, height: rect.height * scale)
    }
    @objc(convertRectFromBacking:) func convertFromBacking(_ rect: NSRect) -> NSRect {
        let scale = backingScaleFactor
        return NSRect(x: rect.minX / scale, y: rect.minY / scale, width: rect.width / scale, height: rect.height / scale)
    }
    @objc(convertPointToBacking:) func convertToBacking(_ point: NSPoint) -> NSPoint {
        NSPoint(x: point.x * backingScaleFactor, y: point.y * backingScaleFactor)
    }
    @objc(convertPointFromBacking:) func convertFromBacking(_ point: NSPoint) -> NSPoint {
        NSPoint(x: point.x / backingScaleFactor, y: point.y / backingScaleFactor)
    }

    // MARK: Children and sheets

    @objc var childWindows: [NSWindow]? { settings.children }
    @objc(parentWindow) weak var parent: NSWindow? {
        get { settings.parent }
        set { settings.parent = newValue }
    }
    @objc(addChildWindow:ordered:) func addChildWindow(_ childWin: NSWindow, ordered place: NSWindow.OrderingMode) {
        guard !settings.children.contains(where: { $0 === childWin }) else { return }
        settings.children.append(childWin)
        childWin.settings.parent = self
    }
    @objc(removeChildWindow:) func removeChildWindow(_ childWin: NSWindow) {
        settings.children.removeAll { $0 === childWin }
        if childWin.settings.parent === self { childWin.settings.parent = nil }
    }

    @objc(sheet) var isSheet: Bool { @objc(isSheet) get { settings.sheetParent != nil } }
    @objc var sheets: [NSWindow] { settings.sheets }
    @objc var attachedSheet: NSWindow? { settings.sheets.last }
    @objc var sheetParent: NSWindow? { settings.sheetParent }

    @objc(beginSheet:completionHandler:) func beginSheet(_ sheetWindow: NSWindow, completionHandler handler: ((NSApplication.ModalResponse) -> Void)?) {
        settings.sheets.append(sheetWindow)
        sheetWindow.settings.sheetParent = self
        sheetWindow.settings.sheetHandler = handler
        (delegate as? NSWindowDelegate)?.windowWillBeginSheet?(Notification(name: Notification.Name("NSWindowWillBeginSheetNotification"), object: self))
        sheetWindow.orderFront(nil)
    }
    @objc(beginCriticalSheet:completionHandler:) func beginCriticalSheet(_ sheetWindow: NSWindow, completionHandler handler: ((NSApplication.ModalResponse) -> Void)?) {
        beginSheet(sheetWindow, completionHandler: handler)
    }
    @objc(endSheet:) func endSheet(_ sheetWindow: NSWindow) { endSheet(sheetWindow, returnCode: .stop) }
    @objc(endSheet:returnCode:) func endSheet(_ sheetWindow: NSWindow, returnCode: NSApplication.ModalResponse) {
        guard settings.sheets.contains(where: { $0 === sheetWindow }) else { return }
        settings.sheets.removeAll { $0 === sheetWindow }
        sheetWindow.settings.sheetParent = nil
        sheetWindow.orderOut(nil)
        let handler = sheetWindow.settings.sheetHandler
        sheetWindow.settings.sheetHandler = nil
        handler?(returnCode)
        (delegate as? NSWindowDelegate)?.windowDidEndSheet?(Notification(name: Notification.Name("NSWindowDidEndSheetNotification"), object: self))
    }

    // MARK: Saved frame

    @objc(stringWithSavedFrame) var frameDescriptor: String {
        let area = (screen ?? NSScreen.screens.first)?.frame ?? .zero
        func n(_ value: CGFloat) -> String { String(Int(value.rounded())) }
        return [frame.minX, frame.minY, frame.width, frame.height, area.minX, area.minY, area.width, area.height].map(n).joined(separator: " ") + " "
    }
    @objc(setFrameFromString:) func setFrameFrom(_ string: NSWindow.PersistableFrameDescriptor) {
        let numbers = string.split(separator: " ").compactMap { Double($0) }
        guard numbers.count >= 4 else { return }
        setFrame(NSRect(x: numbers[0], y: numbers[1], width: numbers[2], height: numbers[3]), display: false)
    }
    @objc(saveFrameUsingName:) func saveFrame(usingName name: String) {
        UserDefaults.standard.set(frameDescriptor, forKey: "NSWindow Frame " + name)
    }
    @objc(setFrameUsingName:force:) func setFrameUsingName(_ name: String, force: Bool) -> Bool {
        guard let saved = UserDefaults.standard.string(forKey: "NSWindow Frame " + name) else { return false }
        setFrameFrom(saved)
        return true
    }
    @objc(setFrameUsingName:) func setFrameUsingName(_ name: String) -> Bool { setFrameUsingName(name, force: false) }
    @objc(setFrameAutosaveName:) func setFrameAutosaveName(_ name: String) -> Bool {
        settings.autosaveName = name
        return setFrameUsingName(name)
    }
    @objc var frameAutosaveName: String { settings.autosaveName }
    @objc(removeFrameUsingName:) class func removeFrame(usingName name: String) {
        UserDefaults.standard.removeObject(forKey: "NSWindow Frame " + name)
    }
}

public extension NSWindow {
    /// Sets the frame from a string made by `frameDescriptor`.
    func setFrame(from string: NSWindow.PersistableFrameDescriptor) { setFrameFrom(string) }
}
#endif
