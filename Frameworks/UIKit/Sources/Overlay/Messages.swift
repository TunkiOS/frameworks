// UIKit's notifications as typed messages: each message's name, its fields,
// and how it is read from and written to a notification.
import Foundation

@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UIDevice {
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, visionOS 26.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  public struct BatteryLevelDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIDeviceBatteryLevelDidChangeNotification") }
    }
    public typealias Subject = UIDevice
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIDevice.BatteryLevelDidChangeMessage? {
      return UIDevice.BatteryLevelDidChangeMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, visionOS 26.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  public struct BatteryStateDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIDeviceBatteryStateDidChangeNotification") }
    }
    public typealias Subject = UIDevice
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIDevice.BatteryStateDidChangeMessage? {
      return UIDevice.BatteryStateDidChangeMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @available(visionOS, unavailable)
  public struct OrientationDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIDeviceOrientationDidChangeNotification") }
    }
    public typealias Subject = UIDevice
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIDevice.OrientationDidChangeMessage? {
      return UIDevice.OrientationDidChangeMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct ProximityStateDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIDeviceProximityStateDidChangeNotification") }
    }
    public typealias Subject = UIDevice
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIDevice.ProximityStateDidChangeMessage? {
      return UIDevice.ProximityStateDidChangeMessage()
    }
  }
}
@available(iOS 26.0, macCatalyst 26.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIDevice.BatteryLevelDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var batteryLevelDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIDevice.BatteryLevelDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIDevice.BatteryStateDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var batteryStateDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIDevice.BatteryStateDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIDevice.OrientationDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var orientationDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIDevice.OrientationDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIDevice.ProximityStateDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var proximityStateDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIDevice.ProximityStateDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UITextField {
  /// The typed form of the notification named in `name`.
  public struct TextDidBeginEditingMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UITextFieldTextDidBeginEditingNotification") }
    }
    public typealias Subject = UITextField
    /// The text field the change happened in.
    public var textField: UITextField
    /// A message with the given values.
    public init(textField: UITextField) {
      self.textField = textField
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UITextField.TextDidBeginEditingMessage? {
      guard let textField = notification.object as? UITextField else { return nil }
      return UITextField.TextDidBeginEditingMessage(textField: textField)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UITextField.TextDidBeginEditingMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.textField)
    }
  }
  /// The typed form of the notification named in `name`.
  public struct TextDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UITextFieldTextDidChangeNotification") }
    }
    public typealias Subject = UITextField
    /// The text field the change happened in.
    public var textField: UITextField
    /// A message with the given values.
    public init(textField: UITextField) {
      self.textField = textField
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UITextField.TextDidChangeMessage? {
      guard let textField = notification.object as? UITextField else { return nil }
      return UITextField.TextDidChangeMessage(textField: textField)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UITextField.TextDidChangeMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.textField)
    }
  }
  /// The typed form of the notification named in `name`.
  public struct TextDidEndEditingMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UITextFieldTextDidEndEditingNotification") }
    }
    public typealias Subject = UITextField
    /// Why editing ended, if known.
    public var reason: UITextField.DidEndEditingReason?
    /// The text field the change happened in.
    public var textField: UITextField
    /// A message with the given values.
    public init(reason: UITextField.DidEndEditingReason?, textField: UITextField) {
      self.reason = reason
      self.textField = textField
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UITextField.TextDidEndEditingMessage? {
      guard let textField = notification.object as? UITextField else { return nil }
      let reason = notification.userInfo?[UITextField.didEndEditingReasonUserInfoKey] as? UITextField.DidEndEditingReason
      return UITextField.TextDidEndEditingMessage(reason: reason, textField: textField)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UITextField.TextDidEndEditingMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.textField, userInfo: [UITextField.didEndEditingReasonUserInfoKey: message.reason as Any])
    }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UITextField.TextDidBeginEditingMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var textDidBeginEditing: Foundation.NotificationCenter.BaseMessageIdentifier<UITextField.TextDidBeginEditingMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UITextField.TextDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var textDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UITextField.TextDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UITextField.TextDidEndEditingMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var textDidEndEditing: Foundation.NotificationCenter.BaseMessageIdentifier<UITextField.TextDidEndEditingMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UIDocument {
  /// The typed form of the notification named in `name`.
  public struct StateChangedMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIDocumentStateChangedNotification") }
    }
    public typealias Subject = UIDocument
    /// The document the change happened to.
    public var document: UIDocument
    /// A message with the given values.
    public init(document: UIDocument) {
      self.document = document
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIDocument.StateChangedMessage? {
      guard let document = notification.object as? UIDocument else { return nil }
      return UIDocument.StateChangedMessage(document: document)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIDocument.StateChangedMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.document)
    }
  }
  /// The typed form of the notification named in `name`.
  public struct DidMoveToWritableLocationMessage : Foundation.NotificationCenter.AsyncMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIDocumentDidMoveToWritableLocationNotification") }
    }
    public typealias Subject = UIDocument
    /// The document the change happened to.
    public var document: UIDocument
    /// Where the document was before it moved.
    public var oldURL: Foundation.URL
    /// A message with the given values.
    public init(document: UIDocument, oldURL: Foundation.URL) {
      self.document = document
      self.oldURL = oldURL
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    public static func makeMessage(_ notification: Foundation.Notification) -> UIDocument.DidMoveToWritableLocationMessage? {
      guard let document = notification.object as? UIDocument else { return nil }
      guard let oldURL = notification.userInfo?[UIDocument.didMoveToWritableLocationOldURLKey] as? Foundation.URL else { return nil }
      return UIDocument.DidMoveToWritableLocationMessage(document: document, oldURL: oldURL)
    }
    /// The notification that carries the message.
    public static func makeNotification(_ message: UIDocument.DidMoveToWritableLocationMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.document, userInfo: [UIDocument.didMoveToWritableLocationOldURLKey: message.oldURL as Any])
    }
  }
}
@available(iOS 26.0, macCatalyst 26.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIDocument.StateChangedMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var stateChanged: Foundation.NotificationCenter.BaseMessageIdentifier<UIDocument.StateChangedMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIDocument.DidMoveToWritableLocationMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var didMoveToWritableLocation: Foundation.NotificationCenter.BaseMessageIdentifier<UIDocument.DidMoveToWritableLocationMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UIPasteboard {
  /// The typed form of the notification named in `name`.
  public struct ChangedMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIPasteboardChangedNotification") }
    }
    public typealias Subject = UIPasteboard
    /// The representation types added to the pasteboard.
    public var typesAdded: [Swift.String]
    /// The representation types taken off the pasteboard.
    public var typesRemoved: [Swift.String]
    /// A message with the given values.
    public init(typesAdded: [Swift.String], typesRemoved: [Swift.String]) {
      self.typesAdded = typesAdded
      self.typesRemoved = typesRemoved
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIPasteboard.ChangedMessage? {
      guard let typesAdded = notification.userInfo?[UIPasteboard.changedTypesAddedUserInfoKey] as? [Swift.String] else { return nil }
      guard let typesRemoved = notification.userInfo?[UIPasteboard.changedTypesRemovedUserInfoKey] as? [Swift.String] else { return nil }
      return UIPasteboard.ChangedMessage(typesAdded: typesAdded, typesRemoved: typesRemoved)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIPasteboard.ChangedMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: nil, userInfo: [UIPasteboard.changedTypesAddedUserInfoKey: message.typesAdded as Any, UIPasteboard.changedTypesRemovedUserInfoKey: message.typesRemoved as Any])
    }
  }
  /// The typed form of the notification named in `name`.
  public struct RemovedMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIPasteboardRemovedNotification") }
    }
    public typealias Subject = UIPasteboard
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIPasteboard.RemovedMessage? {
      return UIPasteboard.RemovedMessage()
    }
  }
}
@available(iOS 26.0, macCatalyst 26.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIPasteboard.ChangedMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var changed: Foundation.NotificationCenter.BaseMessageIdentifier<UIPasteboard.ChangedMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIPasteboard.RemovedMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var removed: Foundation.NotificationCenter.BaseMessageIdentifier<UIPasteboard.RemovedMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
extension UIResponder {
  /// The typed form of the notification named in `name`.
  public struct KeyboardWillShowMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIKeyboardWillShowNotification") }
    }
    public typealias Subject = UIScreen
    /// The keyboard's frame before the change, in screen coordinates.
    public var beginFrame: CoreFoundation.CGRect
    /// The keyboard's frame after the change, in screen coordinates.
    public var endFrame: CoreFoundation.CGRect
    /// How long the keyboard's animation lasts, in seconds.
    public var animationDuration: Foundation.TimeInterval
    /// The timing curve of the keyboard's animation.
    public var animationCurve: UIView.AnimationCurve
    /// Whether the keyboard belongs to this app.
    public var isLocal: Swift.Bool
    /// The screen the change happened on.
    public var screen: UIScreen
    /// A message with the given values.
    public init(beginFrame: CoreFoundation.CGRect, endFrame: CoreFoundation.CGRect, animationDuration: Foundation.TimeInterval, animationCurve: UIView.AnimationCurve, isLocal: Swift.Bool, screen: UIScreen) {
      self.beginFrame = beginFrame
      self.endFrame = endFrame
      self.animationDuration = animationDuration
      self.animationCurve = animationCurve
      self.isLocal = isLocal
      self.screen = screen
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIResponder.KeyboardWillShowMessage? {
      guard let screen = notification.object as? UIScreen else { return nil }
      guard let beginFrame = notification.userInfo?[UIResponder.keyboardFrameBeginUserInfoKey] as? CoreFoundation.CGRect else { return nil }
      guard let endFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CoreFoundation.CGRect else { return nil }
      guard let animationDuration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Foundation.TimeInterval else { return nil }
      guard let animationCurveNumber = notification.userInfo?[UIResponder.keyboardAnimationCurveUserInfoKey] as? Foundation.NSNumber,
            let animationCurve = UIView.AnimationCurve(rawValue: animationCurveNumber.intValue) else { return nil }
      guard let isLocal = notification.userInfo?[UIResponder.keyboardIsLocalUserInfoKey] as? Swift.Bool else { return nil }
      return UIResponder.KeyboardWillShowMessage(beginFrame: beginFrame, endFrame: endFrame, animationDuration: animationDuration, animationCurve: animationCurve, isLocal: isLocal, screen: screen)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIResponder.KeyboardWillShowMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.screen, userInfo: [UIResponder.keyboardFrameBeginUserInfoKey: message.beginFrame as Any, UIResponder.keyboardFrameEndUserInfoKey: message.endFrame as Any, UIResponder.keyboardAnimationDurationUserInfoKey: message.animationDuration as Any, UIResponder.keyboardAnimationCurveUserInfoKey: message.animationCurve as Any, UIResponder.keyboardIsLocalUserInfoKey: message.isLocal as Any])
    }
  }
  /// The typed form of the notification named in `name`.
  public struct KeyboardDidShowMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIKeyboardDidShowNotification") }
    }
    public typealias Subject = UIScreen
    /// The keyboard's frame before the change, in screen coordinates.
    public var beginFrame: CoreFoundation.CGRect
    /// The keyboard's frame after the change, in screen coordinates.
    public var endFrame: CoreFoundation.CGRect
    /// How long the keyboard's animation lasts, in seconds.
    public var animationDuration: Foundation.TimeInterval
    /// The timing curve of the keyboard's animation.
    public var animationCurve: UIView.AnimationCurve
    /// Whether the keyboard belongs to this app.
    public var isLocal: Swift.Bool
    /// The screen the change happened on.
    public var screen: UIScreen
    /// A message with the given values.
    public init(beginFrame: CoreFoundation.CGRect, endFrame: CoreFoundation.CGRect, animationDuration: Foundation.TimeInterval, animationCurve: UIView.AnimationCurve, isLocal: Swift.Bool, screen: UIScreen) {
      self.beginFrame = beginFrame
      self.endFrame = endFrame
      self.animationDuration = animationDuration
      self.animationCurve = animationCurve
      self.isLocal = isLocal
      self.screen = screen
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIResponder.KeyboardDidShowMessage? {
      guard let screen = notification.object as? UIScreen else { return nil }
      guard let beginFrame = notification.userInfo?[UIResponder.keyboardFrameBeginUserInfoKey] as? CoreFoundation.CGRect else { return nil }
      guard let endFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CoreFoundation.CGRect else { return nil }
      guard let animationDuration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Foundation.TimeInterval else { return nil }
      guard let animationCurveNumber = notification.userInfo?[UIResponder.keyboardAnimationCurveUserInfoKey] as? Foundation.NSNumber,
            let animationCurve = UIView.AnimationCurve(rawValue: animationCurveNumber.intValue) else { return nil }
      guard let isLocal = notification.userInfo?[UIResponder.keyboardIsLocalUserInfoKey] as? Swift.Bool else { return nil }
      return UIResponder.KeyboardDidShowMessage(beginFrame: beginFrame, endFrame: endFrame, animationDuration: animationDuration, animationCurve: animationCurve, isLocal: isLocal, screen: screen)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIResponder.KeyboardDidShowMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.screen, userInfo: [UIResponder.keyboardFrameBeginUserInfoKey: message.beginFrame as Any, UIResponder.keyboardFrameEndUserInfoKey: message.endFrame as Any, UIResponder.keyboardAnimationDurationUserInfoKey: message.animationDuration as Any, UIResponder.keyboardAnimationCurveUserInfoKey: message.animationCurve as Any, UIResponder.keyboardIsLocalUserInfoKey: message.isLocal as Any])
    }
  }
  /// The typed form of the notification named in `name`.
  public struct KeyboardWillHideMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIKeyboardWillHideNotification") }
    }
    public typealias Subject = UIScreen
    /// The keyboard's frame before the change, in screen coordinates.
    public var beginFrame: CoreFoundation.CGRect
    /// The keyboard's frame after the change, in screen coordinates.
    public var endFrame: CoreFoundation.CGRect
    /// How long the keyboard's animation lasts, in seconds.
    public var animationDuration: Foundation.TimeInterval
    /// The timing curve of the keyboard's animation.
    public var animationCurve: UIView.AnimationCurve
    /// Whether the keyboard belongs to this app.
    public var isLocal: Swift.Bool
    /// The screen the change happened on.
    public var screen: UIScreen
    /// A message with the given values.
    public init(beginFrame: CoreFoundation.CGRect, endFrame: CoreFoundation.CGRect, animationDuration: Foundation.TimeInterval, animationCurve: UIView.AnimationCurve, isLocal: Swift.Bool, screen: UIScreen) {
      self.beginFrame = beginFrame
      self.endFrame = endFrame
      self.animationDuration = animationDuration
      self.animationCurve = animationCurve
      self.isLocal = isLocal
      self.screen = screen
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIResponder.KeyboardWillHideMessage? {
      guard let screen = notification.object as? UIScreen else { return nil }
      guard let beginFrame = notification.userInfo?[UIResponder.keyboardFrameBeginUserInfoKey] as? CoreFoundation.CGRect else { return nil }
      guard let endFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CoreFoundation.CGRect else { return nil }
      guard let animationDuration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Foundation.TimeInterval else { return nil }
      guard let animationCurveNumber = notification.userInfo?[UIResponder.keyboardAnimationCurveUserInfoKey] as? Foundation.NSNumber,
            let animationCurve = UIView.AnimationCurve(rawValue: animationCurveNumber.intValue) else { return nil }
      guard let isLocal = notification.userInfo?[UIResponder.keyboardIsLocalUserInfoKey] as? Swift.Bool else { return nil }
      return UIResponder.KeyboardWillHideMessage(beginFrame: beginFrame, endFrame: endFrame, animationDuration: animationDuration, animationCurve: animationCurve, isLocal: isLocal, screen: screen)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIResponder.KeyboardWillHideMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.screen, userInfo: [UIResponder.keyboardFrameBeginUserInfoKey: message.beginFrame as Any, UIResponder.keyboardFrameEndUserInfoKey: message.endFrame as Any, UIResponder.keyboardAnimationDurationUserInfoKey: message.animationDuration as Any, UIResponder.keyboardAnimationCurveUserInfoKey: message.animationCurve as Any, UIResponder.keyboardIsLocalUserInfoKey: message.isLocal as Any])
    }
  }
  /// The typed form of the notification named in `name`.
  public struct KeyboardDidHideMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIKeyboardDidHideNotification") }
    }
    public typealias Subject = UIScreen
    /// The keyboard's frame before the change, in screen coordinates.
    public var beginFrame: CoreFoundation.CGRect
    /// The keyboard's frame after the change, in screen coordinates.
    public var endFrame: CoreFoundation.CGRect
    /// How long the keyboard's animation lasts, in seconds.
    public var animationDuration: Foundation.TimeInterval
    /// The timing curve of the keyboard's animation.
    public var animationCurve: UIView.AnimationCurve
    /// Whether the keyboard belongs to this app.
    public var isLocal: Swift.Bool
    /// The screen the change happened on.
    public var screen: UIScreen
    /// A message with the given values.
    public init(beginFrame: CoreFoundation.CGRect, endFrame: CoreFoundation.CGRect, animationDuration: Foundation.TimeInterval, animationCurve: UIView.AnimationCurve, isLocal: Swift.Bool, screen: UIScreen) {
      self.beginFrame = beginFrame
      self.endFrame = endFrame
      self.animationDuration = animationDuration
      self.animationCurve = animationCurve
      self.isLocal = isLocal
      self.screen = screen
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIResponder.KeyboardDidHideMessage? {
      guard let screen = notification.object as? UIScreen else { return nil }
      guard let beginFrame = notification.userInfo?[UIResponder.keyboardFrameBeginUserInfoKey] as? CoreFoundation.CGRect else { return nil }
      guard let endFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CoreFoundation.CGRect else { return nil }
      guard let animationDuration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Foundation.TimeInterval else { return nil }
      guard let animationCurveNumber = notification.userInfo?[UIResponder.keyboardAnimationCurveUserInfoKey] as? Foundation.NSNumber,
            let animationCurve = UIView.AnimationCurve(rawValue: animationCurveNumber.intValue) else { return nil }
      guard let isLocal = notification.userInfo?[UIResponder.keyboardIsLocalUserInfoKey] as? Swift.Bool else { return nil }
      return UIResponder.KeyboardDidHideMessage(beginFrame: beginFrame, endFrame: endFrame, animationDuration: animationDuration, animationCurve: animationCurve, isLocal: isLocal, screen: screen)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIResponder.KeyboardDidHideMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.screen, userInfo: [UIResponder.keyboardFrameBeginUserInfoKey: message.beginFrame as Any, UIResponder.keyboardFrameEndUserInfoKey: message.endFrame as Any, UIResponder.keyboardAnimationDurationUserInfoKey: message.animationDuration as Any, UIResponder.keyboardAnimationCurveUserInfoKey: message.animationCurve as Any, UIResponder.keyboardIsLocalUserInfoKey: message.isLocal as Any])
    }
  }
  /// The typed form of the notification named in `name`.
  public struct KeyboardWillChangeFrameMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIKeyboardWillChangeFrameNotification") }
    }
    public typealias Subject = UIScreen
    /// The keyboard's frame before the change, in screen coordinates.
    public var beginFrame: CoreFoundation.CGRect
    /// The keyboard's frame after the change, in screen coordinates.
    public var endFrame: CoreFoundation.CGRect
    /// How long the keyboard's animation lasts, in seconds.
    public var animationDuration: Foundation.TimeInterval
    /// The timing curve of the keyboard's animation.
    public var animationCurve: UIView.AnimationCurve
    /// Whether the keyboard belongs to this app.
    public var isLocal: Swift.Bool
    /// The screen the change happened on.
    public var screen: UIScreen
    /// A message with the given values.
    public init(beginFrame: CoreFoundation.CGRect, endFrame: CoreFoundation.CGRect, animationDuration: Foundation.TimeInterval, animationCurve: UIView.AnimationCurve, isLocal: Swift.Bool, screen: UIScreen) {
      self.beginFrame = beginFrame
      self.endFrame = endFrame
      self.animationDuration = animationDuration
      self.animationCurve = animationCurve
      self.isLocal = isLocal
      self.screen = screen
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIResponder.KeyboardWillChangeFrameMessage? {
      guard let screen = notification.object as? UIScreen else { return nil }
      guard let beginFrame = notification.userInfo?[UIResponder.keyboardFrameBeginUserInfoKey] as? CoreFoundation.CGRect else { return nil }
      guard let endFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CoreFoundation.CGRect else { return nil }
      guard let animationDuration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Foundation.TimeInterval else { return nil }
      guard let animationCurveNumber = notification.userInfo?[UIResponder.keyboardAnimationCurveUserInfoKey] as? Foundation.NSNumber,
            let animationCurve = UIView.AnimationCurve(rawValue: animationCurveNumber.intValue) else { return nil }
      guard let isLocal = notification.userInfo?[UIResponder.keyboardIsLocalUserInfoKey] as? Swift.Bool else { return nil }
      return UIResponder.KeyboardWillChangeFrameMessage(beginFrame: beginFrame, endFrame: endFrame, animationDuration: animationDuration, animationCurve: animationCurve, isLocal: isLocal, screen: screen)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIResponder.KeyboardWillChangeFrameMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.screen, userInfo: [UIResponder.keyboardFrameBeginUserInfoKey: message.beginFrame as Any, UIResponder.keyboardFrameEndUserInfoKey: message.endFrame as Any, UIResponder.keyboardAnimationDurationUserInfoKey: message.animationDuration as Any, UIResponder.keyboardAnimationCurveUserInfoKey: message.animationCurve as Any, UIResponder.keyboardIsLocalUserInfoKey: message.isLocal as Any])
    }
  }
  /// The typed form of the notification named in `name`.
  public struct KeyboardDidChangeFrameMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIKeyboardDidChangeFrameNotification") }
    }
    public typealias Subject = UIScreen
    /// The keyboard's frame before the change, in screen coordinates.
    public var beginFrame: CoreFoundation.CGRect
    /// The keyboard's frame after the change, in screen coordinates.
    public var endFrame: CoreFoundation.CGRect
    /// How long the keyboard's animation lasts, in seconds.
    public var animationDuration: Foundation.TimeInterval
    /// The timing curve of the keyboard's animation.
    public var animationCurve: UIView.AnimationCurve
    /// Whether the keyboard belongs to this app.
    public var isLocal: Swift.Bool
    /// The screen the change happened on.
    public var screen: UIScreen
    /// A message with the given values.
    public init(beginFrame: CoreFoundation.CGRect, endFrame: CoreFoundation.CGRect, animationDuration: Foundation.TimeInterval, animationCurve: UIView.AnimationCurve, isLocal: Swift.Bool, screen: UIScreen) {
      self.beginFrame = beginFrame
      self.endFrame = endFrame
      self.animationDuration = animationDuration
      self.animationCurve = animationCurve
      self.isLocal = isLocal
      self.screen = screen
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIResponder.KeyboardDidChangeFrameMessage? {
      guard let screen = notification.object as? UIScreen else { return nil }
      guard let beginFrame = notification.userInfo?[UIResponder.keyboardFrameBeginUserInfoKey] as? CoreFoundation.CGRect else { return nil }
      guard let endFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CoreFoundation.CGRect else { return nil }
      guard let animationDuration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Foundation.TimeInterval else { return nil }
      guard let animationCurveNumber = notification.userInfo?[UIResponder.keyboardAnimationCurveUserInfoKey] as? Foundation.NSNumber,
            let animationCurve = UIView.AnimationCurve(rawValue: animationCurveNumber.intValue) else { return nil }
      guard let isLocal = notification.userInfo?[UIResponder.keyboardIsLocalUserInfoKey] as? Swift.Bool else { return nil }
      return UIResponder.KeyboardDidChangeFrameMessage(beginFrame: beginFrame, endFrame: endFrame, animationDuration: animationDuration, animationCurve: animationCurve, isLocal: isLocal, screen: screen)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIResponder.KeyboardDidChangeFrameMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.screen, userInfo: [UIResponder.keyboardFrameBeginUserInfoKey: message.beginFrame as Any, UIResponder.keyboardFrameEndUserInfoKey: message.endFrame as Any, UIResponder.keyboardAnimationDurationUserInfoKey: message.animationDuration as Any, UIResponder.keyboardAnimationCurveUserInfoKey: message.animationCurve as Any, UIResponder.keyboardIsLocalUserInfoKey: message.isLocal as Any])
    }
  }
}
@available(iOS 26.0, macCatalyst 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIResponder.KeyboardWillShowMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var keyboardWillShow: Foundation.NotificationCenter.BaseMessageIdentifier<UIResponder.KeyboardWillShowMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIResponder.KeyboardDidShowMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var keyboardDidShow: Foundation.NotificationCenter.BaseMessageIdentifier<UIResponder.KeyboardDidShowMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIResponder.KeyboardWillHideMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var keyboardWillHide: Foundation.NotificationCenter.BaseMessageIdentifier<UIResponder.KeyboardWillHideMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIResponder.KeyboardDidHideMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var keyboardDidHide: Foundation.NotificationCenter.BaseMessageIdentifier<UIResponder.KeyboardDidHideMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIResponder.KeyboardWillChangeFrameMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var keyboardWillChangeFrame: Foundation.NotificationCenter.BaseMessageIdentifier<UIResponder.KeyboardWillChangeFrameMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIResponder.KeyboardDidChangeFrameMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var keyboardDidChangeFrame: Foundation.NotificationCenter.BaseMessageIdentifier<UIResponder.KeyboardDidChangeFrameMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, *)
@available(visionOS, unavailable)
@available(watchOS, unavailable)
extension UIScreen {
  /// The typed form of the notification named in `name`.
  public struct BrightnessDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIScreenBrightnessDidChangeNotification") }
    }
    public typealias Subject = UIScreen
    /// The screen the change happened on.
    public var screen: UIScreen
    /// A message with the given values.
    public init(screen: UIScreen) {
      self.screen = screen
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIScreen.BrightnessDidChangeMessage? {
      guard let screen = notification.object as? UIScreen else { return nil }
      return UIScreen.BrightnessDidChangeMessage(screen: screen)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIScreen.BrightnessDidChangeMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.screen)
    }
  }
  /// The typed form of the notification named in `name`.
  public struct ModeDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIScreenModeDidChangeNotification") }
    }
    public typealias Subject = UIScreen
    /// The screen the change happened on.
    public var screen: UIScreen
    /// A message with the given values.
    public init(screen: UIScreen) {
      self.screen = screen
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIScreen.ModeDidChangeMessage? {
      guard let screen = notification.object as? UIScreen else { return nil }
      return UIScreen.ModeDidChangeMessage(screen: screen)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIScreen.ModeDidChangeMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.screen)
    }
  }
  /// The typed form of the notification named in `name`.
  public struct CapturedDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIScreenCapturedDidChangeNotification") }
    }
    public typealias Subject = UIScreen
    /// The screen the change happened on.
    public var screen: UIScreen
    /// A message with the given values.
    public init(screen: UIScreen) {
      self.screen = screen
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIScreen.CapturedDidChangeMessage? {
      guard let screen = notification.object as? UIScreen else { return nil }
      return UIScreen.CapturedDidChangeMessage(screen: screen)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIScreen.CapturedDidChangeMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.screen)
    }
  }
  /// The typed form of the notification named in `name`.
  public struct ReferenceDisplayModeStatusDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIScreenReferenceDisplayModeStatusDidChangeNotification") }
    }
    public typealias Subject = UIScreen
    /// The screen the change happened on.
    public var screen: UIScreen
    /// A message with the given values.
    public init(screen: UIScreen) {
      self.screen = screen
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIScreen.ReferenceDisplayModeStatusDidChangeMessage? {
      guard let screen = notification.object as? UIScreen else { return nil }
      return UIScreen.ReferenceDisplayModeStatusDidChangeMessage(screen: screen)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIScreen.ReferenceDisplayModeStatusDidChangeMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.screen)
    }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, *)
