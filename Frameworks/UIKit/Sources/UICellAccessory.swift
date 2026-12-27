import Foundation
import CoreGraphics

// Cell accessories are values: equal while their class and properties are, copied whole.
// The defaults (widths, displayed states, fonts, positions) were observed on Mac Catalyst 27.0
// and are pinned by runCellAccessoryTests.

@objc @implementation
extension __UICellAccessory {
    @nonobjc final var state: __UICellAccessoryDisplayedState
    @nonobjc final var hiddenFlag = false
    @nonobjc final var width: CGFloat
    @nonobjc final var tint: UIColor?

    /// An accessory shown always, with the class's own width.
    @objc override init() {
        state = Self._defaultState
        width = Self._defaultWidth
        super.init()
    }

    /// Reads the displayed state, hidden flag, width and tint.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        state = __UICellAccessoryDisplayedState(rawValue: coder.decodeInteger(forKey: "displayedState")) ?? Self._defaultState
        width = coder.containsValue(forKey: "reservedLayoutWidth") ? coder.decodeDouble(forKey: "reservedLayoutWidth") : Self._defaultWidth
        super.init()
        hiddenFlag = coder.decodeBool(forKey: "hidden")
        tint = coder.decodeObject(of: UIColor.self, forKey: "tintColor")
        _decodeFields(coder)
    }

    /// Writes the displayed state, hidden flag, width and tint, and then the class's own values.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(state.rawValue, forKey: "displayedState")
        coder.encode(hiddenFlag, forKey: "hidden")
        coder.encode(Double(width), forKey: "reservedLayoutWidth")
        coder.encode(tint, forKey: "tintColor")
        _encodeFields(coder)
    }

    /// Accessories can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// A copy of the same class with the same properties.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = _blankCopy()
        made.state = state
        made.hiddenFlag = hiddenFlag
        made.width = width
        made.tint = tint
        _copyFields(to: made)
        return made
    }

    /// Equal when of the same class with equal properties; handlers count only by whether they are set.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? __UICellAccessory, type(of: other) == type(of: self) else { return false }
        return other.state == state && other.hiddenFlag == hiddenFlag && other.width == width
            && __UICellAccessory._same(other.tint, tint) && _sameFields(as: other)
    }

    /// A hash that agrees with equality.
    @objc public override var hash: Int { ObjectIdentifier(type(of: self)).hashValue &+ state.rawValue }

    /// When the accessory shows.
    @objc var displayedState: __UICellAccessoryDisplayedState {
        get { state }
        set { state = newValue }
    }

    /// Whether the accessory is hidden while keeping its space.
    @objc(isHidden) final func hiddenGetter() -> Bool { hiddenFlag }
    /// Whether the accessory is hidden while keeping its space.
    @objc(hidden) var isHidden: Bool {
        get { hiddenFlag }
        set { hiddenFlag = newValue }
    }

    /// The width kept for the accessory.
    @objc var reservedLayoutWidth: CGFloat {
        get { width }
        set { width = newValue }
    }

    /// The accessory's tint; nil for the cell's.
    @objc var tintColor: UIColor? {
        get { tint }
        set { tint = newValue }
    }
}

extension __UICellAccessory {
    /// The state a new accessory of the class shows in.
    @objc class var _defaultState: __UICellAccessoryDisplayedState { .always }
    /// The width a new accessory of the class keeps: the standard dimension unless the class sizes itself.
    @objc class var _defaultWidth: CGFloat { __UICellAccessoryStandardDimension }
    /// A new accessory of the receiver's class, to copy into.
    @objc func _blankCopy() -> __UICellAccessory { (type(of: self) as NSObject.Type).init() as! __UICellAccessory }
    /// Copies the subclass's own properties.
    @objc func _copyFields(to copy: __UICellAccessory) {}
    /// Compares the subclass's own properties.
    @objc func _sameFields(as other: __UICellAccessory) -> Bool { true }
    /// Archives the subclass's own properties.
    @objc func _encodeFields(_ coder: NSCoder) {}
    /// Reads the subclass's own properties, those that are not set by its initializer.
    @objc func _decodeFields(_ coder: NSCoder) {}

