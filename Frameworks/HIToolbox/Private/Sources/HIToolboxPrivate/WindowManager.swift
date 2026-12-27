import GraphiteCore
import Graphite2D
import GraphiteWindows

// The Window Manager's model, apart from C: a window as Carbon keeps it,
// over GraphiteWindows' window, and the list of windows with the screen they
// are on. GraphiteWindows keeps the geometry, the order, the regions and the
// updates; this keeps what Carbon adds — properties, the modified state, the
// highlight — and, as addresses for the C interface to interpret, what only
// C has: the port, Core Foundation strings, controls.

/// The Window Manager's result codes.
public enum WindowStatus {
    public static let parameter: Int32 = -50
    public static let invalidWindow: Int32 = -5600
    public static let unsupportedAttributes: Int32 = -5601
    public static let propertyInvalid: Int32 = -5603
    public static let propertyNotFound: Int32 = -5604
    public static let windowNotFound: Int32 = -5610
    public static let groupInvalid: Int32 = -5616
    public static let regionCodeInvalid: Int32 = -30593
}

/// The data a program keeps with a window under a creator and a tag
/// (SetWindowProperty), with the attributes of each.
public struct WindowProperties: Sendable {
    private struct Key: Hashable, Sendable {
        let creator: UInt32
        let tag: UInt32
    }

    private var values: [Key: (bytes: [UInt8], attributes: UInt32)] = [:]

    public init() {}

    /// Keeps a copy of the bytes, replacing what the key had; a new value
    /// keeps the old one's attributes. A creator of 0 is not a creator.
    public mutating func set(_ bytes: [UInt8], creator: UInt32, tag: UInt32) throws(ToolboxStatus) {
        guard creator != 0 else { throw ToolboxStatus(WindowStatus.propertyInvalid) }
        let key = Key(creator: creator, tag: tag)
        values[key] = (bytes, values[key]?.attributes ?? 0)
    }

    public func value(creator: UInt32, tag: UInt32) throws(ToolboxStatus) -> [UInt8] {
        guard let found = values[Key(creator: creator, tag: tag)] else {
            throw ToolboxStatus(WindowStatus.propertyNotFound)
        }
        return found.bytes
    }

    public mutating func remove(creator: UInt32, tag: UInt32) throws(ToolboxStatus) {
        guard values.removeValue(forKey: Key(creator: creator, tag: tag)) != nil else {
            throw ToolboxStatus(WindowStatus.propertyNotFound)
        }
    }

    public func attributes(creator: UInt32, tag: UInt32) throws(ToolboxStatus) -> UInt32 {
        guard let found = values[Key(creator: creator, tag: tag)] else {
            throw ToolboxStatus(WindowStatus.propertyNotFound)
        }
        return found.attributes
    }

    public mutating func changeAttributes(creator: UInt32, tag: UInt32, set: UInt32, clear: UInt32) throws(ToolboxStatus) {
        let key = Key(creator: creator, tag: tag)
        guard let found = values[key] else { throw ToolboxStatus(WindowStatus.propertyNotFound) }
        values[key] = (found.bytes, found.attributes & ~clear | set)
    }
}

