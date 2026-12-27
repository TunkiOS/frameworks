// The Control Manager's bookkeeping: GraphiteControls keeps each window's
// controls and their embedding; this keeps what the C interface hands
// out for them (the ControlRef's address, its window, the reference
// constant and action procedure, the classic definition ID) and the
// Control Manager's rules for highlighting and hit testing.

import GraphiteCore
import GraphiteControls
import GraphiteViews

/// The Control Manager's result codes.
public enum ControlStatus {
    public static let parameter: Int32 = -50
    /// errUnknownControl: what was passed is not a control.
    public static let unknownControl: Int32 = -30584
    /// errNoRootControl.
    public static let noRootControl: Int32 = -30586
}

/// A control as the C interface knows it.
public final class ControlModel {
    /// The ControlRef's address.
    public let address: UInt
    /// The WindowRef's address of the window the control is in, 0 for a view
    /// taken out of its window.
    public internal(set) var window: UInt
    public let control: Control
    /// The definition ID NewControl was given; nil for the controls the
    /// Create… calls make, and for a root control.
    public let procID: Int16?
    /// SetControlReference's value, as wide as a pointer.
    public var reference: UInt = 0
    /// SetControlAction's procedure.
    public var action: UInt = 0
    /// A checkbox's or radio button's automatic toggling, as the Create…
    /// calls asked for it.
    public var togglesItself = false
    /// HIDisclosureTriangleSetDisplaysTitle: whether the title is drawn.
    public var displaysTitle = true
    /// HMSetControlHelpContent's help tag.
    public var help = HelpTag()
    /// SetControlPopupMenuHandle's menu, an address the caller keeps.
    public var popupMenu: UInt = 0
    /// SetControlPopupMenuID's menu ID.
    public var popupMenuID: Int16 = 0
    /// SetControlSupervisor's embedder, an address.
    public var supervisor: UInt = 0
    /// SetControlDragTrackingEnabled's flag.
    public var tracksDrags = false
    /// The ID of the menu a bevel button was made with, 0 for none.
    public var bevelMenuID: Int16 = 0

    /// Whether an edit text control was made as the Unicode one, which
    /// differs here only in its kind.
    public var isUnicodeText = false

    /// A list box's list.
    public var listBox = ListBoxState()

    /// What a live clock last showed.
    var clockFace: [String] = []

    /// The control's settings of a fixed size, by SetControlData's tag.
    public var settings: [UInt32: [UInt8]] = [:]
    /// A segmented view's segments' images, by their numbers.
    public internal(set) var segmentImages: [Int: ControlContent] = [:]
    /// Whether a combo box's list is shown now.
    public var isComboBoxListVisible = false
    /// An image view's image, an address the view keeps a reference to.
    public var image: UInt = 0
    /// A text view's text object and background color, addresses.
    public var textObject: UInt = 0
    public var textBackground: UInt = 0
    /// Whether text was typed into a text view and not accepted yet.
    public var hasTypedText = false
    /// What a scroll view keeps.
    public internal(set) var scrollView: ScrollViewState?
    /// What a data browser keeps; nil for other controls.
    public private(set) lazy var dataBrowser = control.kind == .dataBrowser ? DataBrowserModel() : nil
    /// A search field's menu, an address the field keeps a reference to.
    public var searchMenu: UInt = 0
    /// The text of a field as it was last accepted.
    var acceptedText: [UInt8] = []
    /// SetControlProperty's values, kept by creator and tag as a window's
    /// are, with the same result codes.
    public var properties = WindowProperties()
    /// A user pane's features and the program's procedures for it, set
    /// with SetControlData's user pane tags.
    public var pane = UserPane(features: 0)

