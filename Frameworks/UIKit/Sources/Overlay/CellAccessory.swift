// The Swift side of cell accessories: values over the Objective-C accessories that
// `UICellAccessory.swift` implements. Each options value holds a new accessory of its kind, so it
// starts from that kind's defaults; the factories copy it and set when it shows.
import Foundation

/// Copies an accessory before a change when another value shares it.
private func _uniqueAccessory<T: __UICellAccessory>(_ object: inout T) -> T {
  if !isKnownUniquelyReferenced(&object) { object = object.copy() as! T }
  return object
}

/// An accessory of a factory: a copy of the options' object, shown in a state.
private func _made(_ object: __UICellAccessory, _ displayed: UIKit.UICellAccessory.DisplayedState) -> UIKit.UICellAccessory {
  let made = object.copy() as! __UICellAccessory
  made.state = displayed._raw
  return UIKit.UICellAccessory(_object: made)
}

@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
public struct UICellAccessory {
  /// What a tap on an accessory runs.
  public typealias ActionHandler = () -> Swift.Void
  /// When an accessory shows.
  public enum DisplayedState {
    /// Whether or not the cell is editing.
    case always
    /// Only while the cell is editing.
    case whenEditing
    /// Only while the cell is not editing.
    case whenNotEditing
    /// Equal when the same case.
    public static func == (a: UIKit.UICellAccessory.DisplayedState, b: UIKit.UICellAccessory.DisplayedState) -> Swift.Bool {
      a._raw == b._raw
    }
    /// Hashes the case.
    public func hash(into hasher: inout Swift.Hasher) { hasher.combine(_raw) }
    var _raw: __UICellAccessoryDisplayedState {
      switch self {
      case .always: return .always
      case .whenEditing: return .whenEditing
      case .whenNotEditing: return .whenNotEditing
      }
    }
    init(_raw: __UICellAccessoryDisplayedState) {
      switch _raw {
      case .whenEditing: self = .whenEditing
      case .whenNotEditing: self = .whenNotEditing
      default: self = .always
      }
    }
  }
  /// The width kept for an accessory.
  public enum LayoutDimension {
    /// The accessory's own width.
    case actual
    /// The standard width, which lines up accessories across cells.
    case standard
    /// A width in points.
    case custom(CoreFoundation.CGFloat)
    var _width: CoreFoundation.CGFloat {
      switch self {
      case .actual: return 0
      case .standard: return __UICellAccessoryStandardDimension
      case .custom(let width): return width
      }
    }
    init(_width: CoreFoundation.CGFloat) {
      if _width == 0 { self = .actual } else if _width == __UICellAccessoryStandardDimension { self = .standard } else { self = .custom(_width) }
    }
  }
  var _object: __UICellAccessory
  init(_object: __UICellAccessory) { self._object = _object }
  /// How a disclosure indicator looks.
  public struct DisclosureIndicatorOptions {
    var _object: __UICellAccessoryDisclosureIndicator
    /// Whether the accessory is hidden while keeping its space.
    public var isHidden: Swift.Bool {
      get { _object.hiddenFlag }
      set { _uniqueAccessory(&_object).hiddenFlag = newValue }
    }
    /// The width kept for the accessory.
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension {
      get { LayoutDimension(_width: _object.width) }
      set { _uniqueAccessory(&_object).width = newValue._width }
    }
    /// The accessory's tint; nil for the cell's.
    public var tintColor: UIColor? {
      get { _object.tint }
      set { _uniqueAccessory(&_object).tint = newValue }
    }
    /// Options with the accessory's defaults, except where given.
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil) {
      _object = __UICellAccessoryDisclosureIndicator()
      if let isHidden { _object.hiddenFlag = isHidden }
      if let reservedLayoutWidth { _object.width = reservedLayoutWidth._width }
      _object.tint = tintColor
    }
  }
  /// A chevron that shows the cell leads somewhere.
  public static func disclosureIndicator(displayed: UIKit.UICellAccessory.DisplayedState = .always, options: UIKit.UICellAccessory.DisclosureIndicatorOptions = DisclosureIndicatorOptions()) -> UIKit.UICellAccessory {
    _made(options._object, displayed)
  }
  @available(iOS 15.4, tvOS 15.4, *)
  @available(watchOS, unavailable)
  /// How a detail button looks.
  public struct DetailOptions {
    var _object: __UICellAccessoryDetail
    /// Whether the accessory is hidden while keeping its space.
    public var isHidden: Swift.Bool {
      get { _object.hiddenFlag }
      set { _uniqueAccessory(&_object).hiddenFlag = newValue }
    }
    /// The width kept for the accessory.
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension {
      get { LayoutDimension(_width: _object.width) }
      set { _uniqueAccessory(&_object).width = newValue._width }
    }
    /// The accessory's tint; nil for the cell's.
    public var tintColor: UIColor? {
      get { _object.tint }
      set { _uniqueAccessory(&_object).tint = newValue }
    }
    /// Options with the accessory's defaults, except where given.
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil) {
      _object = __UICellAccessoryDetail()
      if let isHidden { _object.hiddenFlag = isHidden }
      if let reservedLayoutWidth { _object.width = reservedLayoutWidth._width }
      _object.tint = tintColor
    }
  }
  /// A button that shows details of the cell's item.
  @available(iOS 15.4, tvOS 15.4, *)
  @available(watchOS, unavailable)
  public static func detail(displayed: UIKit.UICellAccessory.DisplayedState = .always, options: UIKit.UICellAccessory.DetailOptions = DetailOptions(), actionHandler: UIKit.UICellAccessory.ActionHandler? = nil) -> UIKit.UICellAccessory {
    let made = _made(options._object, displayed)
    (made._object as! __UICellAccessoryDetail).handler = actionHandler
    return made
  }
  /// How a checkmark looks.
  public struct CheckmarkOptions {
    var _object: __UICellAccessoryCheckmark
    /// Whether the accessory is hidden while keeping its space.
    public var isHidden: Swift.Bool {
      get { _object.hiddenFlag }
      set { _uniqueAccessory(&_object).hiddenFlag = newValue }
    }
    /// The width kept for the accessory.
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension {
      get { LayoutDimension(_width: _object.width) }
      set { _uniqueAccessory(&_object).width = newValue._width }
    }
    /// The accessory's tint; nil for the cell's.
    public var tintColor: UIColor? {
      get { _object.tint }
      set { _uniqueAccessory(&_object).tint = newValue }
    }
    /// Options with the accessory's defaults, except where given.
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil) {
      _object = __UICellAccessoryCheckmark()
      if let isHidden { _object.hiddenFlag = isHidden }
      if let reservedLayoutWidth { _object.width = reservedLayoutWidth._width }
      _object.tint = tintColor
    }
  }
  /// A checkmark.
  public static func checkmark(displayed: UIKit.UICellAccessory.DisplayedState = .always, options: UIKit.UICellAccessory.CheckmarkOptions = CheckmarkOptions()) -> UIKit.UICellAccessory {
    _made(options._object, displayed)
  }
  /// How a delete button looks.
  public struct DeleteOptions {
    var _object: __UICellAccessoryDelete
    /// Whether the accessory is hidden while keeping its space.
    public var isHidden: Swift.Bool {
      get { _object.hiddenFlag }
      set { _uniqueAccessory(&_object).hiddenFlag = newValue }
    }
    /// The width kept for the accessory.
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension {
      get { LayoutDimension(_width: _object.width) }
      set { _uniqueAccessory(&_object).width = newValue._width }
    }
    /// The accessory's tint; nil for the cell's.
    public var tintColor: UIColor? {
      get { _object.tint }
      set { _uniqueAccessory(&_object).tint = newValue }
    }
    /// The accessory's background; nil for the standard one.
    public var backgroundColor: UIColor? {
      get { _object.background }
      set { _uniqueAccessory(&_object).background = newValue }
    }
    /// Options with the accessory's defaults, except where given.
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil, backgroundColor: UIColor? = nil) {
      _object = __UICellAccessoryDelete()
      if let isHidden { _object.hiddenFlag = isHidden }
      if let reservedLayoutWidth { _object.width = reservedLayoutWidth._width }
      _object.tint = tintColor
      _object.background = backgroundColor
    }
  }
  /// A button that deletes the cell's item, shown while editing.
  public static func delete(displayed: UIKit.UICellAccessory.DisplayedState = .whenEditing, options: UIKit.UICellAccessory.DeleteOptions = DeleteOptions(), actionHandler: UIKit.UICellAccessory.ActionHandler? = nil) -> UIKit.UICellAccessory {
    let made = _made(options._object, displayed)
    (made._object as! __UICellAccessoryDelete).handler = actionHandler
    return made
  }
  /// How an insert button looks.
  public struct InsertOptions {
    var _object: __UICellAccessoryInsert
    /// Whether the accessory is hidden while keeping its space.
    public var isHidden: Swift.Bool {
      get { _object.hiddenFlag }
      set { _uniqueAccessory(&_object).hiddenFlag = newValue }
    }
    /// The width kept for the accessory.
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension {
      get { LayoutDimension(_width: _object.width) }
      set { _uniqueAccessory(&_object).width = newValue._width }
    }
    /// The accessory's tint; nil for the cell's.
    public var tintColor: UIColor? {
      get { _object.tint }
      set { _uniqueAccessory(&_object).tint = newValue }
    }
    /// The accessory's background; nil for the standard one.
    public var backgroundColor: UIColor? {
      get { _object.background }
      set { _uniqueAccessory(&_object).background = newValue }
    }
    /// Options with the accessory's defaults, except where given.
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil, backgroundColor: UIColor? = nil) {
      _object = __UICellAccessoryInsert()
      if let isHidden { _object.hiddenFlag = isHidden }
      if let reservedLayoutWidth { _object.width = reservedLayoutWidth._width }
      _object.tint = tintColor
      _object.background = backgroundColor
    }
  }
  /// A button that inserts an item, shown while editing.
  public static func insert(displayed: UIKit.UICellAccessory.DisplayedState = .whenEditing, options: UIKit.UICellAccessory.InsertOptions = InsertOptions(), actionHandler: UIKit.UICellAccessory.ActionHandler? = nil) -> UIKit.UICellAccessory {
    let made = _made(options._object, displayed)
    (made._object as! __UICellAccessoryInsert).handler = actionHandler
    return made
  }
  /// How a reorder handle looks.
  public struct ReorderOptions {
    var _object: __UICellAccessoryReorder
    /// Whether the accessory is hidden while keeping its space.
    public var isHidden: Swift.Bool {
      get { _object.hiddenFlag }
      set { _uniqueAccessory(&_object).hiddenFlag = newValue }
    }
    /// The width kept for the accessory.
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension {
      get { LayoutDimension(_width: _object.width) }
      set { _uniqueAccessory(&_object).width = newValue._width }
    }
    /// The accessory's tint; nil for the cell's.
    public var tintColor: UIColor? {
      get { _object.tint }
      set { _uniqueAccessory(&_object).tint = newValue }
    }
    /// Whether a line separates the handle from the cell's content.
    public var showsVerticalSeparator: Swift.Bool {
      get { _object.separator }
      set { _uniqueAccessory(&_object).separator = newValue }
    }
    /// Options with the accessory's defaults, except where given.
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil, showsVerticalSeparator: Swift.Bool? = nil) {
      _object = __UICellAccessoryReorder()
      if let isHidden { _object.hiddenFlag = isHidden }
      if let reservedLayoutWidth { _object.width = reservedLayoutWidth._width }
      _object.tint = tintColor
      if let showsVerticalSeparator { _object.separator = showsVerticalSeparator }
    }
  }
  /// A handle that moves the cell, shown while editing.
  public static func reorder(displayed: UIKit.UICellAccessory.DisplayedState = .whenEditing, options: UIKit.UICellAccessory.ReorderOptions = ReorderOptions()) -> UIKit.UICellAccessory {
    _made(options._object, displayed)
  }
  /// How a selection circle looks.
  public struct MultiselectOptions {
    var _object: __UICellAccessoryMultiselect
    /// Whether the accessory is hidden while keeping its space.
    public var isHidden: Swift.Bool {
      get { _object.hiddenFlag }
      set { _uniqueAccessory(&_object).hiddenFlag = newValue }
    }
    /// The width kept for the accessory.
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension {
      get { LayoutDimension(_width: _object.width) }
      set { _uniqueAccessory(&_object).width = newValue._width }
    }
    /// The accessory's tint; nil for the cell's.
    public var tintColor: UIColor? {
      get { _object.tint }
      set { _uniqueAccessory(&_object).tint = newValue }
    }
    /// The accessory's background; nil for the standard one.
    public var backgroundColor: UIColor? {
      get { _object.background }
      set { _uniqueAccessory(&_object).background = newValue }
    }
    /// Options with the accessory's defaults, except where given.
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil, backgroundColor: UIColor? = nil) {
      _object = __UICellAccessoryMultiselect()
      if let isHidden { _object.hiddenFlag = isHidden }
      if let reservedLayoutWidth { _object.width = reservedLayoutWidth._width }
      _object.tint = tintColor
      _object.background = backgroundColor
    }
  }
  /// A circle that shows whether the cell is selected, shown while editing.
  public static func multiselect(displayed: UIKit.UICellAccessory.DisplayedState = .whenEditing, options: UIKit.UICellAccessory.MultiselectOptions = MultiselectOptions()) -> UIKit.UICellAccessory {
    _made(options._object, displayed)
  }
  /// How an outline disclosure looks and acts.
  public struct OutlineDisclosureOptions {
    /// How an outline disclosure acts.
    public enum Style {
      /// As a header in a section's header cell, otherwise as a cell.
      case automatic
      /// A tap anywhere on the cell expands or collapses it.
      case header
      /// Only a tap on the accessory does.
      case cell
      /// Equal when the same case.
      public static func == (a: UIKit.UICellAccessory.OutlineDisclosureOptions.Style, b: UIKit.UICellAccessory.OutlineDisclosureOptions.Style) -> Swift.Bool {
        a._raw == b._raw
      }
      /// Hashes the case.
      public func hash(into hasher: inout Swift.Hasher) { hasher.combine(_raw) }
      var _raw: __UICellAccessoryOutlineDisclosureStyle {
        switch self {
        case .automatic: return .automatic
        case .header: return .header
        case .cell: return .cell
        }
      }
      init(_raw: __UICellAccessoryOutlineDisclosureStyle) {
        switch _raw {
        case .header: self = .header
        case .cell: self = .cell
        default: self = .automatic
        }
      }
    }
    /// How the disclosure acts.
    public var style: UIKit.UICellAccessory.OutlineDisclosureOptions.Style {
      get { Style(_raw: _object.disclosureStyle) }
      set { _uniqueAccessory(&_object).disclosureStyle = newValue._raw }
    }
    var _object: __UICellAccessoryOutlineDisclosure
    /// Whether the accessory is hidden while keeping its space.
    public var isHidden: Swift.Bool {
      get { _object.hiddenFlag }
      set { _uniqueAccessory(&_object).hiddenFlag = newValue }
    }
    /// The width kept for the accessory.
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension {
      get { LayoutDimension(_width: _object.width) }
      set { _uniqueAccessory(&_object).width = newValue._width }
    }
    /// The accessory's tint; nil for the cell's.
    public var tintColor: UIColor? {
      get { _object.tint }
      set { _uniqueAccessory(&_object).tint = newValue }
    }
    /// Options with the accessory's defaults, except where given.
    public init(style: UIKit.UICellAccessory.OutlineDisclosureOptions.Style? = nil, isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil) {
      _object = __UICellAccessoryOutlineDisclosure()
      if let style { _object.disclosureStyle = style._raw }
      if let isHidden { _object.hiddenFlag = isHidden }
      if let reservedLayoutWidth { _object.width = reservedLayoutWidth._width }
      _object.tint = tintColor
    }
  }
  /// A chevron that expands or collapses the cell's children.
  public static func outlineDisclosure(displayed: UIKit.UICellAccessory.DisplayedState = .always, options: UIKit.UICellAccessory.OutlineDisclosureOptions = OutlineDisclosureOptions(), actionHandler: UIKit.UICellAccessory.ActionHandler? = nil) -> UIKit.UICellAccessory {
    let made = _made(options._object, displayed)
    (made._object as! __UICellAccessoryOutlineDisclosure).handler = actionHandler
    return made
  }
  /// What runs when a pop-up menu's chosen element changes.
  public typealias MenuSelectedElementDidChangeHandler = (UIMenu) -> Swift.Void
  @available(iOS 16.0, *)
  /// How a pop-up menu looks.
  public struct PopUpMenuOptions {
    var _object: __UICellAccessoryPopUpMenu
    /// Whether the accessory is hidden while keeping its space.
    public var isHidden: Swift.Bool {
      get { _object.hiddenFlag }
      set { _uniqueAccessory(&_object).hiddenFlag = newValue }
    }
    /// The width kept for the accessory.
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension {
      get { LayoutDimension(_width: _object.width) }
      set { _uniqueAccessory(&_object).width = newValue._width }
    }
    /// The accessory's tint; nil for the cell's.
    public var tintColor: UIColor? {
      get { _object.tint }
      set { _uniqueAccessory(&_object).tint = newValue }
    }
    /// Options with the accessory's defaults, except where given.
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil) {
      _object = __UICellAccessoryPopUpMenu(menu: UIMenu(_compatTitle: "", image: nil, identifier: nil, options: [], children: []))
      if let isHidden { _object.hiddenFlag = isHidden }
      if let reservedLayoutWidth { _object.width = reservedLayoutWidth._width }
      _object.tint = tintColor
    }
  }
  /// A pop-up menu of choices.
  @available(iOS 16.0, *)
  public static func popUpMenu(_ menu: UIMenu, displayed: UIKit.UICellAccessory.DisplayedState = .always, options: UIKit.UICellAccessory.PopUpMenuOptions = PopUpMenuOptions(), selectedElementDidChangeHandler: UIKit.UICellAccessory.MenuSelectedElementDidChangeHandler? = nil) -> UIKit.UICellAccessory {
    let made = __UICellAccessoryPopUpMenu(menu: menu)
    made.state = displayed._raw
    made.hiddenFlag = options._object.hiddenFlag
    made.width = options._object.width
    made.tint = options._object.tint
    made.changeHandler = selectedElementDidChangeHandler
    return UIKit.UICellAccessory(_object: made)
  }
  /// How a label looks.
  @available(iOS 16.0, *)
  public struct LabelOptions {
    var _object: __UICellAccessoryLabel
    /// Whether the accessory is hidden while keeping its space.
    public var isHidden: Swift.Bool {
      get { _object.hiddenFlag }
      set { _uniqueAccessory(&_object).hiddenFlag = newValue }
    }
    /// The width kept for the accessory.
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension {
      get { LayoutDimension(_width: _object.width) }
      set { _uniqueAccessory(&_object).width = newValue._width }
    }
    /// The accessory's tint; nil for the cell's.
    public var tintColor: UIColor? {
      get { _object.tint }
      set { _uniqueAccessory(&_object).tint = newValue }
    }
    /// The text's font; the body style by default.
    public var font: UIFont {
      get { _object.textFont }
      set { _uniqueAccessory(&_object).textFont = newValue }
    }
    /// Whether the font follows the content size category.
    public var adjustsFontForContentSizeCategory: Swift.Bool {
      get { _object.adjustsFont }
      set { _uniqueAccessory(&_object).adjustsFont = newValue }
    }
    /// Options with the label's defaults, except where given.
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil, font: UIFont? = nil, adjustsFontForContentSizeCategory: Swift.Bool? = nil) {
      _object = __UICellAccessoryLabel(text: "")
      if let isHidden { _object.hiddenFlag = isHidden }
      if let reservedLayoutWidth { _object.width = reservedLayoutWidth._width }
      _object.tint = tintColor
      if let font { _object.textFont = font }
      if let adjustsFontForContentSizeCategory { _object.adjustsFont = adjustsFontForContentSizeCategory }
    }
  }
  /// A line of text.
  public static func label(text: Swift.String, displayed: UIKit.UICellAccessory.DisplayedState = .always, options: UIKit.UICellAccessory.LabelOptions = LabelOptions()) -> UIKit.UICellAccessory {
    let made = __UICellAccessoryLabel(text: text)
    made.state = displayed._raw
    options._object._copyFields(to: made)
    made.hiddenFlag = options._object.hiddenFlag
    made.width = options._object.width
    made.tint = options._object.tint
    return UIKit.UICellAccessory(_object: made)
  }
  /// The edge a custom accessory goes at, when it shows, and where among the edge's accessories.
  public enum Placement {
    /// The index among the edge's other accessories.
    public typealias Position = (_ accessories: [UIKit.UICellAccessory]) -> Swift.Int
    /// Just before the first accessory of the same kind, or first of all when there is none.
    public static func position(before accessory: UIKit.UICellAccessory) -> UIKit.UICellAccessory.Placement.Position {
      let block = __UICellAccessoryPositionBeforeAccessoryOfClass(type(of: accessory._object))
      return { Int(block($0.map(\._object))) }
    }
    /// Just after the last accessory of the same kind, or last of all when there is none.
    public static func position(after accessory: UIKit.UICellAccessory) -> UIKit.UICellAccessory.Placement.Position {
      let block = __UICellAccessoryPositionAfterAccessoryOfClass(type(of: accessory._object))
      return { Int(block($0.map(\._object))) }
    }
    /// At the leading edge, last by default.
    case leading(displayed: UIKit.UICellAccessory.DisplayedState = .always, at: UIKit.UICellAccessory.Placement.Position = { $0.count })
    /// At the trailing edge, first by default.
    case trailing(displayed: UIKit.UICellAccessory.DisplayedState = .always, at: UIKit.UICellAccessory.Placement.Position = { _ in 0 })
  }
  /// A view of the caller's shown as an accessory.
  public struct CustomViewConfiguration {
    var _object: __UICellAccessoryCustomView
    /// The view.
    public var customView: UIView { _object.view }
    /// The edge, displayed state and position of the view.
    public var placement: UIKit.UICellAccessory.Placement {
      let position = _object.position!
      let at: UIKit.UICellAccessory.Placement.Position = { Int(position($0.map(\._object))) }
      let displayed = DisplayedState(_raw: _object.state)
      return _object.edge == .leading ? .leading(displayed: displayed, at: at) : .trailing(displayed: displayed, at: at)
    }
    /// Whether the accessory is hidden while keeping its space.
    public var isHidden: Swift.Bool {
      get { _object.hiddenFlag }
      set { _uniqueAccessory(&_object).hiddenFlag = newValue }
    }
    /// The width kept for the accessory.
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension {
      get { LayoutDimension(_width: _object.width) }
      set { _uniqueAccessory(&_object).width = newValue._width }
    }
    /// The accessory's tint; nil for the cell's.
    public var tintColor: UIColor? {
      get { _object.tint }
      set { _uniqueAccessory(&_object).tint = newValue }
    }
    /// Whether the view keeps its size instead of being sized by the cell.
    public var maintainsFixedSize: Swift.Bool {
      get { _object.fixedSize }
      set { _uniqueAccessory(&_object).fixedSize = newValue }
    }
    /// A configuration showing a view at a placement.
    public init(customView: UIView, placement: UIKit.UICellAccessory.Placement, isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil, maintainsFixedSize: Swift.Bool? = nil) {
      let edge: __UICellAccessoryPlacement
      let displayed: DisplayedState
      let at: UIKit.UICellAccessory.Placement.Position
      switch placement {
      case .leading(let state, let position): (edge, displayed, at) = (.leading, state, position)
      case .trailing(let state, let position): (edge, displayed, at) = (.trailing, state, position)
      }
      _object = __UICellAccessoryCustomView(customView: customView, placement: edge)
      _object.state = displayed._raw
      _object.chosenPosition = { UInt(max(0, at($0.map(UIKit.UICellAccessory.init(_object:))))) }
      if let isHidden { _object.hiddenFlag = isHidden }
      if let reservedLayoutWidth { _object.width = reservedLayoutWidth._width }
      _object.tint = tintColor
      if let maintainsFixedSize { _object.fixedSize = maintainsFixedSize }
    }
  }
  /// A view of the caller's.
  public static func customView(configuration: UIKit.UICellAccessory.CustomViewConfiguration) -> UIKit.UICellAccessory {
    UIKit.UICellAccessory(_object: configuration._object.copy() as! __UICellAccessory)
  }
  /// The kinds of accessory.
  public enum AccessoryType : Swift.Hashable {
    /// A disclosure indicator.
    case disclosureIndicator
    /// An outline disclosure.
    case outlineDisclosure
    /// A checkmark.
    case checkmark
    /// A delete button.
    case delete
    /// An insert button.
    case insert
    /// A reorder handle.
    case reorder
    /// A selection circle.
    case multiselect
    /// A label.
    case label
    /// A custom view, with the view.
    case customView(UIView)
    /// A detail button.
    @available(iOS 15.4, tvOS 15.4, *)
    @available(watchOS, unavailable)
    case detail
    /// A pop-up menu.
    @available(iOS 16.0, *)
    case popUpMenu
    var _index: Int {
      switch self {
      case .disclosureIndicator: return 0
      case .outlineDisclosure: return 1
      case .checkmark: return 2
      case .delete: return 3
      case .insert: return 4
      case .reorder: return 5
      case .multiselect: return 6
      case .label: return 7
      case .customView: return 8
      case .detail: return 9
      case .popUpMenu: return 10
      }
    }
    /// Equal when the same kind; custom views also need the same view.
    public static func == (lhs: UIKit.UICellAccessory.AccessoryType, rhs: UIKit.UICellAccessory.AccessoryType) -> Swift.Bool {
      if case .customView(let a) = lhs, case .customView(let b) = rhs { return a === b }
      return lhs._index == rhs._index
    }
    /// Hashes the kind, and a custom view's identity.
    public func hash(into hasher: inout Swift.Hasher) {
      hasher.combine(_index)
      if case .customView(let view) = self { hasher.combine(ObjectIdentifier(view)) }
    }
  }
  /// The accessory's kind.
  public var accessoryType: UIKit.UICellAccessory.AccessoryType {
    switch _object {
    case let custom as __UICellAccessoryCustomView: return .customView(custom.view)
    case is __UICellAccessoryOutlineDisclosure: return .outlineDisclosure
    case is __UICellAccessoryCheckmark: return .checkmark
    case is __UICellAccessoryDelete: return .delete
    case is __UICellAccessoryInsert: return .insert
    case is __UICellAccessoryReorder: return .reorder
    case is __UICellAccessoryMultiselect: return .multiselect
    case is __UICellAccessoryLabel: return .label
    case is __UICellAccessoryDetail: return .detail
    case is __UICellAccessoryPopUpMenu: return .popUpMenu
    default: return .disclosureIndicator
    }
  }
}