@available(visionOS, unavailable)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIScreen.BrightnessDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var brightnessDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIScreen.BrightnessDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, *)
@available(visionOS, unavailable)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIScreen.ModeDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var modeDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIScreen.ModeDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, *)
@available(visionOS, unavailable)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIScreen.CapturedDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var capturedDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIScreen.CapturedDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, *)
@available(visionOS, unavailable)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIScreen.ReferenceDisplayModeStatusDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var referenceDisplayModeStatusDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIScreen.ReferenceDisplayModeStatusDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UIViewController {
  /// The typed form of the notification named in `name`.
  public struct ShowDetailTargetDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIViewControllerShowDetailTargetDidChangeNotification") }
    }
    public typealias Subject = UIViewController
    /// The view controller whose detail target changed.
    public var viewController: UIViewController
    /// A message with the given values.
    public init(viewController: UIViewController) {
      self.viewController = viewController
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIViewController.ShowDetailTargetDidChangeMessage? {
      guard let viewController = notification.object as? UIViewController else { return nil }
      return UIViewController.ShowDetailTargetDidChangeMessage(viewController: viewController)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIViewController.ShowDetailTargetDidChangeMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.viewController)
    }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIViewController.ShowDetailTargetDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var showDetailTargetDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIViewController.ShowDetailTargetDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, *)