    /// The program's own definition of the control, nil for a standard one.
    public internal(set) var custom: CustomControl?
    /// SetControlDataHandle's handle, an address.
    public var dataHandle: UInt = 0
    /// SetControlColorProc's procedure, an address, 0 for none.
    public var colorProcedure: UInt = 0
    /// HIViewChangeAttributes' options.
    public internal(set) var viewAttributes: UInt32 = 0
    /// Which of a compositing window's own views it is, if one.
    public internal(set) var windowPart: WindowViewPart?
    /// HIViewSetBoundsOrigin's origin.
    var viewOrigin = ViewPoint.zero
    /// The frame it was last given, which bounds have only the pixels of.
    var exactFrame: ViewRect?
    var traits = ViewTraits()
    /// Stands for the control in layouts, which don't keep what they name.
    public var layoutView: View {
        if let traitsView { return traitsView }
        let made = View()
        traitsView = made
        return made
    }
    private(set) var traitsView: View?
    var isLayingOut = false

    /// The program's hit-testing procedure of a user pane, called by
    /// `part(at:)`; the C interface sets it with the pane's 'hitt' tag.
    public var paneHitTest: ((Point) -> Int16)?

    /// A scroll bar's view size, as CreateScrollBarControl and
    /// SetControlViewSize give it.
    public var viewSize: Int32 = 0 {
        didSet { if viewSize != oldValue { control.changeHandler?(control, .value) } }
    }

    public init(address: UInt, window: UInt, control: Control, procID: Int16? = nil) {
        self.address = address
        self.window = window
        self.control = control
        self.procID = procID
        // kControlUsesOwningWindowsFontVariant.
        control.usesOwnersFont = variant & 8 != 0
    }

    /// GetControlVariant: the variation code, the definition ID's low four
    /// bits, or what a control of the program's definition was made with.
    public var variant: Int16 { custom?.variation ?? (procID ?? 0) & 0xF }

    /// GetControlKind's kind: the four-character code of the control's
    /// kind, Apple's signature; a root control is a user pane.
    public var kindCode: UInt32 {
        switch control.kind {
        case .button: return 0x7075_7368      // 'push'
        case .checkBox: return 0x6362_6F78    // 'cbox'
        case .radioButton: return 0x7264_696F // 'rdio'
        case .scrollBar: return 0x7362_6172   // 'sbar'
        case .popUpMenu: return 0x706F_7062   // 'popb'
        case .groupBox, .secondaryGroupBox: return 0x6772_7062 // 'grpb'
        case .staticText: return 0x7374_7874  // 'stxt'
        case .editText: return isUnicodeText ? 0x6575_7478 : 0x6574_7874 // 'eutx', 'etxt'
        case .separator: return 0x7365_7061   // 'sepa'
        case .progressBar: return 0x7072_6762 // 'prgb'
        case .relevanceBar: return 0x7265_6C62 // 'relb'
        case .chasingArrows: return 0x6361_7272 // 'carr'
        case .placard: return 0x706C_6163     // 'plac'
        case .windowHeader, .windowListViewHeader: return 0x7768_6564 // 'whed'
        case .littleArrows: return 0x6C61_7272 // 'larr'
        case .disclosureTriangle: return 0x6469_7374 // 'dist'
        case .slider: return 0x736C_6472      // 'sldr'
        case .radioGroup: return 0x7267_7270  // 'rgrp'
        case .imageWell: return 0x7765_6C6C   // 'well'
        case .tabs: return 0x7461_6273        // 'tabs'
        case .bevelButton: return 0x6265_766C // 'bevl'
        case .picture: return 0x7069_6374     // 'pict'
        case .icon: return 0x6963_6F6E        // 'icon'
        case .checkGroupBox: return 0x6367_7270 // 'cgrp'
        case .popUpGroupBox: return 0x7067_7270 // 'pgrp'
        case .listBox: return 0x6C62_6F78 // 'lbox'
        case .scrollingText: return 0x7374_6278 // 'stbx'
        case .clock: return 0x636C_636B       // 'clck'
        case .popupArrow: return 0x7061_7272  // 'parr'
        case .disclosureButton: return 0x6469_7362 // 'disb'
        case .roundButton: return 0x726E_6462 // 'rndb'
        case .segmented: return 0x7367_6D74   // 'sgmt'
        case .comboBox: return 0x6362_6278    // 'cbbx'
        case .searchField: return 0x7372_6664 // 'srfd'
        case .imageView: return 0x696D_6167   // 'imag'
        case .scrollView: return 0x7363_726C  // 'scrl'
        case .dataBrowser: return 0x6461_7462 // 'datb'
        case .textView: return 0x6869_7478    // 'hitx'
        case .userPane, nil: return 0x7570_616E // 'upan'
        // A kind this layer has no code for yet reads as a pane.
        default: return 0x7570_616E
        }
    }