/// A window as Carbon keeps it: GraphiteWindows' window, and the rest.
public final class WindowModel {
    /// The WindowRef's address.
    public let address: UInt
    public let window: Window
    /// The procID a classic call (NewWindow, NewCWindow) made the window
    /// with; nil for a window CreateNewWindow made.
    public let procID: Int16?
    public var properties = WindowProperties()
    /// SetWindowModified. A new window counts as modified.
    public var isModified = true
    /// HMSetWindowHelpContent's help tag.
    public var help = HelpTag()
    /// HiliteWindow's state, apart from whether the window is active.
    public var isHilited = false
    /// The C port over the window's content: its address, and the buffer
    /// it was made over. The C interface makes it when it is asked for.
    public var port: UInt = 0
    public var portPixels: PixelBuffer?
    /// The buffers of ports made before the content was resized: a program
    /// that kept an old port draws into its buffer, which is kept until the
    /// window goes, rather than into freed memory.
    public var retiredPixels: [PixelBuffer] = []
    /// SetWindowAlternateTitle's string, retained by the C interface.
    public var alternateTitle: UInt = 0
    /// SetWindowToolbar's toolbar, an address the window keeps a reference to.
    public var toolbar: UInt = 0
    /// HIWindowSetToolbarView's view, an address whose reference the window
    /// was given; there is a toolbar or a view, not both.
    public var toolbarView: UInt = 0
    /// ShowHideWindowToolbar.
    public var isToolbarVisible = false
    /// SetWindowDefaultButton's and SetWindowCancelButton's controls.
    public var defaultButton: UInt = 0
    public var cancelButton: UInt = 0
    /// Modality, sheets, drawers, the ideal zoom and the content color.
    public var relations = WindowRelations()
    /// The content pattern and paint procedure.
    public var content = WindowContent()
    /// The settings the window server keeps: number, sharing, backing,
    /// content border, changed features, availability, picture.
    public var settings = WindowSettings()
    /// The file the title bar stands for.
    public var proxy = WindowProxy()
    /// SetWindowAlpha's opacity, from 0 to 1, for the host that shows it.
    public var alpha = 1.0
    /// SetWindowResizeLimits' smallest and largest content sizes; GrowWindow
    /// and ResizeWindow use them when the program gives no limits.
    public var minimumSize: (width: Double, height: Double) = (1, 1)
    public var maximumSize: (width: Double, height: Double) = (32767, 32767)

    public init(address: UInt, window: Window, procID: Int16? = nil) {
        self.address = address
        self.window = window
        self.procID = procID
    }

    /// GetWVariant: a classic definition's variant, 0 for the rest.
    public var variant: Int16 {
        procID.flatMap(ClassicWindowDefinition.init(procID:))?.variant ?? 0
    }

    /// Whether the window shows only its title bar.
    public var isCollapsed: Bool {
        window.contentBounds.isEmpty && !window.uncollapsedContentBounds.isEmpty
    }

    /// IsWindowCollapsable: whether the frame offers to collapse it.
    public var isCollapsable: Bool {
        window.attributes.contains(.collapseBox) || window.features.contains(.canCollapse)
    }

    /// The port's rectangle, in local coordinates: the content's size, with
    /// (0, 0) at its top left, collapsed or not.
    public var portBounds: Rect {
        let content = window.uncollapsedContentBounds
        return Rect(top: 0, left: 0, bottom: Int16(content.height), right: Int16(content.width))
    }

    /// GetWindowBounds's region codes: the structure, the content, and the
    /// port in global coordinates.
    public func bounds(of code: UInt16) throws(ToolboxStatus) -> Rect {
        guard let region = WindowRegion(rawValue: code) else { throw ToolboxStatus(WindowStatus.regionCodeInvalid) }
        do { return try window.bounds(of: region) } catch { throw ToolboxStatus(error.code) }
    }

    public func setBounds(_ rect: Rect, of code: UInt16) throws(ToolboxStatus) {
        guard let region = WindowRegion(rawValue: code) else { throw ToolboxStatus(WindowStatus.regionCodeInvalid) }
        do { try window.setBounds(rect, region: region) } catch { throw ToolboxStatus(error.code) }
    }

    /// SizeWindow: without fUpdate, the new content needn't be drawn.
    public func size(width: Int16, height: Int16, update: Bool) {
        window.size(width: width, height: height)
        if !update { window.validate(window.contentBounds) }
    }

    /// ZoomWindow: inZoomOut (8) zooms to the standard state, inZoomIn (7)
    /// back to the user's; a window already there stays, coming to the
    /// front if asked.
    public func zoom(part: Int16, front: Bool) {
        let toStandard = part == 8
        if toStandard != window.isInStandardState {
            window.zoom(front: front)
        } else if front {
            window.select()
        }
    }

