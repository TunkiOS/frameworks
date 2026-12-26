// The Swift side of cells' and header and footer views' configurations, list cells and list content
// views. The Objective-C side is `UICellConfiguration.swift`; both keep their values in the view's
// `ConfigurationRecord`.
import Foundation

@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UICollectionViewCell {
  /// The cell's state: its traits and whether it is selected, highlighted, focused or editing.
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @objc(_bridgedConfigurationState) @_Concurrency.MainActor @preconcurrency dynamic open var configurationState: UIKit.UICellConfigurationState {
    @objc get {
      var state = UICellConfigurationState(traitCollection: _stateTraits)
      state.isSelected = isSelected
      state.isHighlighted = isHighlighted
      state.isFocused = isFocused
      state.isEditing = collectionCell.editing
      state.isExpanded = (self as? UICollectionViewListCell)?.isExpanded ?? false
      state.cellDragState = [.none, .lifting, .dragging][collectionCell.dragState]
      return state
    }
  }
  /// Updates the content and background for a state and calls the handler; subclasses override it.
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @objc(_bridgedUpdateConfigurationUsingState:) @_Concurrency.MainActor @preconcurrency dynamic open func updateConfiguration(using state: UIKit.UICellConfigurationState) {
    __updateConfiguration(using: state._bridgeToObjectiveC())
  }
  /// A block that configures a cell for a state.
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  public typealias ConfigurationUpdateHandler = (_ cell: UICollectionViewCell, _ state: UIKit.UICellConfigurationState) -> Swift.Void
  /// A block called after each configuration update.
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var configurationUpdateHandler: UICollectionViewCell.ConfigurationUpdateHandler? {
    get { configurationRecord.handlerObject as? UICollectionViewCell.ConfigurationUpdateHandler }
    set {
      configurationRecord.handlerObject = newValue
      configurationRecord.handler = newValue.map { handler in
        { view, state, _ in handler(view as! UICollectionViewCell, state as! UICellConfigurationState) }
      }
      setNeedsUpdate()
    }
  }
  /// The content; setting it puts the view it makes in place of the content view.
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var contentConfiguration: (any UIKit.UIContentConfiguration)? {
    get { configurationRecord.content?.swiftValue }
    set { setContent(StoredContent.from(swift: newValue)) }
  }
  /// The background; setting it takes away the background view.
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var backgroundConfiguration: UIKit.UIBackgroundConfiguration? {
    get { configurationRecord.background }
    set {
      if newValue != nil { _dropBackgroundView() }
      setBackground(newValue)
    }
  }
  /// A clear background; a list cell's is a list cell background, as observed on Mac Catalyst 27.0.
  @available(iOS 16.0, tvOS 16.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func defaultBackgroundConfiguration() -> UIKit.UIBackgroundConfiguration {
    self is UICollectionViewListCell ? .listCell() : .clear()
  }
}

@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UICollectionViewListCell {
  /// The accessories, shown beside the content while the cell is in the state each is for.
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var accessories: [UIKit.UICellAccessory] {
    get { listCell.objcAccessories.map(UICellAccessory.init(_object:)) }
    set { __accessories = newValue.map(\._object) }
  }
  /// The list content for the cell's place: a cell's, a header's or a footer's, of a list or of a sidebar.
  ///
  /// QUIRK: a cell dequeued as a header or footer, or as a first item shown as one, starts from the header's or
  /// footer's content; observed on Mac Catalyst 27.0, pinned by runListAccessoryTests.
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func defaultContentConfiguration() -> UIKit.UIListContentConfiguration {
    let place = collectionCell.place
    switch place.part {
    case .row: return place.isInSidebar ? ._sidebar(subtitle: false)._named("Sidebar Cell") : .cell()
    case .header:
      if place.appearance == .sidebar { return ._sidebar(subtitle: false, header: true)._named("Sidebar Header") }
      return .header()
    case .footer: return .footer()
    }
  }
}

@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UITableViewCell {
  /// The cell's state: its traits and whether it is selected, highlighted, focused or editing.
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @objc(_bridgedConfigurationState) @_Concurrency.MainActor @preconcurrency dynamic open var configurationState: UIKit.UICellConfigurationState {
    @objc get {
      var state = UICellConfigurationState(traitCollection: _stateTraits)
      state.isSelected = isSelected
      state.isHighlighted = isHighlighted
      state.isFocused = isFocused
      state.isEditing = isEditing
      state.cellDragState = [.none, .lifting, .dragging][cell.dragState]
      return state
    }
  }
  /// Updates the content and background for a state and calls the handler; subclasses override it.
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @objc(_bridgedUpdateConfigurationUsingState:) @_Concurrency.MainActor @preconcurrency dynamic open func updateConfiguration(using state: UIKit.UICellConfigurationState) {
    __updateConfiguration(using: state._bridgeToObjectiveC())
  }
  /// A block that configures a cell for a state.
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  public typealias ConfigurationUpdateHandler = (_ cell: UITableViewCell, _ state: UIKit.UICellConfigurationState) -> Swift.Void
  /// A block called after each configuration update.
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var configurationUpdateHandler: UITableViewCell.ConfigurationUpdateHandler? {
    get { configurationRecord.handlerObject as? UITableViewCell.ConfigurationUpdateHandler }
    set {
      configurationRecord.handlerObject = newValue
      configurationRecord.handler = newValue.map { handler in
        { view, state, _ in handler(view as! UITableViewCell, state as! UICellConfigurationState) }
      }
      setNeedsUpdate()
    }
  }
  /// The content; setting it puts the view it makes in place of the content view and its labels.
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var contentConfiguration: (any UIKit.UIContentConfiguration)? {
    get { configurationRecord.content?.swiftValue }
    set { setTableContent(StoredContent.from(swift: newValue)) }
  }
  /// The list content of the cell's style: a value cell's for the value styles, a subtitle cell's for
  /// the subtitle style, else a cell's (the subtitle style observed on Mac Catalyst 27.0).
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func defaultContentConfiguration() -> UIKit.UIListContentConfiguration {
    switch cell.style {
    case .value1, .value2: return .valueCell()
    case .subtitle: return .subtitleCell()
    default: return .cell()
    }
  }
  /// The background; setting it takes away the background view.
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var backgroundConfiguration: UIKit.UIBackgroundConfiguration? {
    get { configurationRecord.background }
    set {
      if newValue != nil { _dropBackgroundView() }
      setBackground(newValue)
    }
  }
  /// A list cell background, as observed on Mac Catalyst 27.0.
  @available(iOS 16.0, tvOS 16.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func defaultBackgroundConfiguration() -> UIKit.UIBackgroundConfiguration { .listCell() }
}

@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UITableViewHeaderFooterView {
  /// The view's state: its traits.
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @objc(_bridgedConfigurationState) @_Concurrency.MainActor @preconcurrency dynamic open var configurationState: UIKit.UIViewConfigurationState {
    @objc get { UIViewConfigurationState(traitCollection: _stateTraits) }
  }
  /// Updates the content and background for a state and calls the handler; subclasses override it.
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @objc(_bridgedUpdateConfigurationUsingState:) @_Concurrency.MainActor @preconcurrency dynamic open func updateConfiguration(using state: UIKit.UIViewConfigurationState) {
    __updateConfiguration(using: state._bridgeToObjectiveC())
  }
  /// A block that configures a header or footer for a state.
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  public typealias ConfigurationUpdateHandler = (_ headerFooterView: UITableViewHeaderFooterView, _ state: UIKit.UIViewConfigurationState) -> Swift.Void
  /// A block called after each configuration update.
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var configurationUpdateHandler: UITableViewHeaderFooterView.ConfigurationUpdateHandler? {
    get { configurationRecord.handlerObject as? UITableViewHeaderFooterView.ConfigurationUpdateHandler }
    set {
      configurationRecord.handlerObject = newValue
      configurationRecord.handler = newValue.map { handler in
        { view, state, _ in handler(view as! UITableViewHeaderFooterView, state as! UIViewConfigurationState) }
      }
      setNeedsUpdate()
    }
  }
  /// The content; setting it puts the view it makes in place of the content view and its labels.
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var contentConfiguration: (any UIKit.UIContentConfiguration)? {
    get { configurationRecord.content?.swiftValue }
    set { setHeaderFooterContent(StoredContent.from(swift: newValue)) }
  }
  /// A header's list content, as observed on Mac Catalyst 27.0.
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func defaultContentConfiguration() -> UIKit.UIListContentConfiguration { .header() }
  /// The background; setting it takes away the background view.
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var backgroundConfiguration: UIKit.UIBackgroundConfiguration? {
    get { configurationRecord.background }
    set {
      if newValue != nil { _dropBackgroundView() }
      setBackground(newValue)
    }
  }
  /// A list header background, as observed on Mac Catalyst 27.0.
  @available(iOS 16.0, tvOS 16.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func defaultBackgroundConfiguration() -> UIKit.UIBackgroundConfiguration { .listHeader() }
}

@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIListContentView : UIKit.UIContentView {
  /// Whether the view can show a configuration: list content only.
  @available(iOS 16.0, tvOS 16.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor public func supports(_ configuration: any UIKit.UIContentConfiguration) -> Swift.Bool {
    configuration is UIListContentConfiguration
  }
  /// The content shown; a configuration that is not list content is ignored.
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor public var configuration: any UIKit.UIContentConfiguration {
    get { listContent.value }
    set {
      if let list = newValue as? UIListContentConfiguration { apply(list) }
    }
  }
  /// Makes a view showing list content.
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency convenience public init(configuration: UIKit.UIListContentConfiguration) {
    self.init(__configuration: __UIListContentConfiguration.make(configuration))
  }
}

@available(iOS 16.0, tvOS 16.0, *)
@available(watchOS, unavailable)
extension UIKit.UIContentView {
  /// Whether the view can show a configuration: by default, one of the same type as its own.
  @_Concurrency.MainActor public func supports(_ configuration: any UIKit.UIContentConfiguration) -> Swift.Bool {
    type(of: configuration) == type(of: self.configuration)
  }
}