    /// kControlKindSignatureApple.
    public static let appleSignature: UInt32 = 0x6170_706C

    /// GetControlKind's two codes. A control with the program's own
    /// definition has none: both are 0, which is our choice, since the
    /// reference gives kinds to the standard controls only.
    public var kindCodes: (signature: UInt32, kind: UInt32) {
        custom == nil ? (Self.appleSignature, windowPart?.kind ?? kindCode) : (0, 0)
    }

    /// The highlight state for an inactive control, and for a disabled one.
    public static let inactiveHilite: UInt16 = 255
    public static let disabledHilite: UInt16 = 254

    /// GetControlHilite: 255 while the control is inactive, itself or as
    /// its container is; 254 while it is disabled; otherwise the part
    /// drawn pressed, or 0.
    public var hilite: UInt16 {
        if !control.isActiveInHierarchy { return Self.inactiveHilite }
        if !control.isEnabled { return Self.disabledHilite }
        return UInt16(bitPattern: control.hilitedPart.rawValue)
    }

    /// HiliteControl. 255 makes the control inactive and 254 disabled, as
    /// the reference describes; any other value is a part, which also
    /// makes the control active and enabled again, as the classic's one
    /// highlight field did.
    public func setHilite(_ state: Int16) {
        switch UInt16(bitPattern: state) & 0xFF {
        case Self.inactiveHilite:
            control.deactivate()
        case Self.disabledHilite:
            control.disable()
        case let part:
            control.activate()
            control.enable()
            control.hilite(ControlPart(Int16(part)))
        }
    }

    /// TestControl: the part a point is in, or 0 when the control is
    /// hidden or inactive, itself or as its container is, or disabled,
    /// which is hit nowhere.
    public func part(at point: Point) -> Int16 {
        guard control.isVisibleInHierarchy, control.isActiveInHierarchy, control.isEnabled else { return 0 }
        if control.kind == .userPane {
            guard control.bounds.contains(point), let paneHitTest else { return 0 }
            return paneHitTest(point)
        }
        if let custom {
            return Int16(truncatingIfNeeded: custom.tell(ControlDefinitionMessage.test, ControlDefinitionMessage.parameter(point)))
        }
        return standardPart(at: point)
    }

    /// The part of a standard control at a point, whether or not it can be
    /// worked.
    func standardPart(at point: Point) -> Int16 {
        // kControlDataBrowserPart.
        if dataBrowser != nil { return control.bounds.contains(point) ? 24 : 0 }
        return control.hitTest(point).rawValue
    }

    /// GetControlValue and the other 16-bit calls: the 32-bit setting
    /// pinned to what 16 bits hold.
    public static func short(_ value: Int32) -> Int16 {
        Int16(clamping: value)
    }
}

/// The program's controls, by ControlRef and by window.
public final class ControlRegistry {
    nonisolated(unsafe) public static let shared = ControlRegistry()

    private var models: [UInt: ControlModel] = [:]
    var allModels: some Sequence<ControlModel> { models.values }
    private var addresses: [ObjectIdentifier: UInt] = [:]
    private var lists: [UInt: ControlList] = [:]
    private var automaticDragWindows: Set<UInt> = []
    /// Each window's own views.
    var windowViews: [UInt: WindowViews] = [:]