    @nonobjc static func _same(_ a: NSObject?, _ b: NSObject?) -> Bool {
        a == nil ? b == nil : a!.isEqual(b)
    }
}

@objc @implementation
extension __UICellAccessoryDisclosureIndicator {
    /// It reads secure archives too.
    @objc public override class var supportsSecureCoding: Bool { true }

    /// The indicator sizes itself.
    @objc override class var _defaultWidth: CGFloat { 0 }
}

@objc @implementation
extension __UICellAccessoryDetail {
    /// It reads secure archives too.
    @objc public override class var supportsSecureCoding: Bool { true }

    @nonobjc final var handler: (() -> Void)?

    /// What a tap on the button runs.
    @objc var actionHandler: (() -> Void)? {
        get { handler }
        set { handler = newValue }
    }

    @objc override func _copyFields(to copy: __UICellAccessory) { (copy as! __UICellAccessoryDetail).handler = handler }
    @objc override func _sameFields(as other: __UICellAccessory) -> Bool {
        ((other as! __UICellAccessoryDetail).handler == nil) == (handler == nil)
    }
}

@objc @implementation
extension __UICellAccessoryCheckmark {
    /// It reads secure archives too.
    @objc public override class var supportsSecureCoding: Bool { true }
}

@objc @implementation
extension __UICellAccessoryDelete {
    /// It reads secure archives too.
    @objc public override class var supportsSecureCoding: Bool { true }

    @nonobjc final var background: UIColor?
    @nonobjc final var handler: (() -> Void)?

    /// The button's background; nil for the standard one.
    @objc var backgroundColor: UIColor? {
        get { background }
        set { background = newValue }
    }

    /// What a tap on the button runs.
    @objc var actionHandler: (() -> Void)? {
        get { handler }
        set { handler = newValue }
    }

    /// Shown while editing.
    @objc override class var _defaultState: __UICellAccessoryDisplayedState { .whenEditing }
    @objc override func _copyFields(to copy: __UICellAccessory) {
        let made = copy as! __UICellAccessoryDelete
        made.background = background
        made.handler = handler
    }
    @objc override func _sameFields(as other: __UICellAccessory) -> Bool {
        let other = other as! __UICellAccessoryDelete
        return __UICellAccessory._same(other.background, background) && (other.handler == nil) == (handler == nil)
    }
    @objc override func _encodeFields(_ coder: NSCoder) { coder.encode(background, forKey: "backgroundColor") }
    @objc override func _decodeFields(_ coder: NSCoder) { background = coder.decodeObject(of: UIColor.self, forKey: "backgroundColor") }
}

@objc @implementation
extension __UICellAccessoryInsert {
    /// It reads secure archives too.
    @objc public override class var supportsSecureCoding: Bool { true }

    @nonobjc final var background: UIColor?
    @nonobjc final var handler: (() -> Void)?

    /// The button's background; nil for the standard one.
    @objc var backgroundColor: UIColor? {
        get { background }
        set { background = newValue }
    }

    /// What a tap on the button runs.
    @objc var actionHandler: (() -> Void)? {
        get { handler }
        set { handler = newValue }
    }

    /// Shown while editing.
    @objc override class var _defaultState: __UICellAccessoryDisplayedState { .whenEditing }
    @objc override func _copyFields(to copy: __UICellAccessory) {
        let made = copy as! __UICellAccessoryInsert
        made.background = background
        made.handler = handler
    }
    @objc override func _sameFields(as other: __UICellAccessory) -> Bool {
        let other = other as! __UICellAccessoryInsert
        return __UICellAccessory._same(other.background, background) && (other.handler == nil) == (handler == nil)
    }
    @objc override func _encodeFields(_ coder: NSCoder) { coder.encode(background, forKey: "backgroundColor") }
    @objc override func _decodeFields(_ coder: NSCoder) { background = coder.decodeObject(of: UIColor.self, forKey: "backgroundColor") }
}

