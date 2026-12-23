import Foundation
import ObjectiveC

// The Swift initializers of menus, actions and commands, over the
// Objective-C designated initializers, the context menu configuration's
// initializer, and the bar minimization value.

@available(iOS 13.0, *)
@available(watchOS, unavailable)
extension UIMenu {
  // Each initializer makes the menu from the title, image, identifier,
  // options and children, then sets the values the older ones lack.
  @available(iOS 13.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_disfavoredOverload @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", image: UIImage? = nil, identifier: UIMenu.Identifier? = nil, options: UIMenu.Options = [], children: [UIMenuElement] = []) {
    self.init(_compatTitle: title, image: image, identifier: identifier, options: options, children: children)
  }
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  @_disfavoredOverload @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", subtitle: Swift.String? = nil, image: UIImage? = nil, identifier: UIMenu.Identifier? = nil, options: UIMenu.Options = [], children: [UIMenuElement] = []) {
    self.init(_compatTitle: title, image: image, identifier: identifier, options: options, children: children)
    self.subtitle = subtitle
  }
  @available(iOS 16.0, tvOS 16.0, *)
  @available(watchOS, unavailable)
  @_disfavoredOverload @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", subtitle: Swift.String? = nil, image: UIImage? = nil, identifier: UIMenu.Identifier? = nil, options: UIMenu.Options = [], preferredElementSize: UIMenu.ElementSize = { if #available(iOS 17.0, tvOS 17.0, watchOS 10.0, *) { .automatic } else { .large } }(), children: [UIMenuElement] = []) {
    self.init(_compatTitle: title, image: image, identifier: identifier, options: options, children: children)
    self.subtitle = subtitle
    self.preferredElementSize = preferredElementSize
  }
  @available(iOS 27.0, tvOS 27.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", subtitle: Swift.String? = nil, image: UIImage? = nil, preferredImageVisibility: UIMenuElement.ImageVisibility = .automatic, identifier: UIMenu.Identifier? = nil, options: UIMenu.Options = [], preferredElementSize: UIMenu.ElementSize = .automatic, children: [UIMenuElement] = []) {
    self.init(_compatTitle: title, image: image, identifier: identifier, options: options, children: children)
    self.subtitle = subtitle
    self.preferredElementSize = preferredElementSize
    self.preferredImageVisibility = preferredImageVisibility
  }
}

@available(iOS 13.0, *)
@available(watchOS, unavailable)
extension UICommand {
  // Each initializer makes the command, then sets its other values.
  @available(iOS 13.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @_disfavoredOverload @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", image: UIImage? = nil, action: ObjectiveC.Selector, propertyList: Any? = nil, alternates: [UICommandAlternate] = [], discoverabilityTitle: Swift.String? = nil, attributes: UIMenuElement.Attributes = [], state: UIMenuElement.State = .off) {
    self.init(_compatTitle: title, image: image, action: action, propertyList: propertyList, alternates: alternates)
    self.discoverabilityTitle = discoverabilityTitle
    self.attributes = attributes
    self.state = state
  }
  @available(iOS 15.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @_disfavoredOverload @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", subtitle: Swift.String? = nil, image: UIImage? = nil, action: ObjectiveC.Selector, propertyList: Any? = nil, alternates: [UICommandAlternate] = [], discoverabilityTitle: Swift.String? = nil, attributes: UIMenuElement.Attributes = [], state: UIMenuElement.State = .off) {
    self.init(_compatTitle: title, image: image, action: action, propertyList: propertyList, alternates: alternates)
    self.subtitle = subtitle
    self.discoverabilityTitle = discoverabilityTitle
    self.attributes = attributes
    self.state = state
  }
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  @_disfavoredOverload @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", subtitle: Swift.String? = nil, image: UIImage? = nil, selectedImage: UIImage? = nil, action: ObjectiveC.Selector, propertyList: Any? = nil, alternates: [UICommandAlternate] = [], discoverabilityTitle: Swift.String? = nil, attributes: UIMenuElement.Attributes = [], state: UIMenuElement.State = .off) {
    self.init(_compatTitle: title, image: image, action: action, propertyList: propertyList, alternates: alternates)
    self.subtitle = subtitle
    self.selectedImage = selectedImage
    self.discoverabilityTitle = discoverabilityTitle
    self.attributes = attributes
    self.state = state
  }
  @available(iOS 27.0, tvOS 27.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", subtitle: Swift.String? = nil, image: UIImage? = nil, selectedImage: UIImage? = nil, preferredImageVisibility: UIMenuElement.ImageVisibility = .automatic, action: ObjectiveC.Selector, propertyList: Any? = nil, alternates: [UICommandAlternate] = [], discoverabilityTitle: Swift.String? = nil, attributes: UIMenuElement.Attributes = [], state: UIMenuElement.State = .off) {
    self.init(_compatTitle: title, image: image, action: action, propertyList: propertyList, alternates: alternates)
    self.subtitle = subtitle
    self.selectedImage = selectedImage
    self.preferredImageVisibility = preferredImageVisibility
    self.discoverabilityTitle = discoverabilityTitle
    self.attributes = attributes
    self.state = state
  }
}