    public init() {}

    /// Called when a scroll view has another size or another view in it.
    public var scrollViewChanged: ((ControlModel) -> Void)?

    /// Sends a control's handlers an event about it. Set once by the C
    /// interface.
    public var sendEvent: ((ControlModel, CarbonEvent) -> Void)?
    /// The events to send when what is being done is done.
    var delayedEvents: [(model: ControlModel, event: CarbonEvent)]?

    /// The list of a window's controls, made when first asked for.
    public func list(of window: UInt) -> ControlList {
        if let list = lists[window] { return list }
        let list = ControlList()
        lists[window] = list
        return list
    }

    public func model(at address: UInt) -> ControlModel? { models[address] }

    public func model(of control: Control) -> ControlModel? {
        addresses[ObjectIdentifier(control)].flatMap { models[$0] }
    }

    /// A new control, at the front of its window's list and, in a window
    /// with a root control, embedded in the root.
    public func add(_ model: ControlModel) {
        register(model)
        list(of: model.window).add(model.control)
    }

    /// Keeps a view made in no window.
    public func addOutsideWindows(_ model: ControlModel) { register(model) }

    /// Keeps a window's own views, which its list has none of but a
    /// compositing window's content.
    func adopt(_ views: WindowViews, of window: UInt) {
        register(views.frame)
        if !views.isCompositing { register(views.content) }
        windowViews[window] = views
    }

    private func register(_ model: ControlModel) {
        models[model.address] = model
        addresses[ObjectIdentifier(model.control)] = model.address
        observe(model)
    }

    /// CreateRootControl's work, for a control object already made at
    /// `address`: errRootAlreadyExists, or errControlsAlreadyExist when the
    /// window has controls.
    public func makeRoot(window: UInt, address: UInt) throws(ToolboxStatus) -> ControlModel {
        let root: Control
        do { root = try list(of: window).createRoot() } catch { throw ToolboxStatus(error.code) }
        let model = ControlModel(address: address, window: window, control: root)
        register(model)
        // It is in the window's root view, beside the content view.
        if let views = windowViews[window] { try? list(of: window).enclose(rootIn: views.frame.control) }
        return model
    }

    /// GetRootControl's control.
    public func root(of window: UInt) -> ControlModel? {
        lists[window]?.root.flatMap(model(of:))
    }

    /// DisposeControl's work: the control and every control embedded in
    /// it leave the window. The addresses of those gone, the embedded ones
    /// before their containers, for the caller to free.
    @discardableResult
    public func remove(_ model: ControlModel) -> [UInt] {
        var gone: [UInt] = []
        func collect(_ control: Control) {
            for child in control.subControls { collect(child) }
            guard let address = addresses.removeValue(forKey: ObjectIdentifier(control)) else { return }
            models[address] = nil
            gone.append(address)
        }
        collect(model.control)
        lists[model.window]?.remove(model.control)
        return gone
    }

    /// KillControls' work, and the window's when it goes: every control of
    /// the window, the root's among them, in the order they are freed. A
    /// compositing window keeps its own two views.
    @discardableResult
    public func removeAll(ofWindow window: UInt) -> [UInt] {
        automaticDragWindows.remove(window)
        guard let list = lists[window] else { return [] }
        var gone: [UInt] = []
        if let root = list.root.flatMap(model(of:)) {
            if root.windowPart == nil {
                gone += remove(root)
            } else {
                for child in root.control.subControls { if let found = model(of: child) { gone += remove(found) } }
            }
        }
        while let control = list.controls.first, let found = model(of: control) {
            gone += remove(found)
        }
        return gone
    }

    /// The window is gone: its controls, and its list.
    @discardableResult
    public func forgetWindow(_ window: UInt) -> [UInt] {
        var gone = removeAll(ofWindow: window)
        if let views = windowViews.removeValue(forKey: window) { gone += remove(views.frame) }
        lists[window] = nil
        return gone
    }