@objc @implementation
extension __UICellAccessoryReorder {
    /// It reads secure archives too.
    @objc public override class var supportsSecureCoding: Bool { true }

    @nonobjc final var separator = true

    /// Whether a line separates the handle from the cell's content.
    @objc var showsVerticalSeparator: Bool {
        get { separator }
        set { separator = newValue }
    }

    /// Shown while editing.
    @objc override class var _defaultState: __UICellAccessoryDisplayedState { .whenEditing }
    @objc override func _copyFields(to copy: __UICellAccessory) { (copy as! __UICellAccessoryReorder).separator = separator }
    @objc override func _sameFields(as other: __UICellAccessory) -> Bool { (other as! __UICellAccessoryReorder).separator == separator }
    @objc override func _encodeFields(_ coder: NSCoder) { coder.encode(separator, forKey: "showsVerticalSeparator") }
    @objc override func _decodeFields(_ coder: NSCoder) { separator = coder.decodeBool(forKey: "showsVerticalSeparator") }
}

@objc @implementation
extension __UICellAccessoryMultiselect {
    /// It reads secure archives too.
    @objc public override class var supportsSecureCoding: Bool { true }

    @nonobjc final var background: UIColor?

    /// The circle's background; nil for the standard one.
    @objc var backgroundColor: UIColor? {
        get { background }
        set { background = newValue }
    }

    /// Shown while editing.
    @objc override class var _defaultState: __UICellAccessoryDisplayedState { .whenEditing }
    @objc override func _copyFields(to copy: __UICellAccessory) { (copy as! __UICellAccessoryMultiselect).background = background }
    @objc override func _sameFields(as other: __UICellAccessory) -> Bool {
        __UICellAccessory._same((other as! __UICellAccessoryMultiselect).background, background)
    }
    @objc override func _encodeFields(_ coder: NSCoder) { coder.encode(background, forKey: "backgroundColor") }
    @objc override func _decodeFields(_ coder: NSCoder) { background = coder.decodeObject(of: UIColor.self, forKey: "backgroundColor") }
}

@objc @implementation
extension __UICellAccessoryOutlineDisclosure {
    /// It reads secure archives too.
    @objc public override class var supportsSecureCoding: Bool { true }

    @nonobjc final var disclosureStyle = __UICellAccessoryOutlineDisclosureStyle.automatic
    @nonobjc final var handler: (() -> Void)?

    /// How the disclosure acts.
    @objc var style: __UICellAccessoryOutlineDisclosureStyle {
        get { disclosureStyle }
        set { disclosureStyle = newValue }
    }

    /// What a tap runs in place of expanding or collapsing.
    @objc var actionHandler: (() -> Void)? {
        get { handler }
        set { handler = newValue }
    }

    /// The disclosure sizes itself.
    @objc override class var _defaultWidth: CGFloat { 0 }
    @objc override func _copyFields(to copy: __UICellAccessory) {
        let made = copy as! __UICellAccessoryOutlineDisclosure
        made.disclosureStyle = disclosureStyle
        made.handler = handler
    }
    @objc override func _sameFields(as other: __UICellAccessory) -> Bool {
        let other = other as! __UICellAccessoryOutlineDisclosure
        return other.disclosureStyle == disclosureStyle && (other.handler == nil) == (handler == nil)
    }
    @objc override func _encodeFields(_ coder: NSCoder) { coder.encode(disclosureStyle.rawValue, forKey: "style") }
    @objc override func _decodeFields(_ coder: NSCoder) {
        disclosureStyle = __UICellAccessoryOutlineDisclosureStyle(rawValue: coder.decodeInteger(forKey: "style")) ?? .automatic
    }
}

@objc @implementation
extension __UICellAccessoryPopUpMenu {
    /// It reads secure archives too.
    @objc public override class var supportsSecureCoding: Bool { true }

    /// The menu; nil in an accessory `init` made.
    @nonobjc final var shownMenu: UIMenu?
    @nonobjc final var changeHandler: ((UIMenu) -> Void)?

