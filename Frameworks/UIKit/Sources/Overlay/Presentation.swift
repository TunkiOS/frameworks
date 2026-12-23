// Sheets, buttons, paste controls, font pickers and configuration states in
// Swift: the members whose Swift types differ from their Objective-C ones,
// and the frame of a popover's source item.
import Foundation
import ObjectiveC

@available(tvOS, unavailable)
@available(visionOS, unavailable)
extension UISheetPresentationController.Detent {
  /// A detent whose height the block gives; nil from the block leaves the
  /// detent out. With no identifier the detent gets a unique one.
  @available(iOS 16.0, *)
  @_Concurrency.MainActor @preconcurrency public static func custom(identifier: UISheetPresentationController.Detent.Identifier? = nil, resolver: @escaping (_ context: any UISheetPresentationControllerDetentResolutionContext) -> CoreFoundation.CGFloat?) -> UISheetPresentationController.Detent {
    __customDetent(withIdentifier: identifier) { context in resolver(context) ?? _UISheetValues.inactive }
  }
  /// The height the detent has in a context, or nil if it is left out.
  @available(iOS 16.0, *)
  @_Concurrency.MainActor @preconcurrency public func resolvedValue(in context: any UISheetPresentationControllerDetentResolutionContext) -> CoreFoundation.CGFloat? {
    let value = __resolvedValue(in: context)
    return value == _UISheetValues.inactive ? nil : value
  }
}

/// The Objective-C values that stand for nil in a sheet's Swift members:
/// both are the largest finite double.
enum _UISheetValues {
  static let inactive = CGFloat.greatestFiniteMagnitude
  static let automatic = CGFloat.greatestFiniteMagnitude
}