    /// FindControl: the frontmost, deepest control under a point and the
    /// part the point is in. A control found inactive gives no control and
    /// part 0, as TestControl answers for it.
    ///
    /// The front-most control is asked first: the reverse of the drawing
    /// order, so an embedded control comes before its container. Each is
    /// asked through `part(at:)`, so a user pane's own hit testing counts;
    /// one with no part there (a frame, text, a pane's empty place) lets
    /// the search go on behind it. A list box or a data browser answers for
    /// its scroll bars.
    public func find(at point: Point, in window: UInt) -> (model: ControlModel, part: Int16)? {
        for candidate in drawingOrder(of: window).reversed() {
            let control = candidate.control
            guard !candidate.isInsideList, control.isVisibleInHierarchy, control.bounds.contains(point) else { continue }
            guard control.isActiveInHierarchy, control.isEnabled else { return nil }
            let part = candidate.part(at: point)
            if part != 0 { return (candidate, part) }
        }
        return nil
    }

    /// FindControlUnderMouse: the frontmost visible control a point is
    /// in, whether or not it is active or the point is on a part of it,
    /// with the part it would answer if it were live, or 0. The root
    /// control answers for nothing.
    public func underMouse(at point: Point, in window: UInt) -> (model: ControlModel, part: Int16)? {
        let root = lists[window]?.root
        for candidate in drawingOrder(of: window).reversed() {
            let control = candidate.control
            guard control !== root, !candidate.isInsideList, control.isVisibleInHierarchy, control.bounds.contains(point) else { continue }
            let part = control.kind == .userPane || candidate.custom != nil ? candidate.part(at: point) : candidate.standardPart(at: point)
            return (candidate, part)
        }
        return nil
    }

    /// The windows SetAutomaticControlDragTrackingEnabledForWindow turned
    /// automatic drag tracking on for.
    public func tracksDragsAutomatically(_ window: UInt) -> Bool { automaticDragWindows.contains(window) }

    public func setTracksDragsAutomatically(_ tracks: Bool, for window: UInt) {
        if tracks { automaticDragWindows.insert(window) } else { automaticDragWindows.remove(window) }
    }

    /// GetControlByID.
    public func control(signature: UInt32, id: Int32, in window: UInt) -> ControlModel? {
        lists[window]?.control(signature: GraphiteCore.FourCharCode(rawValue: signature), id: id).flatMap(model(of:))
    }
}

/// SetControlData's and GetControlData's tags for the kinds written here,
/// and their rules.
public enum ControlDataTag {
    /// kControlStaticTextTextTag: static text's text, as bytes.
    public static let text: UInt32 = 0x7465_7874
    /// kControlStaticTextCFStringTag: static text's text, as a Core
    /// Foundation string.
    public static let cfString: UInt32 = 0x6366_7374

    /// errDataNotSupported, errDataSizeMismatch.
    public static let notSupported: Int32 = -30581
    public static let sizeMismatch: Int32 = -30591