@available(iOS 13.0, *)
@available(watchOS, unavailable)
extension UIAction {
  // Each initializer makes the action with its handler, then sets its other values.
  @available(iOS 13.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_disfavoredOverload @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", image: UIImage? = nil, identifier: UIAction.Identifier? = nil, discoverabilityTitle: Swift.String? = nil, attributes: UIMenuElement.Attributes = [], state: UIMenuElement.State = .off, handler: @escaping UIActionHandler) {
    self.init()
    _compatConfigure(title: title, image: image, identifier: identifier, handler: handler)
    self.discoverabilityTitle = discoverabilityTitle
    self.attributes = attributes
    self.state = state
  }
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  @_disfavoredOverload @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", subtitle: Swift.String? = nil, image: UIImage? = nil, identifier: UIAction.Identifier? = nil, discoverabilityTitle: Swift.String? = nil, attributes: UIMenuElement.Attributes = [], state: UIMenuElement.State = .off, handler: @escaping UIActionHandler) {
    self.init()
    _compatConfigure(title: title, image: image, identifier: identifier, handler: handler)
    self.subtitle = subtitle
    self.discoverabilityTitle = discoverabilityTitle
    self.attributes = attributes
    self.state = state
  }
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  @_disfavoredOverload @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", subtitle: Swift.String? = nil, image: UIImage? = nil, selectedImage: UIImage? = nil, identifier: UIAction.Identifier? = nil, discoverabilityTitle: Swift.String? = nil, attributes: UIMenuElement.Attributes = [], state: UIMenuElement.State = .off, handler: @escaping UIActionHandler) {
    self.init()
    _compatConfigure(title: title, image: image, identifier: identifier, handler: handler)
    self.subtitle = subtitle
    self.selectedImage = selectedImage
    self.discoverabilityTitle = discoverabilityTitle
    self.attributes = attributes
    self.state = state
  }
  @available(iOS 27.0, tvOS 27.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", subtitle: Swift.String? = nil, image: UIImage? = nil, selectedImage: UIImage? = nil, preferredImageVisibility: UIMenuElement.ImageVisibility = .automatic, identifier: UIAction.Identifier? = nil, discoverabilityTitle: Swift.String? = nil, attributes: UIMenuElement.Attributes = [], state: UIMenuElement.State = .off, handler: @escaping UIActionHandler) {
    self.init()
    _compatConfigure(title: title, image: image, identifier: identifier, handler: handler)
    self.subtitle = subtitle
    self.selectedImage = selectedImage
    self.preferredImageVisibility = preferredImageVisibility
    self.discoverabilityTitle = discoverabilityTitle
    self.attributes = attributes
    self.state = state
  }
}

@available(iOS 27.0, visionOS 27.0, tvOS 27.0, *)
@available(watchOS, unavailable)
public struct UIBarMinimization : Swift.Hashable, Swift.Sendable {
  /// When the bar shrinks.
  public var minimizationBehavior: UIBarMinimizationBehavior
  /// Whether the safe area follows the shrunken bar.
  public var safeAreaAdjustment: UIBarMinimizationSafeAreaAdjustment
  /// When the bar grows back.
  public var restorationBehavior: UIBarMinimizationRestorationBehavior
  /// Three automatic choices, as the Objective-C object starts with.
  public init() {
    minimizationBehavior = .automatic
    safeAreaAdjustment = .automatic
    restorationBehavior = .automatic
  }
  /// Whether the three choices match.
  public static func == (a: UIKit.UIBarMinimization, b: UIKit.UIBarMinimization) -> Swift.Bool {
    a.minimizationBehavior == b.minimizationBehavior && a.safeAreaAdjustment == b.safeAreaAdjustment
      && a.restorationBehavior == b.restorationBehavior
  }
  /// Hashes the three choices.
  public func hash(into hasher: inout Swift.Hasher) {
    hasher.combine(minimizationBehavior)
    hasher.combine(safeAreaAdjustment)
    hasher.combine(restorationBehavior)
  }
  /// The hash of the three choices.
  public var hashValue: Swift.Int {
    get {
      var hasher = Swift.Hasher()
      hash(into: &hasher)
      return hasher.finalize()
    }
  }
}