@available(tvOS, unavailable)
extension UISheetPresentationController {
  /// The radius of the sheet's top corners; nil for the system's.
  @available(iOS 15.0, *)
  @available(visionOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var preferredCornerRadius: CoreFoundation.CGFloat? {
    get { __preferredCornerRadius == _UISheetValues.automatic ? nil : __preferredCornerRadius }
    set { __preferredCornerRadius = newValue ?? _UISheetValues.automatic }
  }
}

@available(iOS 13.4, *)
extension UIButton {
  /// A block giving the pointer style over a button from the effect and shape the system proposes.
  public typealias PointerStyleProvider = (_ button: UIButton, _ proposedEffect: UIKit.UIPointerEffect, _ proposedShape: UIKit.UIPointerShape) -> UIPointerStyle?
  /// The block giving the button's pointer style; nil by default.
  @_Concurrency.MainActor @preconcurrency public var pointerStyleProvider: UIButton.PointerStyleProvider? {
    get {
      guard let block = __pointerStyleProvider else { return nil }
      return { button, effect, shape in block(button, effect._bridgeToObjectiveC(), shape._bridgeToObjectiveC()) }
    }
    set {
      __pointerStyleProvider = newValue.map { provider in
        { button, effect, shape in
          provider(button, UIPointerEffect._unconditionallyBridgeFromObjectiveC(effect), UIPointerShape._unconditionallyBridgeFromObjectiveC(shape))
        }
      }
    }
  }
}

@available(iOS 16.0, *)
extension UIPasteControl.Configuration {
  /// How the control's corners are rounded; the medium style by default.
  @_Concurrency.MainActor @preconcurrency public var cornerStyle: UIButton.Configuration.CornerStyle {
    get { UIButton.Configuration.CornerStyle(__cornerStyle) }
    set { __cornerStyle = newValue.objectiveC }
  }
}

@available(iOS 11.0, *)
extension UIPasteConfiguration {
  /// A configuration accepting the types a bridged Swift type can be read from.
  @available(iOS 11.0, *)
  @_Concurrency.MainActor @preconcurrency convenience public init<T>(forAccepting _: T.Type) where T : Swift._ObjectiveCBridgeable, T._ObjectiveCType : Foundation.NSItemProviderReading {
    self.init(typeIdentifiersForAcceptingClass: T._ObjectiveCType.self)
  }
  /// Adds the types a bridged Swift type can be read from.
  @available(iOS 11.0, *)
  @_Concurrency.MainActor @preconcurrency public func addTypeIdentifiers<T>(forAccepting aClass: T.Type) where T : Swift._ObjectiveCBridgeable, T._ObjectiveCType : Foundation.NSItemProviderReading {
    addTypeIdentifiers(forAcceptingClass: T._ObjectiveCType.self)
  }
}

/// A font picker configuration's language filter, kept with the configuration.
final class _UIFontLanguageFilter {
  let predicate: Foundation.Predicate<[Swift.String]>
  init(_ predicate: Foundation.Predicate<[Swift.String]>) { self.predicate = predicate }
  nonisolated(unsafe) static var key: UInt8 = 0
}

extension UIFontPickerViewController.Configuration {
  /// The test a font's languages must pass for the font to be offered; nil
  /// offers every font.
  @available(iOS 18.0, visionOS 2.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var languageFilter: Foundation.Predicate<[Swift.String]>? {
    get { (objc_getAssociatedObject(self, &_UIFontLanguageFilter.key) as? _UIFontLanguageFilter)?.predicate }
    set { objc_setAssociatedObject(self, &_UIFontLanguageFilter.key, newValue.map(_UIFontLanguageFilter.init), .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
  }
}

/// The parts of a configuration state's description.
enum _UIStateDescription {
  /// `<Name: address; traitCollection = …; flags…; Custom = {…}>`, with the
  /// flags that are on, in order, and the custom states only when there are some.
  static func describe(_ name: String, object: AnyObject, traits: UITraitCollection, flags: [String], custom: [UIConfigurationStateCustomKey: AnyHashable]) -> String {
    var parts = ["traitCollection = \(traits.description)"] + flags
    if !custom.isEmpty {
      let dictionary = NSMutableDictionary()
      for (key, value) in custom { dictionary[key.rawValue] = value.base }
      parts.append("Custom = \(dictionary.description)")
    }
    return "<\(name): \(String(format: "%p", unsafeBitCast(object, to: Int.self))); \(parts.joined(separator: "; "))>"
  }

  static func flags(disabled: Bool, highlighted: Bool, selected: Bool, focused: Bool, pinned: Bool) -> [String] {
    [(disabled, "Disabled"), (highlighted, "Highlighted"), (selected, "Selected"), (focused, "Focused"), (pinned, "Pinned")]
      .filter(\.0).map(\.1)
  }
}

@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UIViewConfigurationState : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  // QUIRK: the description names the traits, the flags that are on and the
  // custom states; the debug description is the same, and the mirror has no
  // children. Observed with a probe on Mac Catalyst 27.0, pinned by
  // runViewOverlayTests.
  /// The traits, the flags that are on, and the custom states.
  public var description: Swift.String {
    get {
      _UIStateDescription.describe("UIViewConfigurationState", object: _bridgeToObjectiveC(), traits: traitCollection,
        flags: _UIStateDescription.flags(disabled: isDisabled, highlighted: isHighlighted, selected: isSelected, focused: isFocused, pinned: _isPinned),
        custom: _custom)
    }
  }
  /// The same as the description.
  public var debugDescription: Swift.String {
    get { description }
  }
  /// A mirror with no children.
  public var customMirror: Swift.Mirror {
    get { Mirror(self, children: [:]) }
  }
}

@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UICellConfigurationState : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  /// The traits, the flags that are on, the drag and drop states, and the
  /// custom states.
  public var description: Swift.String {
    get {
      var flags = _UIStateDescription.flags(disabled: isDisabled, highlighted: isHighlighted, selected: isSelected, focused: isFocused, pinned: _isPinned)
      flags += [(isEditing, "Editing"), (isExpanded, "Expanded"), (isSwiped, "Swiped"), (isReordering, "Reordering")].filter(\.0).map(\.1)
      switch cellDragState {
      case .lifting: flags.append("cellDragState = Lifting")
      case .dragging: flags.append("cellDragState = Dragging")
      default: break
      }
      switch cellDropState {
      case .notTargeted: flags.append("cellDropState = Not Targeted")
      case .targeted: flags.append("cellDropState = Targeted")
      default: break
      }
      return _UIStateDescription.describe("UICellConfigurationState", object: _bridgeToObjectiveC(), traits: traitCollection, flags: flags, custom: _custom)
    }
  }
  /// The same as the description.
  public var debugDescription: Swift.String {
    get { description }
  }
  /// A mirror with no children.
  public var customMirror: Swift.Mirror {
    get { Mirror(self, children: [:]) }
  }
}

@available(iOS 17.0, *)
@available(tvOS, unavailable)
extension UIPopoverPresentationControllerSourceItem {
  /// The item's frame in the view's coordinates, or nil when the item gives
  /// the null rectangle because it has no frame there. Every other rectangle,
  /// empty or not, is returned as it is.
  public func frame(in referenceView: UIView) -> CoreFoundation.CGRect? {
    let frame = __frame(in: referenceView)
    return frame.isNull ? nil : frame
  }
}