    /// An accessory showing a menu.
    @objc(initWithMenu:) init(menu: UIMenu) {
        shownMenu = menu
        super.init()
    }

    /// An accessory with an empty menu and the standard width.
    /// QUIRK: the width is the standard one, though one with a menu sizes itself, and an archive of the accessory gives
    /// nothing back; observed on Mac Catalyst 27.0, pinned by runMadeConfigurationTests.
    @objc override init() {
        super.init()
        width = __UICellAccessoryStandardDimension
    }

    /// Reads the accessory and its menu; an archive with no menu gives no accessory.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        shownMenu = coder.decodeObject(of: UIMenu.self, forKey: "menu")
        guard shownMenu != nil else { return nil }
    }

    /// The menu.
    @objc var menu: UIMenu { shownMenu ?? UIMenu(_compatTitle: "", image: nil, identifier: nil, options: [], children: []) }

    /// What runs when the chosen element changes.
    @objc var selectedElementDidChangeHandler: ((UIMenu) -> Void)? {
        get { changeHandler }
        set { changeHandler = newValue }
    }

    /// The menu sizes itself.
    @objc override class var _defaultWidth: CGFloat { 0 }
    @objc override func _blankCopy() -> __UICellAccessory {
        guard let shownMenu else { return __UICellAccessoryPopUpMenu() }
        return __UICellAccessoryPopUpMenu(menu: shownMenu)
    }
    @objc override func _copyFields(to copy: __UICellAccessory) { (copy as! __UICellAccessoryPopUpMenu).changeHandler = changeHandler }
    @objc override func _sameFields(as other: __UICellAccessory) -> Bool {
        let other = other as! __UICellAccessoryPopUpMenu
        return __UICellAccessory._same(other.shownMenu, shownMenu) && (other.changeHandler == nil) == (changeHandler == nil)
    }
    @objc override func _encodeFields(_ coder: NSCoder) { coder.encode(shownMenu, forKey: "menu") }
}

@objc @implementation
extension __UICellAccessoryLabel {
    /// It reads secure archives too.
    @objc public override class var supportsSecureCoding: Bool { true }

    /// The text and its font; nil in an accessory `init` made.
    @nonobjc final var shownText: String?
    @nonobjc final var textFont: UIFont? = UIFont.preferredFont(forTextStyle: .body)
    @nonobjc final var adjustsFont = true

    /// An accessory showing text in the body style.
    @objc(initWithText:) init(text: String) {
        shownText = text
        super.init()
    }

    /// An accessory with no text and the standard width.
    /// QUIRK: the width is the standard one, though one with a text sizes itself, the font does not follow the content
    /// size category, and an archive of the accessory gives nothing back; observed on Mac Catalyst 27.0, pinned by
    /// runMadeConfigurationTests.
    @objc override init() {
        super.init()
        textFont = nil
        adjustsFont = false
        width = __UICellAccessoryStandardDimension
    }

    /// Reads the accessory, its text and its font; an archive with no text gives no accessory.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        shownText = coder.decodeObject(of: NSString.self, forKey: "text") as String?
        guard shownText != nil else { return nil }
        if let font = coder.decodeObject(of: UIFont.self, forKey: "font") { textFont = font }
        if coder.containsValue(forKey: "adjustsFontForContentSizeCategory") {
            adjustsFont = coder.decodeBool(forKey: "adjustsFontForContentSizeCategory")
        }
    }

    /// The text.
    @objc var text: String { shownText ?? "" }

    /// The text's font.
    @objc var font: UIFont {
        get { textFont ?? UIFont.preferredFont(forTextStyle: .body) }
        set { textFont = newValue }
    }

    /// Whether the font follows the content size category.
    @objc var adjustsFontForContentSizeCategory: Bool {
        get { adjustsFont }
        set { adjustsFont = newValue }
    }

    /// The label sizes itself.
    @objc override class var _defaultWidth: CGFloat { 0 }
    @objc override func _blankCopy() -> __UICellAccessory {
        guard let shownText else { return __UICellAccessoryLabel() }
        return __UICellAccessoryLabel(text: shownText)
    }
    @objc override func _copyFields(to copy: __UICellAccessory) {
        let made = copy as! __UICellAccessoryLabel
        made.textFont = textFont
        made.adjustsFont = adjustsFont
    }
    @objc override func _sameFields(as other: __UICellAccessory) -> Bool {
        let other = other as! __UICellAccessoryLabel
        return other.shownText == shownText && __UICellAccessory._same(other.textFont, textFont) && other.adjustsFont == adjustsFont
    }
    @objc override func _encodeFields(_ coder: NSCoder) {
        coder.encode(shownText as NSString?, forKey: "text")
        coder.encode(textFont, forKey: "font")
        coder.encode(adjustsFont, forKey: "adjustsFontForContentSizeCategory")
    }
}

