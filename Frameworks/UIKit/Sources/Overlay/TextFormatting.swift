import Foundation

/// Conversions between the Swift and Objective-C forms of the formatting panel's values.
@available(iOS 18.0, *)
@available(macCatalyst, unavailable)
internal enum _TextFormattingBridge {
    /// The attributes of a container as attributed string attributes.
    static func dictionary(of container: AttributeContainer) -> [NSAttributedString.Key: Any] {
        let string = NSAttributedString(AttributedString(" ", attributes: container))
        return string.attributes(at: 0, effectiveRange: nil)
    }

    /// Attributed string attributes as a container of the attributes Foundation knows.
    static func container(of attributes: [NSAttributedString.Key: Any]) -> AttributeContainer {
        let string = AttributedString(NSAttributedString(string: " ", attributes: attributes))
        return string.runs.first?.attributes ?? AttributeContainer()
    }

    /// The Objective-C form of a style.
    static func object(of style: UITextFormattingViewController.FormattingStyle) -> __UITextFormattingViewControllerFormattingStyle {
        __UITextFormattingViewControllerFormattingStyle(styleKey: style.styleKey, title: String(localized: style.title), attributes: dictionary(of: style.attributes))
    }

    /// The Swift form of a style.
    static func style(of object: __UITextFormattingViewControllerFormattingStyle) -> UITextFormattingViewController.FormattingStyle {
        UITextFormattingViewController.FormattingStyle(styleKey: object.styleKey, title: LocalizedStringResource(String.LocalizationValue(object.title)), attributes: object.attributes)
    }
}

