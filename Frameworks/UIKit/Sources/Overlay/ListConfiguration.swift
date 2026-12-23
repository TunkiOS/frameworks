// The Swift side of list layouts: the list and separator configurations, values over the
// Objective-C configurations `UICollectionLayoutList.swift` implements, and the list sections
// and layouts made from them.
import Foundation

/// Copies a configuration before a change when another value shares it.
private func _uniqueList<T: NSObject & NSCopying>(_ object: inout T) -> T {
  if !isKnownUniquelyReferenced(&object) { object = object.copy() as! T }
  return object
}

@available(iOS 14.5, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
public struct UIListSeparatorConfiguration : Swift.Hashable {
  /// Whether a separator is shown.
  public enum Visibility : Swift.Hashable {
    /// As the list decides.
    case automatic
    /// Shown.
    case visible
    /// Hidden.
    case hidden
    /// Equal when the same case.
    public static func == (a: UIKit.UIListSeparatorConfiguration.Visibility, b: UIKit.UIListSeparatorConfiguration.Visibility) -> Swift.Bool {
      a._raw == b._raw
    }
    /// Hashes the case.
    public func hash(into hasher: inout Swift.Hasher) { hasher.combine(_raw) }
    var _raw: __UIListSeparatorVisibility {
      switch self {
      case .automatic: return .automatic
      case .visible: return .visible
      case .hidden: return .hidden
      }
    }
    init(_raw: __UIListSeparatorVisibility) {
      switch _raw {
      case .visible: self = .visible
      case .hidden: self = .hidden
      default: self = .automatic
      }
    }
  }
  var _object: __UIListSeparatorConfiguration
  init(_object: __UIListSeparatorConfiguration) { self._object = _object }
  /// Whether the separator above a row is shown.
  public var topSeparatorVisibility: UIKit.UIListSeparatorConfiguration.Visibility {
    get { Visibility(_raw: _object.topVisibility) }
    set { _uniqueList(&_object).topVisibility = newValue._raw }
  }
  /// Whether the separator below a row is shown.
  public var bottomSeparatorVisibility: UIKit.UIListSeparatorConfiguration.Visibility {
    get { Visibility(_raw: _object.bottomVisibility) }
    set { _uniqueList(&_object).bottomVisibility = newValue._raw }
  }
  /// Insets whose leading and trailing the list decides.
  public static var automaticInsets: NSDirectionalEdgeInsets { __UIListSeparatorAutomaticInsets }
  /// The insets of the separator above a row.
  public var topSeparatorInsets: NSDirectionalEdgeInsets {
    get { _object.topInsets }
    set { _uniqueList(&_object).topInsets = newValue }
  }
  /// The insets of the separator below a row.
  public var bottomSeparatorInsets: NSDirectionalEdgeInsets {
    get { _object.bottomInsets }
    set { _uniqueList(&_object).bottomInsets = newValue }
  }
  /// The separators' color.
  public var color: UIColor {
    get { _object.separatorColor }
    set { _uniqueList(&_object).separatorColor = newValue }
  }
  /// The separators' color while several rows are selected.
  public var multipleSelectionColor: UIColor {
    get { _object.selectionColor }
    set { _uniqueList(&_object).selectionColor = newValue }
  }
  /// An effect the separators are drawn with.
  @available(iOS 15.0, *)
  @available(watchOS, unavailable)
  @available(tvOS, unavailable)
  public var visualEffect: UIVisualEffect? {
    get { _object.effect }
    set { _uniqueList(&_object).effect = newValue }
  }
  /// Separators as a list of an appearance shows them.
  public init(listAppearance: UIKit.UICollectionLayoutListConfiguration.Appearance) {
    _object = __UIListSeparatorConfiguration(listAppearance: listAppearance._raw)
  }
  /// Equal when every value is.
  public static func == (a: UIKit.UIListSeparatorConfiguration, b: UIKit.UIListSeparatorConfiguration) -> Swift.Bool {
    a._object.isEqual(b._object)
  }
  /// Hashes as the Objective-C configuration does.
  public func hash(into hasher: inout Swift.Hasher) { hasher.combine(_object.hash) }
}
@available(iOS 14.5, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
extension UIKit.UIListSeparatorConfiguration : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  /// The visibilities, in a line.
  public var description: Swift.String {
    get { "<UIListSeparatorConfiguration: top = \(topSeparatorVisibility); bottom = \(bottomSeparatorVisibility)>" }
  }
  /// The same as the description.
  public var debugDescription: Swift.String {
    get { description }
  }
  /// A mirror with no children.
  public var customMirror: Swift.Mirror {
    get { Swift.Mirror(self, children: [Swift.Mirror.Child]()) }
  }
}
@available(iOS 14.5, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
extension UIKit.UIListSeparatorConfiguration : Swift._ObjectiveCBridgeable {
  /// A copy of the Objective-C configuration.
  @_semantics("convertToObjectiveC") public func _bridgeToObjectiveC() -> __UIListSeparatorConfiguration {
    _object.copy() as! __UIListSeparatorConfiguration
  }
  /// The value of an Objective-C configuration.
  public static func _forceBridgeFromObjectiveC(_ source: __UIListSeparatorConfiguration, result: inout UIKit.UIListSeparatorConfiguration?) {
    result = _unconditionallyBridgeFromObjectiveC(source)
  }
  /// The value of an Objective-C configuration; it always bridges.
  public static func _conditionallyBridgeFromObjectiveC(_ input: __UIListSeparatorConfiguration, result: inout UIKit.UIListSeparatorConfiguration?) -> Swift.Bool {
    result = _unconditionallyBridgeFromObjectiveC(input)
    return true
  }
  /// The value of an Objective-C configuration; a plain list's for nil.
  @_effects(readonly) public static func _unconditionallyBridgeFromObjectiveC(_ _configuration: __UIListSeparatorConfiguration?) -> UIKit.UIListSeparatorConfiguration {
    UIListSeparatorConfiguration(_object: (_configuration?.copy() as? __UIListSeparatorConfiguration)
                                   ?? __UIListSeparatorConfiguration(listAppearance: .plain))
  }
  @available(iOS 14.5, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  public typealias _ObjectiveCType = __UIListSeparatorConfiguration
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
public struct UICollectionLayoutListConfiguration {
  /// The look of a list.
  public enum Appearance {
    /// Rows from edge to edge.
    case plain
    /// Sections apart, on a grouped background.
    case grouped
    /// Grouped sections inset from the edges.
    @available(tvOS, unavailable)
    case insetGrouped
    /// A sidebar's rows.
    @available(tvOS, unavailable)
    case sidebar
    /// A sidebar's rows on a plain background.
    @available(tvOS, unavailable)
    case sidebarPlain
    /// Equal when the same case.
    public static func == (a: UIKit.UICollectionLayoutListConfiguration.Appearance, b: UIKit.UICollectionLayoutListConfiguration.Appearance) -> Swift.Bool {
      a._raw == b._raw
    }
    /// Hashes the case.
    public func hash(into hasher: inout Swift.Hasher) { hasher.combine(_raw) }
    var _raw: __UICollectionLayoutListAppearance {
      switch self {
      case .plain: return .plain
      case .grouped: return .grouped
      case .insetGrouped: return .insetGrouped
      case .sidebar: return .sidebar
      case .sidebarPlain: return .sidebarPlain
      }
    }
    init(_raw: __UICollectionLayoutListAppearance) {
      switch _raw {
      case .grouped: self = .grouped
      case .insetGrouped: self = .insetGrouped
      case .sidebar: self = .sidebar
      case .sidebarPlain: self = .sidebarPlain
      default: self = .plain
      }
    }
  }
  /// Where a list's section headers come from.
  public enum HeaderMode {
    /// No headers; supplementary views of the header kind; each section's first item.
    case none, supplementary, firstItemInSection
    /// Equal when the same case.
    public static func == (a: UIKit.UICollectionLayoutListConfiguration.HeaderMode, b: UIKit.UICollectionLayoutListConfiguration.HeaderMode) -> Swift.Bool {
      a._raw == b._raw
    }
    /// Hashes the case.
    public func hash(into hasher: inout Swift.Hasher) { hasher.combine(_raw) }
    var _raw: __UICollectionLayoutListHeaderMode {
      switch self {
      case .none: return .none
      case .supplementary: return .supplementary
      case .firstItemInSection: return .firstItemInSection
      }
    }
    init(_raw: __UICollectionLayoutListHeaderMode) {
      switch _raw {
      case .supplementary: self = .supplementary
      case .firstItemInSection: self = .firstItemInSection
      default: self = .none
      }
    }
  }
  /// Where a list's section footers come from.
  public enum FooterMode {
    /// No footers; supplementary views of the footer kind.
    case none, supplementary
    /// Equal when the same case.
    public static func == (a: UIKit.UICollectionLayoutListConfiguration.FooterMode, b: UIKit.UICollectionLayoutListConfiguration.FooterMode) -> Swift.Bool {
      a._raw == b._raw
    }
    /// Hashes the case.
    public func hash(into hasher: inout Swift.Hasher) { hasher.combine(_raw) }
    var _raw: __UICollectionLayoutListFooterMode {
      switch self {
      case .none: return .none
      case .supplementary: return .supplementary
      }
    }
  }
  /// A block giving the swipe actions of a row.
  @available(tvOS, unavailable)
  public typealias SwipeActionsConfigurationProvider = (_ indexPath: Foundation.IndexPath) -> UISwipeActionsConfiguration?
  /// A block giving a row's separators, from the section's.
  @available(iOS 14.5, *)
  @available(watchOS, unavailable)
  @available(tvOS, unavailable)
  public typealias ItemSeparatorHandler = (_ itemIndexPath: Foundation.IndexPath, _ sectionSeparatorConfiguration: UIKit.UIListSeparatorConfiguration) -> UIKit.UIListSeparatorConfiguration
  var _object: __UICollectionLayoutListConfiguration
  /// A configuration of an appearance: separators shown except in a sidebar, no headers or footers.
  public init(appearance: UIKit.UICollectionLayoutListConfiguration.Appearance) {
    _object = __UICollectionLayoutListConfiguration(appearance: appearance._raw)
  }
  /// The look of the list, fixed when the configuration is made.
  public var appearance: UIKit.UICollectionLayoutListConfiguration.Appearance {
    Appearance(_raw: _object.listAppearance)
  }
  /// Whether rows have separators.
  @available(tvOS, unavailable)
  public var showsSeparators: Swift.Bool {
    get { _object.separators }
    set { _uniqueList(&_object).separators = newValue }
  }
  /// How the separators look.
  @available(iOS 14.5, *)
  @available(watchOS, unavailable)
  @available(tvOS, unavailable)
  public var separatorConfiguration: UIKit.UIListSeparatorConfiguration {
    get { UIListSeparatorConfiguration(_object: _object.separatorStore) }
    set { _uniqueList(&_object).separatorStore = newValue._bridgeToObjectiveC() }
  }
  /// A block giving each row's separators.
  @available(iOS 14.5, *)
  @available(watchOS, unavailable)
  @available(tvOS, unavailable)
  public var itemSeparatorHandler: UIKit.UICollectionLayoutListConfiguration.ItemSeparatorHandler? {
    get {
      _object.separatorHandler.map { block in
        { path, section in UIListSeparatorConfiguration._unconditionallyBridgeFromObjectiveC(block(path, section._bridgeToObjectiveC())) }
      }
    }
    set {
      _uniqueList(&_object).separatorHandler = newValue.map { handler in
        { path, section in handler(path, UIListSeparatorConfiguration._unconditionallyBridgeFromObjectiveC(section))._bridgeToObjectiveC() }
      }
    }
  }
  /// The list's background; nil for the appearance's.
  public var backgroundColor: UIColor? {
    get { _object.background }
    set { _uniqueList(&_object).background = newValue }
  }
  /// A block giving the swipe actions at a row's leading edge.
  @available(tvOS, unavailable)
  public var leadingSwipeActionsConfigurationProvider: UIKit.UICollectionLayoutListConfiguration.SwipeActionsConfigurationProvider? {
    get { _object.leadingProvider.map { block in { block($0) } } }
    set { _uniqueList(&_object).leadingProvider = newValue.map { provider in { provider($0) } } }
  }
  /// A block giving the swipe actions at a row's trailing edge.
  @available(tvOS, unavailable)
  public var trailingSwipeActionsConfigurationProvider: UIKit.UICollectionLayoutListConfiguration.SwipeActionsConfigurationProvider? {
    get { _object.trailingProvider.map { block in { block($0) } } }
    set { _uniqueList(&_object).trailingProvider = newValue.map { provider in { provider($0) } } }
  }
  /// Where section headers come from.
  public var headerMode: UIKit.UICollectionLayoutListConfiguration.HeaderMode {
    get { HeaderMode(_raw: _object.headers) }
    set { _uniqueList(&_object).headers = newValue._raw }
  }
  /// Where section footers come from.
  public var footerMode: UIKit.UICollectionLayoutListConfiguration.FooterMode {
    get { _object.footers == .supplementary ? .supplementary : .none }
    set { _uniqueList(&_object).footers = newValue._raw }
  }
  /// The space above each header; nil for the appearance's.
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  public var headerTopPadding: CoreFoundation.CGFloat? {
    get { _object.topPadding < 0 ? nil : _object.topPadding }
    set { _uniqueList(&_object).topPadding = newValue ?? -1 }
  }
  /// The radius of the sections' corners; nil for the appearance's.
  // QUIRK: setting a negative radius clears it, so it reads back nil; zero, infinity and NaN
  // are kept. Observed on Mac Catalyst 27.0 by setting chosen values and reading them back;
  // pinned by runOverlayListConfigurationPrivateTests.
  public var _cornerRadius: CoreFoundation.CGFloat? {
    get { _object.cornerRadius == .greatestFiniteMagnitude ? nil : _object.cornerRadius }
    set {
      let radius = newValue.flatMap { $0 < 0 ? nil : $0 }
      _uniqueList(&_object).cornerRadius = radius ?? .greatestFiniteMagnitude
    }
  }
  /// Whether sections are spaced closer together; false at first.
  public var _hasCompactSectionSpacing: Swift.Bool {
    get { _object.compactSectionSpacing }
    set { _uniqueList(&_object).compactSectionSpacing = newValue }
  }
  /// A block called when a swipe on a row begins; nil at first.
  public var _willBeginSwipingHandler: (() -> Swift.Void)? {
    get { _object.willBeginSwiping }
    set { _uniqueList(&_object).willBeginSwiping = newValue }
  }
  /// A block called when a swipe on a row ends; nil at first.
  public var _didEndSwipingHandler: (() -> Swift.Void)? {
    get { _object.didEndSwiping }
    set { _uniqueList(&_object).didEndSwiping = newValue }
  }
}
@available(iOS 18.0, tvOS 18.0, visionOS 2.0, *)
@available(watchOS, unavailable)
extension UIKit.UICollectionLayoutListConfiguration {
  /// The parts of a list that size to their content across.
  public struct ContentHuggingElements : Swift.OptionSet {
    let _raw: Swift.Int
    /// The bits of the set.
    public var rawValue: Swift.Int { _raw }
    /// A set of the bits.
    public init(rawValue: Swift.Int) { _raw = rawValue }
    /// The section headers.
    public static var supplementaryHeader: UIKit.UICollectionLayoutListConfiguration.ContentHuggingElements { .init(rawValue: 1) }
    @available(iOS 18.0, tvOS 18.0, visionOS 2.0, *)
    @available(watchOS, unavailable)
    public typealias ArrayLiteralElement = UIKit.UICollectionLayoutListConfiguration.ContentHuggingElements
    @available(iOS 18.0, tvOS 18.0, visionOS 2.0, *)
    @available(watchOS, unavailable)
    public typealias Element = UIKit.UICollectionLayoutListConfiguration.ContentHuggingElements
    @available(iOS 18.0, tvOS 18.0, visionOS 2.0, *)
    @available(watchOS, unavailable)
    public typealias RawValue = Swift.Int
  }
  /// The parts that size to their content across; none at first.
  public var contentHuggingElements: UIKit.UICollectionLayoutListConfiguration.ContentHuggingElements {
    get { ContentHuggingElements(rawValue: Int(_object.hugging.rawValue)) }
    set { _uniqueList(&_object).hugging = __UICollectionLayoutListContentHuggingElements(rawValue: UInt(newValue.rawValue)) }
  }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UICollectionViewCompositionalLayout {
  /// A layout whose every section is a list section of the configuration.
  @_Concurrency.MainActor @preconcurrency public static func list(using configuration: UIKit.UICollectionLayoutListConfiguration) -> UICollectionViewCompositionalLayout {
    UICollectionViewCompositionalLayout(__listConfiguration: configuration._object)
  }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension NSCollectionLayoutSection {
  /// A section laid out as a list: full-width rows with the appearance's insets, headers and footers.
  @_Concurrency.MainActor @preconcurrency public static func list(using configuration: UIKit.UICollectionLayoutListConfiguration, layoutEnvironment: any NSCollectionLayoutEnvironment) -> NSCollectionLayoutSection {
    NSCollectionLayoutSection(__listConfiguration: configuration._object, layoutEnvironment: layoutEnvironment)
  }
}