@available(visionOS, unavailable)
@available(watchOS, unavailable)
extension UIContentSizeCategory {
  /// The typed form of the notification named in `name`.
  public struct DidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIContentSizeCategoryDidChangeNotification") }
    }
    public typealias Subject = UIScreen
    /// The new preferred content size category.
    public var contentSize: Swift.String
    /// The screen the change happened on.
    public var screen: UIScreen
    /// A message with the given values.
    public init(contentSize: Swift.String, screen: UIScreen) {
      self.contentSize = contentSize
      self.screen = screen
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIContentSizeCategory.DidChangeMessage? {
      guard let screen = notification.object as? UIScreen else { return nil }
      guard let contentSize = notification.userInfo?[UIContentSizeCategory.newValueUserInfoKey] as? Swift.String else { return nil }
      return UIContentSizeCategory.DidChangeMessage(contentSize: contentSize, screen: screen)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIContentSizeCategory.DidChangeMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.screen, userInfo: [UIContentSizeCategory.newValueUserInfoKey: message.contentSize as Any])
    }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, *)
@available(visionOS, unavailable)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIContentSizeCategory.DidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var contentSizeCategoryDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIContentSizeCategory.DidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UIScene {
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, *)
  @available(watchOS, unavailable)
  @available(tvOS, unavailable)
  @available(visionOS, unavailable)
  public struct SystemProtectionDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UISceneSystemProtectionDidChangeNotification") }
    }
    public typealias Subject = UIScene
    /// The scene the change happened in.
    public var scene: UIScene
    /// A message with the given values.
    public init(scene: UIScene) {
      self.scene = scene
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIScene.SystemProtectionDidChangeMessage? {
      guard let scene = notification.object as? UIScene else { return nil }
      return UIScene.SystemProtectionDidChangeMessage(scene: scene)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIScene.SystemProtectionDidChangeMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.scene)
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct WillConnectMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UISceneWillConnectNotification") }
    }
    public typealias Subject = UIScene
    /// The scene the change happened in.
    public var scene: UIScene
    /// A message with the given values.
    public init(scene: UIScene) {
      self.scene = scene
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIScene.WillConnectMessage? {
      guard let scene = notification.object as? UIScene else { return nil }
      return UIScene.WillConnectMessage(scene: scene)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIScene.WillConnectMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.scene)
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct WillEnterForegroundMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UISceneWillEnterForegroundNotification") }
    }
    public typealias Subject = UIScene
    /// The scene the change happened in.
    public var scene: UIScene
    /// A message with the given values.
    public init(scene: UIScene) {
      self.scene = scene
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIScene.WillEnterForegroundMessage? {
      guard let scene = notification.object as? UIScene else { return nil }
      return UIScene.WillEnterForegroundMessage(scene: scene)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIScene.WillEnterForegroundMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.scene)
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct DidActivateMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UISceneDidActivateNotification") }
    }
    public typealias Subject = UIScene
    /// The scene the change happened in.
    public var scene: UIScene
    /// A message with the given values.
    public init(scene: UIScene) {
      self.scene = scene
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIScene.DidActivateMessage? {
      guard let scene = notification.object as? UIScene else { return nil }
      return UIScene.DidActivateMessage(scene: scene)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIScene.DidActivateMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.scene)
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct WillDeactivateMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UISceneWillDeactivateNotification") }
    }
    public typealias Subject = UIScene
    /// The scene the change happened in.
    public var scene: UIScene
    /// A message with the given values.
    public init(scene: UIScene) {
      self.scene = scene
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIScene.WillDeactivateMessage? {
      guard let scene = notification.object as? UIScene else { return nil }
      return UIScene.WillDeactivateMessage(scene: scene)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIScene.WillDeactivateMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.scene)
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct DidEnterBackgroundMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UISceneDidEnterBackgroundNotification") }
    }
    public typealias Subject = UIScene
    /// The scene the change happened in.
    public var scene: UIScene
    /// A message with the given values.
    public init(scene: UIScene) {
      self.scene = scene
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIScene.DidEnterBackgroundMessage? {
      guard let scene = notification.object as? UIScene else { return nil }
      return UIScene.DidEnterBackgroundMessage(scene: scene)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIScene.DidEnterBackgroundMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.scene)
    }
  }
}
@available(iOS 26.0, macCatalyst 26.0, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIScene.SystemProtectionDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var systemProtectionDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIScene.SystemProtectionDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIScene.WillConnectMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var willConnect: Foundation.NotificationCenter.BaseMessageIdentifier<UIScene.WillConnectMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIScene.WillEnterForegroundMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var willEnterForeground: Foundation.NotificationCenter.BaseMessageIdentifier<UIScene.WillEnterForegroundMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIScene.DidActivateMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var didActivate: Foundation.NotificationCenter.BaseMessageIdentifier<UIScene.DidActivateMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIScene.WillDeactivateMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var willDeactivate: Foundation.NotificationCenter.BaseMessageIdentifier<UIScene.WillDeactivateMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIScene.DidEnterBackgroundMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var didEnterBackground: Foundation.NotificationCenter.BaseMessageIdentifier<UIScene.DidEnterBackgroundMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
extension UIPointerLockState {
  /// The typed form of the notification named in `name`.
  public struct DidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIPointerLockStateDidChangeNotification") }
    }
    public typealias Subject = UIPointerLockState
    /// The scene the change happened in.
    public var scene: UIScene
    /// The pointer lock state that changed.
    public var pointerLockState: UIPointerLockState
    /// A message with the given values.
    public init(scene: UIScene, pointerLockState: UIPointerLockState) {
      self.scene = scene
      self.pointerLockState = pointerLockState
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIPointerLockState.DidChangeMessage? {
      guard let pointerLockState = notification.object as? UIPointerLockState else { return nil }
      guard let scene = notification.userInfo?[UIPointerLockState.sceneUserInfoKey] as? UIScene else { return nil }
      return UIPointerLockState.DidChangeMessage(scene: scene, pointerLockState: pointerLockState)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIPointerLockState.DidChangeMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.pointerLockState, userInfo: [UIPointerLockState.sceneUserInfoKey: message.scene as Any])
    }
  }
}
@available(iOS 26.0, macCatalyst 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIPointerLockState.DidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var didChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIPointerLockState.DidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UIFocusSystem {
  /// The typed form of the notification named in `name`.
  public struct DidUpdateMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIFocusDidUpdateNotification") }
    }
    public typealias Subject = UIFocusSystem
    /// The context of the focus update, if any.
    public var updateContext: UIFocusUpdateContext?
    /// The coordinator for animations that go with the focus update, if any.
    public var animationCoordinator: UIFocusAnimationCoordinator?
    /// The focus system the change happened in.
    public var focusSystem: UIFocusSystem
    /// A message with the given values.
    public init(updateContext: UIFocusUpdateContext?, animationCoordinator: UIFocusAnimationCoordinator?, focusSystem: UIFocusSystem) {
      self.updateContext = updateContext
      self.animationCoordinator = animationCoordinator
      self.focusSystem = focusSystem
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIFocusSystem.DidUpdateMessage? {
      guard let focusSystem = notification.object as? UIFocusSystem else { return nil }
      let updateContext = notification.userInfo?[UIFocusSystem.focusUpdateContextUserInfoKey] as? UIFocusUpdateContext
      let animationCoordinator = notification.userInfo?[UIFocusSystem.animationCoordinatorUserInfoKey] as? UIFocusAnimationCoordinator
      return UIFocusSystem.DidUpdateMessage(updateContext: updateContext, animationCoordinator: animationCoordinator, focusSystem: focusSystem)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIFocusSystem.DidUpdateMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.focusSystem, userInfo: [UIFocusSystem.focusUpdateContextUserInfoKey: message.updateContext as Any, UIFocusSystem.animationCoordinatorUserInfoKey: message.animationCoordinator as Any])
    }
  }
  /// The typed form of the notification named in `name`.
  public struct MovementDidFailMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIFocusMovementDidFailNotification") }
    }
    public typealias Subject = UIFocusSystem
    /// The context of the focus update, if any.
    public var updateContext: UIFocusUpdateContext?
    /// The focus system the change happened in.
    public var focusSystem: UIFocusSystem
    /// A message with the given values.
    public init(updateContext: UIFocusUpdateContext?, focusSystem: UIFocusSystem) {
      self.updateContext = updateContext
      self.focusSystem = focusSystem
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIFocusSystem.MovementDidFailMessage? {
      guard let focusSystem = notification.object as? UIFocusSystem else { return nil }
      let updateContext = notification.userInfo?[UIFocusSystem.focusUpdateContextUserInfoKey] as? UIFocusUpdateContext
      return UIFocusSystem.MovementDidFailMessage(updateContext: updateContext, focusSystem: focusSystem)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIFocusSystem.MovementDidFailMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.focusSystem, userInfo: [UIFocusSystem.focusUpdateContextUserInfoKey: message.updateContext as Any])
    }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIFocusSystem.DidUpdateMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var didUpdate: Foundation.NotificationCenter.BaseMessageIdentifier<UIFocusSystem.DidUpdateMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIFocusSystem.MovementDidFailMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var movementDidFail: Foundation.NotificationCenter.BaseMessageIdentifier<UIFocusSystem.MovementDidFailMessage> {
    get { .init() }
  }
}
extension UIAccessibility {
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct SwitchControlStatusDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIAccessibilitySwitchControlStatusDidChangeNotification") }
    }
    public typealias Subject = UIAccessibility
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIAccessibility.SwitchControlStatusDidChangeMessage? {
      return UIAccessibility.SwitchControlStatusDidChangeMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
  public struct ElementFocusedMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIAccessibilityElementFocusedNotification") }
    }
    public typealias Subject = UIAccessibility
    /// The element that received focus.
    public var element: Swift.AnyObject?
    /// A message with the given values.
    public init(element: Swift.AnyObject?) {
      self.element = element
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIAccessibility.ElementFocusedMessage? {
      // QUIRK: with no element in the notification, the message holds NSNull rather than nil;
      // observed on Mac Catalyst 27.0, pinned by OverlayTests.
      let element: Swift.AnyObject? = notification.userInfo?[UIAccessibility.focusedElementUserInfoKey] as Swift.AnyObject
      return UIAccessibility.ElementFocusedMessage(element: element)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIAccessibility.ElementFocusedMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: nil, userInfo: [UIAccessibility.focusedElementUserInfoKey: message.element as Any])
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct ReduceTransparencyStatusDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIAccessibilityReduceTransparencyStatusDidChangeNotification") }
    }
    public typealias Subject = UIAccessibility
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIAccessibility.ReduceTransparencyStatusDidChangeMessage? {
      return UIAccessibility.ReduceTransparencyStatusDidChangeMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
  public struct AnnouncementDidFinishMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIAccessibilityAnnouncementDidFinishNotification") }
    }
    public typealias Subject = UIAccessibility
    /// The text that was announced.
    public var announcement: Swift.String
    /// Whether the announcement was spoken in full.
    public var wasSuccessful: Swift.Bool
    /// A message with the given values.
    public init(announcement: Swift.String, wasSuccessful: Swift.Bool) {
      self.announcement = announcement
      self.wasSuccessful = wasSuccessful
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIAccessibility.AnnouncementDidFinishMessage? {
      guard let announcement = notification.userInfo?[UIAccessibility.announcementStringValueUserInfoKey] as? Swift.String else { return nil }
      guard let wasSuccessful = notification.userInfo?[UIAccessibility.announcementWasSuccessfulUserInfoKey] as? Swift.Bool else { return nil }
      return UIAccessibility.AnnouncementDidFinishMessage(announcement: announcement, wasSuccessful: wasSuccessful)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIAccessibility.AnnouncementDidFinishMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: nil, userInfo: [UIAccessibility.announcementStringValueUserInfoKey: message.announcement as Any, UIAccessibility.announcementWasSuccessfulUserInfoKey: message.wasSuccessful as Any])
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct BoldTextStatusDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIAccessibilityBoldTextStatusDidChangeNotification") }
    }
    public typealias Subject = UIAccessibility
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIAccessibility.BoldTextStatusDidChangeMessage? {
      return UIAccessibility.BoldTextStatusDidChangeMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct ClosedCaptioningStatusDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIAccessibilityClosedCaptioningChanged") }
    }
    public typealias Subject = UIAccessibility
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIAccessibility.ClosedCaptioningStatusDidChangeMessage? {
      return UIAccessibility.ClosedCaptioningStatusDidChangeMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct DarkerSystemColorsStatusDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIAccessibilityDarkerSystemColorsStatusDidChangeNotification") }
    }
    public typealias Subject = UIAccessibility
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIAccessibility.DarkerSystemColorsStatusDidChangeMessage? {
      return UIAccessibility.DarkerSystemColorsStatusDidChangeMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct GrayscaleStatusDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIAccessibilityGrayscaleStatusDidChangeNotification") }
    }
    public typealias Subject = UIAccessibility
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIAccessibility.GrayscaleStatusDidChangeMessage? {
      return UIAccessibility.GrayscaleStatusDidChangeMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct InvertColorsStatusDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIAccessibilityInvertColorsChanged") }
    }
    public typealias Subject = UIAccessibility
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIAccessibility.InvertColorsStatusDidChangeMessage? {
      return UIAccessibility.InvertColorsStatusDidChangeMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct AssistiveTouchStatusDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIAccessibilityAssistiveTouchStatusDidChangeNotification") }
    }
    public typealias Subject = UIAccessibility
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIAccessibility.AssistiveTouchStatusDidChangeMessage? {
      return UIAccessibility.AssistiveTouchStatusDidChangeMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct GuidedAccessStatusDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIAccessibilityGuidedAccessStateChanged") }
    }
    public typealias Subject = UIAccessibility
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIAccessibility.GuidedAccessStatusDidChangeMessage? {
      return UIAccessibility.GuidedAccessStatusDidChangeMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct MonoAudioStatusDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIAccessibilityMonoAudioStatusChanged") }
    }
    public typealias Subject = UIAccessibility
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIAccessibility.MonoAudioStatusDidChangeMessage? {
      return UIAccessibility.MonoAudioStatusDidChangeMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct SpeakScreenStatusDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIAccessibilitySpeakScreenStatusDidChangeNotification") }
    }
    public typealias Subject = UIAccessibility
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIAccessibility.SpeakScreenStatusDidChangeMessage? {
      return UIAccessibility.SpeakScreenStatusDidChangeMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct SpeakSelectionStatusDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIAccessibilitySpeakSelectionStatusDidChangeNotification") }
    }
    public typealias Subject = UIAccessibility
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIAccessibility.SpeakSelectionStatusDidChangeMessage? {
      return UIAccessibility.SpeakSelectionStatusDidChangeMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, visionOS 26.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  public struct HearingDevicePairedEarDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIAccessibilityHearingDevicePairedEarDidChangeNotification") }
    }
    public typealias Subject = UIAccessibility
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIAccessibility.HearingDevicePairedEarDidChangeMessage? {
      return UIAccessibility.HearingDevicePairedEarDidChangeMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct ReduceMotionStatusDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIAccessibilityReduceMotionStatusDidChangeNotification") }
    }
    public typealias Subject = UIAccessibility
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIAccessibility.ReduceMotionStatusDidChangeMessage? {
      return UIAccessibility.ReduceMotionStatusDidChangeMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct ShakeToUndoDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIAccessibilityShakeToUndoDidChangeNotification") }
    }
    public typealias Subject = UIAccessibility
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIAccessibility.ShakeToUndoDidChangeMessage? {
      return UIAccessibility.ShakeToUndoDidChangeMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct VoiceOverStatusDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIAccessibilityVoiceOverTouchStatusChanged") }
    }
    public typealias Subject = UIAccessibility
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIAccessibility.VoiceOverStatusDidChangeMessage? {
      return UIAccessibility.VoiceOverStatusDidChangeMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS, introduced: 26.0, deprecated: 26.1)
  @available(macCatalyst, introduced: 26.0, deprecated: 26.1)
  @available(tvOS, introduced: 26.0, deprecated: 26.1)
  @available(visionOS, introduced: 26.0, deprecated: 26.1)
  @available(watchOS, unavailable)
  public struct ButtonShapesEnabledStatusDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIAccessibilityButtonShapesEnabledStatusDidChangeNotification") }
    }
    public typealias Subject = UIAccessibility
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIAccessibility.ButtonShapesEnabledStatusDidChangeMessage? {
      return UIAccessibility.ButtonShapesEnabledStatusDidChangeMessage()
    }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.SwitchControlStatusDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var switchControlStatusDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.SwitchControlStatusDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.ElementFocusedMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var elementFocused: Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.ElementFocusedMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.ReduceTransparencyStatusDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var reduceTransparencyStatusDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.ReduceTransparencyStatusDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.AnnouncementDidFinishMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var announcementDidFinish: Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.AnnouncementDidFinishMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.BoldTextStatusDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var boldTextStatusDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.BoldTextStatusDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.ClosedCaptioningStatusDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var closedCaptioningStatusDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.ClosedCaptioningStatusDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.DarkerSystemColorsStatusDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var darkerSystemColorsStatusDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.DarkerSystemColorsStatusDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.GrayscaleStatusDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var grayscaleStatusDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.GrayscaleStatusDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.InvertColorsStatusDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var invertColorsStatusDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.InvertColorsStatusDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.AssistiveTouchStatusDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var assistiveTouchStatusDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.AssistiveTouchStatusDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.GuidedAccessStatusDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var guidedAccessStatusDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.GuidedAccessStatusDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.MonoAudioStatusDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var monoAudioStatusDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.MonoAudioStatusDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.SpeakScreenStatusDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var speakScreenStatusDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.SpeakScreenStatusDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.SpeakSelectionStatusDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var speakSelectionStatusDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.SpeakSelectionStatusDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.HearingDevicePairedEarDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var hearingDevicePairedEarDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.HearingDevicePairedEarDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.ReduceMotionStatusDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var reduceMotionStatusDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.ReduceMotionStatusDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.ShakeToUndoDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var shakeToUndoDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.ShakeToUndoDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.VoiceOverStatusDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var voiceOverStatusDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.VoiceOverStatusDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS, introduced: 26.0, deprecated: 26.1)