@objc @implementation
extension __UICellAccessoryCustomView {
    /// It reads secure archives too.
    @objc public override class var supportsSecureCoding: Bool { true }

    /// The view given; nil in an accessory `init` made.
    @nonobjc final var view: UIView?
    /// The empty view an accessory with none answers.
    @nonobjc final lazy var emptyView = UIView()
    @nonobjc final var edge: __UICellAccessoryPlacement
    @nonobjc final var fixedSize = false
    @nonobjc final var chosenPosition: __UICellAccessoryPosition?

    /// An accessory showing a view at an edge.
    @objc(initWithCustomView:placement:) init(customView: UIView, placement: __UICellAccessoryPlacement) {
        view = customView
        edge = placement
        super.init()
    }

    /// An accessory at the leading edge showing an empty view.
    /// QUIRK: an archive of the accessory gives nothing back; observed on Mac Catalyst 27.0, pinned by
    /// runMadeConfigurationTests. The system's accessory has no view and a cell it is given to raises; this one shows nothing.
    @objc override init() {
        edge = .leading
        super.init()
    }

    /// Reads the accessory and its view; an archive with no view gives no accessory.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        edge = __UICellAccessoryPlacement(rawValue: coder.decodeInteger(forKey: "placement")) ?? .leading
        super.init(coder: coder)
        view = coder.decodeObject(of: UIView.self, forKey: "customView")
        guard view != nil else { return nil }
        fixedSize = coder.decodeBool(forKey: "maintainsFixedSize")
    }

    /// The view.
    @objc var customView: UIView { view ?? emptyView }

    /// The edge the view is placed at.
    @objc var placement: __UICellAccessoryPlacement { edge }

    /// Whether the view keeps its size.
    @objc var maintainsFixedSize: Bool {
        get { fixedSize }
        set { fixedSize = newValue }
    }

    /// Where among the edge's accessories the view goes: last at the leading edge and first at
    /// the trailing edge unless set.
    @objc var position: __UICellAccessoryPosition! {
        get {
            if let chosenPosition { return chosenPosition }
            return edge == .leading ? { UInt($0.count) } : { _ in 0 }
        }
        set { chosenPosition = newValue }
    }

    @objc override func _blankCopy() -> __UICellAccessory {
        guard let view else { return __UICellAccessoryCustomView() }
        return __UICellAccessoryCustomView(customView: view, placement: edge)
    }
    @objc override func _copyFields(to copy: __UICellAccessory) {
        let made = copy as! __UICellAccessoryCustomView
        made.fixedSize = fixedSize
        made.chosenPosition = chosenPosition
    }
    @objc override func _sameFields(as other: __UICellAccessory) -> Bool {
        let other = other as! __UICellAccessoryCustomView
        return other.view === view && other.edge == edge && other.fixedSize == fixedSize
            && (other.chosenPosition == nil) == (chosenPosition == nil)
    }
    @objc override func _encodeFields(_ coder: NSCoder) {
        coder.encode(view, forKey: "customView")
        coder.encode(edge.rawValue, forKey: "placement")
        coder.encode(fixedSize, forKey: "maintainsFixedSize")
    }
}
