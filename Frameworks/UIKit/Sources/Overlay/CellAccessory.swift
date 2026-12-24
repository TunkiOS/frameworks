// The Swift side of cell accessories: values over the Objective-C accessories that
// `UICellAccessory.swift` implements. Each options value stores its settings as plain fields,
// starting from the defaults of a new accessory of its kind; the factories make a new accessory
// from them and set when it shows.
//
// The stored fields, their order and the private ones are what reflection shows: `print`, `dump`
// and `Mirror` list them, so they follow what those print for the system's values.
import Foundation

/// Sets the settings every kind shares on a new accessory and wraps it, shown in a state.
private func _made(
  _ object: __UICellAccessory, _ displayed: UIKit.UICellAccessory.DisplayedState,
  isHidden: Swift.Bool, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension, tintColor: UIColor?
) -> UIKit.UICellAccessory {
  object.state = displayed._raw
  object.hiddenFlag = isHidden
  object.width = reservedLayoutWidth._width
  object.tint = tintColor
  return UIKit.UICellAccessory(_object: object)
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
  /// How an accessory's symbol takes on the tint. Only the automatic treatment is reachable
  /// through the public API, so it is the only case.
  enum _MonochromaticTreatment {
    /// The treatment the accessory picks itself.
    case automatic
  }
  /// The accessory's kind.
  public let accessoryType: UIKit.UICellAccessory.AccessoryType
  // QUIRK: an accessory reflects two stored fields, `accessoryType` and then `_impl`, the
  // Objective-C accessory; observed with Mirror(reflecting:), print and dump on
  // `UICellAccessory.checkmark()` and others on Mac Catalyst 27.0, pinned by
  // runCellAccessoryReflectionTests.
  let _impl: __UICellAccessory
  /// The Objective-C accessory.
  var _object: __UICellAccessory { _impl }
  init(_object: __UICellAccessory) {
    accessoryType = Self._accessoryType(of: _object)
    _impl = _object
  }
  /// How a disclosure indicator looks.
  public struct DisclosureIndicatorOptions {
    /// Whether the accessory is hidden while keeping its space.
    public var isHidden: Swift.Bool
    /// The width kept for the accessory.
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension
    /// The accessory's tint; nil for the cell's.
    public var tintColor: UIColor?
    // QUIRK: the options reflect a private `_monochromaticTreatment` field, `.automatic`, after the
    // public ones; observed with Mirror(reflecting:) and print on Mac Catalyst 27.0, pinned by
    // runCellAccessoryReflectionTests.
    var _monochromaticTreatment = _MonochromaticTreatment.automatic
    /// Options with the accessory's defaults, except where given.
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil) {
      let fresh = __UICellAccessoryDisclosureIndicator()
      self.isHidden = isHidden ?? fresh.hiddenFlag
      self.reservedLayoutWidth = reservedLayoutWidth ?? LayoutDimension(_width: fresh.width)
      self.tintColor = tintColor
    }
  }
  /// A chevron that shows the cell leads somewhere.
  public static func disclosureIndicator(displayed: UIKit.UICellAccessory.DisplayedState = .always, options: UIKit.UICellAccessory.DisclosureIndicatorOptions = DisclosureIndicatorOptions()) -> UIKit.UICellAccessory {
    _made(__UICellAccessoryDisclosureIndicator(), displayed, isHidden: options.isHidden, reservedLayoutWidth: options.reservedLayoutWidth, tintColor: options.tintColor)
  }
  @available(iOS 15.4, tvOS 15.4, *)
  @available(watchOS, unavailable)
  /// How a detail button looks.
  public struct DetailOptions {
    /// Whether the accessory is hidden while keeping its space.
    public var isHidden: Swift.Bool
    /// The width kept for the accessory.
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension
    /// The accessory's tint; nil for the cell's.
    public var tintColor: UIColor?
    // QUIRK: the options reflect a private `_monochromaticTreatment` field, `.automatic`, after the
    // public ones; observed with Mirror(reflecting:) and print on Mac Catalyst 27.0, pinned by
    // runCellAccessoryReflectionTests.
    var _monochromaticTreatment = _MonochromaticTreatment.automatic
    /// Options with the accessory's defaults, except where given.
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil) {
      let fresh = __UICellAccessoryDetail()
      self.isHidden = isHidden ?? fresh.hiddenFlag
      self.reservedLayoutWidth = reservedLayoutWidth ?? LayoutDimension(_width: fresh.width)
      self.tintColor = tintColor
    }
  }
  /// A button that shows details of the cell's item.
  @available(iOS 15.4, tvOS 15.4, *)
  @available(watchOS, unavailable)
  public static func detail(displayed: UIKit.UICellAccessory.DisplayedState = .always, options: UIKit.UICellAccessory.DetailOptions = DetailOptions(), actionHandler: UIKit.UICellAccessory.ActionHandler? = nil) -> UIKit.UICellAccessory {
    let made = __UICellAccessoryDetail()
    made.handler = actionHandler
    return _made(made, displayed, isHidden: options.isHidden, reservedLayoutWidth: options.reservedLayoutWidth, tintColor: options.tintColor)
  }
  /// How a checkmark looks.
  public struct CheckmarkOptions {
    /// Whether the accessory is hidden while keeping its space.
    public var isHidden: Swift.Bool
    /// The width kept for the accessory.
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension
    /// The accessory's tint; nil for the cell's.
    public var tintColor: UIColor?
    // QUIRK: the options reflect a private `_monochromaticTreatment` field, `.automatic`, after the
    // public ones; observed with Mirror(reflecting:) and print on Mac Catalyst 27.0, pinned by
    // runCellAccessoryReflectionTests.
    var _monochromaticTreatment = _MonochromaticTreatment.automatic
    /// Options with the accessory's defaults, except where given.
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil) {
      let fresh = __UICellAccessoryCheckmark()
      self.isHidden = isHidden ?? fresh.hiddenFlag
      self.reservedLayoutWidth = reservedLayoutWidth ?? LayoutDimension(_width: fresh.width)
      self.tintColor = tintColor
    }
  }
  /// A checkmark.
  public static func checkmark(displayed: UIKit.UICellAccessory.DisplayedState = .always, options: UIKit.UICellAccessory.CheckmarkOptions = CheckmarkOptions()) -> UIKit.UICellAccessory {
    _made(__UICellAccessoryCheckmark(), displayed, isHidden: options.isHidden, reservedLayoutWidth: options.reservedLayoutWidth, tintColor: options.tintColor)
  }
  /// How a delete button looks.
  public struct DeleteOptions {
    /// Whether the accessory is hidden while keeping its space.
    public var isHidden: Swift.Bool
    /// The width kept for the accessory.
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension
    /// The accessory's tint; nil for the cell's.
    public var tintColor: UIColor?
    /// The accessory's background; nil for the standard one.
    public var backgroundColor: UIColor?
    // QUIRK: the options reflect a private `_monochromaticTreatment` field, `.automatic`, after the
    // public ones; observed with Mirror(reflecting:) and print on Mac Catalyst 27.0, pinned by
    // runCellAccessoryReflectionTests.
    var _monochromaticTreatment = _MonochromaticTreatment.automatic
    /// Options with the accessory's defaults, except where given.
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil, backgroundColor: UIColor? = nil) {
      let fresh = __UICellAccessoryDelete()
      self.isHidden = isHidden ?? fresh.hiddenFlag
      self.reservedLayoutWidth = reservedLayoutWidth ?? LayoutDimension(_width: fresh.width)
      self.tintColor = tintColor
      self.backgroundColor = backgroundColor
    }
  }
  /// A button that deletes the cell's item, shown while editing.
  public static func delete(displayed: UIKit.UICellAccessory.DisplayedState = .whenEditing, options: UIKit.UICellAccessory.DeleteOptions = DeleteOptions(), actionHandler: UIKit.UICellAccessory.ActionHandler? = nil) -> UIKit.UICellAccessory {
    let made = __UICellAccessoryDelete()
    made.background = options.backgroundColor
    made.handler = actionHandler
    return _made(made, displayed, isHidden: options.isHidden, reservedLayoutWidth: options.reservedLayoutWidth, tintColor: options.tintColor)
  }
  /// How an insert button looks.
  public struct InsertOptions {
    /// Whether the accessory is hidden while keeping its space.
    public var isHidden: Swift.Bool
    /// The width kept for the accessory.
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension
    /// The accessory's tint; nil for the cell's.
    public var tintColor: UIColor?
    /// The accessory's background; nil for the standard one.
    public var backgroundColor: UIColor?
    // QUIRK: the options reflect a private `_monochromaticTreatment` field, `.automatic`, after the
    // public ones; observed with Mirror(reflecting:) and print on Mac Catalyst 27.0, pinned by
    // runCellAccessoryReflectionTests.
    var _monochromaticTreatment = _MonochromaticTreatment.automatic
    /// Options with the accessory's defaults, except where given.
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil, backgroundColor: UIColor? = nil) {
      let fresh = __UICellAccessoryInsert()
      self.isHidden = isHidden ?? fresh.hiddenFlag
      self.reservedLayoutWidth = reservedLayoutWidth ?? LayoutDimension(_width: fresh.width)
      self.tintColor = tintColor
      self.backgroundColor = backgroundColor
    }
  }
  /// A button that inserts an item, shown while editing.
  public static func insert(displayed: UIKit.UICellAccessory.DisplayedState = .whenEditing, options: UIKit.UICellAccessory.InsertOptions = InsertOptions(), actionHandler: UIKit.UICellAccessory.ActionHandler? = nil) -> UIKit.UICellAccessory {
    let made = __UICellAccessoryInsert()
    made.background = options.backgroundColor
    made.handler = actionHandler
    return _made(made, displayed, isHidden: options.isHidden, reservedLayoutWidth: options.reservedLayoutWidth, tintColor: options.tintColor)
  }
  /// How a reorder handle looks.
  public struct ReorderOptions {
    /// Whether the accessory is hidden while keeping its space.
    public var isHidden: Swift.Bool
    /// The width kept for the accessory.
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension
    /// The accessory's tint; nil for the cell's.
    public var tintColor: UIColor?
    /// Whether a line separates the handle from the cell's content.
    public var showsVerticalSeparator: Swift.Bool
    // QUIRK: the options reflect a private `_monochromaticTreatment` field, `.automatic`, after the
    // public ones; observed with Mirror(reflecting:) and print on Mac Catalyst 27.0, pinned by
    // runCellAccessoryReflectionTests.
    var _monochromaticTreatment = _MonochromaticTreatment.automatic
    /// Options with the accessory's defaults, except where given.
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil, showsVerticalSeparator: Swift.Bool? = nil) {
      let fresh = __UICellAccessoryReorder()
      self.isHidden = isHidden ?? fresh.hiddenFlag
      self.reservedLayoutWidth = reservedLayoutWidth ?? LayoutDimension(_width: fresh.width)
      self.tintColor = tintColor
      self.showsVerticalSeparator = showsVerticalSeparator ?? fresh.separator
    }
  }
  /// A handle that moves the cell, shown while editing.
  public static func reorder(displayed: UIKit.UICellAccessory.DisplayedState = .whenEditing, options: UIKit.UICellAccessory.ReorderOptions = ReorderOptions()) -> UIKit.UICellAccessory {
    let made = __UICellAccessoryReorder()
    made.separator = options.showsVerticalSeparator
    return _made(made, displayed, isHidden: options.isHidden, reservedLayoutWidth: options.reservedLayoutWidth, tintColor: options.tintColor)
  }
  /// How a selection circle looks.
  public struct MultiselectOptions {
    /// Whether the accessory is hidden while keeping its space.
    public var isHidden: Swift.Bool
    /// The width kept for the accessory.
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension
    /// The accessory's tint; nil for the cell's.
    public var tintColor: UIColor?
    /// The accessory's background; nil for the standard one.
    public var backgroundColor: UIColor?
    // QUIRK: the options reflect a private `_monochromaticTreatment` field, `.automatic`, after the
    // public ones; observed with Mirror(reflecting:) and print on Mac Catalyst 27.0, pinned by
    // runCellAccessoryReflectionTests.
    var _monochromaticTreatment = _MonochromaticTreatment.automatic
    /// Options with the accessory's defaults, except where given.
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil, backgroundColor: UIColor? = nil) {
      let fresh = __UICellAccessoryMultiselect()
      self.isHidden = isHidden ?? fresh.hiddenFlag
      self.reservedLayoutWidth = reservedLayoutWidth ?? LayoutDimension(_width: fresh.width)
      self.tintColor = tintColor
      self.backgroundColor = backgroundColor
    }
  }
  /// A circle that shows whether the cell is selected, shown while editing.
  public static func multiselect(displayed: UIKit.UICellAccessory.DisplayedState = .whenEditing, options: UIKit.UICellAccessory.MultiselectOptions = MultiselectOptions()) -> UIKit.UICellAccessory {
    let made = __UICellAccessoryMultiselect()
    made.background = options.backgroundColor
    return _made(made, displayed, isHidden: options.isHidden, reservedLayoutWidth: options.reservedLayoutWidth, tintColor: options.tintColor)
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
    public var style: UIKit.UICellAccessory.OutlineDisclosureOptions.Style
    /// Whether the accessory is hidden while keeping its space.
    public var isHidden: Swift.Bool
    /// The width kept for the accessory.
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension
    /// The accessory's tint; nil for the cell's.
    public var tintColor: UIColor?
    /// Options with the accessory's defaults, except where given.
    // QUIRK: the options reflect a private `__customImage` field, nil, after `tintColor`; no public
    // API sets it. Observed with Mirror(reflecting:) and print on Mac Catalyst 27.0, pinned by
    // runCellAccessoryReflectionTests.
    var __customImage: UIImage? = nil
    // QUIRK: the options reflect a private `_monochromaticTreatment` field, `.automatic`, after the
    // public ones; observed with Mirror(reflecting:) and print on Mac Catalyst 27.0, pinned by
    // runCellAccessoryReflectionTests.
    var _monochromaticTreatment = _MonochromaticTreatment.automatic
    /// Options with the accessory's defaults, except where given.
    public init(style: UIKit.UICellAccessory.OutlineDisclosureOptions.Style? = nil, isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil) {
      let fresh = __UICellAccessoryOutlineDisclosure()
      self.style = style ?? Style(_raw: fresh.disclosureStyle)
      self.isHidden = isHidden ?? fresh.hiddenFlag
      self.reservedLayoutWidth = reservedLayoutWidth ?? LayoutDimension(_width: fresh.width)
      self.tintColor = tintColor
    }
  }
  /// A chevron that expands or collapses the cell's children.
  public static func outlineDisclosure(displayed: UIKit.UICellAccessory.DisplayedState = .always, options: UIKit.UICellAccessory.OutlineDisclosureOptions = OutlineDisclosureOptions(), actionHandler: UIKit.UICellAccessory.ActionHandler? = nil) -> UIKit.UICellAccessory {
    let made = __UICellAccessoryOutlineDisclosure()
    made.disclosureStyle = options.style._raw
    made.handler = actionHandler
    return _made(made, displayed, isHidden: options.isHidden, reservedLayoutWidth: options.reservedLayoutWidth, tintColor: options.tintColor)
  }
  /// What runs when a pop-up menu's chosen element changes.
  public typealias MenuSelectedElementDidChangeHandler = (UIMenu) -> Swift.Void
  @available(iOS 16.0, *)
  /// How a pop-up menu looks.
  public struct PopUpMenuOptions {
    /// Whether the accessory is hidden while keeping its space.
    public var isHidden: Swift.Bool
    /// The width kept for the accessory.
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension
    /// The accessory's tint; nil for the cell's.
    public var tintColor: UIColor?
    // QUIRK: the options reflect a private `_monochromaticTreatment` field, `.automatic`, after the
    // public ones; observed with Mirror(reflecting:) and print on Mac Catalyst 27.0, pinned by
    // runCellAccessoryReflectionTests.
    var _monochromaticTreatment = _MonochromaticTreatment.automatic
    /// Options with the accessory's defaults, except where given.
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil) {
      self.isHidden = isHidden ?? false
      self.reservedLayoutWidth = reservedLayoutWidth ?? LayoutDimension(_width: __UICellAccessoryPopUpMenu._defaultWidth)
      self.tintColor = tintColor
    }
  }
  /// A pop-up menu of choices.
  @available(iOS 16.0, *)
  public static func popUpMenu(_ menu: UIMenu, displayed: UIKit.UICellAccessory.DisplayedState = .always, options: UIKit.UICellAccessory.PopUpMenuOptions = PopUpMenuOptions(), selectedElementDidChangeHandler: UIKit.UICellAccessory.MenuSelectedElementDidChangeHandler? = nil) -> UIKit.UICellAccessory {
    let made = __UICellAccessoryPopUpMenu(menu: menu)
    made.changeHandler = selectedElementDidChangeHandler
    return _made(made, displayed, isHidden: options.isHidden, reservedLayoutWidth: options.reservedLayoutWidth, tintColor: options.tintColor)
  }
  /// How a label looks.
  @available(iOS 16.0, *)
  public struct LabelOptions {
    /// Whether the accessory is hidden while keeping its space.
    public var isHidden: Swift.Bool
    /// The width kept for the accessory.
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension
    /// The accessory's tint; nil for the cell's.
    public var tintColor: UIColor?
    // QUIRK: the options reflect a private `_backgroundColor` field, nil, between `tintColor` and
    // `font`; no public API sets it. Observed with Mirror(reflecting:) and print on Mac Catalyst
    // 27.0, pinned by runCellAccessoryReflectionTests.
    var _backgroundColor: UIColor? = nil
    /// The text's font; the body style by default.
    public var font: UIFont
    /// Whether the font follows the content size category.
    public var adjustsFontForContentSizeCategory: Swift.Bool
    // QUIRK: the options reflect a private `_monochromaticTreatment` field, `.automatic`, after the
    // public ones; observed with Mirror(reflecting:) and print on Mac Catalyst 27.0, pinned by
    // runCellAccessoryReflectionTests.
    var _monochromaticTreatment = _MonochromaticTreatment.automatic
    /// Options with the label's defaults, except where given.
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil, font: UIFont? = nil, adjustsFontForContentSizeCategory: Swift.Bool? = nil) {
      let fresh = __UICellAccessoryLabel(text: "")
      self.isHidden = isHidden ?? fresh.hiddenFlag
      self.reservedLayoutWidth = reservedLayoutWidth ?? LayoutDimension(_width: fresh.width)
      self.tintColor = tintColor
      self.font = font ?? fresh.textFont
      self.adjustsFontForContentSizeCategory = adjustsFontForContentSizeCategory ?? fresh.adjustsFont
    }
  }
  /// A line of text.
  public static func label(text: Swift.String, displayed: UIKit.UICellAccessory.DisplayedState = .always, options: UIKit.UICellAccessory.LabelOptions = LabelOptions()) -> UIKit.UICellAccessory {
    let made = __UICellAccessoryLabel(text: text)
    made.textFont = options.font
    made.adjustsFont = options.adjustsFontForContentSizeCategory
    return _made(made, displayed, isHidden: options.isHidden, reservedLayoutWidth: options.reservedLayoutWidth, tintColor: options.tintColor)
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
    /// The view.
    public let customView: UIView
    /// The edge, displayed state and position of the view.
    public let placement: UIKit.UICellAccessory.Placement
    /// Whether the accessory is hidden while keeping its space.
    public var isHidden: Swift.Bool
    /// The width kept for the accessory.
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension
    /// The accessory's tint; nil for the cell's.
    public var tintColor: UIColor?
    /// Whether the view keeps its size instead of being sized by the cell.
    public var maintainsFixedSize: Swift.Bool
    // QUIRK: the options reflect a private `_monochromaticTreatment` field, `.automatic`, after the
    // public ones; observed with Mirror(reflecting:) and print on Mac Catalyst 27.0, pinned by
    // runCellAccessoryReflectionTests.
    var _monochromaticTreatment = _MonochromaticTreatment.automatic
    /// A configuration showing a view at a placement.
    public init(customView: UIView, placement: UIKit.UICellAccessory.Placement, isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil, maintainsFixedSize: Swift.Bool? = nil) {
      let fresh = __UICellAccessoryCustomView(customView: customView, placement: .leading)
      self.customView = customView
      self.placement = placement
      self.isHidden = isHidden ?? fresh.hiddenFlag
      self.reservedLayoutWidth = reservedLayoutWidth ?? LayoutDimension(_width: fresh.width)
      self.tintColor = tintColor
      self.maintainsFixedSize = maintainsFixedSize ?? fresh.fixedSize
    }
  }
  /// A view of the caller's.
  public static func customView(configuration: UIKit.UICellAccessory.CustomViewConfiguration) -> UIKit.UICellAccessory {
    let edge: __UICellAccessoryPlacement
    let displayed: DisplayedState
    let at: UIKit.UICellAccessory.Placement.Position
    switch configuration.placement {
    case .leading(let state, let position): (edge, displayed, at) = (.leading, state, position)
    case .trailing(let state, let position): (edge, displayed, at) = (.trailing, state, position)
    }
    let made = __UICellAccessoryCustomView(customView: configuration.customView, placement: edge)
    made.chosenPosition = { UInt(max(0, at($0.map(UIKit.UICellAccessory.init(_object:))))) }
    made.fixedSize = configuration.maintainsFixedSize
    return _made(made, displayed, isHidden: configuration.isHidden, reservedLayoutWidth: configuration.reservedLayoutWidth, tintColor: configuration.tintColor)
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
  /// The kind of an Objective-C accessory.
  static func _accessoryType(of object: __UICellAccessory) -> UIKit.UICellAccessory.AccessoryType {
    switch object {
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