@available(iOS 18.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(macCatalyst, unavailable)
extension UITextFormattingViewController {
  /// What the formatting panel tells about the changes asked for in it.
  @_Concurrency.MainActor public protocol Delegate : AnyObject {
    /// A change was asked for.
    @_Concurrency.MainActor func textFormattingViewController(_ viewController: UITextFormattingViewController, didChangeValue changeValue: UITextFormattingViewController.ChangeValue)
    /// Whether the panel may show its font picker; the delegate may show the picker itself instead.
    @_Concurrency.MainActor func textFormattingViewController(_ viewController: UITextFormattingViewController, shouldPresentFontPicker fontPicker: UIFontPickerViewController) -> Swift.Bool
    /// Whether the panel may show its color picker; the delegate may show the picker itself instead.
    @_Concurrency.MainActor func textFormattingViewController(_ viewController: UITextFormattingViewController, shouldPresentColorPicker colorPicker: UIColorPickerViewController) -> Swift.Bool
    /// The panel was put away.
    @_Concurrency.MainActor func textFormattingDidFinish(_ viewController: UITextFormattingViewController)
  }
}
@available(iOS 18.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(macCatalyst, unavailable)
extension UITextFormattingViewController.Delegate {
  /// The panel shows its font picker unless told otherwise.
  @_Concurrency.MainActor public func textFormattingViewController(_ viewController: UITextFormattingViewController, shouldPresentFontPicker fontPicker: UIFontPickerViewController) -> Swift.Bool { true }
  /// The panel shows its color picker unless told otherwise.
  @_Concurrency.MainActor public func textFormattingViewController(_ viewController: UITextFormattingViewController, shouldPresentColorPicker colorPicker: UIColorPickerViewController) -> Swift.Bool { true }
  /// Nothing is done when the panel is put away.
  @_Concurrency.MainActor public func textFormattingDidFinish(_ viewController: UITextFormattingViewController) {}
  /// No component is turned off.
  @_Concurrency.MainActor public func _disabledComponentsForTextFormattingViewController(_ viewController: UITextFormattingViewController) -> Swift.Set<UITextFormattingViewController.ComponentKey> { [] }
  /// Nothing is done when the font picker is put away.
  @_Concurrency.MainActor public func _didFinishFontPickingForTextFormattingViewController(_ viewController: UITextFormattingViewController) {}
  /// Nothing is done when the color picker is put away.
  @_Concurrency.MainActor public func _didFinishColorPickingForTextFormattingViewController(_ viewController: UITextFormattingViewController) {}
}
@available(iOS 18.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(macCatalyst, unavailable)
extension UITextFormattingViewController {
  /// Told of the changes asked for in the panel. It is held weakly, as the Objective-C delegate is.
  @_Concurrency.MainActor @preconcurrency weak public var delegate: (any UITextFormattingViewController.Delegate)? {
    get { (__delegate as? _TextFormattingDelegateRelay)?.delegate }
    set {
      guard let newValue else {
        __delegate = nil
        _TextFormattingDelegateRelay.keep(nil, for: self)
        return
      }
      let relay = _TextFormattingDelegateRelay(delegate: newValue)
      _TextFormattingDelegateRelay.keep(relay, for: self)
      __delegate = relay
    }
  }
}

/// The Objective-C delegate a panel calls, passing each call on to the Swift delegate with Swift values.
@available(iOS 18.0, *)
@available(macCatalyst, unavailable)
internal final class _TextFormattingDelegateRelay : NSObject, __UITextFormattingViewControllerDelegate {
  private static var key: UInt8 = 0
  weak var delegate: (any UITextFormattingViewController.Delegate)?

  init(delegate: any UITextFormattingViewController.Delegate) { self.delegate = delegate }

  /// Keeps a panel's relay alive as long as the panel, since the panel holds its delegate weakly.
  static func keep(_ relay: _TextFormattingDelegateRelay?, for viewController: UITextFormattingViewController) {
    objc_setAssociatedObject(viewController, &key, relay, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
  }

  func textFormattingViewController(_ viewController: Any, didChangeValue changeValue: Any) {
    guard let viewController = viewController as? UITextFormattingViewController, let changeValue = changeValue as? NSObject else { return }
    MainActor.assumeIsolated { delegate?.textFormattingViewController(viewController, didChangeValue: _TextFormattingBridge.change(of: changeValue)) }
  }

  func textFormattingViewController(_ viewController: Any, shouldPresentFontPicker fontPicker: Any) -> Bool {
    guard let viewController = viewController as? UITextFormattingViewController, let fontPicker = fontPicker as? UIFontPickerViewController else { return true }
    return MainActor.assumeIsolated { delegate?.textFormattingViewController(viewController, shouldPresentFontPicker: fontPicker) ?? true }
  }

  func textFormattingViewController(_ viewController: Any, shouldPresentColorPicker colorPicker: Any) -> Bool {
    guard let viewController = viewController as? UITextFormattingViewController, let colorPicker = colorPicker as? UIColorPickerViewController else { return true }
    return MainActor.assumeIsolated { delegate?.textFormattingViewController(viewController, shouldPresentColorPicker: colorPicker) ?? true }
  }

  func textFormattingDidFinish(_ viewController: Any) {
    guard let viewController = viewController as? UITextFormattingViewController else { return }
    MainActor.assumeIsolated { delegate?.textFormattingDidFinish(viewController) }
  }
}

@available(iOS 18.0, *)
@available(macCatalyst, unavailable)
extension _TextFormattingBridge {
  /// The Swift form of a change the panel reports. The object's values are read by key, as a change
  /// leaves those it does not need empty.
  static func change(of object: NSObject) -> UITextFormattingViewController.ChangeValue {
    let type = object.value(forKey: "changeType") as? String
    let number = (object.value(forKey: "numberValue") as? NSNumber)?.doubleValue
    switch type {
    case __UITextFormattingViewControllerSetBoldChangeType: return .bold(true)
    case __UITextFormattingViewControllerRemoveBoldChangeType: return .bold(false)
    case __UITextFormattingViewControllerSetItalicChangeType: return .italic(true)
    case __UITextFormattingViewControllerRemoveItalicChangeType: return .italic(false)
    case __UITextFormattingViewControllerSetUnderlineChangeType: return .underline(true)
    case __UITextFormattingViewControllerRemoveUnderlineChangeType: return .underline(false)
    case __UITextFormattingViewControllerSetStrikethroughChangeType: return .strikethrough(true)
    case __UITextFormattingViewControllerRemoveStrikethroughChangeType: return .strikethrough(false)
    case __UITextFormattingViewControllerFontChangeType:
      guard let font = object.value(forKey: "font") as? UIFont else { return .undefined }
      return .font(font)
    case __UITextFormattingViewControllerFontSizeChangeType:
      guard let number else { return .undefined }
      return .fontSize(number)
    case __UITextFormattingViewControllerIncreaseFontSizeChangeType: return .increaseFontSize
    case __UITextFormattingViewControllerDecreaseFontSizeChangeType: return .decreaseFontSize
    case __UITextFormattingViewControllerTextColorChangeType:
      guard let color = object.value(forKey: "color") as? UIColor else { return .undefined }
      return .textColor(color)
    case __UITextFormattingViewControllerTextListChangeType:
      return .textList((object.value(forKey: "textList") as? String).map(UITextFormattingViewController.TextList.init(rawValue:)))
    case __UITextFormattingViewControllerTextAlignmentChangeType:
      let raw = (object.value(forKey: "textAlignment") as? NSNumber)?.intValue ?? NSTextAlignment.natural.rawValue
      return .textAlignment(UITextFormattingViewController.TextAlignment(nsTextAlignment: NSTextAlignment(rawValue: raw) ?? .natural))
    case __UITextFormattingViewControllerLineHeightPointSizeChangeType:
      guard let number else { return .undefined }
      return .lineHeightPointSize(number)
    case __UITextFormattingViewControllerIncreaseIndentationChangeType: return .increaseIndentation
    case __UITextFormattingViewControllerDecreaseIndentationChangeType: return .decreaseIndentation
    case __UITextFormattingViewControllerHighlightChangeType:
      return .highlight((object.value(forKey: "highlight") as? String).map(UITextFormattingViewController.Highlight.init(rawValue:)))
    case __UITextFormattingViewControllerFormattingStyleChangeType:
      guard let key = object.value(forKey: "formattingStyleKey") as? String else { return .undefined }
      return .formattingStyle(key)
    default: return .undefined
    }
  }
}