    /// kControlLittleArrowsIncrementValueTag: how far little arrows step,
    /// an SInt32.
    public static let increment: UInt32 = 0x696E_6372
    /// kControlProgressBarIndeterminateTag: whether a progress bar shows
    /// work with no known end, a Boolean.
    public static let indeterminate: UInt32 = 0x696E_6465
    /// kControlTriangleLastValueTag: the value a disclosure triangle
    /// animates from, an SInt16.
    public static let lastValue: UInt32 = 0x6C61_7374
    /// kControlContentTag: an image well's or an icon control's content, a
    /// ControlButtonContentInfo.
    public static let content: UInt32 = 0x636F_6E74
    /// kControlPictureHandleTag: a picture control's picture, a handle.
    public static let pictureHandle: UInt32 = 0x7069_6368
    /// kControlImageWellTransformTag: an image well's icon transform, an
    /// SInt16.
    public static let imageWellTransform: UInt32 = 0x7472_616E
    /// kControlBevelButtonTextAlignTag, an SInt16.
    public static let bevelTextAlignment: UInt32 = 0x7461_6C69
    /// kControlBevelButtonTextOffsetTag, an SInt16.
    public static let bevelTextOffset: UInt32 = 0x746F_6666
    /// kControlBevelButtonGraphicAlignTag, an SInt16.
    public static let bevelGraphicAlignment: UInt32 = 0x6761_6C69
    /// kControlBevelButtonGraphicOffsetTag, a Point.
    public static let bevelGraphicOffset: UInt32 = 0x676F_6666
    /// kControlBevelButtonTextPlaceTag, an SInt16.
    public static let bevelTextPlacement: UInt32 = 0x7470_6C63
    /// kControlBevelButtonMenuValueTag: the menu's chosen item, an SInt16.
    public static let bevelMenuValue: UInt32 = 0x6D76_616C
    /// kControlIconTransformTag: an icon control's transform, an SInt16.
    public static let iconTransform: UInt32 = 0x7472_666D
    /// kControlIconAlignmentTag: an icon control's alignment, an SInt16.
    public static let iconAlignment: UInt32 = 0x616C_676E
    /// kControlSizeTag: a control's size, a ControlSize; a round button's
    /// is normal (0) or large (2).
    public static let size: UInt32 = 0x7369_7A65
    /// kControlSizeLarge.
    public static let largeSize: Int16 = 2

    /// How a tag's data is kept for a kind: as bytes of any size, as one
    /// pointer, as a setting of a fixed size, or not at all.
    public enum Shape: Equatable {
        case bytes
        case pointer
        case fixed(size: Int)
        case unsupported
    }

    /// Whether a kind has any data tag here.
    public static func hasTags(_ kind: ControlKind?) -> Bool {
        if hasFontStyle(kind) { return true }
        switch kind {
        case .staticText, .userPane, .littleArrows, .progressBar, .disclosureTriangle, .imageWell, .picture, .icon,
             .bevelButton, .popUpMenu, .popUpGroupBox, .roundButton, .editText, .clock, .scrollingText, .listBox, .comboBox,
             .searchField, .imageView, .dataBrowser, .textView:
            return true
        default:
            return false
        }
    }

    public static func shape(of tag: UInt32, for kind: ControlKind?) -> Shape {
        if tag == fontStyle { return hasFontStyle(kind) ? .fixed(size: ControlFontStyle.recordSize) : .unsupported }
        switch kind {
        case .staticText:
            if tag == text { return .bytes }
            if tag == cfString { return .pointer }
        case .editText(let isPassword):
            return EditTextTag.shape(of: tag, isPassword: isPassword)
        case .comboBox:
            return ComboBoxTag.shape(of: tag)
        case .searchField:
            return tag == EditTextTag.locked || tag == EditTextTag.singleLine ? .unsupported : EditTextTag.shape(of: tag, isPassword: false)
        case .imageView:
            // kHIImageViewImageTag
            if tag == 0x696D_6167 { return .pointer }
        case .dataBrowser:
            return DataBrowserTag.shape(of: tag)
        case .textView:
            return TextViewTag.shape(of: tag)
        case .userPane:
            if UserPane.supports(tag) { return .pointer }
        case .littleArrows:
            if tag == increment { return .fixed(size: 4) }
        case .progressBar:
            if tag == indeterminate { return .fixed(size: 1) }
        case .disclosureTriangle:
            if tag == lastValue { return .fixed(size: 2) }
        case .imageWell:
            if tag == content { return .fixed(size: ControlContent.size) }
            if tag == imageWellTransform { return .fixed(size: 2) }
        case .picture:
            if tag == pictureHandle { return .fixed(size: MemoryLayout<UInt>.size) }
        case .bevelButton:
            if tag == content { return .fixed(size: ControlContent.size) }
            if tag == bevelGraphicOffset { return .fixed(size: 4) }
            if [imageWellTransform, bevelTextAlignment, bevelTextOffset, bevelGraphicAlignment, bevelTextPlacement,
                bevelMenuValue].contains(tag) { return .fixed(size: 2) }
        case .icon:
            if tag == content { return .fixed(size: ControlContent.size) }
            if tag == iconTransform || tag == iconAlignment { return .fixed(size: 2) }
        case .roundButton:
            if tag == content { return .fixed(size: ControlContent.size) }
            if tag == size { return .fixed(size: 2) }
        case .listBox:
            return ListBoxTag.shape(of: tag)
        case .scrollingText:
            return ScrollingTextTag.shape(of: tag)
        case .clock:
            return ClockTag.shape(of: tag)
        case .popUpGroupBox:
            if tag == popupMenu { return .pointer }
        case .popUpMenu:
            if tag == popupMenu || tag == popupOwnedMenu { return .pointer }
            if tag == popupMenuID || tag == popupExtraHeight { return .fixed(size: 2) }
            if tag == popupCheckCurrent { return .fixed(size: 1) }
        default:
            break
        }
        return .unsupported
    }
}