    /// HiliteWindow's state, or whether the window is active.
    public var isHighlighted: Bool { isHilited || window.isActive }
}

/// The program's windows, and the screen they are on.
public final class WindowList {
    /// The program's list.
    nonisolated(unsafe) public static let shared = WindowList()

    public let quickDraw: QuickDraw
    public let manager: WindowManager
    private var models: [UInt: WindowModel] = [:]
    /// SetUserFocusWindow's window, by address; 0 for the automatic focus.
    public var userFocus: UInt = 0
    /// Whether HideFloatingWindows hid them.
    public internal(set) var floatingWindowsHidden = false
    /// DisableScreenUpdates' count, less EnableScreenUpdates'.
    public var screenUpdatesDisabled = 0
    /// The last number given to a window.
    public internal(set) var nextWindowNumber: UInt32 = 0

    /// The screen is QuickDraw's main screen, 640 by 480, with a 32-bit
    /// buffer for windows as Mac OS X gives them.
    public init(screen: Rect = Rect(top: 0, left: 0, bottom: 480, right: 640)) {
        let pixels = PixelBuffer(bounds: screen, format: .argb32)
        quickDraw = QuickDraw(screens: [GraphicsDevice(bounds: screen, pixels: pixels, isScreen: true)])
        manager = WindowManager(quickDraw: quickDraw)
        // Mac OS X's menu bar.
        manager.menuBarHeight = 22
    }

    public func add(_ model: WindowModel) { models[model.address] = model }

    public func model(at address: UInt) -> WindowModel? { models[address] }

    public func model(of window: Window) -> WindowModel? {
        models.values.first { $0.window === window }
    }

    public func model(withPort port: UInt) -> WindowModel? {
        guard port != 0 else { return nil }
        return models.values.first { $0.port == port }
    }

    /// The window gone: out of the manager's list and this one.
    @discardableResult
    public func forget(_ address: UInt) -> WindowModel? {
        guard let model = models.removeValue(forKey: address) else { return nil }
        model.window.dispose()
        return model
    }

    /// The windows, front to back, that have a model.
    public var ordered: [WindowModel] {
        manager.windows.compactMap(model(of:))
    }

    /// GetNextWindow: the one behind, shown or not.
    public func next(after model: WindowModel) -> WindowModel? {
        let list = ordered
        guard let index = list.firstIndex(where: { $0 === model }), index + 1 < list.count else { return nil }
        return list[index + 1]
    }

    /// GetPreviousWindow: the one in front.
    public func previous(before model: WindowModel) -> WindowModel? {
        let list = ordered
        guard let index = list.firstIndex(where: { $0 === model }), index > 0 else { return nil }
        return list[index - 1]
    }

    /// GetFrontWindowOfClass and GetNextWindowOfClass: the windows of a
    /// class, or of any for kAllWindowClasses (0xFFFFFFFF), front to back.
    public func windows(ofClass windowClass: UInt32, visibleOnly: Bool) -> [WindowModel] {
        ordered.filter {
            (windowClass == 0xFFFF_FFFF || $0.window.windowClass.rawValue == windowClass)
                && (!visibleOnly || $0.window.isVisible)
        }
    }

    /// FrontWindow: the frontmost visible window of any class but the
    /// overlays and help tags, which no one works in.
    public var frontWindow: WindowModel? {
        ordered.first { $0.window.isVisible && $0.window.windowClass.activationScope != .none }
    }

    /// FrontNonFloatingWindow: the frontmost document.
    public var frontNonFloatingWindow: WindowModel? {
        manager.frontWindow.flatMap(model(of:))
    }

    /// ActiveNonFloatingWindow.
    public var activeNonFloatingWindow: WindowModel? {
        manager.activeWindow.flatMap(model(of:))
    }
}