@available(macCatalyst, introduced: 26.0, deprecated: 26.1)
@available(tvOS, introduced: 26.0, deprecated: 26.1)
@available(visionOS, introduced: 26.0, deprecated: 26.1)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.ButtonShapesEnabledStatusDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var buttonShapesEnabledStatusDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIAccessibility.ButtonShapesEnabledStatusDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UITableView {
  /// The typed form of the notification named in `name`.
  public struct SelectionDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UITableViewSelectionDidChangeNotification") }
    }
    public typealias Subject = UITableView
    /// The table view whose selection changed.
    public var tableView: UITableView
    /// A message with the given values.
    public init(tableView: UITableView) {
      self.tableView = tableView
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UITableView.SelectionDidChangeMessage? {
      guard let tableView = notification.object as? UITableView else { return nil }
      return UITableView.SelectionDidChangeMessage(tableView: tableView)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UITableView.SelectionDidChangeMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.tableView)
    }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UITableView.SelectionDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var selectionDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UITableView.SelectionDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UIApplication {
  /// The typed form of the notification named in `name`.
  public struct DidFinishLaunchingMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIApplicationDidFinishLaunchingNotification") }
    }
    public typealias Subject = UIApplication
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIApplication.DidFinishLaunchingMessage? {
      return UIApplication.DidFinishLaunchingMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  public struct DidBecomeActiveMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIApplicationDidBecomeActiveNotification") }
    }
    public typealias Subject = UIApplication
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIApplication.DidBecomeActiveMessage? {
      return UIApplication.DidBecomeActiveMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  public struct DidEnterBackgroundMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIApplicationDidEnterBackgroundNotification") }
    }
    public typealias Subject = UIApplication
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIApplication.DidEnterBackgroundMessage? {
      return UIApplication.DidEnterBackgroundMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  public struct WillEnterForegroundMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIApplicationWillEnterForegroundNotification") }
    }
    public typealias Subject = UIApplication
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIApplication.WillEnterForegroundMessage? {
      return UIApplication.WillEnterForegroundMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  public struct WillResignActiveMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIApplicationWillResignActiveNotification") }
    }
    public typealias Subject = UIApplication
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIApplication.WillResignActiveMessage? {
      return UIApplication.WillResignActiveMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  public struct WillTerminateMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIApplicationWillTerminateNotification") }
    }
    public typealias Subject = UIApplication
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIApplication.WillTerminateMessage? {
      return UIApplication.WillTerminateMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  public struct DidReceiveMemoryWarningMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIApplicationDidReceiveMemoryWarningNotification") }
    }
    public typealias Subject = UIApplication
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIApplication.DidReceiveMemoryWarningMessage? {
      return UIApplication.DidReceiveMemoryWarningMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  public struct SignificantTimeChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIApplicationSignificantTimeChangeNotification") }
    }
    public typealias Subject = UIApplication
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIApplication.SignificantTimeChangeMessage? {
      return UIApplication.SignificantTimeChangeMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  public struct BackgroundRefreshStatusDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIApplicationBackgroundRefreshStatusDidChangeNotification") }
    }
    public typealias Subject = UIApplication
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIApplication.BackgroundRefreshStatusDidChangeMessage? {
      return UIApplication.BackgroundRefreshStatusDidChangeMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  public struct UserDidTakeScreenshotMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIApplicationUserDidTakeScreenshotNotification") }
    }
    public typealias Subject = UIApplication
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIApplication.UserDidTakeScreenshotMessage? {
      return UIApplication.UserDidTakeScreenshotMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  public struct ProtectedDataDidBecomeAvailableMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIApplicationProtectedDataDidBecomeAvailable") }
    }
    public typealias Subject = UIApplication
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIApplication.ProtectedDataDidBecomeAvailableMessage? {
      return UIApplication.ProtectedDataDidBecomeAvailableMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  public struct ProtectedDataWillBecomeUnavailableMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIApplicationProtectedDataWillBecomeUnavailable") }
    }
    public typealias Subject = UIApplication
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIApplication.ProtectedDataWillBecomeUnavailableMessage? {
      return UIApplication.ProtectedDataWillBecomeUnavailableMessage()
    }
  }
  /// The typed form of the notification named in `name`.
  @available(iOS 27.0, macCatalyst 27.0, tvOS 27.0, visionOS 27.0, *)
  @available(watchOS, unavailable)
  public struct SystemPrefersReducedResourceUsageDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIApplicationSystemPrefersReducedResourceUsageDidChangeNotification") }
    }
    public typealias Subject = UIApplication
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIApplication.SystemPrefersReducedResourceUsageDidChangeMessage? {
      return UIApplication.SystemPrefersReducedResourceUsageDidChangeMessage()
    }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.DidFinishLaunchingMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var didFinishLaunching: Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.DidFinishLaunchingMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.DidBecomeActiveMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var didBecomeActive: Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.DidBecomeActiveMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.DidEnterBackgroundMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var didEnterBackground: Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.DidEnterBackgroundMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.WillEnterForegroundMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var willEnterForeground: Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.WillEnterForegroundMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.WillResignActiveMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var willResignActive: Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.WillResignActiveMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.WillTerminateMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var willTerminate: Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.WillTerminateMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.DidReceiveMemoryWarningMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var didReceiveMemoryWarning: Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.DidReceiveMemoryWarningMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.SignificantTimeChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var significantTimeChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.SignificantTimeChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.BackgroundRefreshStatusDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var backgroundRefreshStatusDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.BackgroundRefreshStatusDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.UserDidTakeScreenshotMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var userDidTakeScreenshot: Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.UserDidTakeScreenshotMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.ProtectedDataDidBecomeAvailableMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var protectedDataDidBecomeAvailable: Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.ProtectedDataDidBecomeAvailableMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.ProtectedDataWillBecomeUnavailableMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var protectedDataWillBecomeUnavailable: Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.ProtectedDataWillBecomeUnavailableMessage> {
    get { .init() }
  }
}
@available(iOS 27.0, macCatalyst 27.0, tvOS 27.0, visionOS 27.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.SystemPrefersReducedResourceUsageDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var systemPrefersReducedResourceUsageDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UIApplication.SystemPrefersReducedResourceUsageDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UIWindow {
  /// The typed form of the notification named in `name`.
  public struct DidBecomeVisibleMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIWindowDidBecomeVisibleNotification") }
    }
    public typealias Subject = UIWindow
    /// The window that changed.
    public var window: UIWindow
    /// A message with the given values.
    public init(window: UIWindow) {
      self.window = window
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIWindow.DidBecomeVisibleMessage? {
      guard let window = notification.object as? UIWindow else { return nil }
      return UIWindow.DidBecomeVisibleMessage(window: window)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIWindow.DidBecomeVisibleMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.window)
    }
  }
  /// The typed form of the notification named in `name`.
  public struct DidBecomeHiddenMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIWindowDidBecomeHiddenNotification") }
    }
    public typealias Subject = UIWindow
    /// The window that changed.
    public var window: UIWindow
    /// A message with the given values.
    public init(window: UIWindow) {
      self.window = window
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIWindow.DidBecomeHiddenMessage? {
      guard let window = notification.object as? UIWindow else { return nil }
      return UIWindow.DidBecomeHiddenMessage(window: window)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIWindow.DidBecomeHiddenMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.window)
    }
  }
  /// The typed form of the notification named in `name`.
  public struct DidBecomeKeyMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIWindowDidBecomeKeyNotification") }
    }
    public typealias Subject = UIWindow
    /// The window that changed.
    public var window: UIWindow
    /// A message with the given values.
    public init(window: UIWindow) {
      self.window = window
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIWindow.DidBecomeKeyMessage? {
      guard let window = notification.object as? UIWindow else { return nil }
      return UIWindow.DidBecomeKeyMessage(window: window)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIWindow.DidBecomeKeyMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.window)
    }
  }
  /// The typed form of the notification named in `name`.
  public struct DidResignKeyMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UIWindowDidResignKeyNotification") }
    }
    public typealias Subject = UIWindow
    /// The window that changed.
    public var window: UIWindow
    /// A message with the given values.
    public init(window: UIWindow) {
      self.window = window
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UIWindow.DidResignKeyMessage? {
      guard let window = notification.object as? UIWindow else { return nil }
      return UIWindow.DidResignKeyMessage(window: window)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UIWindow.DidResignKeyMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.window)
    }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIWindow.DidBecomeVisibleMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var didBecomeVisible: Foundation.NotificationCenter.BaseMessageIdentifier<UIWindow.DidBecomeVisibleMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIWindow.DidBecomeHiddenMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var didBecomeHidden: Foundation.NotificationCenter.BaseMessageIdentifier<UIWindow.DidBecomeHiddenMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIWindow.DidBecomeKeyMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var didBecomeKey: Foundation.NotificationCenter.BaseMessageIdentifier<UIWindow.DidBecomeKeyMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UIWindow.DidResignKeyMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var didResignKey: Foundation.NotificationCenter.BaseMessageIdentifier<UIWindow.DidResignKeyMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UITextInputMode {
  /// The typed form of the notification named in `name`.
  public struct CurrentInputModeDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UITextInputCurrentInputModeDidChangeNotification") }
    }
    public typealias Subject = UITextInputMode
    /// A message with no values.
    public init() {}
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UITextInputMode.CurrentInputModeDidChangeMessage? {
      return UITextInputMode.CurrentInputModeDidChangeMessage()
    }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UITextInputMode.CurrentInputModeDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var currentInputModeDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UITextInputMode.CurrentInputModeDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UITextView {
  /// The typed form of the notification named in `name`.
  public struct TextDidBeginEditingMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UITextViewTextDidBeginEditingNotification") }
    }
    public typealias Subject = UITextView
    /// The text view the change happened in.
    public var textView: UITextView
    /// A message with the given values.
    public init(textView: UITextView) {
      self.textView = textView
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UITextView.TextDidBeginEditingMessage? {
      guard let textView = notification.object as? UITextView else { return nil }
      return UITextView.TextDidBeginEditingMessage(textView: textView)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UITextView.TextDidBeginEditingMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.textView)
    }
  }
  /// The typed form of the notification named in `name`.
  public struct TextDidChangeMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UITextViewTextDidChangeNotification") }
    }
    public typealias Subject = UITextView
    /// The text view the change happened in.
    public var textView: UITextView
    /// A message with the given values.
    public init(textView: UITextView) {
      self.textView = textView
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UITextView.TextDidChangeMessage? {
      guard let textView = notification.object as? UITextView else { return nil }
      return UITextView.TextDidChangeMessage(textView: textView)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UITextView.TextDidChangeMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.textView)
    }
  }
  /// The typed form of the notification named in `name`.
  public struct TextDidEndEditingMessage : Foundation.NotificationCenter.MainActorMessage {
    /// The name of the notification this message stands for.
    public static var name: Foundation.Notification.Name {
      get { Foundation.Notification.Name("UITextViewTextDidEndEditingNotification") }
    }
    public typealias Subject = UITextView
    /// The text view the change happened in.
    public var textView: UITextView
    /// A message with the given values.
    public init(textView: UITextView) {
      self.textView = textView
    }
    /// The message a notification carries; nil when it lacks what the message needs.
    @_Concurrency.MainActor public static func makeMessage(_ notification: Foundation.Notification) -> UITextView.TextDidEndEditingMessage? {
      guard let textView = notification.object as? UITextView else { return nil }
      return UITextView.TextDidEndEditingMessage(textView: textView)
    }
    /// The notification that carries the message.
    @_Concurrency.MainActor public static func makeNotification(_ message: UITextView.TextDidEndEditingMessage) -> Foundation.Notification {
      Foundation.Notification(name: name, object: message.textView)
    }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UITextView.TextDidBeginEditingMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var textDidBeginEditing: Foundation.NotificationCenter.BaseMessageIdentifier<UITextView.TextDidBeginEditingMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UITextView.TextDidChangeMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var textDidChange: Foundation.NotificationCenter.BaseMessageIdentifier<UITextView.TextDidChangeMessage> {
    get { .init() }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension Foundation.NotificationCenter.MessageIdentifier where Self == Foundation.NotificationCenter.BaseMessageIdentifier<UITextView.TextDidEndEditingMessage> {
  /// The identifier to observe the message by.
  @_alwaysEmitIntoClient public static var textDidEndEditing: Foundation.NotificationCenter.BaseMessageIdentifier<UITextView.TextDidEndEditingMessage> {
    get { .init() }
  }
}