public extension ControlModel {

    /// What a click does to a bevel button made with these behavior flags:
    /// kControlBehaviorToggles (0x0100), kControlBehaviorSticky (0x0200),
    /// or neither, a push button. Sticky wins if both are set, which is a
    /// guess.
    static func bevelBehavior(flags: UInt16) -> Control.BevelBehavior {
        if flags & 0x0200 != 0 { return .sticks }
        if flags & 0x0100 != 0 { return .toggles }
        return .pushes
    }
}

public extension ControlModel {

    /// GetControlFeatures: the features this library gives the control,
    /// as the kControl… feature bits. Embedding (1 << 1) for a control
    /// that holds others, data access (1 << 6) for a kind with data tags,
    /// live feedback (1 << 10) for a scroll bar or slider, radio behavior
    /// (1 << 11) for a radio button, focus (1 << 2) and focus on a click
    /// (1 << 8) for edit text, a clock that can be edited and a list box, a user pane's own that something here acts
    /// on, idle time (1 << 3) for a text box that scrolls itself and a text
    /// view, and get region (1 << 17) for all.
    /// A control of the program's definition has the features that says.
    var features: UInt32 {
        if let declared = custom?.viewFeatures { return declared | viewFeatures.rawValue }
        if let custom { return custom.features ?? 0 }
        var bits: UInt32 = 1 << 17 | paneFeatures
        if control.supportsEmbedding { bits |= 1 << 1 }
        if ControlDataTag.hasTags(control.kind) { bits |= 1 << 6 }
        if control.kind == .scrollBar || control.kind == .slider { bits |= 1 << 10 }
        if control.kind == .radioButton { bits |= 1 << 11 }
        if control.scrollsItself || isTextView { bits |= 1 << 3 }
        if control.isEditText || control.isEditableClock || control.isListBox || dataBrowser != nil || isTextView { bits |= 1 << 2 | 1 << 8 }
        return bits
    }

