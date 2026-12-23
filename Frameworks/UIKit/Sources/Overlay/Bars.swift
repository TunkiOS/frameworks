import Foundation
import ObjectiveC
import Symbols

// The Swift face of bar button items, navigation items, sidebar items and
// menu builders, over their Objective-C members.

@available(iOS 27.0, tvOS 27.0, visionOS 27.0, *)
@available(watchOS, unavailable)
extension UIBarButtonItemVisibilityPriority {
  /// The priority just below another, one less; stops the program below the
  /// lowest number.
  @available(iOS 27.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @available(visionOS, unavailable)
  public init(lowerThan other: UIBarButtonItemVisibilityPriority) { self.init(rawValue: other.rawValue - 1) }
  /// The priority just above another, one more; stops the program above the
  /// highest number.
  @available(iOS 27.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @available(visionOS, unavailable)
  public init(higherThan other: UIBarButtonItemVisibilityPriority) { self.init(rawValue: other.rawValue + 1) }
}
@available(iOS 27.0, tvOS 27.0, macOS 27.0, visionOS 27.0, *)
@available(watchOS, unavailable)
extension UIBarButtonItemVisibilityPriority : Swift.Comparable {
  /// Priorities are ordered by their numbers.
  public static func < (lhs: borrowing UIBarButtonItemVisibilityPriority, rhs: borrowing UIBarButtonItemVisibilityPriority) -> Swift.Bool { lhs.rawValue < rhs.rawValue }
}
extension UIBarButtonItem {
  /// A system item that performs an action and has a menu.
  @available(iOS 14.0, tvOS 14.0, *)
  @_Concurrency.MainActor @preconcurrency convenience public init(systemItem: UIBarButtonItem.SystemItem, primaryAction: UIAction? = nil, menu: UIMenu? = nil) {
    self.init(barButtonSystemItem: systemItem, primaryAction: primaryAction, menu: menu)
  }
  /// An item that performs an action and has a menu. The title and image
  /// are the action's unless either is given; then both are the ones given.
  @available(iOS 14.0, tvOS 14.0, *)
  @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String? = nil, image: UIImage? = nil, primaryAction: UIAction? = nil, menu: UIMenu? = nil) {
    // QUIRK: a title or an image given here replaces both of the action's;
    // observed by making items with each on Mac Catalyst 27.0, pinned by
    // runBarOverlayTests.
    self.init(primaryAction: primaryAction, menu: menu)
    if title != nil || image != nil {
      self.title = title
      self.image = image
    }
  }
  /// An item with a title, an image, a target and action, and a menu.
  @available(iOS 16.0, tvOS 16.0, *)
  @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String?, image: UIImage?, target: Swift.AnyObject?, action: ObjectiveC.Selector?, menu: UIMenu? = nil) {
    self.init(title: title, image: image, target: target as Any?, action: action, menu: menu)
  }
}
extension UIBarButtonItem {
  /// A group of this item alone that the user may add or remove.
  @available(iOS 16.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func creatingOptionalGroup(customizationIdentifier: Swift.String, isInDefaultCustomization: Swift.Bool = true) -> UIBarButtonItemGroup {
    creatingOptionalGroup(withCustomizationIdentifier: customizationIdentifier, inDefaultCustomization: isInDefaultCustomization)
  }
}
// Bar button items are not drawn here, so a symbol effect has nothing to
// animate: adding and removing one change nothing, and a content transition
// sets the image at once.
@available(iOS 17.0, tvOS 17.0, *)
extension UIBarButtonItem {
  /// Runs a discrete effect once; nothing is drawn here.
  @_Concurrency.MainActor @preconcurrency public func addSymbolEffect(_ effect: some Symbols.SymbolEffect & Symbols.DiscreteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true) {}
  /// Starts an indefinite effect; nothing is drawn here.
  @_Concurrency.MainActor @preconcurrency public func addSymbolEffect(_ effect: some Symbols.SymbolEffect & Symbols.IndefiniteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true) {}
  /// Starts an effect that is both; nothing is drawn here.
  @_Concurrency.MainActor @preconcurrency public func addSymbolEffect(_ effect: some Symbols.SymbolEffect & Symbols.DiscreteSymbolEffect & Symbols.IndefiniteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true) {}
  /// Removes effects of a type; there are none running.
  @_Concurrency.MainActor @preconcurrency public func removeSymbolEffect(ofType effect: some Symbols.SymbolEffect & Symbols.DiscreteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true) {}
  /// Removes effects of a type; there are none running.
  @_Concurrency.MainActor @preconcurrency public func removeSymbolEffect(ofType effect: some Symbols.SymbolEffect & Symbols.IndefiniteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true) {}
  /// Removes effects of a type; there are none running.
  @_Concurrency.MainActor @preconcurrency public func removeSymbolEffect(ofType effect: some Symbols.SymbolEffect & Symbols.DiscreteSymbolEffect & Symbols.IndefiniteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true) {}
  /// Removes every effect; there are none running.
  @_Concurrency.MainActor @preconcurrency public func removeAllSymbolEffects(options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true) {}
  /// Changes the image, at once.
  @_Concurrency.MainActor @preconcurrency public func setSymbolImage(_ image: UIImage, contentTransition: some Symbols.SymbolEffect & Symbols.ContentTransitionSymbolEffect, options: Symbols.SymbolEffectOptions = .default) {
    self.image = image
  }
}

// The attributed titles go through Foundation's attributes only, until
// UIKit's attribute scope is written.
private func _attributed(_ string: NSAttributedString?) -> Foundation.AttributedString? {
  string.map { Foundation.AttributedString($0) }
}
private func _attributed(_ string: Foundation.AttributedString?) -> NSAttributedString? {
  string.map { NSAttributedString($0) }
}

@available(iOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
extension UINavigationItem {
  /// The title with attributes; the plain title when none was set with them.
  @_Concurrency.MainActor @preconcurrency public var attributedTitle: Foundation.AttributedString? {
    get { _attributed(__attributedTitle) }
    set { __attributedTitle = _attributed(newValue) }
  }
  /// The subtitle with attributes; the plain subtitle when none was set with them.
  @_Concurrency.MainActor @preconcurrency public var attributedSubtitle: Foundation.AttributedString? {
    get { _attributed(__attributedSubtitle) }
    set { __attributedSubtitle = _attributed(newValue) }
  }
  /// The large title's subtitle with attributes; the plain one when none was set with them.
  @_Concurrency.MainActor @preconcurrency public var largeAttributedSubtitle: Foundation.AttributedString? {
    get { _attributed(__largeAttributedSubtitle) }
    set { __largeAttributedSubtitle = _attributed(newValue) }
  }
}
@available(iOS 16.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@preconcurrency @_Concurrency.MainActor public protocol UINavigationItemRenameDelegate : AnyObject {
  @_Concurrency.MainActor @preconcurrency func navigationItem(_: UINavigationItem, didEndRenamingWith title: Swift.String)
  @_Concurrency.MainActor @preconcurrency func navigationItemShouldBeginRenaming(_: UINavigationItem) -> Swift.Bool
  @_Concurrency.MainActor @preconcurrency func navigationItem(_: UINavigationItem, willBeginRenamingWith suggestedTitle: Swift.String, selectedRange: Swift.Range<Swift.String.Index>) -> (Swift.String, Swift.Range<Swift.String.Index>)
  @_Concurrency.MainActor @preconcurrency func navigationItem(_: UINavigationItem, shouldEndRenamingWith title: Swift.String) -> Swift.Bool
}
@available(iOS 16.0, *)
extension UIKit.UINavigationItemRenameDelegate {
  /// Renaming may begin.
  @_Concurrency.MainActor @preconcurrency public func navigationItemShouldBeginRenaming(_ navigationItem: UINavigationItem) -> Swift.Bool { true }
  /// Renaming starts from the suggested title and selection, unchanged.
  @_Concurrency.MainActor @preconcurrency public func navigationItem(_ navigationItem: UINavigationItem, willBeginRenamingWith suggestedTitle: Swift.String, selectedRange: Swift.Range<Swift.String.Index>) -> (Swift.String, Swift.Range<Swift.String.Index>) { (suggestedTitle, selectedRange) }
  /// Renaming may end with any title, an empty one too.
  @_Concurrency.MainActor @preconcurrency public func navigationItem(_ navigationItem: UINavigationItem, shouldEndRenamingWith title: Swift.String) -> Swift.Bool { true }
}
extension UINavigationItem {
  @available(iOS 16.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  /// The object that takes part in renaming from the title; not retained.
  /// It is kept in the Objective-C property, which holds it weakly.
  @_Concurrency.MainActor @preconcurrency weak public var renameDelegate: (any UIKit.UINavigationItemRenameDelegate)? {
    get { value(forKey: "renameDelegate") as? any UIKit.UINavigationItemRenameDelegate }
    set { setValue(newValue, forKey: "renameDelegate") }
  }
}
@available(iOS 27.0, tvOS 27.0, visionOS 27.0, *)
@available(watchOS, unavailable)
extension UINavigationItem {
  /// How the navigation bar shrinks as content scrolls; automatic until set.
  @_Concurrency.MainActor @preconcurrency public var navigationBarMinimization: UIKit.UIBarMinimization {
    get {
      var value = UIKit.UIBarMinimization()
      if let object = self.value(forKey: "navigationBarMinimization") as? __UIBarMinimization {
        value.minimizationBehavior = object.minimizationBehavior
        value.safeAreaAdjustment = object.safeAreaAdjustment
        value.restorationBehavior = object.restorationBehavior
      }
      return value
    }
    set {
      let object = __UIBarMinimization()
      object.minimizationBehavior = newValue.minimizationBehavior
      object.safeAreaAdjustment = newValue.safeAreaAdjustment
      object.restorationBehavior = newValue.restorationBehavior
      __navigationBarMinimization = object
    }
  }
}
@available(iOS 18.0, visionOS 2.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UITabSidebarItem {
  /// What a sidebar row shows: a tab or an action.
  @available(iOS 18.0, visionOS 2.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  public enum Content {
    /// A tab's row.
    case tab(UITab)
    /// An action's row.
    case action(UIAction)
  }
  /// The tab or action the row shows.
  @_Concurrency.MainActor @preconcurrency public var content: UITabSidebarItem.Content {
    get { shownTab.map { .tab($0) } ?? .action(shownAction!) }
  }
  /// The row's state.
  @_Concurrency.MainActor @preconcurrency public var configurationState: UIKit.UICellConfigurationState {
    get { record.state }
  }
  /// What the row shows.
  @_Concurrency.MainActor @preconcurrency public var contentConfiguration: any UIKit.UIContentConfiguration {
    get { record.content?.swiftValue ?? defaultContentConfiguration() }
    set { record.content = .swift(newValue) }
  }
  /// The row's background.
  @_Concurrency.MainActor @preconcurrency public var backgroundConfiguration: UIKit.UIBackgroundConfiguration {
    get { record.background }
    set { record.background = newValue }
  }
  /// The accessories at the row's ends.
  @_Concurrency.MainActor @preconcurrency public var accessories: [UIKit.UICellAccessory] {
    get { record.accessories.map(UICellAccessory.init(_object:)) }
    set { record.accessories = newValue.map(\._object) }
  }
  /// A new sidebar cell's list content.
  @_Concurrency.MainActor @preconcurrency public func defaultContentConfiguration() -> UIKit.UIListContentConfiguration { .sidebarCell() }
  /// A new sidebar cell's background.
  @_Concurrency.MainActor @preconcurrency public func defaultBackgroundConfiguration() -> UIKit.UIBackgroundConfiguration { .listSidebarCell() }
}
@available(iOS 18.0, visionOS 2.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UITabSidebarItem.Request {
  /// The tab or action asked about.
  @_Concurrency.MainActor @preconcurrency public var content: UITabSidebarItem.Content {
    get { askedTab.map { .tab($0) } ?? .action(askedAction!) }
  }
}
@available(iOS 13.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIMenuBuilder {
  /// The command with an action and property list, if the menus hold one.
  @_Concurrency.MainActor @preconcurrency public func command(for action: ObjectiveC.Selector, propertyList: Any? = nil) -> UICommand? {
    __command(forAction: action, propertyList: propertyList)
  }
}
@available(iOS 26.0, tvOS 26.0, *)
@available(watchOS, unavailable)
extension UIMenuBuilder {
  /// Puts elements in place of a command.
  @_Concurrency.MainActor @preconcurrency public func replace(command replacedAction: ObjectiveC.Selector, propertyList replacedPropertyList: Any? = nil, with replacementElements: [UIMenuElement]) {
    __replaceCommand(forAction: replacedAction, propertyList: replacedPropertyList, with: replacementElements)
  }
  /// Takes a command out of the menus.
  @_Concurrency.MainActor @preconcurrency public func remove(command removedAction: ObjectiveC.Selector, propertyList removedPropertyList: Any? = nil) {
    __removeCommand(forAction: removedAction, propertyList: removedPropertyList)
  }
  /// Puts elements just before a command.
  @_Concurrency.MainActor @preconcurrency public func insertElements(_ insertedElements: [UIMenuElement], beforeCommand siblingAction: ObjectiveC.Selector, propertyList siblingPropertyList: Any? = nil) {
    __insert(insertedElements, beforeCommandForAction: siblingAction, propertyList: siblingPropertyList)
  }
  /// Puts elements just after a command.
  @_Concurrency.MainActor @preconcurrency public func insertElements(_ insertedElements: [UIMenuElement], afterCommand siblingAction: ObjectiveC.Selector, propertyList siblingPropertyList: Any? = nil) {
    __insert(insertedElements, afterCommandForAction: siblingAction, propertyList: siblingPropertyList)
  }
}