@available(iOS 26.0, *)
@available(watchOS, unavailable)
extension UIMainMenuSystem {
  /// Keeps the configuration and the block that builds the menus, and has the menu bar built again.
  @_Concurrency.MainActor @preconcurrency public func setBuildConfiguration(_ configuration: UIMainMenuSystem.Configuration, buildHandler: ((any UIMenuBuilder) -> Swift.Void)? = nil) {
    __setBuild(configuration, buildHandler: buildHandler)
  }
}

/// Where the Swift content configurations of a sidebar are kept.
private final class _UISidebarConfigurations {
  var header: (any UIKit.UIContentConfiguration)?
  var footer: (any UIKit.UIContentConfiguration)?
}

nonisolated(unsafe) private var _sidebarConfigurationsKey: Swift.UInt8 = 0

@available(iOS 18.0, visionOS 2.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UITabBarController.Sidebar {
  /// A place the sidebar scrolls to.
  @available(iOS 18.0, visionOS 2.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  public enum ScrollTarget {
    /// The header.
    case header
    /// The footer.
    case footer
    /// A tab's row.
    case tab(UITab)
  }

  private var _configurations: _UISidebarConfigurations {
    if let found = objc_getAssociatedObject(self, &_sidebarConfigurationsKey) as? _UISidebarConfigurations { return found }
    let made = _UISidebarConfigurations()
    objc_setAssociatedObject(self, &_sidebarConfigurationsKey, made, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    return made
  }

  /// The content above the tabs.
  @_Concurrency.MainActor @preconcurrency public var headerContentConfiguration: (any UIKit.UIContentConfiguration)? {
    get { _configurations.header }
    set { _configurations.header = newValue }
  }
  /// The content below the tabs.
  @_Concurrency.MainActor @preconcurrency public var footerContentConfiguration: (any UIKit.UIContentConfiguration)? {
    get { _configurations.footer }
    set { _configurations.footer = newValue }
  }
  /// Scrolls to the target; the sidebar is not drawn here, so nothing moves.
  @_Concurrency.MainActor @preconcurrency public func scroll(to target: UITabBarController.Sidebar.ScrollTarget, animated: Swift.Bool) {
    let made: __UITabSidebarScrollTarget
    switch target {
    case .header: made = __UITabSidebarScrollTarget.targetForHeader()
    case .footer: made = __UITabSidebarScrollTarget.targetForFooter()
    case .tab(let tab): made = __UITabSidebarScrollTarget.targetForTab(tab)
    }
    __scroll(to: made, animated: animated)
  }
}

extension UIBarButtonItemGroup {
  /// A group kept in place.
  @available(iOS 16.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public class func fixedGroup(representativeItem: UIBarButtonItem? = nil, items: [UIBarButtonItem]) -> UIBarButtonItemGroup {
    fixedGroup(withRepresentativeItem: representativeItem, items: items)
  }
  /// A group the user may move.
  @available(iOS 16.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public class func movableGroup(customizationIdentifier: Swift.String, representativeItem: UIBarButtonItem? = nil, items: [UIBarButtonItem]) -> UIBarButtonItemGroup {
    movableGroup(withCustomizationIdentifier: customizationIdentifier, representativeItem: representativeItem, items: items)
  }
  /// A group the user may add or take away.
  @available(iOS 16.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public class func optionalGroup(customizationIdentifier: Swift.String, isInDefaultCustomization: Swift.Bool = true, representativeItem: UIBarButtonItem? = nil, items: [UIBarButtonItem]) -> UIBarButtonItemGroup {
    optionalGroup(withCustomizationIdentifier: customizationIdentifier, inDefaultCustomization: isInDefaultCustomization, representativeItem: representativeItem, items: items)
  }
}

@available(iOS 13.0, tvOS 17.0, *)
extension UIContextMenuConfiguration {
  /// A configuration with the identifier (a new UUID string when nil) and
  /// the blocks that make its preview and its menu when it is shown.
  @_alwaysEmitIntoClient @_Concurrency.MainActor @preconcurrency convenience public init(identifier: (any Foundation.NSCopying)? = nil, previewProvider: UIContextMenuContentPreviewProvider? = nil, actionProvider: UIContextMenuActionProvider? = nil) {
    self.init(_compatIdentifier: identifier, previewProvider: previewProvider, actionProvider: actionProvider)
  }
}