    /// GetControlRegion: the rectangle of a part. The structure (-1) and
    /// content (-2) meta parts are the whole control; so is a part the
    /// control's definition gives no rectangle for, when it is the part
    /// the control answers everywhere. Nil for a part the control hasn't.
    func rect(ofPart part: Int16) -> Rect? {
        if part == -1 || part == -2 { return control.bounds }
        guard part != 0 else { return nil }
        let asked = ControlPart(rawValue: part)
        if case .comboBox = control.kind {
            if asked == .comboBoxDisclosure { return control.comboBoxButton }
            return asked == .editText ? control.editBox : nil
        }
        if case .searchField = control.kind {
            switch asked {
            case .editText: return control.editBox
            case .searchFieldMenu where !control.searchIconBounds.isEmpty: return control.searchIconBounds
            case .searchFieldCancel where !control.searchCancelBounds.isEmpty: return control.searchCancelBounds
            default: return nil
            }
        }
        if control.isEditText { return asked == .editText ? control.bounds : nil }
        if control.isListBox { return asked == .listBox ? control.bounds : nil }
        if control.isScrollingText {
            return control.textScrollBar.flatMap {
                $0.definition.rect(of: asked, bounds: $0.bounds, kind: .scrollBar, value: $0.value, minimum: $0.minimum, maximum: $0.maximum)
            }
        }
        if isClock {
            if asked == .clock { return control.bounds }
            if let arrows = control.clockArrows, asked == .upButton || asked == .downButton {
                var half = arrows
                let middle = arrows.top &+ Int16(arrows.height / 2)
                if asked == .upButton { half.bottom = middle } else { half.top = middle }
                return half
            }
            return control.clockFields.first { $0.part == asked }?.rect
        }
        if case .popUpGroupBox = control.kind { return asked == .button ? Control.popUpGroupButton(in: control.bounds) : nil }
        if case .tabs = control.kind {
            return part >= 1 && Int(part) <= control.tabs.count ? control.tabRects[Int(part) - 1] : nil
        }
        if case .segmented = control.kind {
            return part >= 1 && Int(part) <= control.segments.count ? control.segmentRects[Int(part) - 1] : nil
        }
        if control.kind == .slider {
            let track = control.sliderTrack
            switch asked {
            case .thumb: return track.thumbRegion.bounds
            default: return nil
            }
        }
        if let kind = control.kind,
           let found = control.definition.rect(of: asked, bounds: control.bounds, kind: kind, value: control.value,
                                               minimum: control.minimum, maximum: control.maximum) {
            return found
        }
        return nil
    }
}

/// What a ControlButtonContentInfo names: a content type and, after it
/// with no padding (the record is packed to two bytes), either a resource
/// ID or a handle or reference the caller keeps.
public struct ControlContent: Equatable, Sendable {

    /// The record's size: the type and a pointer.
    public static let size = 2 + MemoryLayout<UInt>.size

    /// kControlContentPictRes.
    public static let pictureResource: Int16 = 3
    /// kControlContentPictHandle.
    public static let pictureHandleType: Int16 = 131

    public var type: Int16
    /// The resource ID for the resource types.
    public var resourceID: Int16
    /// The handle or reference for the others.
    public var address: UInt

    /// The record's bytes as they are in memory. Nil if there are too few.
    public init?(bytes: [UInt8]) {
        guard bytes.count >= Self.size else { return nil }
        (type, resourceID, address) = bytes.withUnsafeBytes {
            ($0.loadUnaligned(as: Int16.self), $0.loadUnaligned(fromByteOffset: 2, as: Int16.self),
             $0.loadUnaligned(fromByteOffset: 2, as: UInt.self))
        }
    }

    /// A record of a handle or a reference.
    public init(type: Int16, address: UInt) {
        self.init(bytes: withUnsafeBytes(of: type) { Array($0) } + withUnsafeBytes(of: address) { Array($0) })!
    }

    /// The record for a picture's handle.
    public static func bytes(pictureHandle address: UInt) -> [UInt8] {
        withUnsafeBytes(of: pictureHandleType) { Array($0) } + withUnsafeBytes(of: address) { Array($0) }
    }

    /// The record for no content: kControlContentTextOnly.
    public static var none: [UInt8] { [UInt8](repeating: 0, count: size) }

    /// Which picture the content is, if it is one.
    public enum PictureSource: Equatable, Sendable {
        case resource(Int16)
        case handle(UInt)
    }

    public var picture: PictureSource? {
        switch type {
        case Self.pictureResource: return .resource(resourceID)
        case Self.pictureHandleType: return address == 0 ? nil : .handle(address)
        default: return nil
        }
    }
}
