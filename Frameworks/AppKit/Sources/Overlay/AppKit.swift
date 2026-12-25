// The Swift API of AppKit that has no Objective-C header: the declarations the SDK's
// module interface lists, as stubs that stop the program (Scripts/stub-interface.py),
// with a body where a stub cannot stand in. Written bodies replace stubs as the
// behavior is written from the documentation.
@_exported import Accessibility
@_exported import CoreGraphics
import CoreText
import CoreTransferable
import Darwin
import DataDetection
@_exported import DeveloperToolsSupport
import Foundation
import IOKit
import OSLog
import OpenGL
import Swift
import Symbols
import UniformTypeIdentifiers.UTType
import UniformTypeIdentifiers
@_exported import _Concurrency
import _StringProcessing
import _SwiftConcurrencyShims
import Darwin.Mach.message
/// Left or right, on screen.
@available(macCatalyst 18.0, macOS 15.0, *)
@frozen public enum NSHorizontalDirection : Swift::Int8, Swift::CaseIterable, Swift::Codable {
  case left
  case right
  /// A set of directions, one bit each.
  @frozen public struct Set : Swift::OptionSet, Swift::Equatable, Swift::Hashable {
    public typealias Element = AppKit::NSHorizontalDirection.AppKit::Set
    public typealias RawValue = Swift::Int8
    /// The bits of the set: bit n stands for the direction whose raw value is n.
    public let rawValue: AppKit::NSHorizontalDirection.AppKit::Set.AppKit::RawValue
    /// A set with these bits.
    public init(rawValue: AppKit::NSHorizontalDirection.AppKit::Set.AppKit::RawValue) { self.rawValue = rawValue }
    /// The set of the left direction alone.
    public static var left: AppKit::NSHorizontalDirection.AppKit::Set { Self(.left) }
    /// The set of the right direction alone.
    public static var right: AppKit::NSHorizontalDirection.AppKit::Set { Self(.right) }
    /// Both directions.
    public static var all: AppKit::NSHorizontalDirection.AppKit::Set { [.left, .right] }
    /// The set of one direction.
    public init(_ direction: AppKit::NSHorizontalDirection) { self.init(rawValue: 1 << direction.rawValue) }
    @available(macOS 15.0, macCatalyst 18.0, *)
    public typealias ArrayLiteralElement = AppKit::NSHorizontalDirection.AppKit::Set.AppKit::Element
  }
  /// The direction of a raw value: 0 for left, 1 for right; nil for any other.
  public init?(rawValue: Swift::Int8) {
    switch rawValue {
    case 0: self = .left
    case 1: self = .right
    default: return nil
    }
  }
  @available(macOS 15.0, macCatalyst 18.0, *)
  public typealias AllCases = [AppKit::NSHorizontalDirection]
  @available(macOS 15.0, macCatalyst 18.0, *)
  public typealias RawValue = Swift::Int8
  /// Both directions, left first.
  nonisolated public static var allCases: [AppKit::NSHorizontalDirection] {
    get { [.left, .right] }
  }
  /// 0 for left, 1 for right.
  public var rawValue: Swift::Int8 {
    get {
      switch self {
      case .left: 0
      case .right: 1
      }
    }
  }
}
extension AppKit::NSHorizontalDirection.AppKit::Set {
  /// Whether the set holds the direction.
  @available(macCatalyst 18.0, macOS 15.0, *)
  public func contains(_ member: AppKit::NSHorizontalDirection) -> Swift::Bool { contains(Self(member)) }
  /// Adds the direction; reports whether it was missing.
  @available(macCatalyst 18.0, macOS 15.0, *)
  @discardableResult
  public mutating func insert(_ newMember: __owned AppKit::NSHorizontalDirection) -> (inserted: Swift::Bool, memberAfterInsert: AppKit::NSHorizontalDirection) {
    let missing = !contains(newMember)
    self = Self(rawValue: rawValue | Self(newMember).rawValue)
    return (missing, newMember)
  }
  /// Takes the direction out; returns it if the set held it.
  @available(macCatalyst 18.0, macOS 15.0, *)
  @discardableResult
  public mutating func remove(_ member: AppKit::NSHorizontalDirection) -> AppKit::NSHorizontalDirection? {
    guard contains(member) else { return nil }
    self = Self(rawValue: rawValue & ~Self(member).rawValue)
    return member
  }
  /// Adds the direction; returns it if the set already held it.
  @available(macCatalyst 18.0, macOS 15.0, *)
  @discardableResult
  public mutating func update(with newMember: __owned AppKit::NSHorizontalDirection) -> AppKit::NSHorizontalDirection? {
    insert(newMember).inserted ? nil : newMember
  }
}
extension AppKit::NSHorizontalDirection {
  /// The direction toward the start of a line: left in left-to-right layout, right otherwise.
  @available(macOS 15.0, *)
  public static func leading(relativeTo layoutDirection: AppKit::NSUserInterfaceLayoutDirection) -> AppKit::NSHorizontalDirection {
    layoutDirection == .rightToLeft ? .right : .left
  }
  /// The direction toward the end of a line: right in left-to-right layout, left otherwise.
  @available(macOS 15.0, *)
  public static func trailing(relativeTo layoutDirection: AppKit::NSUserInterfaceLayoutDirection) -> AppKit::NSHorizontalDirection {
    layoutDirection == .rightToLeft ? .left : .right
  }
}
/// Up or down, on screen.
@available(macCatalyst 18.0, macOS 15.0, *)
@frozen public enum NSVerticalDirection : Swift::Int8, Swift::CaseIterable, Swift::Codable {
  case up
  case down
  /// A set of directions, one bit each.
  @frozen public struct Set : Swift::OptionSet, Swift::Equatable, Swift::Hashable {
    public typealias Element = AppKit::NSVerticalDirection.AppKit::Set
    public typealias RawValue = Swift::Int8
    /// The bits of the set: bit n stands for the direction whose raw value is n.
    public let rawValue: AppKit::NSVerticalDirection.AppKit::Set.AppKit::RawValue
    /// A set with these bits.
    public init(rawValue: AppKit::NSVerticalDirection.AppKit::Set.AppKit::RawValue) { self.rawValue = rawValue }
    /// The set of the up direction alone.
    public static var up: AppKit::NSVerticalDirection.AppKit::Set { Self(.up) }
    /// The set of the down direction alone.
    public static var down: AppKit::NSVerticalDirection.AppKit::Set { Self(.down) }
    /// Both directions.
    public static var all: AppKit::NSVerticalDirection.AppKit::Set { [.up, .down] }
    /// The set of one direction.
    public init(_ direction: AppKit::NSVerticalDirection) { self.init(rawValue: 1 << direction.rawValue) }
    @available(macOS 15.0, macCatalyst 18.0, *)
    public typealias ArrayLiteralElement = AppKit::NSVerticalDirection.AppKit::Set.AppKit::Element
  }
  /// The direction of a raw value: 0 for up, 1 for down; nil for any other.
  public init?(rawValue: Swift::Int8) {
    switch rawValue {
    case 0: self = .up
    case 1: self = .down
    default: return nil
    }
  }
  @available(macOS 15.0, macCatalyst 18.0, *)
  public typealias AllCases = [AppKit::NSVerticalDirection]
  @available(macOS 15.0, macCatalyst 18.0, *)
  public typealias RawValue = Swift::Int8
  /// Both directions, up first.
  nonisolated public static var allCases: [AppKit::NSVerticalDirection] {
    get { [.up, .down] }
  }
  /// 0 for up, 1 for down.
  public var rawValue: Swift::Int8 {
    get {
      switch self {
      case .up: 0
      case .down: 1
      }
    }
  }
}
extension AppKit::NSVerticalDirection.AppKit::Set {
  /// Whether the set holds the direction.
  @available(macCatalyst 18.0, macOS 15.0, *)
  public func contains(_ member: AppKit::NSVerticalDirection) -> Swift::Bool { contains(Self(member)) }
  /// Adds the direction; reports whether it was missing.
  @available(macCatalyst 18.0, macOS 15.0, *)
  @discardableResult
  public mutating func insert(_ newMember: __owned AppKit::NSVerticalDirection) -> (inserted: Swift::Bool, memberAfterInsert: AppKit::NSVerticalDirection) {
    let missing = !contains(newMember)
    self = Self(rawValue: rawValue | Self(newMember).rawValue)
    return (missing, newMember)
  }
  /// Takes the direction out; returns it if the set held it.
  @available(macCatalyst 18.0, macOS 15.0, *)
  @discardableResult
  public mutating func remove(_ member: AppKit::NSVerticalDirection) -> AppKit::NSVerticalDirection? {
    guard contains(member) else { return nil }
    self = Self(rawValue: rawValue & ~Self(member).rawValue)
    return member
  }
  /// Adds the direction; returns it if the set already held it.
  @available(macCatalyst 18.0, macOS 15.0, *)
  @discardableResult
  public mutating func update(with newMember: __owned AppKit::NSVerticalDirection) -> AppKit::NSVerticalDirection? {
    insert(newMember).inserted ? nil : newMember
  }
}
@available(macOS 14.0, *)
extension AppKit::NSShadow : @unchecked Swift::Sendable {
}
@available(macOS 27.0, *)
extension AppKit::NSTextView {
  /// The typed form of `NSTextDidBeginEditingNotification`: what the notification carries, as properties.
  public struct DidBeginEditingMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSTextDidBeginEditingNotification") }
  }
    /// The text object the notification is about.
    public var text: AppKit::NSText
    /// A message with these values.
    public init(text: AppKit::NSText) { self.text = text }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSText
  }
  /// The typed form of `NSTextDidEndEditingNotification`: what the notification carries, as properties.
  public struct DidEndEditingMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSText
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSTextDidEndEditingNotification") }
  }
    /// The text object the notification is about.
    public var text: AppKit::NSText
    /// How editing ended: one of the NSTextMovement values, when the poster gave one.
    public var textMovement: Swift::Int?
    /// A message with these values.
    public init(text: AppKit::NSText, textMovement: Swift::Int? = nil) { self.text = text; self.textMovement = textMovement }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSTextView.AppKit::DidEndEditingMessage? {
      guard let text = notification.object as? NSText else { return nil }
      let textMovement = notification.userInfo?["NSTextMovement"] as? Int
      return Self(text: text, textMovement: textMovement)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSTextView.AppKit::DidEndEditingMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      if let value = message.textMovement { info["NSTextMovement"] = value }
      return Notification(name: name, object: message.text, userInfo: info.isEmpty ? nil : info)
    }
  }
  /// The typed form of `NSTextDidChangeNotification`: what the notification carries, as properties.
  public struct DidChangeMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSTextDidChangeNotification") }
  }
    /// The text object the notification is about.
    public var text: AppKit::NSText
    /// A message with these values.
    public init(text: AppKit::NSText) { self.text = text }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSText
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTextView.AppKit::DidBeginEditingMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didBeginEditing: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTextView.AppKit::DidBeginEditingMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTextView.AppKit::DidEndEditingMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didEndEditing: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTextView.AppKit::DidEndEditingMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTextView.AppKit::DidChangeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didChange: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTextView.AppKit::DidChangeMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension AppKit::NSScrollView {
  /// The typed form of `NSScrollViewWillStartLiveMagnifyNotification`: what the notification carries, as properties.
  public struct WillStartLiveMagnifyMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSScrollViewWillStartLiveMagnifyNotification") }
  }
    /// The scrollView the notification carries.
    public var scrollView: AppKit::NSScrollView
    /// A message with these values.
    public init(scrollView: AppKit::NSScrollView) { self.scrollView = scrollView }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSScrollView
  }
  /// The typed form of `NSScrollViewDidEndLiveMagnifyNotification`: what the notification carries, as properties.
  public struct DidEndLiveMagnifyMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSScrollViewDidEndLiveMagnifyNotification") }
  }
    /// The scrollView the notification carries.
    public var scrollView: AppKit::NSScrollView
    /// A message with these values.
    public init(scrollView: AppKit::NSScrollView) { self.scrollView = scrollView }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSScrollView
  }
  /// The typed form of `NSScrollViewWillStartLiveScrollNotification`: what the notification carries, as properties.
  public struct WillStartLiveScrollMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSScrollViewWillStartLiveScrollNotification") }
  }
    /// The scrollView the notification carries.
    public var scrollView: AppKit::NSScrollView
    /// A message with these values.
    public init(scrollView: AppKit::NSScrollView) { self.scrollView = scrollView }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSScrollView
  }
  /// The typed form of `NSScrollViewDidLiveScrollNotification`: what the notification carries, as properties.
  public struct DidLiveScrollMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSScrollViewDidLiveScrollNotification") }
  }
    /// The scrollView the notification carries.
    public var scrollView: AppKit::NSScrollView
    /// A message with these values.
    public init(scrollView: AppKit::NSScrollView) { self.scrollView = scrollView }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSScrollView
  }
  /// The typed form of `NSScrollViewDidEndLiveScrollNotification`: what the notification carries, as properties.
  public struct DidEndLiveScrollMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSScrollViewDidEndLiveScrollNotification") }
  }
    /// The scrollView the notification carries.
    public var scrollView: AppKit::NSScrollView
    /// A message with these values.
    public init(scrollView: AppKit::NSScrollView) { self.scrollView = scrollView }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSScrollView
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSScrollView.AppKit::WillStartLiveMagnifyMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willStartLiveMagnify: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSScrollView.AppKit::WillStartLiveMagnifyMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSScrollView.AppKit::DidEndLiveMagnifyMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didEndLiveMagnify: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSScrollView.AppKit::DidEndLiveMagnifyMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSScrollView.AppKit::WillStartLiveScrollMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willStartLiveScroll: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSScrollView.AppKit::WillStartLiveScrollMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSScrollView.AppKit::DidLiveScrollMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didLiveScroll: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSScrollView.AppKit::DidLiveScrollMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSScrollView.AppKit::DidEndLiveScrollMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didEndLiveScroll: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSScrollView.AppKit::DidEndLiveScrollMessage> {
    get { .init() }
  }
}
@available(macOS 26.0, *)
extension AppKit::NSView {
  /// A part of a view to lay content out in: its safe area or its margins, optionally kept clear of the window's rounded corners.
  public struct LayoutRegion : Swift::Hashable, Swift::Equatable {
    /// The axis along which a region gives way to a rounded corner.
    public enum AdaptivityAxis : Swift::Equatable {
      /// The region shrinks from the side to clear the corner.
      case horizontal
      /// The region shrinks from the top or bottom to clear the corner.
      case vertical
      /// Whether both are the same axis.
      public static func == (a: AppKit::NSView.AppKit::LayoutRegion.AppKit::AdaptivityAxis, b: AppKit::NSView.AppKit::LayoutRegion.AppKit::AdaptivityAxis) -> Swift::Bool {
        switch (a, b) {
        case (.horizontal, .horizontal), (.vertical, .vertical): true
        default: false
        }
      }
      /// Feeds the axis to the hasher.
      public func hash(into hasher: inout Swift::Hasher) { hasher.combine(self == .horizontal ? 0 : 1) }
      /// The hash of the axis.
      public var hashValue: Swift::Int {
    get { _hashValue(for: self) }
  }
    }
    /// Whether the region is the safe area (or else the margins).
    private var isSafeArea: Swift::Bool
    /// The axis the region yields to corners along, if any.
    private var cornerAdaptation: AppKit::NSView.AppKit::LayoutRegion.AppKit::AdaptivityAxis?
    private init(isSafeArea: Swift::Bool, cornerAdaptation: AppKit::NSView.AppKit::LayoutRegion.AppKit::AdaptivityAxis?) {
      self.isSafeArea = isSafeArea
      self.cornerAdaptation = cornerAdaptation
    }
    /// The view's safe area, clear of corners along the axis given.
    public static func safeArea(cornerAdaptation: AppKit::NSView.AppKit::LayoutRegion.AppKit::AdaptivityAxis? = nil) -> AppKit::NSView.AppKit::LayoutRegion { Self(isSafeArea: true, cornerAdaptation: cornerAdaptation) }
    /// The view's margins, clear of corners along the axis given.
    public static func margins(cornerAdaptation: AppKit::NSView.AppKit::LayoutRegion.AppKit::AdaptivityAxis? = nil) -> AppKit::NSView.AppKit::LayoutRegion { Self(isSafeArea: false, cornerAdaptation: cornerAdaptation) }
    /// Whether both name the same area with the same corner adaptation.
    public static func == (a: AppKit::NSView.AppKit::LayoutRegion, b: AppKit::NSView.AppKit::LayoutRegion) -> Swift::Bool {
      a.isSafeArea == b.isSafeArea && a.cornerAdaptation == b.cornerAdaptation
    }
    /// Feeds the area and the corner adaptation to the hasher.
    public func hash(into hasher: inout Swift::Hasher) {
      hasher.combine(isSafeArea)
      hasher.combine(cornerAdaptation)
    }
    /// The hash of the region.
    public var hashValue: Swift::Int {
    get { _hashValue(for: self) }
  }
    /// The Objective-C region object of the same area.
    fileprivate var objectiveCRegion: AppKit::__NSViewLayoutRegion {
      let axis: AppKit::NSViewLayoutRegionAdaptivityAxis
      switch cornerAdaptation {
      case nil: axis = .none
      case .horizontal?: axis = .horizontal
      case .vertical?: axis = .vertical
      }
      return isSafeArea ? .safeAreaLayoutRegion(withCornerAdaptation: axis) : .marginsLayoutRegion(withCornerAdaptation: axis)
    }
  }
  /// A layout guide that follows the region.
  @_Concurrency::MainActor @preconcurrency public func layoutGuide(for region: AppKit::NSView.AppKit::LayoutRegion) -> AppKit::NSLayoutGuide { __layoutGuide(for: region.objectiveCRegion) }
  /// How far the region lies inside each edge of the view's bounds.
  @_Concurrency::MainActor @preconcurrency public func edgeInsets(for region: AppKit::NSView.AppKit::LayoutRegion) -> Foundation::NSEdgeInsets { __edgeInsets(for: region.objectiveCRegion) }
  /// The region's rectangle, in the view's coordinates.
  @_Concurrency::MainActor @preconcurrency public func rect(for region: AppKit::NSView.AppKit::LayoutRegion) -> Foundation::NSRect { __rect(for: region.objectiveCRegion) }
}
@available(macOS 27.0, *)
extension AppKit::NSTextView {
  /// The typed form of `NSTextViewWillChangeNotifyingTextViewNotification`: what the notification carries, as properties.
  public struct WillChangeNotifyingTextViewMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSTextView
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSTextViewWillChangeNotifyingTextViewNotification") }
  }
    /// The text view the notification is about.
    public var textView: AppKit::NSTextView
    /// The text view that posted the text notifications before the change.
    public var oldNotifyingTextView: AppKit::NSTextView?
    /// The text view that posts the text notifications after the change.
    public var newNotifyingTextView: AppKit::NSTextView?
    /// A message with these values.
    public init(textView: AppKit::NSTextView, oldNotifyingTextView: AppKit::NSTextView? = nil, newNotifyingTextView: AppKit::NSTextView? = nil) { self.textView = textView; self.oldNotifyingTextView = oldNotifyingTextView; self.newNotifyingTextView = newNotifyingTextView }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSTextView.AppKit::WillChangeNotifyingTextViewMessage? {
      guard let textView = notification.object as? NSTextView else { return nil }
      let oldNotifyingTextView = notification.userInfo?["NSOldNotifyingTextView"] as? NSTextView
      let newNotifyingTextView = notification.userInfo?["NSNewNotifyingTextView"] as? NSTextView
      return Self(textView: textView, oldNotifyingTextView: oldNotifyingTextView, newNotifyingTextView: newNotifyingTextView)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSTextView.AppKit::WillChangeNotifyingTextViewMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      if let value = message.oldNotifyingTextView { info["NSOldNotifyingTextView"] = value }
      if let value = message.newNotifyingTextView { info["NSNewNotifyingTextView"] = value }
      return Notification(name: name, object: message.textView, userInfo: info.isEmpty ? nil : info)
    }
  }
  /// The typed form of `NSTextViewDidChangeSelectionNotification`: what the notification carries, as properties.
  public struct DidChangeSelectionMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSTextView
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSTextViewDidChangeSelectionNotification") }
  }
    /// The text view the notification is about.
    public var textView: AppKit::NSTextView
    /// The selection before the change, when the poster gave it.
    public var oldSelectedCharacterRange: Foundation::NSRange?
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSTextView.AppKit::DidChangeSelectionMessage? {
      guard let textView = notification.object as? NSTextView else { return nil }
      let oldSelectedCharacterRange = notification.userInfo?["NSOldSelectedCharacterRange"] as? NSRange
      return Self(textView: textView, oldSelectedCharacterRange: oldSelectedCharacterRange)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSTextView.AppKit::DidChangeSelectionMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      if let value = message.oldSelectedCharacterRange { info["NSOldSelectedCharacterRange"] = value }
      return Notification(name: name, object: message.textView, userInfo: info.isEmpty ? nil : info)
    }
  }
  /// The typed form of `NSTextViewDidChangeTypingAttributesNotification`: what the notification carries, as properties.
  public struct DidChangeTypingAttributesMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSTextView
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSTextViewDidChangeTypingAttributesNotification") }
  }
    /// The text view the notification is about.
    public var textView: AppKit::NSTextView
    /// A message with these values.
    public init(textView: AppKit::NSTextView) { self.textView = textView }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSTextView.AppKit::DidChangeTypingAttributesMessage? {
      guard let textView = notification.object as? NSTextView else { return nil }
      return Self(textView: textView)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSTextView.AppKit::DidChangeTypingAttributesMessage) -> Foundation::Notification {
      Notification(name: name, object: message.textView)
    }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTextView.AppKit::WillChangeNotifyingTextViewMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willChangeNotifyingTextView: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTextView.AppKit::WillChangeNotifyingTextViewMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTextView.AppKit::DidChangeSelectionMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didChangeSelection: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTextView.AppKit::DidChangeSelectionMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTextView.AppKit::DidChangeTypingAttributesMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didChangeTypingAttributes: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTextView.AppKit::DidChangeTypingAttributesMessage> {
    get { .init() }
  }
}
/// Something that marks a view as needing new layout, display or measurement when a property it wraps changes.
@available(swift 5.1)
@available(macOS 12, *)
public protocol NSViewInvalidating {
  func invalidate(view: AppKit::NSView)
}
extension AppKit::NSView {
  @available(swift 5.1)
  @available(macOS 12, *)
  /// A property wrapper for a view property: changing the value to a different one invalidates what the invalidation names, such as display or layout.
  @propertyWrapper public struct Invalidating<Value, InvalidationType> where Value : Swift::Equatable, InvalidationType : AppKit::NSViewInvalidating {
    @available(*, unavailable, message: "@NSView.Invalidating can only be used on subclasses of NSView")
    /// The value; usable only through the enclosing view.
    public var wrappedValue: Value {
    get { storedValue }
    set { storedValue = newValue }
  }
    /// The current value.
    private var storedValue: Value
    /// What changing the value invalidates.
    private let invalidation: InvalidationType
    /// Wraps the initial value with the invalidation to apply on change.
    public init(wrappedValue: Value, _ invalidation: InvalidationType) {
      storedValue = wrappedValue
      self.invalidation = invalidation
    }
    /// Wraps the initial value with 2 invalidations, applied in order on change.
    public init<InvalidationType1, InvalidationType2>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2) where InvalidationType == AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType1, InvalidationType2>, InvalidationType1 : AppKit::NSViewInvalidating, InvalidationType2 : AppKit::NSViewInvalidating { self.init(wrappedValue: wrappedValue, Invalidations.Tuple(invalidation1, invalidation2)) }
    /// Wraps the initial value with 3 invalidations, applied in order on change.
    public init<InvalidationType1, InvalidationType2, InvalidationType3>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3) where InvalidationType == AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType1, InvalidationType2>, InvalidationType3>, InvalidationType1 : AppKit::NSViewInvalidating, InvalidationType2 : AppKit::NSViewInvalidating, InvalidationType3 : AppKit::NSViewInvalidating { self.init(wrappedValue: wrappedValue, Invalidations.Tuple(Invalidations.Tuple(invalidation1, invalidation2), invalidation3)) }
    /// Wraps the initial value with 4 invalidations, applied in order on change.
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4) where InvalidationType == AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType1, InvalidationType2>, AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType3, InvalidationType4>>, InvalidationType1 : AppKit::NSViewInvalidating, InvalidationType2 : AppKit::NSViewInvalidating, InvalidationType3 : AppKit::NSViewInvalidating, InvalidationType4 : AppKit::NSViewInvalidating { self.init(wrappedValue: wrappedValue, Invalidations.Tuple(Invalidations.Tuple(invalidation1, invalidation2), Invalidations.Tuple(invalidation3, invalidation4))) }
    /// Wraps the initial value with 5 invalidations, applied in order on change.
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5) where InvalidationType == AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType1, InvalidationType2>, AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType3, InvalidationType4>>, InvalidationType5>, InvalidationType1 : AppKit::NSViewInvalidating, InvalidationType2 : AppKit::NSViewInvalidating, InvalidationType3 : AppKit::NSViewInvalidating, InvalidationType4 : AppKit::NSViewInvalidating, InvalidationType5 : AppKit::NSViewInvalidating { self.init(wrappedValue: wrappedValue, Invalidations.Tuple(Invalidations.Tuple(Invalidations.Tuple(invalidation1, invalidation2), Invalidations.Tuple(invalidation3, invalidation4)), invalidation5)) }
    /// Wraps the initial value with 6 invalidations, applied in order on change.
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6) where InvalidationType == AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType1, InvalidationType2>, AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType3, InvalidationType4>>, AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType5, InvalidationType6>>, InvalidationType1 : AppKit::NSViewInvalidating, InvalidationType2 : AppKit::NSViewInvalidating, InvalidationType3 : AppKit::NSViewInvalidating, InvalidationType4 : AppKit::NSViewInvalidating, InvalidationType5 : AppKit::NSViewInvalidating, InvalidationType6 : AppKit::NSViewInvalidating { self.init(wrappedValue: wrappedValue, Invalidations.Tuple(Invalidations.Tuple(Invalidations.Tuple(invalidation1, invalidation2), Invalidations.Tuple(invalidation3, invalidation4)), Invalidations.Tuple(invalidation5, invalidation6))) }
    /// Wraps the initial value with 7 invalidations, applied in order on change.
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6, InvalidationType7>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6, _ invalidation7: InvalidationType7) where InvalidationType == AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType1, InvalidationType2>, AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType3, InvalidationType4>>, AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType5, InvalidationType6>, InvalidationType7>>, InvalidationType1 : AppKit::NSViewInvalidating, InvalidationType2 : AppKit::NSViewInvalidating, InvalidationType3 : AppKit::NSViewInvalidating, InvalidationType4 : AppKit::NSViewInvalidating, InvalidationType5 : AppKit::NSViewInvalidating, InvalidationType6 : AppKit::NSViewInvalidating, InvalidationType7 : AppKit::NSViewInvalidating { self.init(wrappedValue: wrappedValue, Invalidations.Tuple(Invalidations.Tuple(Invalidations.Tuple(invalidation1, invalidation2), Invalidations.Tuple(invalidation3, invalidation4)), Invalidations.Tuple(Invalidations.Tuple(invalidation5, invalidation6), invalidation7))) }
    /// Wraps the initial value with 8 invalidations, applied in order on change.
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6, InvalidationType7, InvalidationType8>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6, _ invalidation7: InvalidationType7, _ invalidation8: InvalidationType8) where InvalidationType == AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType1, InvalidationType2>, AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType3, InvalidationType4>>, AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType5, InvalidationType6>, AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType7, InvalidationType8>>>, InvalidationType1 : AppKit::NSViewInvalidating, InvalidationType2 : AppKit::NSViewInvalidating, InvalidationType3 : AppKit::NSViewInvalidating, InvalidationType4 : AppKit::NSViewInvalidating, InvalidationType5 : AppKit::NSViewInvalidating, InvalidationType6 : AppKit::NSViewInvalidating, InvalidationType7 : AppKit::NSViewInvalidating, InvalidationType8 : AppKit::NSViewInvalidating { self.init(wrappedValue: wrappedValue, Invalidations.Tuple(Invalidations.Tuple(Invalidations.Tuple(invalidation1, invalidation2), Invalidations.Tuple(invalidation3, invalidation4)), Invalidations.Tuple(Invalidations.Tuple(invalidation5, invalidation6), Invalidations.Tuple(invalidation7, invalidation8)))) }
    /// Wraps the initial value with 9 invalidations, applied in order on change.
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6, InvalidationType7, InvalidationType8, InvalidationType9>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6, _ invalidation7: InvalidationType7, _ invalidation8: InvalidationType8, _ invalidation9: InvalidationType9) where InvalidationType == AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType1, InvalidationType2>, AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType3, InvalidationType4>>, AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType5, InvalidationType6>, AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType7, InvalidationType8>>>, InvalidationType9>, InvalidationType1 : AppKit::NSViewInvalidating, InvalidationType2 : AppKit::NSViewInvalidating, InvalidationType3 : AppKit::NSViewInvalidating, InvalidationType4 : AppKit::NSViewInvalidating, InvalidationType5 : AppKit::NSViewInvalidating, InvalidationType6 : AppKit::NSViewInvalidating, InvalidationType7 : AppKit::NSViewInvalidating, InvalidationType8 : AppKit::NSViewInvalidating, InvalidationType9 : AppKit::NSViewInvalidating { self.init(wrappedValue: wrappedValue, Invalidations.Tuple(Invalidations.Tuple(Invalidations.Tuple(Invalidations.Tuple(invalidation1, invalidation2), Invalidations.Tuple(invalidation3, invalidation4)), Invalidations.Tuple(Invalidations.Tuple(invalidation5, invalidation6), Invalidations.Tuple(invalidation7, invalidation8))), invalidation9)) }
    /// Wraps the initial value with 10 invalidations, applied in order on change.
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6, InvalidationType7, InvalidationType8, InvalidationType9, InvalidationType10>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6, _ invalidation7: InvalidationType7, _ invalidation8: InvalidationType8, _ invalidation9: InvalidationType9, _ invalidation10: InvalidationType10) where InvalidationType == AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType1, InvalidationType2>, AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType3, InvalidationType4>>, AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType5, InvalidationType6>, AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType7, InvalidationType8>>>, AppKit::NSView.AppKit::Invalidations.AppKit::Tuple<InvalidationType9, InvalidationType10>>, InvalidationType1 : AppKit::NSViewInvalidating, InvalidationType2 : AppKit::NSViewInvalidating, InvalidationType3 : AppKit::NSViewInvalidating, InvalidationType4 : AppKit::NSViewInvalidating, InvalidationType5 : AppKit::NSViewInvalidating, InvalidationType6 : AppKit::NSViewInvalidating, InvalidationType7 : AppKit::NSViewInvalidating, InvalidationType8 : AppKit::NSViewInvalidating, InvalidationType9 : AppKit::NSViewInvalidating, InvalidationType10 : AppKit::NSViewInvalidating { self.init(wrappedValue: wrappedValue, Invalidations.Tuple(Invalidations.Tuple(Invalidations.Tuple(Invalidations.Tuple(invalidation1, invalidation2), Invalidations.Tuple(invalidation3, invalidation4)), Invalidations.Tuple(Invalidations.Tuple(invalidation5, invalidation6), Invalidations.Tuple(invalidation7, invalidation8))), Invalidations.Tuple(invalidation9, invalidation10))) }
    /// Reads the value from the view, or stores a new one and, when it differs, invalidates the view.
    public static subscript<EnclosingSelf>(_enclosingInstance observed: EnclosingSelf, wrapped wrappedKeyPath: Swift::ReferenceWritableKeyPath<EnclosingSelf, Value>, storage storageKeyPath: Swift::ReferenceWritableKeyPath<EnclosingSelf, AppKit::NSView.AppKit::Invalidating<Value, InvalidationType>>) -> Value where EnclosingSelf : AppKit::NSView {
    get { observed[keyPath: storageKeyPath].storedValue }
    set {
      let oldValue = observed[keyPath: storageKeyPath].storedValue
      observed[keyPath: storageKeyPath].storedValue = newValue
      if oldValue != newValue {
        observed[keyPath: storageKeyPath].invalidation.invalidate(view: observed)
      }
    }
  }
  }
}
@available(swift 5.1)
@available(macOS 12, *)
extension AppKit::NSViewInvalidating where Self == AppKit::NSView.AppKit::Invalidations.AppKit::Display {
  /// Marks the whole view as needing display.
  @_alwaysEmitIntoClient public static var display: AppKit::NSView.AppKit::Invalidations.AppKit::Display {
    get { .init() }
  }
}
@available(swift 5.1)
@available(macOS 12, *)
extension AppKit::NSViewInvalidating where Self == AppKit::NSView.AppKit::Invalidations.AppKit::Layout {
  /// Marks the view as needing layout.
  @_alwaysEmitIntoClient public static var layout: AppKit::NSView.AppKit::Invalidations.AppKit::Layout {
    get { .init() }
  }
}
@available(swift 5.1)
@available(macOS 12, *)
extension AppKit::NSViewInvalidating where Self == AppKit::NSView.AppKit::Invalidations.AppKit::Constraints {
  /// Marks the view's constraints as needing an update.
  @_alwaysEmitIntoClient public static var constraints: AppKit::NSView.AppKit::Invalidations.AppKit::Constraints {
    get { .init() }
  }
}
@available(swift 5.1)
@available(macOS 12, *)
extension AppKit::NSViewInvalidating where Self == AppKit::NSView.AppKit::Invalidations.AppKit::IntrinsicContentSize {
  /// Invalidates the view's intrinsic content size.
  @_alwaysEmitIntoClient public static var intrinsicContentSize: AppKit::NSView.AppKit::Invalidations.AppKit::IntrinsicContentSize {
    get { .init() }
  }
}
@available(swift 5.1)
@available(macOS 12, *)
extension AppKit::NSViewInvalidating where Self == AppKit::NSView.AppKit::Invalidations.AppKit::RestorableState {
  /// Marks the view's restorable state as changed.
  @_alwaysEmitIntoClient public static var restorableState: AppKit::NSView.AppKit::Invalidations.AppKit::RestorableState {
    get { .init() }
  }
}
extension AppKit::NSView {
  @available(swift 5.1)
  @available(macOS 12, *)
  /// The invalidations an `Invalidating` property can apply.
  public enum Invalidations {
    /// Marks the whole view as needing display.
    public struct Display : AppKit::NSViewInvalidating {
      /// The invalidation.
      public init() {}
      /// Marks the whole view as needing display of the view given.
      public func invalidate(view: AppKit::NSView) { view.needsDisplay = true }
    }
    /// Marks the view as needing layout.
    public struct Layout : AppKit::NSViewInvalidating {
      /// The invalidation.
      public init() {}
      /// Marks the view as needing layout of the view given.
      public func invalidate(view: AppKit::NSView) { view.needsLayout = true }
    }
    /// Marks the view's constraints as needing an update.
    public struct Constraints : AppKit::NSViewInvalidating {
      /// The invalidation.
      public init() {}
      /// Marks the view's constraints as needing an update of the view given.
      public func invalidate(view: AppKit::NSView) { view.needsUpdateConstraints = true }
    }
    /// Invalidates the view's intrinsic content size.
    public struct IntrinsicContentSize : AppKit::NSViewInvalidating {
      /// The invalidation.
      public init() {}
      /// Invalidates the view's intrinsic content size of the view given.
      public func invalidate(view: AppKit::NSView) { view.invalidateIntrinsicContentSize() }
    }
    /// Marks the view's restorable state as changed.
    public struct RestorableState : AppKit::NSViewInvalidating {
      /// The invalidation.
      public init() {}
      /// Marks the view's restorable state as changed of the view given.
      public func invalidate(view: AppKit::NSView) { view.invalidateRestorableState() }
    }
    /// Two invalidations applied one after the other.
    public struct Tuple<Invalidation1, Invalidation2> : AppKit::NSViewInvalidating where Invalidation1 : AppKit::NSViewInvalidating, Invalidation2 : AppKit::NSViewInvalidating {
      private let first: Invalidation1
      private let second: Invalidation2
      /// The pair, applied first then second.
      public init(_ invalidation1: Invalidation1, _ invalidation2: Invalidation2) {
        first = invalidation1
        second = invalidation2
      }
      /// Applies both invalidations to the view, in order.
      public func invalidate(view: AppKit::NSView) {
        first.invalidate(view: view)
        second.invalidate(view: view)
      }
    }
  }
}
@available(*, unavailable)
extension AppKit::NSView.AppKit::Invalidating : Swift::Sendable {
}
@available(*, unavailable)
extension AppKit::NSView.AppKit::Invalidations : Swift::Sendable {
}
@available(*, unavailable)
extension AppKit::NSView.AppKit::Invalidations.AppKit::Display : Swift::Sendable {
}
@available(*, unavailable)
extension AppKit::NSView.AppKit::Invalidations.AppKit::Layout : Swift::Sendable {
}
@available(*, unavailable)
extension AppKit::NSView.AppKit::Invalidations.AppKit::Constraints : Swift::Sendable {
}
@available(*, unavailable)
extension AppKit::NSView.AppKit::Invalidations.AppKit::IntrinsicContentSize : Swift::Sendable {
}
@available(*, unavailable)
extension AppKit::NSView.AppKit::Invalidations.AppKit::RestorableState : Swift::Sendable {
}
@available(*, unavailable)
extension AppKit::NSView.AppKit::Invalidations.AppKit::Tuple : Swift::Sendable {
}
@available(macOS 27.0, *)
extension AppKit::NSSpellChecker {
  /// The typed form of `NSSpellCheckerDidChangeAutomaticSpellingCorrectionNotification`: what the notification carries, as properties.
  public struct DidChangeAutomaticSpellingCorrectionMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSSpellCheckerDidChangeAutomaticSpellingCorrectionNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSSpellChecker
  }
  /// The typed form of `NSSpellCheckerDidChangeAutomaticTextReplacementNotification`: what the notification carries, as properties.
  public struct DidChangeAutomaticTextReplacementMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSSpellCheckerDidChangeAutomaticTextReplacementNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSSpellChecker
  }
  /// The typed form of `NSSpellCheckerDidChangeAutomaticQuoteSubstitutionNotification`: what the notification carries, as properties.
  public struct DidChangeAutomaticQuoteSubstitutionMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSSpellCheckerDidChangeAutomaticQuoteSubstitutionNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSSpellChecker
  }
  /// The typed form of `NSSpellCheckerDidChangeAutomaticDashSubstitutionNotification`: what the notification carries, as properties.
  public struct DidChangeAutomaticDashSubstitutionMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSSpellCheckerDidChangeAutomaticDashSubstitutionNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSSpellChecker
  }
  /// The typed form of `NSSpellCheckerDidChangeAutomaticCapitalizationNotification`: what the notification carries, as properties.
  public struct DidChangeAutomaticCapitalizationMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSSpellCheckerDidChangeAutomaticCapitalizationNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSSpellChecker
  }
  /// The typed form of `NSSpellCheckerDidChangeAutomaticPeriodSubstitutionNotification`: what the notification carries, as properties.
  public struct DidChangeAutomaticPeriodSubstitutionMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSSpellCheckerDidChangeAutomaticPeriodSubstitutionNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSSpellChecker
  }
  /// The typed form of `NSSpellCheckerDidChangeAutomaticTextCompletionNotification`: what the notification carries, as properties.
  public struct DidChangeAutomaticTextCompletionMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSSpellCheckerDidChangeAutomaticTextCompletionNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSSpellChecker
  }
  /// The typed form of `NSSpellCheckerDidChangeAutomaticInlinePredictionNotification`: what the notification carries, as properties.
  public struct DidChangeAutomaticInlinePredictionMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSSpellCheckerDidChangeAutomaticInlinePredictionNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSSpellChecker
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSSpellChecker.AppKit::DidChangeAutomaticSpellingCorrectionMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didChangeAutomaticSpellingCorrection: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSSpellChecker.AppKit::DidChangeAutomaticSpellingCorrectionMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSSpellChecker.AppKit::DidChangeAutomaticTextReplacementMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didChangeAutomaticTextReplacement: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSSpellChecker.AppKit::DidChangeAutomaticTextReplacementMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSSpellChecker.AppKit::DidChangeAutomaticQuoteSubstitutionMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didChangeAutomaticQuoteSubstitution: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSSpellChecker.AppKit::DidChangeAutomaticQuoteSubstitutionMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSSpellChecker.AppKit::DidChangeAutomaticDashSubstitutionMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didChangeAutomaticDashSubstitution: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSSpellChecker.AppKit::DidChangeAutomaticDashSubstitutionMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSSpellChecker.AppKit::DidChangeAutomaticCapitalizationMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didChangeAutomaticCapitalization: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSSpellChecker.AppKit::DidChangeAutomaticCapitalizationMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSSpellChecker.AppKit::DidChangeAutomaticPeriodSubstitutionMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didChangeAutomaticPeriodSubstitution: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSSpellChecker.AppKit::DidChangeAutomaticPeriodSubstitutionMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSSpellChecker.AppKit::DidChangeAutomaticTextCompletionMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didChangeAutomaticTextCompletion: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSSpellChecker.AppKit::DidChangeAutomaticTextCompletionMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSSpellChecker.AppKit::DidChangeAutomaticInlinePredictionMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didChangeAutomaticInlinePrediction: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSSpellChecker.AppKit::DidChangeAutomaticInlinePredictionMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension AppKit::NSColorList {
  /// The typed form of `NSColorListDidChangeNotification`: what the notification carries, as properties.
  public struct DidChangeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSColorList
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSColorListDidChangeNotification") }
  }
    /// The colorList the notification carries.
    public var colorList: AppKit::NSColorList
    /// A message with these values.
    public init(colorList: AppKit::NSColorList) { self.colorList = colorList }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSColorList.AppKit::DidChangeMessage? {
      guard let colorList = notification.object as? NSColorList else { return nil }
      return Self(colorList: colorList)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSColorList.AppKit::DidChangeMessage) -> Foundation::Notification {
      Notification(name: name, object: message.colorList)
    }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSColorList.AppKit::DidChangeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didChange: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSColorList.AppKit::DidChangeMessage> {
    get { .init() }
  }
}
@available(macOS 10.15.1, *)
/// The sections of a list's content and the items of each, by identifier, in order: the value a diffable data source shows.
/// A value type over the Objective-C snapshot; copies share storage until one of them changes.
public struct NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType> where SectionIdentifierType : Swift::Hashable, ItemIdentifierType : Swift::Hashable {
  /// The Objective-C snapshot holding the identifiers, as objects.
  fileprivate var reference: AppKit::NSDiffableDataSourceSnapshotReference
  fileprivate init(reference: AppKit::NSDiffableDataSourceSnapshotReference) { self.reference = reference }
  /// The snapshot to change: a copy of its own when the storage is shared.
  private mutating func unique() -> AppKit::NSDiffableDataSourceSnapshotReference {
    if !isKnownUniquelyReferenced(&reference) {
      reference = reference.copy() as! AppKit::NSDiffableDataSourceSnapshotReference
    }
    return reference
  }
  private static func object(_ identifier: some Swift::Hashable) -> Swift::AnyObject { identifier as Swift::AnyObject }
  private static func objects<T: Swift::Hashable>(_ identifiers: [T]) -> [Swift::AnyObject] { identifiers.map { $0 as Swift::AnyObject } }
  private static func found(_ index: Swift::Int) -> Swift::Int? { index == Foundation::NSNotFound ? nil : index }
  /// An empty snapshot: no sections, no items.
  public init() { reference = AppKit::NSDiffableDataSourceSnapshotReference() }
  /// How many items there are in all sections.
  public var numberOfItems: Swift::Int {
    get { reference.numberOfItems }
  }
  /// How many sections there are.
  public var numberOfSections: Swift::Int {
    get { reference.numberOfSections }
  }
  /// The sections, in order.
  public var sectionIdentifiers: [SectionIdentifierType] {
    get { reference.sectionIdentifiers.map { $0 as! SectionIdentifierType } }
  }
  /// Every item, section after section.
  public var itemIdentifiers: [ItemIdentifierType] {
    get { reference.itemIdentifiers.map { $0 as! ItemIdentifierType } }
  }
  /// How many items the section holds; the section must be in the snapshot.
  public func numberOfItems(inSection identifier: SectionIdentifierType) -> Swift::Int { reference.numberOfItems(inSection: Self.object(identifier)) }
  /// The items of the section, in order; the section must be in the snapshot.
  public func itemIdentifiers(inSection identifier: SectionIdentifierType) -> [ItemIdentifierType] {
    reference.itemIdentifiersInSection(withIdentifier: Self.object(identifier)).map { $0 as! ItemIdentifierType }
  }
  /// The section holding the item, or nil when the snapshot lacks the item.
  public func sectionIdentifier(containingItem identifier: ItemIdentifierType) -> SectionIdentifierType? {
    reference.sectionIdentifier(forSectionContainingItemIdentifier: Self.object(identifier)).map { $0 as! SectionIdentifierType }
  }
  /// Where the item is among all items, or nil.
  public func indexOfItem(_ identifier: ItemIdentifierType) -> Swift::Int? { Self.found(reference.index(ofItemIdentifier: Self.object(identifier))) }
  /// Where the section is, or nil.
  public func indexOfSection(_ identifier: SectionIdentifierType) -> Swift::Int? { Self.found(reference.index(ofSectionIdentifier: Self.object(identifier))) }
  /// Adds the items at the end of the section, or of the last section when none is named.
  public mutating func appendItems(_ identifiers: [ItemIdentifierType], toSection sectionIdentifier: SectionIdentifierType? = nil) {
    if let sectionIdentifier {
      unique().appendItems(withIdentifiers: Self.objects(identifiers), intoSectionWithIdentifier: Self.object(sectionIdentifier))
    } else {
      unique().appendItems(withIdentifiers: Self.objects(identifiers))
    }
  }
  /// Puts the items just before an item already in the snapshot.
  public mutating func insertItems(_ identifiers: [ItemIdentifierType], beforeItem beforeIdentifier: ItemIdentifierType) {
    unique().insertItems(withIdentifiers: Self.objects(identifiers), beforeItemWithIdentifier: Self.object(beforeIdentifier))
  }
  /// Puts the items just after an item already in the snapshot.
  public mutating func insertItems(_ identifiers: [ItemIdentifierType], afterItem afterIdentifier: ItemIdentifierType) {
    unique().insertItems(withIdentifiers: Self.objects(identifiers), afterItemWithIdentifier: Self.object(afterIdentifier))
  }
  /// Takes the items out; ones the snapshot lacks are passed over.
  public mutating func deleteItems(_ identifiers: [ItemIdentifierType]) { unique().deleteItems(withIdentifiers: Self.objects(identifiers)) }
  /// Takes every section and item out.
  public mutating func deleteAllItems() { unique().deleteAllItems() }
  /// Moves the item just before another.
  public mutating func moveItem(_ identifier: ItemIdentifierType, beforeItem toIdentifier: ItemIdentifierType) {
    unique().moveItem(withIdentifier: Self.object(identifier), beforeItemWithIdentifier: Self.object(toIdentifier))
  }
  /// Moves the item just after another.
  public mutating func moveItem(_ identifier: ItemIdentifierType, afterItem toIdentifier: ItemIdentifierType) {
    unique().moveItem(withIdentifier: Self.object(identifier), afterItemWithIdentifier: Self.object(toIdentifier))
  }
  /// Marks the items to be shown again when the snapshot is applied.
  public mutating func reloadItems(_ identifiers: [ItemIdentifierType]) { unique().reloadItems(withIdentifiers: Self.objects(identifiers)) }
  /// Adds the sections at the end.
  public mutating func appendSections(_ identifiers: [SectionIdentifierType]) { unique().appendSections(withIdentifiers: Self.objects(identifiers)) }
  /// Puts the sections just before a section already in the snapshot.
  public mutating func insertSections(_ identifiers: [SectionIdentifierType], beforeSection toIdentifier: SectionIdentifierType) {
    unique().insertSections(withIdentifiers: Self.objects(identifiers), beforeSectionWithIdentifier: Self.object(toIdentifier))
  }
  /// Puts the sections just after a section already in the snapshot.
  public mutating func insertSections(_ identifiers: [SectionIdentifierType], afterSection toIdentifier: SectionIdentifierType) {
    unique().insertSections(withIdentifiers: Self.objects(identifiers), afterSectionWithIdentifier: Self.object(toIdentifier))
  }
  /// Takes the sections out, with their items.
  public mutating func deleteSections(_ identifiers: [SectionIdentifierType]) { unique().deleteSections(withIdentifiers: Self.objects(identifiers)) }
  /// Moves the section just before another.
  public mutating func moveSection(_ identifier: SectionIdentifierType, beforeSection toIdentifier: SectionIdentifierType) {
    unique().moveSection(withIdentifier: Self.object(identifier), beforeSectionWithIdentifier: Self.object(toIdentifier))
  }
  /// Moves the section just after another.
  public mutating func moveSection(_ identifier: SectionIdentifierType, afterSection toIdentifier: SectionIdentifierType) {
    unique().moveSection(withIdentifier: Self.object(identifier), afterSectionWithIdentifier: Self.object(toIdentifier))
  }
  /// Marks the sections to be shown again when the snapshot is applied.
  public mutating func reloadSections(_ identifiers: [SectionIdentifierType]) { unique().reloadSections(withIdentifiers: Self.objects(identifiers)) }
}
@available(macOS 10.15.1, *)
extension AppKit::NSDiffableDataSourceSnapshot : Swift::_ObjectiveCBridgeable {
  /// A copy of the snapshot as the Objective-C class.
  @_semantics("convertToObjectiveC") public func _bridgeToObjectiveC() -> AppKit::NSDiffableDataSourceSnapshotReference {
    reference.copy() as! AppKit::NSDiffableDataSourceSnapshotReference
  }
  /// The snapshot of a copy of the Objective-C one.
  public static func _forceBridgeFromObjectiveC(_ input: AppKit::NSDiffableDataSourceSnapshotReference, result: inout AppKit::NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>?) {
    result = _unconditionallyBridgeFromObjectiveC(input)
  }
  /// The snapshot of a copy of the Objective-C one; always succeeds.
  public static func _conditionallyBridgeFromObjectiveC(_ input: AppKit::NSDiffableDataSourceSnapshotReference, result: inout AppKit::NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>?) -> Swift::Bool {
    result = _unconditionallyBridgeFromObjectiveC(input)
    return true
  }
  /// The snapshot of a copy of the Objective-C one; an empty snapshot for nil.
  @_effects(readonly) public static func _unconditionallyBridgeFromObjectiveC(_ snapshot: AppKit::NSDiffableDataSourceSnapshotReference?) -> AppKit::NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType> {
    guard let snapshot else { return Self() }
    return Self(reference: snapshot.copy() as! AppKit::NSDiffableDataSourceSnapshotReference)
  }
  public typealias _ObjectiveCType = AppKit::NSDiffableDataSourceSnapshotReference
}
@available(macOS 27.0, *)
extension AppKit::NSScreen {
  /// The typed form of `NSScreenColorSpaceDidChangeNotification`: what the notification carries, as properties.
  public struct ColorSpaceDidChangeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSScreen
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSScreenColorSpaceDidChangeNotification") }
  }
    /// The screen the notification carries.
    public var screen: AppKit::NSScreen
    /// A message with these values.
    public init(screen: AppKit::NSScreen) { self.screen = screen }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSScreen.AppKit::ColorSpaceDidChangeMessage? {
      guard let screen = notification.object as? NSScreen else { return nil }
      return Self(screen: screen)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSScreen.AppKit::ColorSpaceDidChangeMessage) -> Foundation::Notification {
      Notification(name: name, object: message.screen)
    }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSScreen.AppKit::ColorSpaceDidChangeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var colorSpaceDidChange: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSScreen.AppKit::ColorSpaceDidChangeMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension AppKit::NSOutlineView {
  /// The typed form of `NSOutlineViewSelectionDidChangeNotification`: what the notification carries, as properties.
  public struct SelectionDidChangeMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSOutlineViewSelectionDidChangeNotification") }
  }
    /// The outlineView the notification carries.
    public var outlineView: AppKit::NSOutlineView
    /// A message with these values.
    public init(outlineView: AppKit::NSOutlineView) { self.outlineView = outlineView }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSOutlineView
  }
  /// The typed form of `NSOutlineViewColumnDidMoveNotification`: what the notification carries, as properties.
  public struct ColumnDidMoveMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSOutlineView
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSOutlineViewColumnDidMoveNotification") }
  }
    /// The outlineView the notification carries.
    public var outlineView: AppKit::NSOutlineView
    /// The index the column had before it moved.
    public var oldColumn: Swift::Int
    /// The index the column has now.
    public var newColumn: Swift::Int
    /// A message with these values.
    public init(outlineView: AppKit::NSOutlineView, oldColumn: Swift::Int, newColumn: Swift::Int) { self.outlineView = outlineView; self.oldColumn = oldColumn; self.newColumn = newColumn }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSOutlineView.AppKit::ColumnDidMoveMessage? {
      guard let outlineView = notification.object as? NSOutlineView else { return nil }
      guard let oldColumn = notification.userInfo?["NSOldColumn"] as? Int else { return nil }
      guard let newColumn = notification.userInfo?["NSNewColumn"] as? Int else { return nil }
      return Self(outlineView: outlineView, oldColumn: oldColumn, newColumn: newColumn)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSOutlineView.AppKit::ColumnDidMoveMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      info["NSOldColumn"] = message.oldColumn
      info["NSNewColumn"] = message.newColumn
      return Notification(name: name, object: message.outlineView, userInfo: info.isEmpty ? nil : info)
    }
  }
  /// The typed form of `NSOutlineViewColumnDidResizeNotification`: what the notification carries, as properties.
  public struct ColumnDidResizeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSOutlineView
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSOutlineViewColumnDidResizeNotification") }
  }
    /// The outlineView the notification carries.
    public var outlineView: AppKit::NSOutlineView
    /// The column whose width changed.
    public var tableColumn: AppKit::NSTableColumn
    /// The width the column had before.
    public var oldWidth: CoreFoundation::CGFloat
    /// A message with these values.
    public init(outlineView: AppKit::NSOutlineView, tableColumn: AppKit::NSTableColumn, oldWidth: CoreFoundation::CGFloat) { self.outlineView = outlineView; self.tableColumn = tableColumn; self.oldWidth = oldWidth }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSOutlineView.AppKit::ColumnDidResizeMessage? {
      guard let outlineView = notification.object as? NSOutlineView else { return nil }
      guard let tableColumn = notification.userInfo?["NSTableColumn"] as? NSTableColumn else { return nil }
      guard let oldWidth = notification.userInfo?["NSOldWidth"] as? CGFloat else { return nil }
      return Self(outlineView: outlineView, tableColumn: tableColumn, oldWidth: oldWidth)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSOutlineView.AppKit::ColumnDidResizeMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      info["NSTableColumn"] = message.tableColumn
      info["NSOldWidth"] = message.oldWidth
      return Notification(name: name, object: message.outlineView, userInfo: info.isEmpty ? nil : info)
    }
  }
  /// The typed form of `NSOutlineViewSelectionIsChangingNotification`: what the notification carries, as properties.
  public struct SelectionIsChangingMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSOutlineViewSelectionIsChangingNotification") }
  }
    /// The outlineView the notification carries.
    public var outlineView: AppKit::NSOutlineView
    /// A message with these values.
    public init(outlineView: AppKit::NSOutlineView) { self.outlineView = outlineView }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSOutlineView
  }
  /// The typed form of `NSOutlineViewItemWillExpandNotification`: what the notification carries, as properties.
  public struct ItemWillExpandMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSOutlineViewItemWillExpandNotification") }
  }
    /// The outlineView the notification carries.
    public var outlineView: AppKit::NSOutlineView
    /// The item the notification is about.
    public var item: Any
    /// A message with these values.
    public init(outlineView: AppKit::NSOutlineView, item: Any) { self.outlineView = outlineView; self.item = item }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSOutlineView
  }
  /// The typed form of `NSOutlineViewItemDidExpandNotification`: what the notification carries, as properties.
  public struct ItemDidExpandMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSOutlineViewItemDidExpandNotification") }
  }
    /// The outlineView the notification carries.
    public var outlineView: AppKit::NSOutlineView
    /// The item the notification is about.
    public var item: Any
    /// A message with these values.
    public init(outlineView: AppKit::NSOutlineView, item: Any) { self.outlineView = outlineView; self.item = item }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSOutlineView
  }
  /// The typed form of `NSOutlineViewItemWillCollapseNotification`: what the notification carries, as properties.
  public struct ItemWillCollapseMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSOutlineViewItemWillCollapseNotification") }
  }
    /// The outlineView the notification carries.
    public var outlineView: AppKit::NSOutlineView
    /// The item the notification is about.
    public var item: Any
    /// A message with these values.
    public init(outlineView: AppKit::NSOutlineView, item: Any) { self.outlineView = outlineView; self.item = item }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSOutlineView
  }
  /// The typed form of `NSOutlineViewItemDidCollapseNotification`: what the notification carries, as properties.
  public struct ItemDidCollapseMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSOutlineViewItemDidCollapseNotification") }
  }
    /// The outlineView the notification carries.
    public var outlineView: AppKit::NSOutlineView
    /// The item the notification is about.
    public var item: Any
    /// A message with these values.
    public init(outlineView: AppKit::NSOutlineView, item: Any) { self.outlineView = outlineView; self.item = item }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSOutlineView
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSOutlineView.AppKit::SelectionDidChangeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var selectionDidChange: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSOutlineView.AppKit::SelectionDidChangeMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSOutlineView.AppKit::ColumnDidMoveMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var columnDidMove: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSOutlineView.AppKit::ColumnDidMoveMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSOutlineView.AppKit::ColumnDidResizeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var columnDidResize: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSOutlineView.AppKit::ColumnDidResizeMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSOutlineView.AppKit::SelectionIsChangingMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var selectionIsChanging: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSOutlineView.AppKit::SelectionIsChangingMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSOutlineView.AppKit::ItemWillExpandMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var itemWillExpand: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSOutlineView.AppKit::ItemWillExpandMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSOutlineView.AppKit::ItemDidExpandMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var itemDidExpand: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSOutlineView.AppKit::ItemDidExpandMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSOutlineView.AppKit::ItemWillCollapseMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var itemWillCollapse: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSOutlineView.AppKit::ItemWillCollapseMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSOutlineView.AppKit::ItemDidCollapseMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var itemDidCollapse: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSOutlineView.AppKit::ItemDidCollapseMessage> {
    get { .init() }
  }
}
@available(macCatalyst 18.0, macOS 15.0, *)
extension AppKit::NSCursor {
  /// The cursor for moving a vertical divider in the directions it can go; the plain column resize cursor for both or neither.
  public class func columnResize(directions: AppKit::NSHorizontalDirection.AppKit::Set) -> AppKit::NSCursor {
    var objectiveC: AppKit::NSHorizontalDirections = []
    if directions.contains(.left) { objectiveC.insert(.left) }
    if directions.contains(.right) { objectiveC.insert(.right) }
    return __columnResize(in: objectiveC)
  }
  /// The cursor for moving a horizontal divider in the directions it can go.
  public class func rowResize(directions: AppKit::NSVerticalDirection.AppKit::Set) -> AppKit::NSCursor {
    var objectiveC: AppKit::NSVerticalDirections = []
    if directions.contains(.up) { objectiveC.insert(.up) }
    if directions.contains(.down) { objectiveC.insert(.down) }
    return __rowResize(in: objectiveC)
  }
  /// Which way a frame's edge or corner can be dragged: toward the inside or the outside of the frame.
  public enum FrameResizeDirection : Swift::Int8, Swift::CaseIterable {
    /// Toward the inside, shrinking the frame.
    case inward
    /// Toward the outside, growing the frame.
    case outward
    /// A set of frame resize directions.
    public struct Set : Swift::OptionSet, Swift::Equatable, Swift::Hashable {
      public typealias Element = AppKit::NSCursor.AppKit::FrameResizeDirection.AppKit::Set
      public typealias RawValue = Swift::Int8
      /// The bits of the set: bit n stands for the direction whose raw value is n.
      public let rawValue: AppKit::NSCursor.AppKit::FrameResizeDirection.AppKit::Set.AppKit::RawValue
      /// A set with these bits.
      public init(rawValue: AppKit::NSCursor.AppKit::FrameResizeDirection.AppKit::Set.AppKit::RawValue) { self.rawValue = rawValue }
      /// Inward alone.
      public static var inward: AppKit::NSCursor.AppKit::FrameResizeDirection.AppKit::Set { Self(.inward) }
      /// Outward alone.
      public static var outward: AppKit::NSCursor.AppKit::FrameResizeDirection.AppKit::Set { Self(.outward) }
      /// Both directions.
      public static var all: AppKit::NSCursor.AppKit::FrameResizeDirection.AppKit::Set { [.inward, .outward] }
      /// The set of one direction.
      public init(_ direction: AppKit::NSCursor.AppKit::FrameResizeDirection) { self.init(rawValue: 1 << direction.rawValue) }
      @available(macOS 15.0, macCatalyst 18.0, *)
      public typealias ArrayLiteralElement = AppKit::NSCursor.AppKit::FrameResizeDirection.AppKit::Set.AppKit::Element
    }
    /// The direction of a raw value: 1 for inward, 2 for outward; nil for any other.
    public init?(rawValue: Swift::Int8) {
      switch rawValue {
      case 1: self = .inward
      case 2: self = .outward
      default: return nil
      }
    }
    @available(macOS 15.0, macCatalyst 18.0, *)
    public typealias AllCases = [AppKit::NSCursor.AppKit::FrameResizeDirection]
    @available(macOS 15.0, macCatalyst 18.0, *)
    public typealias RawValue = Swift::Int8
    /// Inward, then outward.
    nonisolated public static var allCases: [AppKit::NSCursor.AppKit::FrameResizeDirection] {
    get { [.inward, .outward] }
  }
    /// 1 for inward, 2 for outward.
    public var rawValue: Swift::Int8 {
    get {
      switch self {
      case .inward: 1
      case .outward: 2
      }
    }
  }
  }
  /// The cursor for dragging an edge or corner of a frame in the directions it can go.
  public class func frameResize(position: AppKit::NSCursor.AppKit::FrameResizePosition, directions: AppKit::NSCursor.AppKit::FrameResizeDirection.AppKit::Set) -> AppKit::NSCursor {
    var objectiveC: AppKit::NSCursorFrameResizeDirections = []
    if directions.contains(.inward) { objectiveC.insert(.inward) }
    if directions.contains(.outward) { objectiveC.insert(.outward) }
    return __frameResize(from: position, in: objectiveC)
  }
}
extension AppKit::NSCursor.AppKit::FrameResizeDirection.AppKit::Set {
  /// Whether the set holds the direction.
  @available(macCatalyst 18.0, macOS 15.0, *)
  public func contains(_ member: AppKit::NSCursor.AppKit::FrameResizeDirection) -> Swift::Bool { contains(Self(member)) }
  /// Adds the direction; reports whether it was missing.
  @available(macCatalyst 18.0, macOS 15.0, *)
  @discardableResult
  public mutating func insert(_ newMember: __owned AppKit::NSCursor.AppKit::FrameResizeDirection) -> (inserted: Swift::Bool, memberAfterInsert: AppKit::NSCursor.AppKit::FrameResizeDirection) {
    let missing = !contains(newMember)
    self = Self(rawValue: rawValue | Self(newMember).rawValue)
    return (missing, newMember)
  }
  /// Takes the direction out; returns it if the set held it.
  @available(macCatalyst 18.0, macOS 15.0, *)
  @discardableResult
  public mutating func remove(_ member: AppKit::NSCursor.AppKit::FrameResizeDirection) -> AppKit::NSCursor.AppKit::FrameResizeDirection? {
    guard contains(member) else { return nil }
    self = Self(rawValue: rawValue & ~Self(member).rawValue)
    return member
  }
  /// Adds the direction; returns it if the set already held it.
  @available(macCatalyst 18.0, macOS 15.0, *)
  @discardableResult
  public mutating func update(with newMember: __owned AppKit::NSCursor.AppKit::FrameResizeDirection) -> AppKit::NSCursor.AppKit::FrameResizeDirection? {
    insert(newMember).inserted ? nil : newMember
  }
}
@available(macCatalyst 18.0, macOS 15.0, *)
extension AppKit::NSCursor.AppKit::FrameResizePosition : Swift::CaseIterable {
  /// The four edges (top, left, bottom, right), then the four corners (top left, top right, bottom left, bottom right).
  public static var allCases: [AppKit::NSCursor.AppKit::FrameResizePosition] {
    get { [.top, .left, .bottom, .right, .topLeft, .topRight, .bottomLeft, .bottomRight] }
  }
  @available(macOS 15.0, macCatalyst 18.0, *)
  public typealias AllCases = [AppKit::NSCursor.AppKit::FrameResizePosition]
}
extension AppKit::NSCursor.AppKit::FrameResizePosition {
  /// The leading edge: the left one in left-to-right layout, the right one in right-to-left.
  @available(macOS 15.0, *)
  public static func leading(relativeTo layoutDirection: AppKit::NSUserInterfaceLayoutDirection) -> AppKit::NSCursor.AppKit::FrameResizePosition { layoutDirection == .rightToLeft ? .right : .left }
  /// The trailing edge: the right one in left-to-right layout, the left one in right-to-left.
  @available(macOS 15.0, *)
  public static func trailing(relativeTo layoutDirection: AppKit::NSUserInterfaceLayoutDirection) -> AppKit::NSCursor.AppKit::FrameResizePosition { layoutDirection == .rightToLeft ? .left : .right }
  /// The top leading corner: the topLeft one in left-to-right layout, the topRight one in right-to-left.
  @available(macOS 15.0, *)
  public static func topLeading(relativeTo layoutDirection: AppKit::NSUserInterfaceLayoutDirection) -> AppKit::NSCursor.AppKit::FrameResizePosition { layoutDirection == .rightToLeft ? .topRight : .topLeft }
  /// The top trailing corner: the topRight one in left-to-right layout, the topLeft one in right-to-left.
  @available(macOS 15.0, *)
  public static func topTrailing(relativeTo layoutDirection: AppKit::NSUserInterfaceLayoutDirection) -> AppKit::NSCursor.AppKit::FrameResizePosition { layoutDirection == .rightToLeft ? .topLeft : .topRight }
  /// The bottom leading corner: the bottomLeft one in left-to-right layout, the bottomRight one in right-to-left.
  @available(macOS 15.0, *)
  public static func bottomLeading(relativeTo layoutDirection: AppKit::NSUserInterfaceLayoutDirection) -> AppKit::NSCursor.AppKit::FrameResizePosition { layoutDirection == .rightToLeft ? .bottomRight : .bottomLeft }
  /// The bottom trailing corner: the bottomRight one in left-to-right layout, the bottomLeft one in right-to-left.
  @available(macOS 15.0, *)
  public static func bottomTrailing(relativeTo layoutDirection: AppKit::NSUserInterfaceLayoutDirection) -> AppKit::NSCursor.AppKit::FrameResizePosition { layoutDirection == .rightToLeft ? .bottomLeft : .bottomRight }
}
@available(macOS 10.9, *)
extension AppKit::NSCursor : Swift::__DefaultCustomPlaygroundQuickLookable {
  @available(*, deprecated, message: "NSCursor._defaultCustomPlaygroundQuickLook will be removed in a future Swift version")
  /// The cursor's image, for a playground to show.
  public var _defaultCustomPlaygroundQuickLook: Swift::PlaygroundQuickLook {
    get { .image(image) }
  }
}
/// Starts the application: the Swift form of the C function, which it calls.
@available(macOS 10.9, *)
public func NSApplicationMain(_ argc: Swift::Int32, _ argv: Swift::UnsafeMutablePointer<Swift::UnsafeMutablePointer<Swift::CChar>?>) -> Swift::Int32 {
  AppKit.NSApplicationMain(argc, Swift::UnsafeMutablePointer<Swift::UnsafePointer<Swift::CChar>>(Swift::OpaquePointer(argv)))
}
extension AppKit::NSApplicationDelegate {
  /// The entry point of a program whose application delegate is marked `@main`: starts the application.
  @_alwaysEmitIntoClient public static func main() { _ = NSApplicationMain(CommandLine.argc, CommandLine.unsafeArgv) }
}
extension AppKit::NSApplication {
  /// Makes the shared application, for a program that runs its own event loop.
  @available(swift 4)
  @available(macOS 10.9, *)
  @_Concurrency::MainActor @preconcurrency public static func loadApplication() { _ = NSApplicationLoad() }
}
extension AppKit::NSApplication {
  @available(macOS 26.0, *)
  /// The typed form of `NSApplicationShouldBeginSuppressingHighDynamicRangeContentNotification`: what the notification carries, as properties.
  public struct ShouldBeginSuppressingHighDynamicRangeContent : Foundation::NotificationCenter.Foundation::MainActorMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSApplicationShouldBeginSuppressingHighDynamicRangeContentNotification") }
  }
    public typealias Subject = AppKit::NSApplication
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSApplication.AppKit::ShouldBeginSuppressingHighDynamicRangeContent? {
      return Self()
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSApplication.AppKit::ShouldBeginSuppressingHighDynamicRangeContent) -> Foundation::Notification {
      Notification(name: name, object: nil)
    }
  }
  @available(macOS 26.0, *)
  /// The typed form of `NSApplicationShouldEndSuppressingHighDynamicRangeContentNotification`: what the notification carries, as properties.
  public struct ShouldEndSuppressingHighDynamicRangeContent : Foundation::NotificationCenter.Foundation::MainActorMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSApplicationShouldEndSuppressingHighDynamicRangeContentNotification") }
  }
    public typealias Subject = AppKit::NSApplication
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSApplication.AppKit::ShouldEndSuppressingHighDynamicRangeContent? {
      return Self()
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSApplication.AppKit::ShouldEndSuppressingHighDynamicRangeContent) -> Foundation::Notification {
      Notification(name: name, object: nil)
    }
  }
}
@available(macOS 26.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::ShouldBeginSuppressingHighDynamicRangeContent> {
  @available(macOS 26.0, *)
  /// Identifies the message when observing or listing messages.
  public static var shouldBeginSuppressingHighDynamicRangeContent: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::ShouldBeginSuppressingHighDynamicRangeContent> {
    get { .init() }
  }
}
@available(macOS 26.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::ShouldEndSuppressingHighDynamicRangeContent> {
  @available(macOS 26.0, *)
  /// Identifies the message when observing or listing messages.
  public static var shouldEndSuppressingHighDynamicRangeContent: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::ShouldEndSuppressingHighDynamicRangeContent> {
    get { .init() }
  }
}
@available(macOS 10.9, *)
extension AppKit::NSAppKitVersion {
  /// AppKit's version number in macOS 10.14; the older name of the same constant.
  @available(*, deprecated, renamed: "macOS10_14")
  public static var number10_14: AppKit::NSAppKitVersion {
    get { AppKit::NSAppKitVersion(rawValue: 1671) }
  }
  /// AppKit's version number in macOS 10.14.1; the older name of the same constant.
  @available(*, deprecated, renamed: "macOS10_14_1")
  public static var number10_14_1: AppKit::NSAppKitVersion {
    get { AppKit::NSAppKitVersion(rawValue: 1671.1) }
  }
  /// AppKit's version number in macOS 10.14.2; the older name of the same constant.
  @available(*, deprecated, renamed: "macOS10_14_2")
  public static var number10_14_2: AppKit::NSAppKitVersion {
    get { AppKit::NSAppKitVersion(rawValue: 1671.2) }
  }
  /// AppKit's version number in macOS 10.14.3; the older name of the same constant.
  @available(*, deprecated, renamed: "macOS10_14_3")
  public static var number10_14_3: AppKit::NSAppKitVersion {
    get { AppKit::NSAppKitVersion(rawValue: 1671.3) }
  }
  /// AppKit's version number in macOS 10.14.4; the older name of the same constant.
  @available(*, deprecated, renamed: "macOS10_14_4")
  public static var number10_14_4: AppKit::NSAppKitVersion {
    get { AppKit::NSAppKitVersion(rawValue: 1671.4) }
  }
  /// AppKit's version number in macOS 10.14.5; the older name of the same constant.
  @available(*, deprecated, renamed: "macOS10_14_5")
  public static var number10_14_5: AppKit::NSAppKitVersion {
    get { AppKit::NSAppKitVersion(rawValue: 1671.5) }
  }
  /// AppKit's version number in macOS 10.15; the older name of the same constant.
  @available(*, deprecated, renamed: "macOS10_15")
  public static var number10_15: AppKit::NSAppKitVersion {
    get { AppKit::NSAppKitVersion(rawValue: 1894) }
  }
}
@available(macOS 11.0, *)
/// The data source of a table view that shows a snapshot: it becomes the table's data source, and applying a snapshot reloads the table.
/// With a section header provider, each section takes a row of its own before its items.
open class NSTableViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType> : ObjectiveC::NSObject, AppKit::NSTableViewDataSource where SectionIdentifierType : Swift::Hashable, ItemIdentifierType : Swift::Hashable {
  public typealias CellProvider = (_ tableView: AppKit::NSTableView, _ tableColumn: AppKit::NSTableColumn, _ row: Swift::Int, _ identifier: ItemIdentifierType) -> AppKit::NSView
  public typealias SectionHeaderViewProvider = (_ tableView: AppKit::NSTableView, _ row: Swift::Int, _ identifier: SectionIdentifierType) -> AppKit::NSView
  public typealias RowProvider = (_ tableView: AppKit::NSTableView, _ row: Swift::Int, _ identifier: Swift::AnyHashable) -> AppKit::NSTableRowView
  /// What a row stands for.
  private enum Row {
    case header(SectionIdentifierType)
    case item(ItemIdentifierType)
  }
  private weak var tableView: AppKit::NSTableView?
  /// Makes the view of an item's cell.
  private let cellProvider: AppKit::NSTableViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType>.AppKit::CellProvider
  /// The snapshot shown.
  private var current = AppKit::NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>()
  /// The rows of the snapshot shown, in order.
  private var rows: [Row] = []
  /// Makes the row views, when set.
  public var rowViewProvider: AppKit::NSTableViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType>.AppKit::RowProvider?
  /// Makes the views of section header rows; while it is nil, sections have no rows of their own.
  public var sectionHeaderViewProvider: AppKit::NSTableViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType>.AppKit::SectionHeaderViewProvider? {
    didSet { layOutRows() }
  }
  /// The animation used for inserted and removed rows; a fade unless set.
  public var defaultRowAnimation: AppKit::NSTableView.AppKit::AnimationOptions = .effectFade
  /// A data source showing an empty snapshot, made the table view's data source.
  public init(tableView: AppKit::NSTableView, cellProvider: @escaping AppKit::NSTableViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType>.AppKit::CellProvider) {
    self.tableView = tableView
    self.cellProvider = cellProvider
    super.init()
    tableView.dataSource = self
  }
  /// Lists the rows of the snapshot: a header row first in each section when there is a header provider, then its items.
  private func layOutRows() {
    var list: [Row] = []
    let headers = sectionHeaderViewProvider != nil
    for section in current.sectionIdentifiers {
      if headers { list.append(.header(section)) }
      list += current.itemIdentifiers(inSection: section).map { Row.item($0) }
    }
    rows = list
  }
  /// A copy of the snapshot shown.
  public func snapshot() -> AppKit::NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType> { current }
  /// Shows the snapshot: the table reloads. Without animation the completion runs before this returns; with it, on a later turn of the main queue.
  public func apply(_ snapshot: AppKit::NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>, animatingDifferences: Swift::Bool, completion: (() -> Swift::Void)? = nil) {
    current = snapshot
    layOutRows()
    tableView?.reloadData()
    guard let completion else { return }
    if animatingDifferences {
      DispatchQueue.main.async { completion() }
    } else {
      completion()
    }
  }
  /// The item shown in the row; nil for a header row or a row past the end.
  public func itemIdentifier(forRow row: Swift::Int) -> ItemIdentifierType? {
    guard rows.indices.contains(row), case .item(let item) = rows[row] else { return nil }
    return item
  }
  /// The row showing the item, or nil.
  public func row(forItemIdentifier identifier: ItemIdentifierType) -> Swift::Int? {
    rows.firstIndex { if case .item(let item) = $0 { item == identifier } else { false } }
  }
  /// The section whose header the row is; nil for item rows.
  public func sectionIdentifier(forRow row: Swift::Int) -> SectionIdentifierType? {
    guard rows.indices.contains(row), case .header(let section) = rows[row] else { return nil }
    return section
  }
  /// The header row of the section, or nil when sections have no rows.
  public func row(forSectionIdentifier identifier: SectionIdentifierType) -> Swift::Int? {
    rows.firstIndex { if case .header(let section) = $0 { section == identifier } else { false } }
  }
  /// How many rows the snapshot makes.
  @_Concurrency::MainActor @preconcurrency @objc public func numberOfRows(in tableView: AppKit::NSTableView) -> Swift::Int { rows.count }
}
@available(macOS 26.0, *)
extension AppKit::NSWorkspace {
  /// The typed form of `NSWorkspaceDidHideApplicationNotification`: what the notification carries, as properties.
  public struct DidHideApplicationMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSWorkspace
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWorkspaceDidHideApplicationNotification") }
  }
    /// The application the notification is about.
    public var application: AppKit::NSRunningApplication
    /// A message with these values.
    public init(application: AppKit::NSRunningApplication) { self.application = application }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWorkspace.AppKit::DidHideApplicationMessage? {
      guard let application = notification.userInfo?["NSWorkspaceApplicationKey"] as? NSRunningApplication else { return nil }
      return Self(application: application)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSWorkspace.AppKit::DidHideApplicationMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      info["NSWorkspaceApplicationKey"] = message.application
      return Notification(name: name, object: NSWorkspace.shared, userInfo: info.isEmpty ? nil : info)
    }
  }
  /// The typed form of `NSWorkspaceDidUnhideApplicationNotification`: what the notification carries, as properties.
  public struct DidUnhideApplicationMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSWorkspace
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWorkspaceDidUnhideApplicationNotification") }
  }
    /// The application the notification is about.
    public var application: AppKit::NSRunningApplication
    /// A message with these values.
    public init(application: AppKit::NSRunningApplication) { self.application = application }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWorkspace.AppKit::DidUnhideApplicationMessage? {
      guard let application = notification.userInfo?["NSWorkspaceApplicationKey"] as? NSRunningApplication else { return nil }
      return Self(application: application)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSWorkspace.AppKit::DidUnhideApplicationMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      info["NSWorkspaceApplicationKey"] = message.application
      return Notification(name: name, object: NSWorkspace.shared, userInfo: info.isEmpty ? nil : info)
    }
  }
  /// The typed form of `NSWorkspaceWillLaunchApplicationNotification`: what the notification carries, as properties.
  public struct WillLaunchApplicationMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSWorkspace
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWorkspaceWillLaunchApplicationNotification") }
  }
    /// The application the notification is about.
    public var application: AppKit::NSRunningApplication
    /// A message with these values.
    public init(application: AppKit::NSRunningApplication) { self.application = application }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWorkspace.AppKit::WillLaunchApplicationMessage? {
      guard let application = notification.userInfo?["NSWorkspaceApplicationKey"] as? NSRunningApplication else { return nil }
      return Self(application: application)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSWorkspace.AppKit::WillLaunchApplicationMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      info["NSWorkspaceApplicationKey"] = message.application
      return Notification(name: name, object: NSWorkspace.shared, userInfo: info.isEmpty ? nil : info)
    }
  }
  /// The typed form of `NSWorkspaceDidLaunchApplicationNotification`: what the notification carries, as properties.
  public struct DidLaunchApplicationMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSWorkspace
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWorkspaceDidLaunchApplicationNotification") }
  }
    /// The application the notification is about.
    public var application: AppKit::NSRunningApplication
    /// A message with these values.
    public init(application: AppKit::NSRunningApplication) { self.application = application }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWorkspace.AppKit::DidLaunchApplicationMessage? {
      guard let application = notification.userInfo?["NSWorkspaceApplicationKey"] as? NSRunningApplication else { return nil }
      return Self(application: application)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSWorkspace.AppKit::DidLaunchApplicationMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      info["NSWorkspaceApplicationKey"] = message.application
      return Notification(name: name, object: NSWorkspace.shared, userInfo: info.isEmpty ? nil : info)
    }
  }
  /// The typed form of `NSWorkspaceWillSleepNotification`: what the notification carries, as properties.
  public struct WillSleepMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSWorkspace
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWorkspaceWillSleepNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWorkspace.AppKit::WillSleepMessage? {
      return Self()
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSWorkspace.AppKit::WillSleepMessage) -> Foundation::Notification {
      Notification(name: name, object: NSWorkspace.shared)
    }
  }
  /// The typed form of `NSWorkspaceDidWakeNotification`: what the notification carries, as properties.
  public struct DidWakeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSWorkspace
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWorkspaceDidWakeNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWorkspace.AppKit::DidWakeMessage? {
      return Self()
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSWorkspace.AppKit::DidWakeMessage) -> Foundation::Notification {
      Notification(name: name, object: NSWorkspace.shared)
    }
  }
  /// The typed form of `NSWorkspaceDidTerminateApplicationNotification`: what the notification carries, as properties.
  public struct DidTerminateApplicationMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSWorkspace
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWorkspaceDidTerminateApplicationNotification") }
  }
    /// The application the notification is about.
    public var application: AppKit::NSRunningApplication
    /// A message with these values.
    public init(application: AppKit::NSRunningApplication) { self.application = application }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWorkspace.AppKit::DidTerminateApplicationMessage? {
      guard let application = notification.userInfo?["NSWorkspaceApplicationKey"] as? NSRunningApplication else { return nil }
      return Self(application: application)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSWorkspace.AppKit::DidTerminateApplicationMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      info["NSWorkspaceApplicationKey"] = message.application
      return Notification(name: name, object: NSWorkspace.shared, userInfo: info.isEmpty ? nil : info)
    }
  }
  /// The typed form of `NSWorkspaceDidMountNotification`: what the notification carries, as properties.
  public struct DidMountVolumeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSWorkspace
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWorkspaceDidMountNotification") }
  }
    /// The volume's name as shown to the user.
    public var localizedVolumeName: Swift::String
    /// The location of the volume.
    public var volumeURL: Foundation::URL
    /// A message with these values.
    public init(localizedVolumeName: Swift::String, volumeURL: Foundation::URL) { self.localizedVolumeName = localizedVolumeName; self.volumeURL = volumeURL }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWorkspace.AppKit::DidMountVolumeMessage? {
      guard let localizedVolumeName = notification.userInfo?["NSWorkspaceVolumeLocalizedNameKey"] as? String else { return nil }
      guard let volumeURL = notification.userInfo?["NSWorkspaceVolumeURLKey"] as? URL else { return nil }
      return Self(localizedVolumeName: localizedVolumeName, volumeURL: volumeURL)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSWorkspace.AppKit::DidMountVolumeMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      info["NSWorkspaceVolumeLocalizedNameKey"] = message.localizedVolumeName
      info["NSWorkspaceVolumeURLKey"] = message.volumeURL
      return Notification(name: name, object: NSWorkspace.shared, userInfo: info.isEmpty ? nil : info)
    }
  }
  /// The typed form of `NSWorkspaceWillUnmountNotification`: what the notification carries, as properties.
  public struct WillUnmountVolumeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSWorkspace
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWorkspaceWillUnmountNotification") }
  }
    /// The volume's name as shown to the user.
    public var localizedVolumeName: Swift::String
    /// The location of the volume.
    public var volumeURL: Foundation::URL
    /// A message with these values.
    public init(localizedVolumeName: Swift::String, volumeURL: Foundation::URL) { self.localizedVolumeName = localizedVolumeName; self.volumeURL = volumeURL }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWorkspace.AppKit::WillUnmountVolumeMessage? {
      guard let localizedVolumeName = notification.userInfo?["NSWorkspaceVolumeLocalizedNameKey"] as? String else { return nil }
      guard let volumeURL = notification.userInfo?["NSWorkspaceVolumeURLKey"] as? URL else { return nil }
      return Self(localizedVolumeName: localizedVolumeName, volumeURL: volumeURL)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSWorkspace.AppKit::WillUnmountVolumeMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      info["NSWorkspaceVolumeLocalizedNameKey"] = message.localizedVolumeName
      info["NSWorkspaceVolumeURLKey"] = message.volumeURL
      return Notification(name: name, object: NSWorkspace.shared, userInfo: info.isEmpty ? nil : info)
    }
  }
  /// The typed form of `NSWorkspaceDidUnmountNotification`: what the notification carries, as properties.
  public struct DidUnmountVolumeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSWorkspace
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWorkspaceDidUnmountNotification") }
  }
    /// The volume's name as shown to the user.
    public var localizedVolumeName: Swift::String
    /// The location of the volume.
    public var volumeURL: Foundation::URL
    /// A message with these values.
    public init(localizedVolumeName: Swift::String, volumeURL: Foundation::URL) { self.localizedVolumeName = localizedVolumeName; self.volumeURL = volumeURL }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWorkspace.AppKit::DidUnmountVolumeMessage? {
      guard let localizedVolumeName = notification.userInfo?["NSWorkspaceVolumeLocalizedNameKey"] as? String else { return nil }
      guard let volumeURL = notification.userInfo?["NSWorkspaceVolumeURLKey"] as? URL else { return nil }
      return Self(localizedVolumeName: localizedVolumeName, volumeURL: volumeURL)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSWorkspace.AppKit::DidUnmountVolumeMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      info["NSWorkspaceVolumeLocalizedNameKey"] = message.localizedVolumeName
      info["NSWorkspaceVolumeURLKey"] = message.volumeURL
      return Notification(name: name, object: NSWorkspace.shared, userInfo: info.isEmpty ? nil : info)
    }
  }
  /// The typed form of `NSWorkspaceDidActivateApplicationNotification`: what the notification carries, as properties.
  public struct DidActivateApplicationMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSWorkspace
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWorkspaceDidActivateApplicationNotification") }
  }
    /// The application the notification is about.
    public var application: AppKit::NSRunningApplication
    /// A message with these values.
    public init(application: AppKit::NSRunningApplication) { self.application = application }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWorkspace.AppKit::DidActivateApplicationMessage? {
      guard let application = notification.userInfo?["NSWorkspaceApplicationKey"] as? NSRunningApplication else { return nil }
      return Self(application: application)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSWorkspace.AppKit::DidActivateApplicationMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      info["NSWorkspaceApplicationKey"] = message.application
      return Notification(name: name, object: NSWorkspace.shared, userInfo: info.isEmpty ? nil : info)
    }
  }
  /// The typed form of `NSWorkspaceDidDeactivateApplicationNotification`: what the notification carries, as properties.
  public struct DidDeactivateApplicationMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSWorkspace
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWorkspaceDidDeactivateApplicationNotification") }
  }
    /// The application the notification is about.
    public var application: AppKit::NSRunningApplication
    /// A message with these values.
    public init(application: AppKit::NSRunningApplication) { self.application = application }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWorkspace.AppKit::DidDeactivateApplicationMessage? {
      guard let application = notification.userInfo?["NSWorkspaceApplicationKey"] as? NSRunningApplication else { return nil }
      return Self(application: application)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSWorkspace.AppKit::DidDeactivateApplicationMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      info["NSWorkspaceApplicationKey"] = message.application
      return Notification(name: name, object: NSWorkspace.shared, userInfo: info.isEmpty ? nil : info)
    }
  }
  /// The typed form of `NSWorkspaceDidRenameVolumeNotification`: what the notification carries, as properties.
  public struct DidRenameVolumeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSWorkspace
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWorkspaceDidRenameVolumeNotification") }
  }
    /// The volume's name as shown to the user.
    public var localizedVolumeName: Swift::String
    /// The location of the volume.
    public var volumeURL: Foundation::URL
    /// The name the volume had before it was renamed.
    public var oldLocalizedVolumeName: Swift::String
    /// The location the volume had before it was renamed.
    public var oldVolumeURL: Foundation::URL
    /// A message with these values.
    public init(localizedVolumeName: Swift::String, volumeURL: Foundation::URL, oldLocalizedVolumeName: Swift::String, oldVolumeURL: Foundation::URL) { self.localizedVolumeName = localizedVolumeName; self.volumeURL = volumeURL; self.oldLocalizedVolumeName = oldLocalizedVolumeName; self.oldVolumeURL = oldVolumeURL }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWorkspace.AppKit::DidRenameVolumeMessage? {
      guard let localizedVolumeName = notification.userInfo?["NSWorkspaceVolumeLocalizedNameKey"] as? String else { return nil }
      guard let volumeURL = notification.userInfo?["NSWorkspaceVolumeURLKey"] as? URL else { return nil }
      guard let oldLocalizedVolumeName = notification.userInfo?["NSWorkspaceVolumeOldLocalizedNameKey"] as? String else { return nil }
      guard let oldVolumeURL = notification.userInfo?["NSWorkspaceVolumeOldURLKey"] as? URL else { return nil }
      return Self(localizedVolumeName: localizedVolumeName, volumeURL: volumeURL, oldLocalizedVolumeName: oldLocalizedVolumeName, oldVolumeURL: oldVolumeURL)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSWorkspace.AppKit::DidRenameVolumeMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      info["NSWorkspaceVolumeLocalizedNameKey"] = message.localizedVolumeName
      info["NSWorkspaceVolumeURLKey"] = message.volumeURL
      info["NSWorkspaceVolumeOldLocalizedNameKey"] = message.oldLocalizedVolumeName
      info["NSWorkspaceVolumeOldURLKey"] = message.oldVolumeURL
      return Notification(name: name, object: NSWorkspace.shared, userInfo: info.isEmpty ? nil : info)
    }
  }
  /// The typed form of `NSWorkspaceSessionDidBecomeActiveNotification`: what the notification carries, as properties.
  public struct SessionDidBecomeActiveMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSWorkspace
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWorkspaceSessionDidBecomeActiveNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWorkspace.AppKit::SessionDidBecomeActiveMessage? {
      return Self()
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSWorkspace.AppKit::SessionDidBecomeActiveMessage) -> Foundation::Notification {
      Notification(name: name, object: NSWorkspace.shared)
    }
  }
  /// The typed form of `NSWorkspaceSessionDidResignActiveNotification`: what the notification carries, as properties.
  public struct SessionDidResignActiveMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSWorkspace
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWorkspaceSessionDidResignActiveNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWorkspace.AppKit::SessionDidResignActiveMessage? {
      return Self()
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSWorkspace.AppKit::SessionDidResignActiveMessage) -> Foundation::Notification {
      Notification(name: name, object: NSWorkspace.shared)
    }
  }
  /// The typed form of `NSWorkspaceDidChangeFileLabelsNotification`: what the notification carries, as properties.
  public struct DidChangeFileLabelsMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSWorkspace
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWorkspaceDidChangeFileLabelsNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWorkspace.AppKit::DidChangeFileLabelsMessage? {
      return Self()
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSWorkspace.AppKit::DidChangeFileLabelsMessage) -> Foundation::Notification {
      Notification(name: name, object: NSWorkspace.shared)
    }
  }
  /// The typed form of `NSWorkspaceScreensDidSleepNotification`: what the notification carries, as properties.
  public struct ScreensDidSleepMessage : Foundation::NotificationCenter.Foundation::AsyncMessage {
    public typealias Subject = AppKit::NSWorkspace
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWorkspaceScreensDidSleepNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWorkspace.AppKit::ScreensDidSleepMessage? {
      return Self()
    }
    /// The notification that carries the message.
    public static func makeNotification(_ message: AppKit::NSWorkspace.AppKit::ScreensDidSleepMessage) -> Foundation::Notification {
      Notification(name: name, object: NSWorkspace.shared)
    }
  }
  /// The typed form of `NSWorkspaceScreensDidWakeNotification`: what the notification carries, as properties.
  public struct ScreensDidWakeMessage : Foundation::NotificationCenter.Foundation::AsyncMessage {
    public typealias Subject = AppKit::NSWorkspace
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWorkspaceScreensDidWakeNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWorkspace.AppKit::ScreensDidWakeMessage? {
      return Self()
    }
    /// The notification that carries the message.
    public static func makeNotification(_ message: AppKit::NSWorkspace.AppKit::ScreensDidWakeMessage) -> Foundation::Notification {
      Notification(name: name, object: NSWorkspace.shared)
    }
  }
  /// The typed form of `NSWorkspaceActiveSpaceDidChangeNotification`: what the notification carries, as properties.
  public struct ActiveSpaceDidChangeMessage : Foundation::NotificationCenter.Foundation::AsyncMessage {
    public typealias Subject = AppKit::NSWorkspace
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWorkspaceActiveSpaceDidChangeNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWorkspace.AppKit::ActiveSpaceDidChangeMessage? {
      return Self()
    }
    /// The notification that carries the message.
    public static func makeNotification(_ message: AppKit::NSWorkspace.AppKit::ActiveSpaceDidChangeMessage) -> Foundation::Notification {
      Notification(name: name, object: NSWorkspace.shared)
    }
  }
  /// The typed form of `NSWorkspaceAccessibilityDisplayOptionsDidChangeNotification`: what the notification carries, as properties.
  public struct AccessibilityDisplayOptionsDidChangeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSWorkspace
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWorkspaceAccessibilityDisplayOptionsDidChangeNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWorkspace.AppKit::AccessibilityDisplayOptionsDidChangeMessage? {
      return Self()
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSWorkspace.AppKit::AccessibilityDisplayOptionsDidChangeMessage) -> Foundation::Notification {
      Notification(name: name, object: NSWorkspace.shared)
    }
  }
}
@available(macOS 26.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::DidHideApplicationMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didHideApplication: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::DidHideApplicationMessage> {
    get { .init() }
  }
}
@available(macOS 26.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::DidUnhideApplicationMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didUnhideApplication: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::DidUnhideApplicationMessage> {
    get { .init() }
  }
}
@available(macOS 26.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::WillLaunchApplicationMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willLaunchApplication: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::WillLaunchApplicationMessage> {
    get { .init() }
  }
}
@available(macOS 26.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::DidLaunchApplicationMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didLaunchApplication: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::DidLaunchApplicationMessage> {
    get { .init() }
  }
}
@available(macOS 26.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::WillSleepMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willSleep: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::WillSleepMessage> {
    get { .init() }
  }
}
@available(macOS 26.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::DidWakeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didWake: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::DidWakeMessage> {
    get { .init() }
  }
}
@available(macOS 26.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::DidTerminateApplicationMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didTerminateApplication: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::DidTerminateApplicationMessage> {
    get { .init() }
  }
}
@available(macOS 26.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::DidMountVolumeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didMountVolume: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::DidMountVolumeMessage> {
    get { .init() }
  }
}
@available(macOS 26.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::WillUnmountVolumeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willUnmountVolume: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::WillUnmountVolumeMessage> {
    get { .init() }
  }
}
@available(macOS 26.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::DidUnmountVolumeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didUnmountVolume: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::DidUnmountVolumeMessage> {
    get { .init() }
  }
}
@available(macOS 26.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::DidActivateApplicationMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didActivateApplication: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::DidActivateApplicationMessage> {
    get { .init() }
  }
}
@available(macOS 26.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::DidDeactivateApplicationMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didDeactivateApplication: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::DidDeactivateApplicationMessage> {
    get { .init() }
  }
}
@available(macOS 26.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::DidRenameVolumeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didRenameVolume: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::DidRenameVolumeMessage> {
    get { .init() }
  }
}
@available(macOS 26.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::SessionDidBecomeActiveMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var sessionDidBecomeActive: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::SessionDidBecomeActiveMessage> {
    get { .init() }
  }
}
@available(macOS 26.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::SessionDidResignActiveMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var sessionDidResignActive: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::SessionDidResignActiveMessage> {
    get { .init() }
  }
}
@available(macOS 26.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::DidChangeFileLabelsMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didChangeFileLabels: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::DidChangeFileLabelsMessage> {
    get { .init() }
  }
}
@available(macOS 26.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::ScreensDidSleepMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var screensDidSleep: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::ScreensDidSleepMessage> {
    get { .init() }
  }
}
@available(macOS 26.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::ScreensDidWakeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var screensDidWake: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::ScreensDidWakeMessage> {
    get { .init() }
  }
}
@available(macOS 26.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::ActiveSpaceDidChangeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var activeSpaceDidChange: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::ActiveSpaceDidChangeMessage> {
    get { .init() }
  }
}
@available(macOS 26.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::AccessibilityDisplayOptionsDidChangeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var accessibilityDisplayOptionsDidChange: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWorkspace.AppKit::AccessibilityDisplayOptionsDidChangeMessage> {
    get { .init() }
  }
}
@available(macOS 14.0, *)
extension AppKit::NSImage {
  /// The image the resource names in its bundle; the program stops if there is none.
  convenience public init(resource: DeveloperToolsSupport::ImageResource) { self.init(_compatReplacedBy: resolvedImage(resource)) }
}
@available(macOS 10.9, *)
extension AppKit::NSImage : Swift::_ExpressibleByImageLiteral {
  /// The shared image of the name, as NSImage(named:) gives it; the program stops if there is none.
  @nonobjc required convenience public init(imageLiteralResourceName name: Swift::String) { self.init(_compatReplacedBy: literalImage(name)) }
}
public typealias _ImageLiteralType = AppKit::NSImage
@available(macOS 14.0, *)
extension AppKit::NSMenuItemBadge {
  /// The text the badge shows: its own string for a badge made with one (nil when empty);
  /// otherwise its count, worded for its type ("2 updates", "4 new", "1 alert"), or nil below 1.
  @objc dynamic public var stringValue: Swift::String? {
    @objc get { menuItemBadgeText(self) }
  }
}
@available(macOS 15.0, *)
extension AppKit::NSMenuItemBadge : Swift::Codable {
  /// Reads a badge archived with Codable: its count and type, or its text.
  required convenience public init(from decoder: any Swift::Decoder) throws {
    let archive = try MenuItemBadgeArchive(from: decoder)
    if archive.isText, let text = archive.stringValue {
      self.init(string: text)
    } else {
      self.init(_compatReplacedBy: countedBadge(archive.itemCount, archive.type))
    }
  }
  /// Archives the badge under the keys `init(from:)` reads: its count, type and own string.
  public func encode(to encoder: any Swift::Encoder) throws { try MenuItemBadgeArchive(self).encode(to: encoder) }
}
@available(macOS 27.0, *)
extension AppKit::NSApplication {
  /// The typed form of `NSApplicationDidBecomeActiveNotification`: what the notification carries, as properties.
  public struct DidBecomeActiveMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSApplicationDidBecomeActiveNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSApplication
  }
  /// The typed form of `NSApplicationDidChangeOcclusionStateNotification`: what the notification carries, as properties.
  public struct DidChangeOcclusionStateMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSApplicationDidChangeOcclusionStateNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSApplication
  }
  /// The typed form of `NSApplicationDidChangeScreenParametersNotification`: what the notification carries, as properties.
  public struct DidChangeScreenParametersMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSApplicationDidChangeScreenParametersNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSApplication
  }
  /// The typed form of `NSApplicationDidFinishRestoringWindowsNotification`: what the notification carries, as properties.
  public struct DidFinishRestoringWindowsMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSApplicationDidFinishRestoringWindowsNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSApplication
  }
  /// The typed form of `NSApplicationDidHideNotification`: what the notification carries, as properties.
  public struct DidHideMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSApplicationDidHideNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSApplication
  }
  /// The typed form of `NSApplicationDidResignActiveNotification`: what the notification carries, as properties.
  public struct DidResignActiveMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSApplicationDidResignActiveNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSApplication
  }
  /// The typed form of `NSApplicationDidUnhideNotification`: what the notification carries, as properties.
  public struct DidUnhideMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSApplicationDidUnhideNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSApplication
  }
  /// The typed form of `NSApplicationDidUpdateNotification`: what the notification carries, as properties.
  public struct DidUpdateWindowsMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSApplicationDidUpdateNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSApplication
  }
  /// The typed form of `NSApplicationWillBecomeActiveNotification`: what the notification carries, as properties.
  public struct WillBecomeActiveMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSApplicationWillBecomeActiveNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSApplication
  }
  /// The typed form of `NSApplicationWillFinishLaunchingNotification`: what the notification carries, as properties.
  public struct WillFinishLaunchingMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSApplicationWillFinishLaunchingNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSApplication
  }
  /// The typed form of `NSApplicationWillHideNotification`: what the notification carries, as properties.
  public struct WillHideMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSApplicationWillHideNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSApplication
  }
  /// The typed form of `NSApplicationWillResignActiveNotification`: what the notification carries, as properties.
  public struct WillResignActiveMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSApplicationWillResignActiveNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSApplication
  }
  /// The typed form of `NSApplicationWillTerminateNotification`: what the notification carries, as properties.
  public struct WillTerminateMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSApplicationWillTerminateNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSApplication
  }
  /// The typed form of `NSApplicationWillUnhideNotification`: what the notification carries, as properties.
  public struct WillUnhideMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSApplicationWillUnhideNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSApplication
  }
  /// The typed form of `NSApplicationWillUpdateNotification`: what the notification carries, as properties.
  public struct WillUpdateWindowsMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSApplicationWillUpdateNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSApplication
  }
  /// The typed form of `NSApplicationProtectedDataDidBecomeAvailableNotification`: what the notification carries, as properties.
  public struct ProtectedDataDidBecomeAvailableMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSApplicationProtectedDataDidBecomeAvailableNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSApplication
  }
  /// The typed form of `NSApplicationProtectedDataWillBecomeUnavailableNotification`: what the notification carries, as properties.
  public struct ProtectedDataWillBecomeUnavailableMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSApplicationProtectedDataWillBecomeUnavailableNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSApplication
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::DidBecomeActiveMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didBecomeActive: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::DidBecomeActiveMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::DidChangeOcclusionStateMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didChangeOcclusionState: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::DidChangeOcclusionStateMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::DidChangeScreenParametersMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didChangeScreenParameters: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::DidChangeScreenParametersMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::DidFinishRestoringWindowsMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didFinishRestoringWindows: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::DidFinishRestoringWindowsMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::DidHideMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didHide: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::DidHideMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::DidResignActiveMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didResignActive: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::DidResignActiveMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::DidUnhideMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didUnhide: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::DidUnhideMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::DidUpdateWindowsMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didUpdateWindows: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::DidUpdateWindowsMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::WillBecomeActiveMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willBecomeActive: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::WillBecomeActiveMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::WillFinishLaunchingMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willFinishLaunching: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::WillFinishLaunchingMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::WillHideMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willHide: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::WillHideMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::WillResignActiveMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willResignActive: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::WillResignActiveMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::WillTerminateMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willTerminate: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::WillTerminateMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::WillUnhideMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willUnhide: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::WillUnhideMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::WillUpdateWindowsMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willUpdateWindows: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::WillUpdateWindowsMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::ProtectedDataDidBecomeAvailableMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var protectedDataDidBecomeAvailable: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::ProtectedDataDidBecomeAvailableMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::ProtectedDataWillBecomeUnavailableMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var protectedDataWillBecomeUnavailable: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSApplication.AppKit::ProtectedDataWillBecomeUnavailableMessage> {
    get { .init() }
  }
}
@available(macOS 12, *)
extension Foundation::AttributeScopes {
  /// The scope of AppKit's attributes, for naming them in key paths.
  public var appKit: Foundation::AttributeScopes.AppKit::AppKitAttributes.Type {
    get { Foundation::AttributeScopes.AppKitAttributes.self }
  }
  /// The attributes AppKit draws text with, and those of the scopes it includes. The members
  /// only name attribute keys in key paths; no value of the scope is ever made.
  public struct AppKitAttributes : Foundation::AttributeScope {
    /// Names the attribute key in key paths, such as `\.appKit.font`; a scope is never made, so it holds no value.
    public let font: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::FontAttribute
    /// Names the attribute key in key paths, such as `\.appKit.paragraphStyle`; a scope is never made, so it holds no value.
    public let paragraphStyle: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::ParagraphStyleAttribute
    /// Names the attribute key in key paths, such as `\.appKit.foregroundColor`; a scope is never made, so it holds no value.
    public let foregroundColor: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::ForegroundColorAttribute
    /// Names the attribute key in key paths, such as `\.appKit.backgroundColor`; a scope is never made, so it holds no value.
    public let backgroundColor: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::BackgroundColorAttribute
    /// Names the attribute key in key paths, such as `\.appKit.ligature`; a scope is never made, so it holds no value.
    public let ligature: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::LigatureAttribute
    /// Names the attribute key in key paths, such as `\.appKit.kern`; a scope is never made, so it holds no value.
    public let kern: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::KernAttribute
    /// Names the attribute key in key paths, such as `\.appKit.tracking`; a scope is never made, so it holds no value.
    public let tracking: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::TrackingAttribute
    /// Names the attribute key in key paths, such as `\.appKit.strikethroughStyle`; a scope is never made, so it holds no value.
    public let strikethroughStyle: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::StrikethroughStyleAttribute
    /// Names the attribute key in key paths, such as `\.appKit.underlineStyle`; a scope is never made, so it holds no value.
    public let underlineStyle: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::UnderlineStyleAttribute
    /// Names the attribute key in key paths, such as `\.appKit.strokeColor`; a scope is never made, so it holds no value.
    public let strokeColor: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::StrokeColorAttribute
    /// Names the attribute key in key paths, such as `\.appKit.strokeWidth`; a scope is never made, so it holds no value.
    public let strokeWidth: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::StrokeWidthAttribute
    /// Names the attribute key in key paths, such as `\.appKit.shadow`; a scope is never made, so it holds no value.
    public let shadow: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::ShadowAttribute
    /// Names the attribute key in key paths, such as `\.appKit.textEffect`; a scope is never made, so it holds no value.
    public let textEffect: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::TextEffectAttribute
    /// Names the attribute key in key paths, such as `\.appKit.attachment`; a scope is never made, so it holds no value.
    public let attachment: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::AttachmentAttribute
    /// Names the attribute key in key paths, such as `\.appKit.baselineOffset`; a scope is never made, so it holds no value.
    public let baselineOffset: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::BaselineOffsetAttribute
    /// Names the attribute key in key paths, such as `\.appKit.underlineColor`; a scope is never made, so it holds no value.
    public let underlineColor: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::UnderlineColorAttribute
    /// Names the attribute key in key paths, such as `\.appKit.strikethroughColor`; a scope is never made, so it holds no value.
    public let strikethroughColor: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::StrikethroughColorAttribute
    @available(macOS, introduced: 12.0, deprecated: 100000.0, message: "This attribute is not supported with TextKit 2")
    /// Names the attribute key in key paths, such as `\.appKit.obliqueness`; a scope is never made, so it holds no value.
    public let obliqueness: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::ObliquenessAttribute
    @available(macOS, introduced: 12.0, deprecated: 100000.0, message: "This attribute is not supported with TextKit 2")
    /// Names the attribute key in key paths, such as `\.appKit.expansion`; a scope is never made, so it holds no value.
    public let expansion: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::ExpansionAttribute
    /// Names the attribute key in key paths, such as `\.appKit.toolTip`; a scope is never made, so it holds no value.
    public let toolTip: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::ToolTipAttribute
    /// Names the attribute key in key paths, such as `\.appKit.markedClauseSegment`; a scope is never made, so it holds no value.
    public let markedClauseSegment: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::MarkedClauseSegmentAttribute
    /// Names the attribute key in key paths, such as `\.appKit.superscript`; a scope is never made, so it holds no value.
    public let superscript: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::SuperscriptAttribute
    /// Names the attribute key in key paths, such as `\.appKit.textAlternatives`; a scope is never made, so it holds no value.
    public let textAlternatives: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::TextAlternativesAttribute
    /// Names the attribute key in key paths, such as `\.appKit.glyphInfo`; a scope is never made, so it holds no value.
    public let glyphInfo: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::GlyphInfoAttribute
    /// Names the attribute key in key paths, such as `\.appKit.cursor`; a scope is never made, so it holds no value.
    public let cursor: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::CursorAttribute
    @available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
    /// Names the attribute key in key paths, such as `\.appKit.adaptiveImageGlyph`; a scope is never made, so it holds no value.
    public let adaptiveImageGlyph: Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::AdaptiveImageGlyphAttribute
    /// Names the attribute key in key paths, such as `\.appKit.accessibility`; a scope is never made, so it holds no value.
    public let accessibility: Foundation::AttributeScopes.Accessibility::AccessibilityAttributes
    /// Names the attribute key in key paths, such as `\.appKit.foundation`; a scope is never made, so it holds no value.
    public let foundation: Foundation::AttributeScopes.Foundation::FoundationAttributes
    @available(macOS 12, iOS 15, tvOS 15, watchOS 8, *)
    public typealias DecodingConfiguration = Foundation::AttributeScopeCodableConfiguration
    @available(macOS 12, iOS 15, tvOS 15, watchOS 8, *)
    public typealias EncodingConfiguration = Foundation::AttributeScopeCodableConfiguration
  }
}
@available(macOS 12, *)
extension Foundation::AttributeDynamicLookup {
  /// Reaches AppKit's attribute keys by name, as in `\.font`; only the key path's type is used.
  @_disfavoredOverload public subscript<T>(dynamicMember keyPath: Swift::KeyPath<Foundation::AttributeScopes.AppKit::AppKitAttributes, T>) -> T where T : Foundation::AttributedStringKey {
    get { attributeKeyPathOnly() }
  }
}
@available(macOS 12, *)
extension AppKit::NSUnderlineStyle : @retroactive Swift::Hashable {
}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes {
  /// The attribute key: The font of the text.
  @frozen public enum FontAttribute : Foundation::CodableAttributedStringKey {
    public typealias Value = AppKit::NSFont
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSFont" }
  }
  /// The attribute key: How the paragraph is laid out.
  @frozen public enum ParagraphStyleAttribute : Foundation::CodableAttributedStringKey {
    public typealias Value = AppKit::NSParagraphStyle
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSParagraphStyle" }
  }
  /// The attribute key: The color of the glyphs.
  @frozen public enum ForegroundColorAttribute : Foundation::CodableAttributedStringKey {
    public typealias Value = AppKit::NSColor
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSColor" }
  }
  /// The attribute key: The color behind the glyphs.
  @frozen public enum BackgroundColorAttribute : Foundation::CodableAttributedStringKey {
    public typealias Value = AppKit::NSColor
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSBackgroundColor" }
  }
  /// The attribute key: Which ligatures to use: 0 none, 1 the default ones, 2 all.
  @frozen public enum LigatureAttribute : Foundation::CodableAttributedStringKey {
    public typealias Value = Swift::Int
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSLigature" }
  }
  /// The attribute key: Points added between characters, or removed when negative.
  @frozen public enum KernAttribute : Foundation::CodableAttributedStringKey {
    public typealias Value = CoreFoundation::CGFloat
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSKern" }
  }
  /// The attribute key: Points of tracking spread over the characters.
  @frozen public enum TrackingAttribute : Foundation::CodableAttributedStringKey {
    public typealias Value = CoreFoundation::CGFloat
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "CTTracking" }
  }
  /// The attribute key: How the text is struck through.
  @frozen public enum StrikethroughStyleAttribute : Foundation::CodableAttributedStringKey, Foundation::ObjectiveCConvertibleAttributedStringKey {
    public typealias Value = AppKit::NSUnderlineStyle
    public typealias ObjectiveCValue = Foundation::NSNumber
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSStrikethrough" }
    /// Archives the style as its raw value, a single integer.
    public static func encode(_ value: AppKit::NSUnderlineStyle, to encoder: any Swift::Encoder) throws {
      var container = encoder.singleValueContainer()
      try container.encode(value.rawValue)
    }
    /// Reads a style archived as its raw value.
    public static func decode(from decoder: any Swift::Decoder) throws -> AppKit::NSUnderlineStyle {
      AppKit::NSUnderlineStyle(rawValue: try decoder.singleValueContainer().decode(Swift::Int.self))
    }
  }
  /// The attribute key: How the text is underlined.
  @frozen public enum UnderlineStyleAttribute : Foundation::CodableAttributedStringKey, Foundation::ObjectiveCConvertibleAttributedStringKey {
    public typealias Value = AppKit::NSUnderlineStyle
    public typealias ObjectiveCValue = Foundation::NSNumber
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSUnderline" }
    /// Archives the style as its raw value, a single integer.
    public static func encode(_ value: AppKit::NSUnderlineStyle, to encoder: any Swift::Encoder) throws {
      var container = encoder.singleValueContainer()
      try container.encode(value.rawValue)
    }
    /// Reads a style archived as its raw value.
    public static func decode(from decoder: any Swift::Decoder) throws -> AppKit::NSUnderlineStyle {
      AppKit::NSUnderlineStyle(rawValue: try decoder.singleValueContainer().decode(Swift::Int.self))
    }
  }
  /// The attribute key: The color of the outline of the glyphs.
  @frozen public enum StrokeColorAttribute : Foundation::CodableAttributedStringKey {
    public typealias Value = AppKit::NSColor
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSStrokeColor" }
  }
  /// The attribute key: The width of the outline, as a percentage of the font size; negative to stroke and fill.
  @frozen public enum StrokeWidthAttribute : Foundation::CodableAttributedStringKey {
    public typealias Value = CoreFoundation::CGFloat
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSStrokeWidth" }
  }
  /// The attribute key: The shadow drawn under the text.
  @frozen public enum ShadowAttribute : Foundation::CodableAttributedStringKey {
    public typealias Value = AppKit::NSShadow
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSShadow" }
  }
  /// The attribute key: A text effect, such as letterpress.
  @frozen public enum TextEffectAttribute : Foundation::CodableAttributedStringKey {
    public typealias Value = Foundation::NSAttributedString.AppKit::TextEffectStyle
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSTextEffect" }
    /// Archives the effect as its raw value, a string.
    public static func encode(_ value: Foundation::NSAttributedString.AppKit::TextEffectStyle, to encoder: any Swift::Encoder) throws {
      var container = encoder.singleValueContainer()
      try container.encode(value.rawValue)
    }
    /// Reads an effect archived as its raw value; any string is taken.
    public static func decode(from decoder: any Swift::Decoder) throws -> Foundation::NSAttributedString.AppKit::TextEffectStyle {
      Foundation::NSAttributedString.TextEffectStyle(rawValue: try decoder.singleValueContainer().decode(Swift::String.self))
    }
  }
  /// The attribute key: The attachment the run shows in place of its character.
  @frozen public enum AttachmentAttribute : Foundation::CodableAttributedStringKey {
    public typealias Value = AppKit::NSTextAttachment
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSAttachment" }
  }
  /// The attribute key: Points the glyphs are raised from the baseline.
  @available(macOS 12, iOS 15, tvOS 15, watchOS 8, *)
  @frozen public enum BaselineOffsetAttribute : Foundation::CodableAttributedStringKey {
    public typealias Value = CoreFoundation::CGFloat
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSBaselineOffset" }
  }
  /// The attribute key: The color of the underline.
  @frozen public enum UnderlineColorAttribute : Foundation::CodableAttributedStringKey {
    public typealias Value = AppKit::NSColor
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSUnderlineColor" }
  }
  /// The attribute key: The color of the strikethrough line.
  @frozen public enum StrikethroughColorAttribute : Foundation::CodableAttributedStringKey {
    public typealias Value = AppKit::NSColor
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSStrikethroughColor" }
  }
  /// The attribute key: The skew of the glyphs.
  @available(macOS, introduced: 12.0, deprecated: 100000.0, message: "This attribute is not supported with TextKit 2")
  @frozen public enum ObliquenessAttribute : Foundation::CodableAttributedStringKey {
    public typealias Value = CoreFoundation::CGFloat
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSObliqueness" }
  }
  /// The attribute key: How much the glyphs are stretched horizontally, as the log of the factor.
  @available(macOS, introduced: 12.0, deprecated: 100000.0, message: "This attribute is not supported with TextKit 2")
  @frozen public enum ExpansionAttribute : Foundation::CodableAttributedStringKey {
    public typealias Value = CoreFoundation::CGFloat
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSExpansion" }
  }
  /// The attribute key: The tool tip shown over the text.
  @frozen public enum ToolTipAttribute : Foundation::CodableAttributedStringKey {
    public typealias Value = Swift::String
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSToolTip" }
  }
  /// The attribute key: The index of the clause segment in marked text.
  @frozen public enum MarkedClauseSegmentAttribute : Foundation::CodableAttributedStringKey {
    public typealias Value = Swift::Int
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSMarkedClauseSegment" }
  }
  /// The attribute key: How many levels the text is raised (positive) or lowered (negative).
  @frozen public enum SuperscriptAttribute : Foundation::CodableAttributedStringKey {
    public typealias Value = Swift::Int
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSSuperScript" }
  }
  /// The attribute key: Other strings the text could be replaced with.
  @frozen public enum TextAlternativesAttribute : Foundation::CodableAttributedStringKey {
    public typealias Value = AppKit::NSTextAlternatives
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSTextAlternatives" }
  }
  /// The attribute key: A glyph that stands in for the run's characters.
  @frozen public enum GlyphInfoAttribute : Foundation::CodableAttributedStringKey {
    public typealias Value = AppKit::NSGlyphInfo
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSGlyphInfo" }
  }
  /// The attribute key: The cursor shown over the text.
  @frozen public enum CursorAttribute : Foundation::AttributedStringKey {
    public typealias Value = AppKit::NSCursor
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "NSCursor" }
  }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
extension Foundation::AttributedString.CoreText::AdaptiveImageGlyph {
  /// The glyph of the Objective-C glyph's image content.
  public init(_ nsAdaptiveImageGlyph: AppKit::NSAdaptiveImageGlyph) { self.init(imageContent: nsAdaptiveImageGlyph.imageContent) }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
extension AppKit::NSAdaptiveImageGlyph {
  /// A glyph of the same image content.
  /// QUIRK: content that makes no glyph stops the program, as the system's does with a failed assertion;
  /// observed with four bytes that are no image on macOS 27.0, pinned by SharedClassTests.
  convenience public init(_ adaptiveImageGlypth: Foundation::AttributedString.CoreText::AdaptiveImageGlyph) {
    precondition(adaptiveImageGlyph(of: adaptiveImageGlypth.imageContent) != nil, noAdaptiveImageGlyphMessage)
    self.init(imageContent: adaptiveImageGlypth.imageContent)
  }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes {
  /// The attribute key: The adaptive image glyph the run shows.
  @frozen public enum AdaptiveImageGlyphAttribute : Foundation::CodableAttributedStringKey, Foundation::ObjectiveCConvertibleAttributedStringKey, Swift::Sendable {
    public typealias Value = Foundation::AttributedString.CoreText::AdaptiveImageGlyph
    public typealias ObjectiveCValue = AppKit::NSAdaptiveImageGlyph
    /// The key the attribute has in an `NSAttributedString`.
    public static var name: Swift::String { "CTAdaptiveImageProvider" }
    /// Whether text typed after the glyph takes the attribute too: false unless set.
    public static var inheritedByAddedText: Swift::Bool {
    get { adaptiveImageGlyphInheritedByAddedText }
    set { adaptiveImageGlyphInheritedByAddedText = newValue }
  }
    /// The attribute covers single characters, the object replacement character U+FFFC.
    public static var runBoundaries: Foundation::AttributedString.Foundation::AttributeRunBoundaries? {
    get { .character("\u{FFFC}") }
  }
    /// The glyph as the Objective-C class: one with the same image content.
    /// QUIRK: content that makes no glyph stops the program here too, and throws nothing; observed by
    /// converting an attributed string whose glyph is four bytes that are no image on macOS 27.0, pinned by
    /// SharedClassTests.
    public static func objectiveCValue(for value: Foundation::AttributedString.CoreText::AdaptiveImageGlyph) throws -> AppKit::NSAdaptiveImageGlyph {
      AppKit::NSAdaptiveImageGlyph(value)
    }
    /// The glyph of the Objective-C object's image content.
    public static func value(for object: AppKit::NSAdaptiveImageGlyph) throws -> Foundation::AttributedString.CoreText::AdaptiveImageGlyph {
      Foundation::AttributedString.AdaptiveImageGlyph(imageContent: object.imageContent)
    }
    /// Archives the glyph as the glyph archives itself.
    public static func encode(_ value: Foundation::AttributedString.CoreText::AdaptiveImageGlyph, to encoder: any Swift::Encoder) throws {
      try value.encode(to: encoder)
    }
    /// Reads a glyph archived with `encode`.
    public static func decode(from decoder: any Swift::Decoder) throws -> Foundation::AttributedString.CoreText::AdaptiveImageGlyph {
      try Foundation::AttributedString.AdaptiveImageGlyph(from: decoder)
    }
  }
}
@available(macOS 14.0, *)
extension AppKit::NSColor {
  /// The color the resource names in its bundle; the program stops if there is none.
  convenience public init(resource: DeveloperToolsSupport::ColorResource) { self.init(_compatReplacedBy: resolvedColor(resource)) }
}
@available(macOS 10.9, *)
extension AppKit::NSColor : Swift::_ExpressibleByColorLiteral {
  /// The sRGB color of a color literal's components.
  @nonobjc required convenience public init(_colorLiteralRed red: Swift::Float, green: Swift::Float, blue: Swift::Float, alpha: Swift::Float) {
    self.init(srgbRed: CoreFoundation::CGFloat(red), green: CoreFoundation::CGFloat(green), blue: CoreFoundation::CGFloat(blue), alpha: CoreFoundation::CGFloat(alpha))
  }
}
public typealias _ColorLiteralType = AppKit::NSColor
@available(macOS 11.0, *)
extension Foundation::IndexPath {
  /// The two-index path of an item in a section: the section first, then the item.
  public init(item: Swift::Int, section: Swift::Int) { self.init(indexes: [section, item]) }
  /// The item: the second index, which the path must have.
  public var item: Swift::Int {
    get { self[1] }
    set { self[1] = newValue }
  }
  /// The section: the first index, which the path must have.
  public var section: Swift::Int {
    get { self[0] }
    set { self[0] = newValue }
  }
}
@available(macOS 10.9, *)
extension Foundation::URLResourceValues {
  @available(macOS, introduced: 10.10, deprecated: 12.0, message: "Use the QuickLookThumbnailing framework and extension point instead")
  /// The thumbnail image read for the thumbnail key, if it was asked for and there is one.
  public var thumbnail: AppKit::NSImage? {
    get { allValues[.thumbnailKey] as? AppKit::NSImage }
  }
  /// The color of the item's Finder label, if it was asked for and there is one.
  public var labelColor: AppKit::NSColor? {
    get { allValues[.labelColorKey] as? AppKit::NSColor }
  }
  /// The icon Finder shows for the item, if it was asked for.
  public var effectiveIcon: Swift::AnyObject? {
    get { allValues[.effectiveIconKey].map { $0 as Swift::AnyObject } }
  }
  /// The custom icon given to the item, if it was asked for and there is one.
  public var customIcon: AppKit::NSImage? {
    get { allValues[.customIconKey] as? AppKit::NSImage }
  }
  @available(macOS, introduced: 10.10, deprecated: 12.0, message: "Use the QuickLookThumbnailing framework and extension point instead")
  /// The thumbnails read for the thumbnail dictionary key, by size, if they were asked for.
  public var thumbnailDictionary: [Foundation::URLThumbnailDictionaryItem : AppKit::NSImage]? {
    get { allValues[.thumbnailDictionaryKey] as? [Foundation::URLThumbnailDictionaryItem : AppKit::NSImage] }
  }
}
@available(macOS 27.0, *)
extension AppKit::NSColorPanel {
  /// The typed form of `NSColorPanelColorDidChangeNotification`: what the notification carries, as properties.
  public struct ColorDidChangeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSColorPanel
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSColorPanelColorDidChangeNotification") }
  }
    /// The colorPanel the notification carries.
    public var colorPanel: AppKit::NSColorPanel
    /// A message with these values.
    public init(colorPanel: AppKit::NSColorPanel) { self.colorPanel = colorPanel }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSColorPanel.AppKit::ColorDidChangeMessage? {
      guard let colorPanel = notification.object as? NSColorPanel else { return nil }
      return Self(colorPanel: colorPanel)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSColorPanel.AppKit::ColorDidChangeMessage) -> Foundation::Notification {
      Notification(name: name, object: message.colorPanel)
    }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSColorPanel.AppKit::ColorDidChangeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var colorDidChange: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSColorPanel.AppKit::ColorDidChangeMessage> {
    get { .init() }
  }
}
extension AppKit::NSScreen {
  /// The area left of the camera housing at the top of the screen, or nil on a screen without one.
  @available(macOS 12, *)
  public var auxiliaryTopLeftArea: Foundation::NSRect? {
    get { let area = __auxiliaryTopLeftArea; return area.isEmpty ? nil : area }
  }
  /// The area right of the camera housing at the top of the screen, or nil on a screen without one.
  @available(macOS 12, *)
  public var auxiliaryTopRightArea: Foundation::NSRect? {
    get { let area = __auxiliaryTopRightArea; return area.isEmpty ? nil : area }
  }
  /// The Quartz display the screen is, read from its device description; nil if it names none.
  @available(macOS 26.0, *)
  public var cgDirectDisplayID: CoreGraphics::CGDirectDisplayID? {
    get { (deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? Foundation::NSNumber)?.uint32Value }
  }
}
@available(macOS 26.0, *)
/// A badge on an item such as a toolbar item: a count, a short text, or a plain indicator.
public struct NSItemBadge : Swift::Equatable {
  /// The text the badge shows.
  private var label: Swift::String
  /// The count it shows, for a count badge.
  private var number: Swift::Int?
  fileprivate init(label: Swift::String, number: Swift::Int?) { self.label = label; self.number = number }
  /// A badge showing the count, formatted as a number for the current locale ("1,000").
  @available(macOS 26.0, *)
  public static func count(_ count: Swift::Int) -> AppKit::NSItemBadge {
    NSItemBadge(label: count.formatted(.number), number: count)
  }
  /// A badge showing the text.
  @available(macOS 26.0, *)
  public static func text(_ text: Swift::String) -> AppKit::NSItemBadge { NSItemBadge(label: text, number: nil) }
  /// A badge that only marks the item, with no text: the same as a badge of empty text.
  @available(macOS 26.0, *)
  public static var indicator: AppKit::NSItemBadge {
    get { itemBadgeIndicator }
    set { itemBadgeIndicator = newValue }
  }
  /// The text the badge shows: the formatted count, the text, or nothing for the indicator.
  @available(macOS 26.0, *)
  public var text: Swift::String {
    get { label }
  }
  /// Whether the badges show the same text and the same count, if any.
  @available(macOS 26.0, *)
  public static func == (lhs: AppKit::NSItemBadge, rhs: AppKit::NSItemBadge) -> Swift::Bool {
    lhs.label == rhs.label && lhs.number == rhs.number
  }
}
@available(macOS 27.0, *)
extension AppKit::NSColor {
  /// The typed form of `NSSystemColorsDidChangeNotification`: what the notification carries, as properties.
  public struct SystemColorsDidChangeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSColor
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSSystemColorsDidChangeNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSColor.AppKit::SystemColorsDidChangeMessage? {
      return Self()
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSColor.AppKit::SystemColorsDidChangeMessage) -> Foundation::Notification {
      Notification(name: name, object: nil)
    }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSColor.AppKit::SystemColorsDidChangeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var systemColorsDidChange: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSColor.AppKit::SystemColorsDidChangeMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension AppKit::NSFont {
  /// The typed form of `NSFontSetChangedNotification`: what the notification carries, as properties.
  public struct FontSetChangedMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSFontSetChangedNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSFont
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSFont.AppKit::FontSetChangedMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var fontSetChanged: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSFont.AppKit::FontSetChangedMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension AppKit::NSSplitView {
  /// The typed form of `NSSplitViewWillResizeSubviewsNotification`: what the notification carries, as properties.
  public struct WillResizeSubviewsMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSSplitView
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSSplitViewWillResizeSubviewsNotification") }
  }
    /// The splitView the notification carries.
    public var splitView: AppKit::NSSplitView
    /// The divider being dragged, when the change comes from one.
    public var dividerIndex: Swift::Int?
    /// Whether the user is resizing the subviews.
    public var userResize: Swift::Bool
    /// A message with these values.
    public init(splitView: AppKit::NSSplitView, dividerIndex: Swift::Int? = nil, userResize: Swift::Bool? = nil) { self.splitView = splitView; self.dividerIndex = dividerIndex; self.userResize = userResize ?? false }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSSplitView.AppKit::WillResizeSubviewsMessage? {
      guard let splitView = notification.object as? NSSplitView else { return nil }
      let dividerIndex = notification.userInfo?["NSSplitViewDividerIndex"] as? Int
      let userResize = notification.userInfo?["NSSplitViewUserResizeKey"] as? Bool ?? false
      return Self(splitView: splitView, dividerIndex: dividerIndex, userResize: userResize)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSSplitView.AppKit::WillResizeSubviewsMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      if let value = message.dividerIndex { info["NSSplitViewDividerIndex"] = value }
      info["NSSplitViewUserResizeKey"] = message.userResize
      return Notification(name: name, object: message.splitView, userInfo: info.isEmpty ? nil : info)
    }
  }
  /// The typed form of `NSSplitViewDidResizeSubviewsNotification`: what the notification carries, as properties.
  public struct DidResizeSubviewsMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSSplitView
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSSplitViewDidResizeSubviewsNotification") }
  }
    /// The splitView the notification carries.
    public var splitView: AppKit::NSSplitView
    /// The divider being dragged, when the change comes from one.
    public var dividerIndex: Swift::Int?
    /// Whether the user is resizing the subviews.
    public var userResize: Swift::Bool
    /// A message with these values.
    public init(splitView: AppKit::NSSplitView, dividerIndex: Swift::Int? = nil, userResize: Swift::Bool? = nil) { self.splitView = splitView; self.dividerIndex = dividerIndex; self.userResize = userResize ?? false }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSSplitView.AppKit::DidResizeSubviewsMessage? {
      guard let splitView = notification.object as? NSSplitView else { return nil }
      let dividerIndex = notification.userInfo?["NSSplitViewDividerIndex"] as? Int
      let userResize = notification.userInfo?["NSSplitViewUserResizeKey"] as? Bool ?? false
      return Self(splitView: splitView, dividerIndex: dividerIndex, userResize: userResize)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSSplitView.AppKit::DidResizeSubviewsMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      if let value = message.dividerIndex { info["NSSplitViewDividerIndex"] = value }
      info["NSSplitViewUserResizeKey"] = message.userResize
      return Notification(name: name, object: message.splitView, userInfo: info.isEmpty ? nil : info)
    }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSSplitView.AppKit::WillResizeSubviewsMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willResizeSubviews: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSSplitView.AppKit::WillResizeSubviewsMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSSplitView.AppKit::DidResizeSubviewsMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didResizeSubviews: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSSplitView.AppKit::DidResizeSubviewsMessage> {
    get { .init() }
  }
}
@available(macOS 14.0, *)
extension AppKit::NSImage : CoreTransferable::Transferable {
  /// An image is sent as TIFF data and read from data of any image type.
  public static var transferRepresentation: some CoreTransferable::TransferRepresentation {
    get {
      DataRepresentation(exportedContentType: .tiff) { image in
        guard let data = image.tiffRepresentation else { throw CocoaError(.fileWriteUnknown) }
        return data
      }
      DataRepresentation(importedContentType: .image) { data in
        guard let image = NSImage(data: data) else { throw CocoaError(.fileReadCorruptFile) }
        return image
      }
    }
  }
  @available(macOS 14.0, *)
  public typealias Representation = @_opaqueReturnTypeOf("$sSo7NSImageC6AppKitE22transferRepresentationQrvpZ", 0) __
}
@available(macOS 14.0, *)
extension AppKit::NSSound : CoreTransferable::Transferable {
  /// A sound is sent as its keyed archive and read from the data of an audio file.
  public static var transferRepresentation: some CoreTransferable::TransferRepresentation {
    get {
      DataRepresentation(exportedContentType: .audio) { sound in
        try NSKeyedArchiver.archivedData(withRootObject: sound, requiringSecureCoding: false)
      }
      DataRepresentation(importedContentType: .audio) { data in
        guard let sound = NSSound(data: data) else { throw CocoaError(.fileReadCorruptFile) }
        return sound
      }
    }
  }
  @available(macOS 14.0, *)
  public typealias Representation = @_opaqueReturnTypeOf("$sSo7NSSoundC6AppKitE22transferRepresentationQrvpZ", 0) __
}
@available(macOS 10.15.1, *)
/// The data source of a collection view that shows a snapshot of section and item identifiers.
/// It makes itself the collection view's data source; applying a snapshot reloads the view, and
/// the item provider makes the item for each identifier. It is built on the Objective-C
/// `NSCollectionViewDiffableDataSourceReference`, which holds the snapshot shown.
open class NSCollectionViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType> : ObjectiveC::NSObject, AppKit::NSCollectionViewDataSource where SectionIdentifierType : Swift::Hashable, ItemIdentifierType : Swift::Hashable {
  public typealias ItemProvider = (AppKit::NSCollectionView, Foundation::IndexPath, ItemIdentifierType) -> AppKit::NSCollectionViewItem?
  public typealias SupplementaryViewProvider = (AppKit::NSCollectionView, Swift::String, Foundation::IndexPath) -> (any AppKit::NSView & AppKit::NSCollectionViewElement)?
  /// The Objective-C data source that keeps the snapshot and answers for it.
  private let reference: AppKit::NSCollectionViewDiffableDataSourceReference
  private weak var collectionView: AppKit::NSCollectionView?
  private var supplementaryProvider: SupplementaryViewProvider?
  /// Makes the supplementary views, such as headers; nil until set.
  public var supplementaryViewProvider: AppKit::NSCollectionViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType>.AppKit::SupplementaryViewProvider? {
    get { supplementaryProvider }
    set {
      supplementaryProvider = newValue
      reference.supplementaryViewProvider = newValue.map { provider in { collectionView, kind, indexPath in provider(collectionView, kind, indexPath as Foundation::IndexPath) } }
    }
  }
  /// An empty data source that becomes the collection view's data source.
  public init(collectionView: AppKit::NSCollectionView, itemProvider: @escaping AppKit::NSCollectionViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType>.AppKit::ItemProvider) {
    reference = AppKit::NSCollectionViewDiffableDataSourceReference(collectionView: collectionView) { collectionView, indexPath, identifier in
      itemProvider(collectionView, indexPath as Foundation::IndexPath, identifier as! ItemIdentifierType)
    }
    self.collectionView = collectionView
    super.init()
    collectionView.dataSource = self
  }
  /// Shows the snapshot: the collection view reloads from it. The completion runs right away
  /// without animation, and on the main queue's next turn with it.
  open func apply(_ snapshot: AppKit::NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>, animatingDifferences: Swift::Bool = true, completion: (() -> Swift::Void)? = nil) {
    reference.applySnapshot(snapshot._bridgeToObjectiveC(), animatingDifferences: animatingDifferences)
    guard let completion else { return }
    if animatingDifferences {
      DispatchQueue.main.async(execute: completion)
    } else {
      completion()
    }
  }
  /// A copy of the snapshot shown; an empty one before any is applied.
  open func snapshot() -> AppKit::NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType> {
    AppKit::NSDiffableDataSourceSnapshot._unconditionallyBridgeFromObjectiveC(reference.snapshot())
  }
  /// The item shown at the index path, or nil when there is none.
  open func itemIdentifier(for indexPath: Foundation::IndexPath) -> ItemIdentifierType? {
    guard indexPath.count == 2 else { return nil }
    return reference.itemIdentifier(for: indexPath).map { $0 as! ItemIdentifierType }
  }
  /// Where the item is shown, or nil when the snapshot lacks it.
  open func indexPath(for itemIdentifier: ItemIdentifierType) -> Foundation::IndexPath? {
    reference.indexPath(forItemIdentifier: itemIdentifier as Swift::AnyObject).map { $0 as Foundation::IndexPath }
  }
  /// How many sections the snapshot has.
  @_Concurrency::MainActor @preconcurrency @objc open func numberOfSections(in collectionView: AppKit::NSCollectionView) -> Swift::Int { reference.numberOfSections(in: collectionView) }
  /// How many items the snapshot's section has.
  @_Concurrency::MainActor @preconcurrency @objc open func collectionView(_ collectionView: AppKit::NSCollectionView, numberOfItemsInSection section: Swift::Int) -> Swift::Int {
    reference.collectionView(collectionView, numberOfItemsInSection: section)
  }
  /// The item the item provider makes for the identifier at the index path.
  @_Concurrency::MainActor @preconcurrency @objc open func collectionView(_ collectionView: AppKit::NSCollectionView, itemForRepresentedObjectAt indexPath: Foundation::IndexPath) -> AppKit::NSCollectionViewItem {
    reference.collectionView(collectionView, itemForRepresentedObjectAt: indexPath)
  }
  /// The view the supplementary view provider makes.
  @_Concurrency::MainActor @preconcurrency @objc open func collectionView(_ collectionView: AppKit::NSCollectionView, viewForSupplementaryElementOfKind kind: AppKit::NSCollectionView.AppKit::SupplementaryElementKind, at indexPath: Foundation::IndexPath) -> AppKit::NSView {
    reference.collectionView(collectionView, viewForSupplementaryElementOfKind: kind, at: indexPath)
  }
  /// A description for debugging: the class, and how many items each section of the snapshot holds.
  public func description() -> Swift::String {
    let shown = reference.snapshot()
    let counts = shown.sectionIdentifiers.map { "\(shown.numberOfItems(inSection: $0))" }.joined(separator: ", ")
    return "<\(type(of: self)): \(UnsafeRawPointer(Unmanaged.passUnretained(self).toOpaque())); sections=\(shown.numberOfSections); items=[\(counts)]>"
  }
}
@available(macOS 27.0, *)
extension AppKit::NSScroller {
  /// The typed form of `NSPreferredScrollerStyleDidChangeNotification`: what the notification carries, as properties.
  public struct PreferredScrollerStyleDidChangeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSScroller
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSPreferredScrollerStyleDidChangeNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSScroller.AppKit::PreferredScrollerStyleDidChangeMessage? {
      return Self()
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSScroller.AppKit::PreferredScrollerStyleDidChangeMessage) -> Foundation::Notification {
      Notification(name: name, object: nil)
    }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSScroller.AppKit::PreferredScrollerStyleDidChangeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var preferredScrollerStyleDidChange: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSScroller.AppKit::PreferredScrollerStyleDidChangeMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension AppKit::NSRuleEditor {
  /// The typed form of `NSRuleEditorRowsDidChangeNotification`: what the notification carries, as properties.
  public struct RowsDidChangeMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSRuleEditorRowsDidChangeNotification") }
  }
    /// The ruleEditor the notification carries.
    public var ruleEditor: AppKit::NSRuleEditor
    /// A message with these values.
    public init(ruleEditor: AppKit::NSRuleEditor) { self.ruleEditor = ruleEditor }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSRuleEditor
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSRuleEditor.AppKit::RowsDidChangeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var rowsDidChange: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSRuleEditor.AppKit::RowsDidChangeMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension AppKit::NSImageRep {
  /// The typed form of `NSImageRepRegistryDidChangeNotification`: what the notification carries, as properties.
  public struct RegistryDidChangeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSImageRep
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSImageRepRegistryDidChangeNotification") }
  }
    /// The imageRep the notification carries.
    public var imageRep: AppKit::NSImageRep
    /// A message with these values.
    public init(imageRep: AppKit::NSImageRep) { self.imageRep = imageRep }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSImageRep.AppKit::RegistryDidChangeMessage? {
      guard let imageRep = notification.object as? NSImageRep else { return nil }
      return Self(imageRep: imageRep)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSImageRep.AppKit::RegistryDidChangeMessage) -> Foundation::Notification {
      Notification(name: name, object: message.imageRep)
    }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSImageRep.AppKit::RegistryDidChangeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var registryDidChange: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSImageRep.AppKit::RegistryDidChangeMessage> {
    get { .init() }
  }
}
@available(macOS 10.9, *)
extension AppKit::NSWindow.AppKit::Depth {
  /// The window depth closest to the given format, and whether it matches exactly.
  @available(swift 4)
  public static func bestDepth(colorSpaceName: AppKit::NSColorSpaceName, bitsPerSample: Swift::Int, bitsPerPixel: Swift::Int, isPlanar: Swift::Bool) -> (AppKit::NSWindow.AppKit::Depth, isExactMatch: Swift::Bool) {
    var exact = ObjCBool(false)
    let depth = __NSBestDepth(colorSpaceName, bitsPerSample, bitsPerPixel, isPlanar, &exact)
    return (depth, exact.boolValue)
  }
  /// The depths windows can have on this machine.
  @available(swift 4)
  public static var availableDepths: [AppKit::NSWindow.AppKit::Depth] {
    get {
      var depths: [AppKit::NSWindow.AppKit::Depth] = []
      var next = __NSAvailableWindowDepths()
      while UnsafeRawPointer(next).load(as: Int32.self) != 0 {
        depths.append(next.pointee)
        next += 1
      }
      return depths
    }
  }
}
@available(macOS, introduced: 10.9, deprecated: 14.0, message: "Use NSCursor.disappearingItemCursor instead")
extension AppKit::NSAnimationEffect {
  @available(swift 4)
  /// Plays the effect centered at the point, in screen coordinates, at the size; the handler runs when it ends.
  public func show(centeredAt centerLocation: Foundation::NSPoint, size: Foundation::NSSize, completionHandler: @escaping () -> Swift::Void = { }) {
    let ending = AnimationEffectEnding(completionHandler)
    // The ending object is the context, retained until the effect calls it back.
    NSShowAnimationEffect(self, centerLocation, size, ending, #selector(AnimationEffectEnding.effectDidEnd(_:)), Swift::Unmanaged.passRetained(ending).toOpaque())
  }
}
@available(macOS 10.9, *)
extension AppKit::NSSound {
  @available(swift 4)
  /// Plays the system's alert sound.
  public static func beep() { NSBeep() }
}
@available(macOS 10.9, *)
extension AppKit::NSView : Swift::__DefaultCustomPlaygroundQuickLookable {
  @available(*, deprecated, message: "NSView._defaultCustomPlaygroundQuickLook will be removed in a future Swift version")
  /// A picture of the view: a bitmap of its bounds as drawn, or the view itself if it cannot be cached.
  @_Concurrency::MainActor @preconcurrency public var _defaultCustomPlaygroundQuickLook: Swift::PlaygroundQuickLook {
    get {
      guard let bitmap = bitmapImageRepForCachingDisplay(in: bounds) else { return .view(self) }
      cacheDisplay(in: bounds, to: bitmap)
      return .view(bitmap)
    }
  }
}
@available(macOS 14.0, *)
extension DeveloperToolsSupport::Preview {
  /// A preview of the view the body makes, for Xcode's canvas. `Preview` has no public
  /// initializer to build one with, and only Xcode's preview agent makes previews, so this stops the program.
  @_Concurrency::MainActor public init(_ name: Swift::String? = nil, traits: DeveloperToolsSupport::PreviewTrait<DeveloperToolsSupport::Preview.DeveloperToolsSupport::ViewTraits>..., body: @escaping @_Concurrency::MainActor () -> AppKit::NSView) { previewsNeedXcode(name) }
  /// A preview of the view controller the body makes, for Xcode's canvas. `Preview` has no public
  /// initializer to build one with, and only Xcode's preview agent makes previews, so this stops the program.
  @_Concurrency::MainActor public init(_ name: Swift::String? = nil, traits: DeveloperToolsSupport::PreviewTrait<DeveloperToolsSupport::Preview.DeveloperToolsSupport::ViewTraits>..., body: @escaping @_Concurrency::MainActor () -> AppKit::NSViewController) { previewsNeedXcode(name) }
}
@available(macOS 27.0, *)
extension DeveloperToolsSupport::Preview {
  /// A preview of the view the body makes, one for each argument, for Xcode's canvas. `Preview` has no public
  /// initializer to build one with, and only Xcode's preview agent makes previews, so this stops the program.
  @_Concurrency::MainActor public init<T>(_ name: Swift::String? = nil, traits: DeveloperToolsSupport::PreviewTrait<DeveloperToolsSupport::Preview.DeveloperToolsSupport::ViewTraits>..., arguments: [T], @DeveloperToolsSupport::PreviewBodyBuilder<AppKit::NSView> body: @escaping @_Concurrency::MainActor (T) -> AppKit::NSView) { previewsNeedXcode(name) }
  /// A preview of the view controller the body makes, one for each argument, for Xcode's canvas. `Preview` has no public
  /// initializer to build one with, and only Xcode's preview agent makes previews, so this stops the program.
  @_Concurrency::MainActor public init<T>(_ name: Swift::String? = nil, traits: DeveloperToolsSupport::PreviewTrait<DeveloperToolsSupport::Preview.DeveloperToolsSupport::ViewTraits>..., arguments: [T], @DeveloperToolsSupport::PreviewBodyBuilder<AppKit::NSViewController> body: @escaping @_Concurrency::MainActor (T) -> AppKit::NSViewController) { previewsNeedXcode(name) }
}
@available(macOS 14.0, *)
@freestanding(declaration) public macro Preview(_ name: Swift::String? = nil, traits: DeveloperToolsSupport::PreviewTrait<DeveloperToolsSupport::Preview.DeveloperToolsSupport::ViewTraits>..., @DeveloperToolsSupport::PreviewMacroBodyBuilder<AppKit::NSView> body: @escaping @_Concurrency::MainActor () -> AppKit::NSView) = #externalMacro(module: "PreviewsMacros", type: "KitViewMacro")
@available(macOS 14.0, *)
@freestanding(declaration) public macro Preview(_ name: Swift::String? = nil, traits: DeveloperToolsSupport::PreviewTrait<DeveloperToolsSupport::Preview.DeveloperToolsSupport::ViewTraits>..., @DeveloperToolsSupport::PreviewMacroBodyBuilder<AppKit::NSViewController> body: @escaping @_Concurrency::MainActor () -> AppKit::NSViewController) = #externalMacro(module: "PreviewsMacros", type: "KitViewMacro")
@available(macOS 27.0, *)
@freestanding(declaration) public macro Preview<T>(_ name: Swift::String? = nil, traits: DeveloperToolsSupport::PreviewTrait<DeveloperToolsSupport::Preview.DeveloperToolsSupport::ViewTraits>..., arguments: [T], @DeveloperToolsSupport::PreviewBodyBuilder<AppKit::NSView> body: @escaping @_Concurrency::MainActor (T) -> AppKit::NSView) = #externalMacro(module: "PreviewsMacros", type: "PreviewCommonGroup")
@available(macOS 27.0, *)
@freestanding(declaration) public macro Preview<T>(_ name: Swift::String? = nil, traits: DeveloperToolsSupport::PreviewTrait<DeveloperToolsSupport::Preview.DeveloperToolsSupport::ViewTraits>..., arguments: [T], @DeveloperToolsSupport::PreviewBodyBuilder<AppKit::NSViewController> body: @escaping @_Concurrency::MainActor (T) -> AppKit::NSViewController) = #externalMacro(module: "PreviewsMacros", type: "PreviewCommonGroup")
@available(macOS 27.0, *)
extension AppKit::NSHelpManager {
  /// The typed form of `NSContextHelpModeDidActivateNotification`: what the notification carries, as properties.
  public struct ContextHelpModeDidActivateMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSHelpManager
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSContextHelpModeDidActivateNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSHelpManager.AppKit::ContextHelpModeDidActivateMessage? {
      return Self()
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSHelpManager.AppKit::ContextHelpModeDidActivateMessage) -> Foundation::Notification {
      Notification(name: name, object: NSHelpManager.shared)
    }
  }
  /// The typed form of `NSContextHelpModeDidDeactivateNotification`: what the notification carries, as properties.
  public struct ContextHelpModeDidDeactivateMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSHelpManager
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSContextHelpModeDidDeactivateNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSHelpManager.AppKit::ContextHelpModeDidDeactivateMessage? {
      return Self()
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSHelpManager.AppKit::ContextHelpModeDidDeactivateMessage) -> Foundation::Notification {
      Notification(name: name, object: NSHelpManager.shared)
    }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSHelpManager.AppKit::ContextHelpModeDidActivateMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var contextHelpModeDidActivate: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSHelpManager.AppKit::ContextHelpModeDidActivateMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSHelpManager.AppKit::ContextHelpModeDidDeactivateMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var contextHelpModeDidDeactivate: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSHelpManager.AppKit::ContextHelpModeDidDeactivateMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension AppKit::NSTableView {
  /// The typed form of `NSTableViewSelectionDidChangeNotification`: what the notification carries, as properties.
  public struct SelectionDidChangeMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSTableViewSelectionDidChangeNotification") }
  }
    /// The tableView the notification carries.
    public var tableView: AppKit::NSTableView
    /// A message with these values.
    public init(tableView: AppKit::NSTableView) { self.tableView = tableView }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSTableView
  }
  /// The typed form of `NSTableViewColumnDidMoveNotification`: what the notification carries, as properties.
  public struct ColumnDidMoveMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSTableView
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSTableViewColumnDidMoveNotification") }
  }
    /// The tableView the notification carries.
    public var tableView: AppKit::NSTableView
    /// The index the column had before it moved.
    public var oldColumn: Swift::Int
    /// The index the column has now.
    public var newColumn: Swift::Int
    /// A message with these values.
    public init(tableView: AppKit::NSTableView, oldColumn: Swift::Int, newColumn: Swift::Int) { self.tableView = tableView; self.oldColumn = oldColumn; self.newColumn = newColumn }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSTableView.AppKit::ColumnDidMoveMessage? {
      guard let tableView = notification.object as? NSTableView else { return nil }
      guard let oldColumn = notification.userInfo?["NSOldColumn"] as? Int else { return nil }
      guard let newColumn = notification.userInfo?["NSNewColumn"] as? Int else { return nil }
      return Self(tableView: tableView, oldColumn: oldColumn, newColumn: newColumn)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSTableView.AppKit::ColumnDidMoveMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      info["NSOldColumn"] = message.oldColumn
      info["NSNewColumn"] = message.newColumn
      return Notification(name: name, object: message.tableView, userInfo: info.isEmpty ? nil : info)
    }
  }
  /// The typed form of `NSTableViewColumnDidResizeNotification`: what the notification carries, as properties.
  public struct ColumnDidResizeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSTableView
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSTableViewColumnDidResizeNotification") }
  }
    /// The tableView the notification carries.
    public var tableView: AppKit::NSTableView
    /// The column whose width changed.
    public var tableColumn: AppKit::NSTableColumn
    /// The width the column had before.
    public var oldWidth: CoreFoundation::CGFloat
    /// A message with these values.
    public init(tableView: AppKit::NSTableView, tableColumn: AppKit::NSTableColumn, oldWidth: CoreFoundation::CGFloat) { self.tableView = tableView; self.tableColumn = tableColumn; self.oldWidth = oldWidth }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSTableView.AppKit::ColumnDidResizeMessage? {
      guard let tableView = notification.object as? NSTableView else { return nil }
      guard let tableColumn = notification.userInfo?["NSTableColumn"] as? NSTableColumn else { return nil }
      guard let oldWidth = notification.userInfo?["NSOldWidth"] as? CGFloat else { return nil }
      return Self(tableView: tableView, tableColumn: tableColumn, oldWidth: oldWidth)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSTableView.AppKit::ColumnDidResizeMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      info["NSTableColumn"] = message.tableColumn
      info["NSOldWidth"] = message.oldWidth
      return Notification(name: name, object: message.tableView, userInfo: info.isEmpty ? nil : info)
    }
  }
  /// The typed form of `NSTableViewSelectionIsChangingNotification`: what the notification carries, as properties.
  public struct SelectionIsChangingMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSTableViewSelectionIsChangingNotification") }
  }
    /// The tableView the notification carries.
    public var tableView: AppKit::NSTableView
    /// A message with these values.
    public init(tableView: AppKit::NSTableView) { self.tableView = tableView }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSTableView
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTableView.AppKit::SelectionDidChangeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var selectionDidChange: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTableView.AppKit::SelectionDidChangeMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTableView.AppKit::ColumnDidMoveMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var columnDidMove: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTableView.AppKit::ColumnDidMoveMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTableView.AppKit::ColumnDidResizeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var columnDidResize: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTableView.AppKit::ColumnDidResizeMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTableView.AppKit::SelectionIsChangingMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var selectionIsChanging: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTableView.AppKit::SelectionIsChangingMessage> {
    get { .init() }
  }
}
@available(macOS, introduced: 10.9, deprecated: 10.14, message: "Please use Metal or MetalKit.")
extension AppKit::NSOpenGLGlobalOption {
  @available(swift 4)
  /// The option's value for every OpenGL context of the process.
  public var globalValue: OpenGL::GLint {
    get {
      var value: OpenGL::GLint = 0
      NSOpenGLGetOption(self, &value)
      return value
    }
    set { NSOpenGLSetOption(self, newValue) }
  }
}
@available(macOS, introduced: 10.9, deprecated: 10.14, message: "Please use Metal or MetalKit.")
extension AppKit::NSOpenGLContext {
  @available(swift 4)
  /// The version of AppKit's OpenGL support.
  public static var openGLVersion: (major: OpenGL::GLint, minor: OpenGL::GLint) {
    get {
      var major: OpenGL::GLint = 0, minor: OpenGL::GLint = 0
      NSOpenGLGetVersion(&major, &minor)
      return (major, minor)
    }
  }
}
extension AppKit::NSViewController {
  @available(swift 5.1)
  @available(macOS 13.3, *)
  /// Wraps a property of a NSViewController subclass that is set when the view loads: reading it loads
  /// the view first, so the value is there; setting it only stores the value.
  @propertyWrapper public struct ViewLoading<Value> {
    /// The value, nil until set.
    private var stored: Value?
    /// Not available: the property must belong to a NSViewController subclass.
    @available(*, unavailable, message: "@NSViewController.ViewLoading can only be used on subclasses of NSViewController")
    public var wrappedValue: Value {
    get { fatalError("@NSViewController.ViewLoading can only be used on subclasses of NSViewController") }
    set { fatalError("@NSViewController.ViewLoading can only be used on subclasses of NSViewController") }
  }
    /// A property with no value until the view loads or it is set.
    public init() { stored = nil }
    /// A property with a first value.
    public init(wrappedValue: Value) { stored = wrappedValue }
    /// Reads the property after loading the view, stopping the program if it still has no value; or sets it.
    public static subscript<EnclosingSelf>(_enclosingInstance observed: EnclosingSelf, wrapped wrappedKeyPath: Swift::ReferenceWritableKeyPath<EnclosingSelf, Value>, storage storageKeyPath: Swift::ReferenceWritableKeyPath<EnclosingSelf, AppKit::NSViewController.AppKit::ViewLoading<Value>>) -> Value where EnclosingSelf : AppKit::NSViewController {
    get {
      observed.loadViewIfNeeded()
      guard let value = observed[keyPath: storageKeyPath].stored else {
        fatalError("\(wrappedKeyPath) has no value after the view loaded")
      }
      return value
    }
    set { observed[keyPath: storageKeyPath].stored = newValue }
  }
  }
}
extension AppKit::NSWindowController {
  @available(swift 5.1)
  @available(macOS 13.3, *)
  /// Wraps a property of a NSWindowController subclass that is set when the window loads: reading it asks
  /// the controller to load its window first, so the value is there; setting it only stores the value.
  @propertyWrapper public struct WindowLoading<Value> {
    /// The value, nil until set.
    private var stored: Value?
    /// Not available: the property must belong to a NSWindowController subclass.
    @available(*, unavailable, message: "@NSWindowController.WindowLoading can only be used on subclasses of NSWindowController")
    public var wrappedValue: Value {
    get { fatalError("@NSWindowController.WindowLoading can only be used on subclasses of NSWindowController") }
    set { fatalError("@NSWindowController.WindowLoading can only be used on subclasses of NSWindowController") }
  }
    /// A property with no value until the window loads or it is set.
    public init() { stored = nil }
    /// A property with a first value.
    public init(wrappedValue: Value) { stored = wrappedValue }
    /// Reads the property after asking the controller to load its window, stopping the program if it still
    /// has no value; or sets it.
    public static subscript<EnclosingSelf>(_enclosingInstance observed: EnclosingSelf, wrapped wrappedKeyPath: Swift::ReferenceWritableKeyPath<EnclosingSelf, Value>, storage storageKeyPath: Swift::ReferenceWritableKeyPath<EnclosingSelf, AppKit::NSWindowController.AppKit::WindowLoading<Value>>) -> Value where EnclosingSelf : AppKit::NSWindowController {
    get {
      // QUIRK: every read calls loadWindow(), even when the controller already has a window. Observed on
      // macOS 27.0.1 by counting loadWindow() calls of a subclass across reads, with and without a window
      // (runLoadingTests in Tests/OverlayTests.swift).
      observed.loadWindow()
      guard let value = observed[keyPath: storageKeyPath].stored else {
        fatalError("\(wrappedKeyPath) has no value after the window loaded")
      }
      return value
    }
    set { observed[keyPath: storageKeyPath].stored = newValue }
  }
  }
}
@available(macOS 10.9, *)
extension AppKit::NSGradient {
  /// A gradient through the colors at their locations, from 0 to 1, in the extended sRGB color
  /// space, the one `init(colors:)` uses; nil if the colors cannot make one.
  convenience public init?(colorsAndLocations objects: (AppKit::NSColor, CoreFoundation::CGFloat)...) {
    let locations = objects.map { $0.1 }
    self.init(colors: objects.map { $0.0 }, atLocations: locations, colorSpace: AppKit::NSColorSpace.extendedSRGB)
  }
}
@available(macOS 27.0, *)
extension AppKit::NSFontCollection {
  /// The typed form of `NSFontCollectionDidChange`: what the notification carries, as properties.
  public struct DidChangeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSFontCollection
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSFontCollectionDidChange") }
  }
    /// The fontCollection the notification carries.
    public var fontCollection: AppKit::NSFontCollection
    /// What happened to the collection.
    public var action: AppKit::NSFontCollection.AppKit::ActionTypeKey
    /// The collection's name.
    public var collectionName: Swift::String?
    /// The name the collection had before it was renamed.
    public var oldName: Swift::String?
    /// Where the collection is visible.
    public var visibility: AppKit::NSFontCollection.AppKit::Visibility?
    /// A message with these values.
    public init(fontCollection: AppKit::NSFontCollection, action: AppKit::NSFontCollection.AppKit::ActionTypeKey, collectionName: Swift::String? = nil, oldName: Swift::String? = nil, visibility: AppKit::NSFontCollection.AppKit::Visibility? = nil) { self.fontCollection = fontCollection; self.action = action; self.collectionName = collectionName; self.oldName = oldName; self.visibility = visibility }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSFontCollection.AppKit::DidChangeMessage? {
      guard let fontCollection = notification.object as? NSFontCollection else { return nil }
      guard let action = notification.userInfo?["NSFontCollectionAction"] as? NSFontCollection.ActionTypeKey else { return nil }
      let collectionName = notification.userInfo?["NSFontCollectionName"] as? String
      let oldName = notification.userInfo?["NSFontCollectionOldName"] as? String
      let visibility = notification.userInfo?["NSFontCollectionVisibility"] as? NSFontCollection.Visibility
      return Self(fontCollection: fontCollection, action: action, collectionName: collectionName, oldName: oldName, visibility: visibility)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSFontCollection.AppKit::DidChangeMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      info["NSFontCollectionAction"] = message.action
      if let value = message.collectionName { info["NSFontCollectionName"] = value }
      if let value = message.oldName { info["NSFontCollectionOldName"] = value }
      if let value = message.visibility { info["NSFontCollectionVisibility"] = value }
      return Notification(name: name, object: message.fontCollection, userInfo: info.isEmpty ? nil : info)
    }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSFontCollection.AppKit::DidChangeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didChange: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSFontCollection.AppKit::DidChangeMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension AppKit::NSPopover {
  /// The typed form of `NSPopoverWillShowNotification`: what the notification carries, as properties.
  public struct WillShowMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSPopoverWillShowNotification") }
  }
    /// The popover the notification carries.
    public var popover: AppKit::NSPopover
    /// A message with these values.
    public init(popover: AppKit::NSPopover) { self.popover = popover }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSPopover
  }
  /// The typed form of `NSPopoverDidShowNotification`: what the notification carries, as properties.
  public struct DidShowMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSPopoverDidShowNotification") }
  }
    /// The popover the notification carries.
    public var popover: AppKit::NSPopover
    /// A message with these values.
    public init(popover: AppKit::NSPopover) { self.popover = popover }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSPopover
  }
  /// The typed form of `NSPopoverWillCloseNotification`: what the notification carries, as properties.
  public struct WillCloseMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSPopoverWillCloseNotification") }
  }
    /// The popover the notification carries.
    public var popover: AppKit::NSPopover
    /// Why the popover closes.
    public var closeReason: AppKit::NSPopover.AppKit::CloseReason
    /// A message with these values.
    public init(popover: AppKit::NSPopover, closeReason: AppKit::NSPopover.AppKit::CloseReason) { self.popover = popover; self.closeReason = closeReason }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSPopover
  }
  /// The typed form of `NSPopoverDidCloseNotification`: what the notification carries, as properties.
  public struct DidCloseMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSPopoverDidCloseNotification") }
  }
    /// The popover the notification carries.
    public var popover: AppKit::NSPopover
    /// Why the popover closes.
    public var closeReason: AppKit::NSPopover.AppKit::CloseReason
    /// A message with these values.
    public init(popover: AppKit::NSPopover, closeReason: AppKit::NSPopover.AppKit::CloseReason) { self.popover = popover; self.closeReason = closeReason }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSPopover
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSPopover.AppKit::WillShowMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willShow: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSPopover.AppKit::WillShowMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSPopover.AppKit::DidShowMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didShow: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSPopover.AppKit::DidShowMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSPopover.AppKit::WillCloseMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willClose: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSPopover.AppKit::WillCloseMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSPopover.AppKit::DidCloseMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didClose: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSPopover.AppKit::DidCloseMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension AppKit::NSTextInputContext {
  /// The typed form of `NSTextInputContextKeyboardSelectionDidChangeNotification`: what the notification carries, as properties.
  public struct KeyboardSelectionDidChangeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSTextInputContext
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSTextInputContextKeyboardSelectionDidChangeNotification") }
  }
    /// The message, which carries nothing but its name.
    public init() {}
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSTextInputContext.AppKit::KeyboardSelectionDidChangeMessage? {
      return Self()
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSTextInputContext.AppKit::KeyboardSelectionDidChangeMessage) -> Foundation::Notification {
      Notification(name: name, object: nil)
    }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTextInputContext.AppKit::KeyboardSelectionDidChangeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var keyboardSelectionDidChange: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTextInputContext.AppKit::KeyboardSelectionDidChangeMessage> {
    get { .init() }
  }
}
@available(macOS 10.10, *)
extension AppKit::NSStoryboard {
  /// Makes the storyboard's initial controller, letting `creator` make it from its archive;
  /// nil if there is none or it is not a `Controller`.
  @available(macOS 10.15, *)
  public func instantiateInitialController<Controller>(creator: ((Foundation::NSCoder) -> Controller?)? = nil) -> Controller? where Controller : AppKit::NSViewController {
    let make: ((Foundation::NSCoder) -> Any?)? = creator.map { make in { coder in make(coder) } }
    return instantiateInitialController(creator: make) as? Controller
  }
  /// Makes the storyboard's initial controller, letting `creator` make it from its archive;
  /// nil if there is none or it is not a `Controller`.
  @available(macOS 10.15, *)
  public func instantiateInitialController<Controller>(creator: ((Foundation::NSCoder) -> Controller?)? = nil) -> Controller? where Controller : AppKit::NSWindowController {
    let make: ((Foundation::NSCoder) -> Any?)? = creator.map { make in { coder in make(coder) } }
    return instantiateInitialController(creator: make) as? Controller
  }
  /// Makes the controller of the identifier, letting `creator` make it from its archive;
  /// the program stops if it is not a `Controller`.
  @available(macOS 10.15, *)
  public func instantiateController<Controller>(identifier: AppKit::NSStoryboard.AppKit::SceneIdentifier, creator: ((Foundation::NSCoder) -> Controller?)? = nil) -> Controller where Controller : AppKit::NSViewController {
    let make: ((Foundation::NSCoder) -> Any?)? = creator.map { make in { coder in make(coder) } }
    let controller = instantiateController(withIdentifier: identifier, creator: make)
    guard let typed = controller as? Controller else {
      fatalError("The controller of \(identifier) is \(type(of: controller)), not \(Controller.self)")
    }
    return typed
  }
  /// Makes the controller of the identifier, letting `creator` make it from its archive;
  /// the program stops if it is not a `Controller`.
  @available(macOS 10.15, *)
  public func instantiateController<Controller>(identifier: AppKit::NSStoryboard.AppKit::SceneIdentifier, creator: ((Foundation::NSCoder) -> Controller?)? = nil) -> Controller where Controller : AppKit::NSWindowController {
    let make: ((Foundation::NSCoder) -> Any?)? = creator.map { make in { coder in make(coder) } }
    let controller = instantiateController(withIdentifier: identifier, creator: make)
    guard let typed = controller as? Controller else {
      fatalError("The controller of \(identifier) is \(type(of: controller)), not \(Controller.self)")
    }
    return typed
  }
}
@available(macOS 27.0, *)
extension AppKit::NSWindow {
  /// The typed form of `NSWindowDidBecomeKeyNotification`: what the notification carries, as properties.
  public struct DidBecomeKeyMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowDidBecomeKeyNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowDidBecomeMainNotification`: what the notification carries, as properties.
  public struct DidBecomeMainMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowDidBecomeMainNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowDidChangeScreenNotification`: what the notification carries, as properties.
  public struct DidChangeScreenMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowDidChangeScreenNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowDidDeminiaturizeNotification`: what the notification carries, as properties.
  public struct DidDeminiaturizeMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowDidDeminiaturizeNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowDidExposeNotification`: what the notification carries, as properties.
  public struct DidExposeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowDidExposeNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// The part of the window that needs drawing.
    public var exposedRect: Foundation::NSRect
    /// A message with these values.
    public init(window: AppKit::NSWindow, exposedRect: Foundation::NSRect) { self.window = window; self.exposedRect = exposedRect }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWindow.AppKit::DidExposeMessage? {
      guard let window = notification.object as? NSWindow else { return nil }
      guard let exposedRect = notification.userInfo?["NSExposedRect"] as? NSRect else { return nil }
      return Self(window: window, exposedRect: exposedRect)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSWindow.AppKit::DidExposeMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      info["NSExposedRect"] = message.exposedRect
      return Notification(name: name, object: message.window, userInfo: info.isEmpty ? nil : info)
    }
  }
  /// The typed form of `NSWindowDidMiniaturizeNotification`: what the notification carries, as properties.
  public struct DidMiniaturizeMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowDidMiniaturizeNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowDidMoveNotification`: what the notification carries, as properties.
  public struct DidMoveMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowDidMoveNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowDidResignKeyNotification`: what the notification carries, as properties.
  public struct DidResignKeyMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowDidResignKeyNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowDidResignMainNotification`: what the notification carries, as properties.
  public struct DidResignMainMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowDidResignMainNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowDidResizeNotification`: what the notification carries, as properties.
  public struct DidResizeMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowDidResizeNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowDidUpdateNotification`: what the notification carries, as properties.
  public struct DidUpdateMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowDidUpdateNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowWillCloseNotification`: what the notification carries, as properties.
  public struct WillCloseMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowWillCloseNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowWillMiniaturizeNotification`: what the notification carries, as properties.
  public struct WillMiniaturizeMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowWillMiniaturizeNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowWillMoveNotification`: what the notification carries, as properties.
  public struct WillMoveMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowWillMoveNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowWillBeginSheetNotification`: what the notification carries, as properties.
  public struct WillBeginSheetMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowWillBeginSheetNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowDidEndSheetNotification`: what the notification carries, as properties.
  public struct DidEndSheetMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowDidEndSheetNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowDidChangeBackingPropertiesNotification`: what the notification carries, as properties.
  public struct DidChangeBackingPropertiesMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowDidChangeBackingPropertiesNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// The backing scale factor before the change, when it changed.
    public var oldScaleFactor: CoreFoundation::CGFloat?
    /// The color space before the change, when it changed.
    public var oldColorSpace: AppKit::NSColorSpace?
    /// A message with these values.
    public init(window: AppKit::NSWindow, oldScaleFactor: CoreFoundation::CGFloat? = nil, oldColorSpace: AppKit::NSColorSpace? = nil) { self.window = window; self.oldScaleFactor = oldScaleFactor; self.oldColorSpace = oldColorSpace }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWindow.AppKit::DidChangeBackingPropertiesMessage? {
      guard let window = notification.object as? NSWindow else { return nil }
      let oldScaleFactor = notification.userInfo?["NSBackingPropertyOldScaleFactorKey"] as? CGFloat
      let oldColorSpace = notification.userInfo?["NSBackingPropertyOldColorSpaceKey"] as? NSColorSpace
      return Self(window: window, oldScaleFactor: oldScaleFactor, oldColorSpace: oldColorSpace)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSWindow.AppKit::DidChangeBackingPropertiesMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      if let value = message.oldScaleFactor { info["NSBackingPropertyOldScaleFactorKey"] = value }
      if let value = message.oldColorSpace { info["NSBackingPropertyOldColorSpaceKey"] = value }
      return Notification(name: name, object: message.window, userInfo: info.isEmpty ? nil : info)
    }
  }
  /// The typed form of `NSWindowDidChangeScreenProfileNotification`: what the notification carries, as properties.
  public struct DidChangeScreenProfileMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowDidChangeScreenProfileNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowWillStartLiveResizeNotification`: what the notification carries, as properties.
  public struct WillStartLiveResizeMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowWillStartLiveResizeNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowDidEndLiveResizeNotification`: what the notification carries, as properties.
  public struct DidEndLiveResizeMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowDidEndLiveResizeNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowWillEnterFullScreenNotification`: what the notification carries, as properties.
  public struct WillEnterFullScreenMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowWillEnterFullScreenNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowDidEnterFullScreenNotification`: what the notification carries, as properties.
  public struct DidEnterFullScreenMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowDidEnterFullScreenNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowWillExitFullScreenNotification`: what the notification carries, as properties.
  public struct WillExitFullScreenMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowWillExitFullScreenNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowDidExitFullScreenNotification`: what the notification carries, as properties.
  public struct DidExitFullScreenMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowDidExitFullScreenNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSWindow.AppKit::DidExitFullScreenMessage? {
      guard let window = notification.object as? NSWindow else { return nil }
      return Self(window: window)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSWindow.AppKit::DidExitFullScreenMessage) -> Foundation::Notification {
      Notification(name: name, object: message.window)
    }
  }
  /// The typed form of `NSWindowWillEnterVersionBrowserNotification`: what the notification carries, as properties.
  public struct WillEnterVersionBrowserMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowWillEnterVersionBrowserNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowDidEnterVersionBrowserNotification`: what the notification carries, as properties.
  public struct DidEnterVersionBrowserMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowDidEnterVersionBrowserNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowWillExitVersionBrowserNotification`: what the notification carries, as properties.
  public struct WillExitVersionBrowserMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowWillExitVersionBrowserNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowDidExitVersionBrowserNotification`: what the notification carries, as properties.
  public struct DidExitVersionBrowserMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowDidExitVersionBrowserNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
  /// The typed form of `NSWindowDidChangeOcclusionStateNotification`: what the notification carries, as properties.
  public struct DidChangeOcclusionStateMessage {
    public typealias Subject = AppKit::NSWindow
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSWindowDidChangeOcclusionStateNotification") }
  }
    /// The window the notification carries.
    public var window: AppKit::NSWindow
    /// A message with these values.
    public init(window: AppKit::NSWindow) { self.window = window }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidBecomeKeyMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didBecomeKey: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidBecomeKeyMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidBecomeMainMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didBecomeMain: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidBecomeMainMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidChangeScreenMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didChangeScreen: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidChangeScreenMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidDeminiaturizeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didDeminiaturize: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidDeminiaturizeMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidExposeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didExpose: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidExposeMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidMiniaturizeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didMiniaturize: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidMiniaturizeMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidMoveMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didMove: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidMoveMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidResignKeyMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didResignKey: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidResignKeyMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidResignMainMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didResignMain: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidResignMainMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidResizeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didResize: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidResizeMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidUpdateMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didUpdate: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidUpdateMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::WillCloseMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willClose: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::WillCloseMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::WillMiniaturizeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willMiniaturize: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::WillMiniaturizeMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::WillMoveMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willMove: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::WillMoveMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::WillBeginSheetMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willBeginSheet: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::WillBeginSheetMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidEndSheetMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didEndSheet: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidEndSheetMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidChangeBackingPropertiesMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didChangeBackingProperties: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidChangeBackingPropertiesMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidChangeScreenProfileMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didChangeScreenProfile: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidChangeScreenProfileMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::WillStartLiveResizeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willStartLiveResize: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::WillStartLiveResizeMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidEndLiveResizeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didEndLiveResize: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidEndLiveResizeMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::WillEnterFullScreenMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willEnterFullScreen: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::WillEnterFullScreenMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidEnterFullScreenMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didEnterFullScreen: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidEnterFullScreenMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::WillExitFullScreenMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willExitFullScreen: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::WillExitFullScreenMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidExitFullScreenMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didExitFullScreen: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidExitFullScreenMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::WillEnterVersionBrowserMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willEnterVersionBrowser: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::WillEnterVersionBrowserMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidEnterVersionBrowserMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didEnterVersionBrowser: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidEnterVersionBrowserMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::WillExitVersionBrowserMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willExitVersionBrowser: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::WillExitVersionBrowserMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidExitVersionBrowserMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didExitVersionBrowser: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidExitVersionBrowserMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidChangeOcclusionStateMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didChangeOcclusionState: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSWindow.AppKit::DidChangeOcclusionStateMessage> {
    get { .init() }
  }
}
@available(macOS 10.9, *)
extension AppKit::NSEvent {
  /// A key that types no printable character: an arrow, a function key, or one of the
  /// control characters keys send. Its raw value is the character the key's events carry.
  public struct SpecialKey : Swift::RawRepresentable, Swift::Equatable, Swift::Hashable {
    /// The key whose events carry the character of this code; any value is kept as given.
    public init(rawValue: Swift::Int) { self.rawValue = rawValue }
    /// The code of the character the key's events carry.
    public let rawValue: Swift::Int
    /// The character the key's events carry; the program stops if the raw value is not a Unicode scalar.
    public var unicodeScalar: Swift::Unicode.Swift::Scalar {
    get {
      guard let value = Swift::UInt32(exactly: rawValue), let scalar = Swift::Unicode.Scalar(value) else {
        fatalError("\(rawValue) is not a Unicode scalar")
      }
      return scalar
    }
  }
    @available(macOS 10.9, *)
    public typealias RawValue = Swift::Int
  }
  /// The special key the event's characters, read without modifiers, stand for: nil unless they
  /// are a single character that is a function key (U+F700 to U+F8FF) or one of the control
  /// characters `SpecialKey` names. Like `charactersIgnoringModifiers`, it is for key events only.
  public var specialKey: AppKit::NSEvent.AppKit::SpecialKey? {
    get {
      guard let characters = charactersIgnoringModifiers else { return nil }
      let scalars = characters.unicodeScalars
      guard scalars.count == 1, let scalar = scalars.first else { return nil }
      let code = Swift::Int(scalar.value)
      switch code {
      case 0xF700...0xF8FF,
           NSEnterCharacter, NSBackspaceCharacter, NSTabCharacter, NSNewlineCharacter, NSFormFeedCharacter,
           NSCarriageReturnCharacter, NSBackTabCharacter, NSDeleteCharacter, NSLineSeparatorCharacter,
           NSParagraphSeparatorCharacter:
        return SpecialKey(rawValue: code)
      default:
        return nil
      }
    }
  }
}
@available(macOS 10.9, *)
extension AppKit::NSEvent.AppKit::SpecialKey {
  /// The up arrow key.
  public static var upArrow: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSUpArrowFunctionKey) }
  /// The down arrow key.
  public static var downArrow: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSDownArrowFunctionKey) }
  /// The left arrow key.
  public static var leftArrow: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSLeftArrowFunctionKey) }
  /// The right arrow key.
  public static var rightArrow: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSRightArrowFunctionKey) }
  /// Function key F1.
  public static var f1: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF1FunctionKey) }
  /// Function key F2.
  public static var f2: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF2FunctionKey) }
  /// Function key F3.
  public static var f3: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF3FunctionKey) }
  /// Function key F4.
  public static var f4: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF4FunctionKey) }
  /// Function key F5.
  public static var f5: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF5FunctionKey) }
  /// Function key F6.
  public static var f6: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF6FunctionKey) }
  /// Function key F7.
  public static var f7: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF7FunctionKey) }
  /// Function key F8.
  public static var f8: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF8FunctionKey) }
  /// Function key F9.
  public static var f9: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF9FunctionKey) }
  /// Function key F10.
  public static var f10: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF10FunctionKey) }
  /// Function key F11.
  public static var f11: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF11FunctionKey) }
  /// Function key F12.
  public static var f12: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF12FunctionKey) }
  /// Function key F13.
  public static var f13: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF13FunctionKey) }
  /// Function key F14.
  public static var f14: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF14FunctionKey) }
  /// Function key F15.
  public static var f15: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF15FunctionKey) }
  /// Function key F16.
  public static var f16: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF16FunctionKey) }
  /// Function key F17.
  public static var f17: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF17FunctionKey) }
  /// Function key F18.
  public static var f18: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF18FunctionKey) }
  /// Function key F19.
  public static var f19: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF19FunctionKey) }
  /// Function key F20.
  public static var f20: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF20FunctionKey) }
  /// Function key F21.
  public static var f21: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF21FunctionKey) }
  /// Function key F22.
  public static var f22: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF22FunctionKey) }
  /// Function key F23.
  public static var f23: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF23FunctionKey) }
  /// Function key F24.
  public static var f24: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF24FunctionKey) }
  /// Function key F25.
  public static var f25: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF25FunctionKey) }
  /// Function key F26.
  public static var f26: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF26FunctionKey) }
  /// Function key F27.
  public static var f27: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF27FunctionKey) }
  /// Function key F28.
  public static var f28: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF28FunctionKey) }
  /// Function key F29.
  public static var f29: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF29FunctionKey) }
  /// Function key F30.
  public static var f30: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF30FunctionKey) }
  /// Function key F31.
  public static var f31: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF31FunctionKey) }
  /// Function key F32.
  public static var f32: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF32FunctionKey) }
  /// Function key F33.
  public static var f33: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF33FunctionKey) }
  /// Function key F34.
  public static var f34: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF34FunctionKey) }
  /// Function key F35.
  public static var f35: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSF35FunctionKey) }
  /// The Insert key.
  public static var insert: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSInsertFunctionKey) }
  /// The forward-delete key.
  public static var deleteForward: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSDeleteFunctionKey) }
  /// The Home key.
  public static var home: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSHomeFunctionKey) }
  /// The Begin key.
  public static var begin: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSBeginFunctionKey) }
  /// The End key.
  public static var end: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSEndFunctionKey) }
  /// The Page Up key.
  public static var pageUp: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSPageUpFunctionKey) }
  /// The Page Down key.
  public static var pageDown: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSPageDownFunctionKey) }
  /// The Print Screen key.
  public static var printScreen: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSPrintScreenFunctionKey) }
  /// The Scroll Lock key.
  public static var scrollLock: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSScrollLockFunctionKey) }
  /// The Pause key.
  public static var pause: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSPauseFunctionKey) }
  /// The System Request key.
  public static var sysReq: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSSysReqFunctionKey) }
  /// The Break key.
  public static var `break`: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSBreakFunctionKey) }
  /// The Reset key.
  public static var reset: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSResetFunctionKey) }
  /// The Stop key.
  public static var stop: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSStopFunctionKey) }
  /// The Menu key.
  public static var menu: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSMenuFunctionKey) }
  /// The User key.
  public static var user: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSUserFunctionKey) }
  /// The System key.
  public static var system: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSSystemFunctionKey) }
  /// The Print key.
  public static var print: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSPrintFunctionKey) }
  /// The Clear Line key.
  public static var clearLine: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSClearLineFunctionKey) }
  /// The Clear Display key.
  public static var clearDisplay: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSClearDisplayFunctionKey) }
  /// The Insert Line key.
  public static var insertLine: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSInsertLineFunctionKey) }
  /// The Delete Line key.
  public static var deleteLine: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSDeleteLineFunctionKey) }
  /// The Insert Character key.
  public static var insertCharacter: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSInsertCharFunctionKey) }
  /// The Delete Character key.
  public static var deleteCharacter: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSDeleteCharFunctionKey) }
  /// The Previous key.
  public static var prev: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSPrevFunctionKey) }
  /// The Next key.
  public static var next: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSNextFunctionKey) }
  /// The Select key.
  public static var select: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSSelectFunctionKey) }
  /// The Execute key.
  public static var execute: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSExecuteFunctionKey) }
  /// The Undo key.
  public static var undo: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSUndoFunctionKey) }
  /// The Redo key.
  public static var redo: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSRedoFunctionKey) }
  /// The Find key.
  public static var find: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSFindFunctionKey) }
  /// The Help key.
  public static var help: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSHelpFunctionKey) }
  /// The Mode Switch key.
  public static var modeSwitch: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSModeSwitchFunctionKey) }
  /// The Enter key (U+0003).
  public static var enter: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSEnterCharacter) }
  /// Backspace (U+0008).
  public static var backspace: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSBackspaceCharacter) }
  /// Tab (U+0009).
  public static var tab: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSTabCharacter) }
  /// Line feed (U+000A).
  public static var newline: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSNewlineCharacter) }
  /// Form feed (U+000C).
  public static var formFeed: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSFormFeedCharacter) }
  /// Carriage return (U+000D).
  public static var carriageReturn: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSCarriageReturnCharacter) }
  /// Shift-Tab, back tab (U+0019).
  public static var backTab: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSBackTabCharacter) }
  /// The Delete key (U+007F).
  public static var delete: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSDeleteCharacter) }
  /// The Unicode line separator (U+2028).
  public static var lineSeparator: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSLineSeparatorCharacter) }
  /// The Unicode paragraph separator (U+2029).
  public static var paragraphSeparator: AppKit::NSEvent.AppKit::SpecialKey { Self(rawValue: NSParagraphSeparatorCharacter) }
}
@available(macOS 27.0, *)
extension AppKit::NSBrowser {
  /// The typed form of `NSBrowserColumnConfigurationDidChangeNotification`: what the notification carries, as properties.
  public struct ColumnConfigurationDidChangeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSBrowser
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSBrowserColumnConfigurationDidChangeNotification") }
  }
    /// The browser the notification carries.
    public var browser: AppKit::NSBrowser
    /// A message with these values.
    public init(browser: AppKit::NSBrowser) { self.browser = browser }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSBrowser.AppKit::ColumnConfigurationDidChangeMessage? {
      guard let browser = notification.object as? NSBrowser else { return nil }
      return Self(browser: browser)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSBrowser.AppKit::ColumnConfigurationDidChangeMessage) -> Foundation::Notification {
      Notification(name: name, object: message.browser)
    }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSBrowser.AppKit::ColumnConfigurationDidChangeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var columnConfigurationDidChange: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSBrowser.AppKit::ColumnConfigurationDidChangeMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension AppKit::NSMenu {
  /// The typed form of `NSMenuWillSendActionNotification`: what the notification carries, as properties.
  public struct WillSendActionMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSMenuWillSendActionNotification") }
  }
    /// The menu the notification carries.
    public var menu: AppKit::NSMenu
    /// A message with these values.
    public init(menu: AppKit::NSMenu) { self.menu = menu }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSMenu
  }
  /// The typed form of `NSMenuDidSendActionNotification`: what the notification carries, as properties.
  public struct DidSendActionMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSMenuDidSendActionNotification") }
  }
    /// The menu the notification carries.
    public var menu: AppKit::NSMenu
    /// A message with these values.
    public init(menu: AppKit::NSMenu) { self.menu = menu }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSMenu
  }
  /// The typed form of `NSMenuDidAddItemNotification`: what the notification carries, as properties.
  public struct DidAddItemMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSMenuDidAddItemNotification") }
  }
    /// The menu the notification carries.
    public var menu: AppKit::NSMenu
    /// The index of the item in the menu.
    public var itemIndex: Swift::Int
    /// A message with these values.
    public init(menu: AppKit::NSMenu, itemIndex: Swift::Int) { self.menu = menu; self.itemIndex = itemIndex }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSMenu
  }
  /// The typed form of `NSMenuDidRemoveItemNotification`: what the notification carries, as properties.
  public struct DidRemoveItemMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSMenuDidRemoveItemNotification") }
  }
    /// The menu the notification carries.
    public var menu: AppKit::NSMenu
    /// The index of the item in the menu.
    public var itemIndex: Swift::Int
    /// A message with these values.
    public init(menu: AppKit::NSMenu, itemIndex: Swift::Int) { self.menu = menu; self.itemIndex = itemIndex }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSMenu
  }
  /// The typed form of `NSMenuDidChangeItemNotification`: what the notification carries, as properties.
  public struct DidChangeItemMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSMenuDidChangeItemNotification") }
  }
    /// The menu the notification carries.
    public var menu: AppKit::NSMenu
    /// The index of the item in the menu.
    public var itemIndex: Swift::Int
    /// A message with these values.
    public init(menu: AppKit::NSMenu, itemIndex: Swift::Int) { self.menu = menu; self.itemIndex = itemIndex }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSMenu
  }
  /// The typed form of `NSMenuDidBeginTrackingNotification`: what the notification carries, as properties.
  public struct DidBeginTrackingMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSMenuDidBeginTrackingNotification") }
  }
    /// The menu the notification carries.
    public var menu: AppKit::NSMenu
    /// A message with these values.
    public init(menu: AppKit::NSMenu) { self.menu = menu }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSMenu
  }
  /// The typed form of `NSMenuDidEndTrackingNotification`: what the notification carries, as properties.
  public struct DidEndTrackingMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSMenuDidEndTrackingNotification") }
  }
    /// The menu the notification carries.
    public var menu: AppKit::NSMenu
    /// A message with these values.
    public init(menu: AppKit::NSMenu) { self.menu = menu }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSMenu
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSMenu.AppKit::WillSendActionMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willSendAction: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSMenu.AppKit::WillSendActionMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSMenu.AppKit::DidSendActionMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didSendAction: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSMenu.AppKit::DidSendActionMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSMenu.AppKit::DidAddItemMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didAddItem: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSMenu.AppKit::DidAddItemMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSMenu.AppKit::DidRemoveItemMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didRemoveItem: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSMenu.AppKit::DidRemoveItemMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSMenu.AppKit::DidChangeItemMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didChangeItem: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSMenu.AppKit::DidChangeItemMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSMenu.AppKit::DidBeginTrackingMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didBeginTracking: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSMenu.AppKit::DidBeginTrackingMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSMenu.AppKit::DidEndTrackingMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didEndTracking: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSMenu.AppKit::DidEndTrackingMessage> {
    get { .init() }
  }
}
@available(macOS 10.9, *)
extension Foundation::CocoaError.Foundation::Code {
  /// Reading text failed because the document is not of a type the reader handles.
  public static var textReadInapplicableDocumentType: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSTextReadInapplicableDocumentTypeError) }
  }
  /// Writing text failed because the document type cannot hold it.
  public static var textWriteInapplicableDocumentType: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSTextWriteInapplicableDocumentTypeError) }
  }
  /// The application that provides a service could not be found.
  public static var serviceApplicationNotFound: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceApplicationNotFoundError) }
  }
  /// The application that provides a service failed to launch.
  public static var serviceApplicationLaunchFailed: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceApplicationLaunchFailedError) }
  }
  /// A service did not answer in time.
  public static var serviceRequestTimedOut: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceRequestTimedOutError) }
  }
  /// A service returned pasteboard data it should not have.
  public static var serviceInvalidPasteboardData: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceInvalidPasteboardDataError) }
  }
  /// A service is described wrongly in its application's property list.
  public static var serviceMalformedServiceDictionary: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceMalformedServiceDictionaryError) }
  }
  /// A service failed for another reason.
  public static var serviceMiscellaneousError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceMiscellaneousError) }
  }
  /// A sharing service has not been set up.
  public static var sharingServiceNotConfigured: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSSharingServiceNotConfiguredError) }
  }
  @available(macOS 10.13, *)
  /// A font asset could not be downloaded.
  public static var fontAssetDownloadError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSFontAssetDownloadError) }
  }
}
@available(macOS 10.9, *)
extension Foundation::CocoaError.Foundation::Code {
  @available(*, deprecated, renamed: "textReadInapplicableDocumentType")
  /// The older name of `textReadInapplicableDocumentType`.
  public static var textReadInapplicableDocumentTypeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSTextReadInapplicableDocumentTypeError) }
  }
  @available(*, deprecated, renamed: "textWriteInapplicableDocumentType")
  /// The older name of `textWriteInapplicableDocumentType`.
  public static var textWriteInapplicableDocumentTypeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSTextWriteInapplicableDocumentTypeError) }
  }
  @available(*, deprecated, renamed: "serviceApplicationNotFound")
  /// The older name of `serviceApplicationNotFound`.
  public static var serviceApplicationNotFoundError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceApplicationNotFoundError) }
  }
  @available(*, deprecated, renamed: "serviceApplicationLaunchFailed")
  /// The older name of `serviceApplicationLaunchFailed`.
  public static var serviceApplicationLaunchFailedError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceApplicationLaunchFailedError) }
  }
  @available(*, deprecated, renamed: "serviceRequestTimedOut")
  /// The older name of `serviceRequestTimedOut`.
  public static var serviceRequestTimedOutError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceRequestTimedOutError) }
  }
  @available(*, deprecated, renamed: "serviceInvalidPasteboardData")
  /// The older name of `serviceInvalidPasteboardData`.
  public static var serviceInvalidPasteboardDataError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceInvalidPasteboardDataError) }
  }
  @available(*, deprecated, renamed: "serviceMalformedServiceDictionary")
  /// The older name of `serviceMalformedServiceDictionary`.
  public static var serviceMalformedServiceDictionaryError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceMalformedServiceDictionaryError) }
  }
  @available(*, deprecated, renamed: "serviceMiscellaneousError")
  /// The older name of `serviceMiscellaneousError`.
  public static var serviceMiscellaneous: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceMiscellaneousError) }
  }
  @available(*, deprecated, renamed: "sharingServiceNotConfigured")
  /// The older name of `sharingServiceNotConfigured`.
  public static var sharingServiceNotConfiguredError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSSharingServiceNotConfiguredError) }
  }
}
@available(macOS 10.9, *)
extension Foundation::CocoaError {
  /// Reading text failed because the document is not of a type the reader handles.
  public static var textReadInapplicableDocumentType: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSTextReadInapplicableDocumentTypeError) }
  }
  /// Writing text failed because the document type cannot hold it.
  public static var textWriteInapplicableDocumentType: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSTextWriteInapplicableDocumentTypeError) }
  }
  /// The application that provides a service could not be found.
  public static var serviceApplicationNotFound: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceApplicationNotFoundError) }
  }
  /// The application that provides a service failed to launch.
  public static var serviceApplicationLaunchFailed: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceApplicationLaunchFailedError) }
  }
  /// A service did not answer in time.
  public static var serviceRequestTimedOut: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceRequestTimedOutError) }
  }
  /// A service returned pasteboard data it should not have.
  public static var serviceInvalidPasteboardData: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceInvalidPasteboardDataError) }
  }
  /// A service is described wrongly in its application's property list.
  public static var serviceMalformedServiceDictionary: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceMalformedServiceDictionaryError) }
  }
  /// A service failed for another reason.
  public static var serviceMiscellaneous: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceMiscellaneousError) }
  }
  /// A sharing service has not been set up.
  public static var sharingServiceNotConfigured: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSSharingServiceNotConfiguredError) }
  }
  @available(macOS 10.13, *)
  /// A font asset could not be downloaded.
  public static var fontAssetDownloadError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSFontAssetDownloadError) }
  }
}
@available(macOS 10.9, *)
extension Foundation::CocoaError {
  @available(*, deprecated, renamed: "textReadInapplicableDocumentType")
  /// The older name of `textReadInapplicableDocumentType`.
  public static var textReadInapplicableDocumentTypeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSTextReadInapplicableDocumentTypeError) }
  }
  @available(*, deprecated, renamed: "textWriteInapplicableDocumentType")
  /// The older name of `textWriteInapplicableDocumentType`.
  public static var textWriteInapplicableDocumentTypeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSTextWriteInapplicableDocumentTypeError) }
  }
  @available(*, deprecated, renamed: "serviceApplicationNotFound")
  /// The older name of `serviceApplicationNotFound`.
  public static var serviceApplicationNotFoundError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceApplicationNotFoundError) }
  }
  @available(*, deprecated, renamed: "serviceApplicationLaunchFailed")
  /// The older name of `serviceApplicationLaunchFailed`.
  public static var serviceApplicationLaunchFailedError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceApplicationLaunchFailedError) }
  }
  @available(*, deprecated, renamed: "serviceRequestTimedOut")
  /// The older name of `serviceRequestTimedOut`.
  public static var serviceRequestTimedOutError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceRequestTimedOutError) }
  }
  @available(*, deprecated, renamed: "serviceInvalidPasteboardData")
  /// The older name of `serviceInvalidPasteboardData`.
  public static var serviceInvalidPasteboardDataError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceInvalidPasteboardDataError) }
  }
  @available(*, deprecated, renamed: "serviceMalformedServiceDictionary")
  /// The older name of `serviceMalformedServiceDictionary`.
  public static var serviceMalformedServiceDictionaryError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceMalformedServiceDictionaryError) }
  }
  @available(*, deprecated, renamed: "serviceMiscellaneous")
  /// The older name of `serviceMiscellaneous`.
  public static var serviceMiscellaneousError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceMiscellaneousError) }
  }
  @available(*, deprecated, renamed: "sharingServiceNotConfigured")
  /// The older name of `sharingServiceNotConfigured`.
  public static var sharingServiceNotConfiguredError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSSharingServiceNotConfiguredError) }
  }
}
@available(macOS 10.9, *)
extension Foundation::CocoaError {
  /// Whether the code is in the range of the errors of services.
  public var isServiceError: Swift::Bool {
    get { (NSServiceErrorMinimum...NSServiceErrorMaximum).contains(code.rawValue) }
  }
  /// Whether the code is in the range of the errors of sharing services.
  public var isSharingServiceError: Swift::Bool {
    get { (NSSharingServiceErrorMinimum...NSSharingServiceErrorMaximum).contains(code.rawValue) }
  }
  /// Whether the code is in the range of the errors of reading and writing text.
  public var isTextReadWriteError: Swift::Bool {
    get { (NSTextReadWriteErrorMinimum...NSTextReadWriteErrorMaximum).contains(code.rawValue) }
  }
  @available(macOS 10.13, *)
  /// Whether the code is in the range of the errors of fonts.
  public var isFontError: Swift::Bool {
    get { (NSFontErrorMinimum...NSFontErrorMaximum).contains(code.rawValue) }
  }
}
@available(macOS 10.9, *)
extension Foundation::CocoaError {
  @available(*, deprecated, renamed: "textReadInapplicableDocumentType")
  /// The older name of `textReadInapplicableDocumentType`.
  public static var TextReadInapplicableDocumentTypeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSTextReadInapplicableDocumentTypeError) }
  }
  @available(*, deprecated, renamed: "textWriteInapplicableDocumentType")
  /// The older name of `textWriteInapplicableDocumentType`.
  public static var TextWriteInapplicableDocumentTypeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSTextWriteInapplicableDocumentTypeError) }
  }
  @available(*, deprecated, renamed: "serviceApplicationNotFound")
  /// The older name of `serviceApplicationNotFound`.
  public static var ServiceApplicationNotFoundError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceApplicationNotFoundError) }
  }
  @available(*, deprecated, renamed: "serviceApplicationLaunchFailed")
  /// The older name of `serviceApplicationLaunchFailed`.
  public static var ServiceApplicationLaunchFailedError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceApplicationLaunchFailedError) }
  }
  @available(*, deprecated, renamed: "serviceRequestTimedOut")
  /// The older name of `serviceRequestTimedOut`.
  public static var ServiceRequestTimedOutError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceRequestTimedOutError) }
  }
  @available(*, deprecated, renamed: "serviceInvalidPasteboardData")
  /// The older name of `serviceInvalidPasteboardData`.
  public static var ServiceInvalidPasteboardDataError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceInvalidPasteboardDataError) }
  }
  @available(*, deprecated, renamed: "serviceMalformedServiceDictionary")
  /// The older name of `serviceMalformedServiceDictionary`.
  public static var ServiceMalformedServiceDictionaryError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceMalformedServiceDictionaryError) }
  }
  @available(*, deprecated, renamed: "serviceMiscellaneous")
  /// The older name of `serviceMiscellaneous`.
  public static var ServiceMiscellaneousError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceMiscellaneousError) }
  }
  @available(*, deprecated, renamed: "sharingServiceNotConfigured")
  /// The older name of `sharingServiceNotConfigured`.
  public static var SharingServiceNotConfiguredError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSSharingServiceNotConfiguredError) }
  }
}
@available(macOS 10.9, *)
extension Foundation::CocoaError.Foundation::Code {
  @available(*, deprecated, renamed: "textReadInapplicableDocumentType")
  /// The older name of `textReadInapplicableDocumentType`.
  public static var TextReadInapplicableDocumentTypeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSTextReadInapplicableDocumentTypeError) }
  }
  @available(*, deprecated, renamed: "textWriteInapplicableDocumentType")
  /// The older name of `textWriteInapplicableDocumentType`.
  public static var TextWriteInapplicableDocumentTypeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSTextWriteInapplicableDocumentTypeError) }
  }
  @available(*, deprecated, renamed: "serviceApplicationNotFound")
  /// The older name of `serviceApplicationNotFound`.
  public static var ServiceApplicationNotFoundError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceApplicationNotFoundError) }
  }
  @available(*, deprecated, renamed: "serviceApplicationLaunchFailed")
  /// The older name of `serviceApplicationLaunchFailed`.
  public static var ServiceApplicationLaunchFailedError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceApplicationLaunchFailedError) }
  }
  @available(*, deprecated, renamed: "serviceRequestTimedOut")
  /// The older name of `serviceRequestTimedOut`.
  public static var ServiceRequestTimedOutError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceRequestTimedOutError) }
  }
  @available(*, deprecated, renamed: "serviceInvalidPasteboardData")
  /// The older name of `serviceInvalidPasteboardData`.
  public static var ServiceInvalidPasteboardDataError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceInvalidPasteboardDataError) }
  }
  @available(*, deprecated, renamed: "serviceMalformedServiceDictionary")
  /// The older name of `serviceMalformedServiceDictionary`.
  public static var ServiceMalformedServiceDictionaryError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceMalformedServiceDictionaryError) }
  }
  @available(*, deprecated, renamed: "serviceMiscellaneous")
  /// The older name of `serviceMiscellaneous`.
  public static var ServiceMiscellaneousError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSServiceMiscellaneousError) }
  }
  @available(*, deprecated, renamed: "sharingServiceNotConfigured")
  /// The older name of `sharingServiceNotConfigured`.
  public static var SharingServiceNotConfiguredError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Code(rawValue: NSSharingServiceNotConfiguredError) }
  }
}
@available(macOS 14.0, *)
extension AppKit::NSMenuItem {
  /// The older name of `sectionHeader(title:)`.
  @available(*, deprecated, renamed: "sectionHeader(title:)", message: "Use sectionHeader(title:) instead.")
  public static func sectionHeader(withTitle title: Swift::String) -> AppKit::NSMenuItem { __sectionHeader(withTitle: title) }
  /// A disabled item that heads a section of a menu with the title.
  public static func sectionHeader(title: Swift::String) -> AppKit::NSMenuItem { __sectionHeader(withTitle: title) }
}
@available(macOS 14.0, *)
extension AppKit::NSMenu {
  /// A palette menu with one item for each color, titled from `titles` in order and drawn
  /// with the template image if there is one; the handler runs when the selection changes.
  public static func palette(colors: [AppKit::NSColor], titles: [Swift::String] = [], template: AppKit::NSImage? = nil, onSelectionChange: ((AppKit::NSMenu) -> Swift::Void)? = nil) -> AppKit::NSMenu {
    if let template {
      return __paletteMenu(with: colors, titles: titles, templateImage: template, selectionHandler: onSelectionChange)
    }
    return __paletteMenu(with: colors, titles: titles, selectionHandler: onSelectionChange)
  }
}
@available(macOS 10.12.2, *)
extension AppKit::NSTouchBar : Swift::__DefaultCustomPlaygroundQuickLookable {
  /// A picture of the bar: a stack view of the views of its default items, in order.
  @available(swift, deprecated: 4.2, message: "PlaygroundQuickLook will be removed in a future Swift version. For customizing how types are presented in playgrounds, use CustomPlaygroundDisplayConvertible instead.")
  @_Concurrency::MainActor @preconcurrency public var _defaultCustomPlaygroundQuickLook: Swift::PlaygroundQuickLook {
    get {
      let views = defaultItemIdentifiers.compactMap { item(forIdentifier: $0)?.view }
      return .view(AppKit::NSStackView(views: views))
    }
  }
}
@available(macOS 10.12.2, *)
extension AppKit::NSTouchBarItem : Swift::__DefaultCustomPlaygroundQuickLookable {
  /// A picture of the item: its view, or its identifier when it has none.
  @available(swift, deprecated: 4.2, message: "PlaygroundQuickLook will be removed in a future Swift version. For customizing how types are presented in playgrounds, use CustomPlaygroundDisplayConvertible instead.")
  @_Concurrency::MainActor @preconcurrency public var _defaultCustomPlaygroundQuickLook: Swift::PlaygroundQuickLook {
    get {
      guard let view else { return .text(identifier.rawValue) }
      return .view(view)
    }
  }
}
/// A wrapper of a number, such as a window level or a layout priority, that adds, subtracts and
/// compares through its raw value.
@available(swift 4)
@available(macOS 10.13, *)
public protocol _AppKitKitNumericRawRepresentable : Swift::Comparable, Swift::RawRepresentable where Self.RawValue : Swift::Comparable, Self.RawValue : Swift::Numeric {
}
@available(swift 4)
@available(macOS 10.13, *)
extension AppKit::_AppKitKitNumericRawRepresentable {
  /// Orders the values by their raw values.
  public static func < (lhs: Self, rhs: Self) -> Swift::Bool { lhs.rawValue < rhs.rawValue }
  /// The value whose raw value is larger by the amount.
  public static func + (lhs: Self, rhs: Self.RawValue) -> Self { numericValue(lhs.rawValue + rhs) }
  /// The value whose raw value is larger by the amount.
  public static func + (lhs: Self.RawValue, rhs: Self) -> Self { numericValue(lhs + rhs.rawValue) }
  /// The value whose raw value is smaller by the amount.
  public static func - (lhs: Self, rhs: Self.RawValue) -> Self { numericValue(lhs.rawValue - rhs) }
  /// How far apart the raw values are.
  public static func - (lhs: Self, rhs: Self) -> Self.RawValue { lhs.rawValue - rhs.rawValue }
  /// Raises the raw value by the amount.
  public static func += (lhs: inout Self, rhs: Self.RawValue) { lhs = lhs + rhs }
  /// Lowers the raw value by the amount.
  public static func -= (lhs: inout Self, rhs: Self.RawValue) { lhs = lhs - rhs }
  /// The value of a raw value; every raw value makes one for the types that adopt the protocol.
  private static func numericValue(_ raw: Self.RawValue) -> Self {
    guard let value = Self(rawValue: raw) else { fatalError("\(raw) is not a raw value of \(Self.self)") }
    return value
  }
}
@available(swift 4)
@available(macOS 10.13, *)
extension AppKit::NSAppKitVersion : AppKit::_AppKitKitNumericRawRepresentable {
}
@available(swift 4)
@available(macOS 10.13, *)
extension AppKit::NSLayoutConstraint.AppKit::Priority : AppKit::_AppKitKitNumericRawRepresentable {
}
@available(swift 4)
@available(macOS 10.13, *)
extension AppKit::NSStackView.AppKit::VisibilityPriority : AppKit::_AppKitKitNumericRawRepresentable {
}
@available(swift 4)
@available(macOS 10.13, *)
extension AppKit::NSToolbarItem.AppKit::VisibilityPriority : AppKit::_AppKitKitNumericRawRepresentable {
}
@available(swift 4)
@available(macOS 10.13, *)
extension AppKit::NSTouchBarItem.AppKit::Priority : AppKit::_AppKitKitNumericRawRepresentable {
}
@available(swift 4)
@available(macOS 10.13, *)
extension AppKit::NSWindow.AppKit::Level : AppKit::_AppKitKitNumericRawRepresentable {
}
@available(swift 4)
@available(macOS 10.13, *)
extension AppKit::NSFont.AppKit::Weight : AppKit::_AppKitKitNumericRawRepresentable {
}
@available(swift 4)
@available(macOS 13, *)
extension AppKit::NSFont.AppKit::Width : AppKit::_AppKitKitNumericRawRepresentable {
}
@available(macOS 27.0, *)
extension AppKit::NSControl {
  /// The typed form of `NSControlTextDidBeginEditingNotification`: what the notification carries, as properties.
  public struct TextDidBeginEditingMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSControlTextDidBeginEditingNotification") }
  }
    /// The control whose text is being edited.
    public var control: AppKit::NSControl
    /// The field editor doing the editing.
    public var fieldEditor: AppKit::NSText
    /// A message with these values.
    public init(control: AppKit::NSControl, fieldEditor: AppKit::NSText) { self.control = control; self.fieldEditor = fieldEditor }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSControl
  }
  /// The typed form of `NSControlTextDidChangeNotification`: what the notification carries, as properties.
  public struct TextDidChangeMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSControlTextDidChangeNotification") }
  }
    /// The control whose text is being edited.
    public var control: AppKit::NSControl
    /// The field editor doing the editing.
    public var fieldEditor: AppKit::NSText
    /// A message with these values.
    public init(control: AppKit::NSControl, fieldEditor: AppKit::NSText) { self.control = control; self.fieldEditor = fieldEditor }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSControl
  }
  /// The typed form of `NSControlTextDidEndEditingNotification`: what the notification carries, as properties.
  public struct TextDidEndEditingMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSControlTextDidEndEditingNotification") }
  }
    /// The control whose text is being edited.
    public var control: AppKit::NSControl
    /// The field editor doing the editing.
    public var fieldEditor: AppKit::NSText
    /// A message with these values.
    public init(control: AppKit::NSControl, fieldEditor: AppKit::NSText) { self.control = control; self.fieldEditor = fieldEditor }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSControl
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSControl.AppKit::TextDidBeginEditingMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var textDidBeginEditing: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSControl.AppKit::TextDidBeginEditingMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSControl.AppKit::TextDidChangeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var textDidChange: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSControl.AppKit::TextDidChangeMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSControl.AppKit::TextDidEndEditingMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var textDidEndEditing: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSControl.AppKit::TextDidEndEditingMessage> {
    get { .init() }
  }
}
extension AppKit::NSImageView {
  /// Starts the symbol effect on the image, with the options.
  @available(macOS 14.0, *)
  @_Concurrency::MainActor @preconcurrency public func addSymbolEffect(_ effect: some SymbolEffect & DiscreteSymbolEffect, options: Symbols::SymbolEffectOptions = .default, animated: Swift::Bool = true) {
    add(symbolEffectObject(effect), options: symbolEffectOptionsObject(options), animated: animated)
  }
  /// Starts the symbol effect on the image, with the options.
  @available(macOS 14.0, *)
  @_Concurrency::MainActor @preconcurrency public func addSymbolEffect(_ effect: some Symbols.SymbolEffect & Symbols.IndefiniteSymbolEffect, options: Symbols::SymbolEffectOptions = .default, animated: Swift::Bool = true) {
    add(symbolEffectObject(effect), options: symbolEffectOptionsObject(options), animated: animated)
  }
  /// Starts the symbol effect on the image, with the options.
  @available(macOS 14.0, *)
  @_Concurrency::MainActor @preconcurrency public func addSymbolEffect(_ effect: some Symbols.SymbolEffect & Symbols.IndefiniteSymbolEffect & Symbols.DiscreteSymbolEffect, options: Symbols::SymbolEffectOptions = .default, animated: Swift::Bool = true) {
    add(symbolEffectObject(effect), options: symbolEffectOptionsObject(options), animated: animated)
  }
  /// Stops the effects of the effect's kind on the image.
  @available(macOS 14.0, *)
  @_Concurrency::MainActor @preconcurrency public func removeSymbolEffect(ofType effect: some Symbols.SymbolEffect & Symbols.DiscreteSymbolEffect, options: Symbols::SymbolEffectOptions = .default, animated: Swift::Bool = true) {
    removeSymbolEffect(ofType: symbolEffectObject(effect), options: symbolEffectOptionsObject(options), animated: animated)
  }
  /// Stops the effects of the effect's kind on the image.
  @available(macOS 14.0, *)
  @_Concurrency::MainActor @preconcurrency public func removeSymbolEffect(ofType effect: some Symbols.SymbolEffect & Symbols.IndefiniteSymbolEffect, options: Symbols::SymbolEffectOptions = .default, animated: Swift::Bool = true) {
    removeSymbolEffect(ofType: symbolEffectObject(effect), options: symbolEffectOptionsObject(options), animated: animated)
  }
  /// Stops the effects of the effect's kind on the image.
  @available(macOS 14.0, *)
  @_Concurrency::MainActor @preconcurrency public func removeSymbolEffect(ofType effect: some Symbols.SymbolEffect & Symbols.DiscreteSymbolEffect & Symbols.IndefiniteSymbolEffect, options: Symbols::SymbolEffectOptions = .default, animated: Swift::Bool = true) {
    removeSymbolEffect(ofType: symbolEffectObject(effect), options: symbolEffectOptionsObject(options), animated: animated)
  }
  /// Stops every symbol effect on the image.
  @available(macOS 14.0, *)
  @_Concurrency::MainActor @preconcurrency public func removeAllSymbolEffects(options: Symbols::SymbolEffectOptions = .default, animated: Swift::Bool = true) {
    removeAllSymbolEffects(with: symbolEffectOptionsObject(options), animated: animated)
  }
  /// Changes the symbol image, animating the change with the content transition.
  @available(macOS 14.0, *)
  @_Concurrency::MainActor @preconcurrency public func setSymbolImage(_ image: AppKit::NSImage, contentTransition: some Symbols.SymbolEffect & Symbols.ContentTransitionSymbolEffect, options: Symbols::SymbolEffectOptions = .default) {
    setSymbolImage(image, with: symbolContentTransitionObject(contentTransition), options: symbolEffectOptionsObject(options))
  }
}
extension AppKit::NSPopUpButton {
  @available(macOS 10.10, *)
  @_alwaysEmitIntoClient @_Concurrency::MainActor @preconcurrency internal func _configurePullDown(title: Swift::String?, image: AppKit::NSImage?, pullDownMenu: AppKit::NSMenu) {
    // The item shown over the menu is the button's own, so that every item of the menu is a command.
    pullsDown = true
    menu = pullDownMenu
    let shown = AppKit::NSMenuItem(title: title ?? "", action: nil, keyEquivalent: "")
    shown.image = image
    if let cell = cell as? AppKit::NSPopUpButtonCell {
      cell.usesItemFromMenu = false
      cell.menuItem = shown
    }
  }
  @available(macOS 10.10, *)
  @backDeployed(before: macOS 15.0)
  /// A pull-down button that shows the title and image over the menu's commands.
  @_Concurrency::MainActor @preconcurrency convenience public init(title: Swift::String, image: AppKit::NSImage? = nil, pullDownMenu: AppKit::NSMenu) {
    self.init(frame: .zero, pullsDown: true)
    _configurePullDown(title: title, image: image, pullDownMenu: pullDownMenu)
  }
  @available(macOS 10.10, *)
  @backDeployed(before: macOS 15.0)
  /// A pull-down button that shows the image over the menu's commands.
  @_Concurrency::MainActor @preconcurrency convenience public init(image: AppKit::NSImage, pullDownMenu: AppKit::NSMenu) {
    self.init(frame: .zero, pullsDown: true)
    _configurePullDown(title: nil, image: image, pullDownMenu: pullDownMenu)
  }
  @available(macOS 10.10, *)
  @backDeployed(before: macOS 15.0)
  /// A pop-up button of the menu that sends the action to the target.
  @_Concurrency::MainActor @preconcurrency convenience public init(popUpMenu: AppKit::NSMenu, target: Swift::AnyObject?, action: ObjectiveC::Selector?) {
    self.init(frame: .zero, pullsDown: false)
    menu = popUpMenu
    self.target = target
    self.action = action
  }
}
@available(macOS 27.0, *)
extension AppKit::NSPopUpButtonCell {
  /// The typed form of `NSPopUpButtonCellWillPopUpNotification`: what the notification carries, as properties.
  public struct WillPopUpMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSPopUpButtonCell
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSPopUpButtonCellWillPopUpNotification") }
  }
    /// The popUpButtonCell the notification carries.
    public var popUpButtonCell: AppKit::NSPopUpButtonCell
    /// A message with these values.
    public init(popUpButtonCell: AppKit::NSPopUpButtonCell) { self.popUpButtonCell = popUpButtonCell }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSPopUpButtonCell.AppKit::WillPopUpMessage? {
      guard let popUpButtonCell = notification.object as? NSPopUpButtonCell else { return nil }
      return Self(popUpButtonCell: popUpButtonCell)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSPopUpButtonCell.AppKit::WillPopUpMessage) -> Foundation::Notification {
      Notification(name: name, object: message.popUpButtonCell)
    }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSPopUpButtonCell.AppKit::WillPopUpMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willPopUp: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSPopUpButtonCell.AppKit::WillPopUpMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension AppKit::NSPopUpButton {
  /// The typed form of `NSPopUpButtonWillPopUpNotification`: what the notification carries, as properties.
  public struct WillPopUpMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSPopUpButton
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSPopUpButtonWillPopUpNotification") }
  }
    /// The popUpButton the notification carries.
    public var popUpButton: AppKit::NSPopUpButton
    /// A message with these values.
    public init(popUpButton: AppKit::NSPopUpButton) { self.popUpButton = popUpButton }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSPopUpButton.AppKit::WillPopUpMessage? {
      guard let popUpButton = notification.object as? NSPopUpButton else { return nil }
      return Self(popUpButton: popUpButton)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSPopUpButton.AppKit::WillPopUpMessage) -> Foundation::Notification {
      Notification(name: name, object: message.popUpButton)
    }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSPopUpButton.AppKit::WillPopUpMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willPopUp: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSPopUpButton.AppKit::WillPopUpMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension AppKit::NSComboBox {
  /// The typed form of `NSComboBoxSelectionDidChangeNotification`: what the notification carries, as properties.
  public struct SelectionDidChangeMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSComboBoxSelectionDidChangeNotification") }
  }
    /// The comboBox the notification carries.
    public var comboBox: AppKit::NSComboBox
    /// A message with these values.
    public init(comboBox: AppKit::NSComboBox) { self.comboBox = comboBox }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSComboBox
  }
  /// The typed form of `NSComboBoxSelectionIsChangingNotification`: what the notification carries, as properties.
  public struct SelectionIsChangingMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSComboBoxSelectionIsChangingNotification") }
  }
    /// The comboBox the notification carries.
    public var comboBox: AppKit::NSComboBox
    /// A message with these values.
    public init(comboBox: AppKit::NSComboBox) { self.comboBox = comboBox }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSComboBox
  }
  /// The typed form of `NSComboBoxWillDismissNotification`: what the notification carries, as properties.
  public struct WillDismissMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSComboBoxWillDismissNotification") }
  }
    /// The comboBox the notification carries.
    public var comboBox: AppKit::NSComboBox
    /// A message with these values.
    public init(comboBox: AppKit::NSComboBox) { self.comboBox = comboBox }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSComboBox
  }
  /// The typed form of `NSComboBoxWillPopUpNotification`: what the notification carries, as properties.
  public struct WillPopUpMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSComboBoxWillPopUpNotification") }
  }
    /// The comboBox the notification carries.
    public var comboBox: AppKit::NSComboBox
    /// A message with these values.
    public init(comboBox: AppKit::NSComboBox) { self.comboBox = comboBox }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSComboBox
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSComboBox.AppKit::SelectionDidChangeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var selectionDidChange: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSComboBox.AppKit::SelectionDidChangeMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSComboBox.AppKit::SelectionIsChangingMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var selectionIsChanging: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSComboBox.AppKit::SelectionIsChangingMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSComboBox.AppKit::WillDismissMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willDismiss: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSComboBox.AppKit::WillDismissMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSComboBox.AppKit::WillPopUpMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willPopUp: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSComboBox.AppKit::WillPopUpMessage> {
    get { .init() }
  }
}
@available(macOS 15.0, *)
/// One suggestion a text field offers: the value it stands for, the title shown, and optional
/// secondary title, tool tip and image. Titles are kept as attributed strings; setting a plain
/// title replaces the attributed one with one of no attributes.
public struct NSSuggestionItem<SuggestionItemType> {
  private var styledTitle: Foundation::AttributedString
  private var styledSecondaryTitle: Foundation::AttributedString?
  /// The value the suggestion stands for.
  public var representedValue: SuggestionItemType
  /// The title, as plain text.
  public var title: Swift::String {
    get { Swift::String(styledTitle.characters) }
    set { styledTitle = Foundation::AttributedString(newValue) }
  }
  /// The title, with its attributes.
  public var attributedTitle: Foundation::AttributedString {
    get { styledTitle }
    set { styledTitle = newValue }
  }
  /// The secondary title, as plain text; nil when there is none.
  public var secondaryTitle: Swift::String? {
    get { styledSecondaryTitle.map { Swift::String($0.characters) } }
    set { styledSecondaryTitle = newValue.map { Foundation::AttributedString($0) } }
  }
  /// The secondary title, with its attributes; nil when there is none.
  public var attributedSecondaryTitle: Foundation::AttributedString? {
    get { styledSecondaryTitle }
    set { styledSecondaryTitle = newValue }
  }
  /// The tool tip shown over the suggestion; nil when there is none.
  public var toolTip: Swift::String?
  /// The image shown with the suggestion; nil when there is none.
  public var image: AppKit::NSImage?
  /// A suggestion for the value with a plain title.
  public init(representedValue: SuggestionItemType, title: Swift::String) {
    self.init(representedValue: representedValue, attributedTitle: Foundation::AttributedString(title))
  }
  /// A suggestion for the value with an attributed title.
  public init(representedValue: SuggestionItemType, attributedTitle: Foundation::AttributedString) {
    self.representedValue = representedValue
    styledTitle = attributedTitle
    styledSecondaryTitle = nil
    toolTip = nil
    image = nil
  }
}
@available(macOS 15.0, *)
extension AppKit::NSSuggestionItem : Swift::Equatable where SuggestionItemType : Swift::Equatable {
  /// Whether the suggestions have equal values, titles with their attributes, secondary titles
  /// and tool tips; the images are not compared.
  public static func == (lhs: AppKit::NSSuggestionItem<SuggestionItemType>, rhs: AppKit::NSSuggestionItem<SuggestionItemType>) -> Swift::Bool {
    lhs.representedValue == rhs.representedValue && lhs.attributedTitle == rhs.attributedTitle
      && lhs.attributedSecondaryTitle == rhs.attributedSecondaryTitle && lhs.toolTip == rhs.toolTip
  }
}
@available(macOS 15.0, *)
extension AppKit::NSSuggestionItem : Swift::Hashable where SuggestionItemType : Swift::Hashable {
  /// Hashes what `==` compares.
  public func hash(into hasher: inout Swift::Hasher) {
    hasher.combine(representedValue)
    hasher.combine(attributedTitle)
    hasher.combine(attributedSecondaryTitle)
    hasher.combine(toolTip)
  }
  /// The hash of what `==` compares.
  public var hashValue: Swift::Int {
    get { _hashValue(for: self) }
  }
}
@available(macOS 15.0, *)
/// What a suggestions delegate answers with: sections of suggestions, whether more answers
/// follow, and which suggestion to highlight first.
public struct NSSuggestionItemResponse<SuggestionItemType> {
  public typealias Item = AppKit::NSSuggestionItem<SuggestionItemType>
  public typealias ItemSection = AppKit::NSSuggestionItemSection<SuggestionItemType>
  /// The sections, in order.
  public var itemSections: [AppKit::NSSuggestionItemResponse<SuggestionItemType>.AppKit::ItemSection]
  /// Whether the response is the last for the text the field holds.
  public enum Phase : Swift::Equatable, Swift::Hashable {
    /// More responses follow for the same text.
    case intermediate
    /// The last response for the text.
    case final
    /// Whether the phases are the same.
    public static func == (a: AppKit::NSSuggestionItemResponse<SuggestionItemType>.AppKit::Phase, b: AppKit::NSSuggestionItemResponse<SuggestionItemType>.AppKit::Phase) -> Swift::Bool {
      switch (a, b) {
      case (.intermediate, .intermediate), (.final, .final): true
      default: false
      }
    }
    /// Hashes which phase it is.
    public func hash(into hasher: inout Swift::Hasher) { hasher.combine(self == .final) }
    /// The hash of which phase it is.
    public var hashValue: Swift::Int {
    get { _hashValue(for: self) }
  }
  }
  /// Whether more responses follow; final unless set.
  public var phase: AppKit::NSSuggestionItemResponse<SuggestionItemType>.AppKit::Phase
  /// Which suggestion the field highlights when the response is shown.
  public enum Highlight : Swift::Equatable, Swift::Hashable {
    /// The field decides.
    case automatic
    /// The first suggestion that can be chosen.
    case firstSelectableItem
    /// Whether the choices are the same.
    public static func == (a: AppKit::NSSuggestionItemResponse<SuggestionItemType>.AppKit::Highlight, b: AppKit::NSSuggestionItemResponse<SuggestionItemType>.AppKit::Highlight) -> Swift::Bool {
      switch (a, b) {
      case (.automatic, .automatic), (.firstSelectableItem, .firstSelectableItem): true
      default: false
      }
    }
    /// Hashes which choice it is.
    public func hash(into hasher: inout Swift::Hasher) { hasher.combine(self == .firstSelectableItem) }
    /// The hash of which choice it is.
    public var hashValue: Swift::Int {
    get { _hashValue(for: self) }
  }
  }
  /// Which suggestion to highlight; automatic unless set.
  public var preferredHighlight: AppKit::NSSuggestionItemResponse<SuggestionItemType>.AppKit::Highlight
  /// A final response of the sections.
  public init(itemSections: [AppKit::NSSuggestionItemResponse<SuggestionItemType>.AppKit::ItemSection]) {
    self.itemSections = itemSections
    phase = .final
    preferredHighlight = .automatic
  }
  /// A final response of one untitled section of the items, even when there are none.
  public init(items: [AppKit::NSSuggestionItemResponse<SuggestionItemType>.AppKit::Item]) {
    self.init(itemSections: [ItemSection(items: items)])
  }
  /// A final response with no sections.
  public init() { self.init(itemSections: []) }
}
@available(macOS 15.0, *)
extension AppKit::NSSuggestionItemResponse : Swift::Equatable where SuggestionItemType : Swift::Equatable {
  /// Whether the responses have equal sections, phase and highlight.
  public static func == (a: AppKit::NSSuggestionItemResponse<SuggestionItemType>, b: AppKit::NSSuggestionItemResponse<SuggestionItemType>) -> Swift::Bool {
    a.itemSections == b.itemSections && a.phase == b.phase && a.preferredHighlight == b.preferredHighlight
  }
}
@available(macOS 15.0, *)
extension AppKit::NSSuggestionItemResponse : Swift::Hashable where SuggestionItemType : Swift::Hashable {
  /// Hashes what `==` compares.
  public func hash(into hasher: inout Swift::Hasher) {
    hasher.combine(itemSections)
    hasher.combine(phase)
    hasher.combine(preferredHighlight)
  }
  /// The hash of what `==` compares.
  public var hashValue: Swift::Int {
    get { _hashValue(for: self) }
  }
}
@available(macOS 15.0, *)
/// A group of suggestions, with an optional title shown above it.
public struct NSSuggestionItemSection<SuggestionItemType> {
  public typealias Item = AppKit::NSSuggestionItem<SuggestionItemType>
  /// The title shown above the section; nil for none.
  public var title: Swift::String?
  /// The suggestions, in order.
  public var items: [AppKit::NSSuggestionItemSection<SuggestionItemType>.AppKit::Item]
  /// A section with a title.
  public init(title: Swift::String?, items: [AppKit::NSSuggestionItemSection<SuggestionItemType>.AppKit::Item]) {
    self.title = title
    self.items = items
  }
  /// A section with no title.
  public init(items: [AppKit::NSSuggestionItemSection<SuggestionItemType>.AppKit::Item]) { self.init(title: nil, items: items) }
}
@available(macOS 15.0, *)
extension AppKit::NSSuggestionItemSection : Swift::Equatable where SuggestionItemType : Swift::Equatable {
  /// Whether the sections have the same title and equal items.
  public static func == (a: AppKit::NSSuggestionItemSection<SuggestionItemType>, b: AppKit::NSSuggestionItemSection<SuggestionItemType>) -> Swift::Bool {
    a.title == b.title && a.items == b.items
  }
}
@available(macOS 15.0, *)
extension AppKit::NSSuggestionItemSection : Swift::Hashable where SuggestionItemType : Swift::Hashable {
  /// Hashes what `==` compares.
  public func hash(into hasher: inout Swift::Hasher) {
    hasher.combine(title)
    hasher.combine(items)
  }
  /// The hash of what `==` compares.
  public var hashValue: Swift::Int {
    get { _hashValue(for: self) }
  }
}
extension AppKit::NSTextField {
  @available(macOS 15.0, *)
  /// The object that gives the field's suggestions as text is typed; held weakly.
  @_Concurrency::MainActor @preconcurrency weak public var suggestionsDelegate: (any AppKit::NSTextSuggestionsDelegate)? {
    get { (objc_getAssociatedObject(self, &textSuggestionsDelegateKey) as? WeakReference)?.object as? any NSTextSuggestionsDelegate }
    set { objc_setAssociatedObject(self, &textSuggestionsDelegateKey, newValue.map { WeakReference($0) }, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
  }
}
/// An object that gives a text field the suggestions to show as the user types, and hears which one is used.
@available(macOS 15.0, *)
@_Concurrency::MainActor public protocol NSTextSuggestionsDelegate<SuggestionItemType> : AnyObject {
  associatedtype SuggestionItemType
  typealias Item = AppKit::NSSuggestionItem<Self.SuggestionItemType>
  typealias ItemSection = AppKit::NSSuggestionItemSection<Self.SuggestionItemType>
  typealias ItemResponse = AppKit::NSSuggestionItemResponse<Self.SuggestionItemType>
  @_Concurrency::MainActor func textField(_ textField: AppKit::NSTextField, provideUpdatedSuggestions responseHandler: @escaping (Self.ItemResponse) -> Swift::Void)
  @_Concurrency::MainActor func textField(_ textField: AppKit::NSTextField, textCompletionFor item: Self.Item) -> Swift::String?
  @_Concurrency::MainActor func textField(_ textField: AppKit::NSTextField, didSelect item: Self.Item)
}
extension AppKit::NSTextSuggestionsDelegate {
  /// Completes the field's text with the suggestion's title.
  @available(macOS 15.0, *)
  @_Concurrency::MainActor public func textField(_ textField: AppKit::NSTextField, textCompletionFor item: Self.Item) -> Swift::String? { item.title }
  /// Does nothing when a suggestion is chosen.
  @available(macOS 15.0, *)
  @_Concurrency::MainActor public func textField(_ textField: AppKit::NSTextField, didSelect item: Self.Item) {}
}
extension AppKit::NSTextSuggestionsDelegate where Self.SuggestionItemType : Swift::Hashable {
  /// A delegate that offers this delegate's suggestions and then the other's, once both have
  /// answered; a completion or choice goes to whichever offered the item.
  @available(macOS 15.0, *)
  @_Concurrency::MainActor public func appending(_ other: some NSTextSuggestionsDelegate<SuggestionItemType>) -> some AppKit::NSTextSuggestionsDelegate<Self.SuggestionItemType> { AppendedSuggestions(first: self, second: other) }
  
  /// The same for a delegate of another value type: the values are wrapped in `AnyHashable`.
  @available(macOS 15.0, *)
  @_disfavoredOverload @_Concurrency::MainActor public func appending<T>(_ other: some NSTextSuggestionsDelegate<T>) -> some AppKit::NSTextSuggestionsDelegate<Swift::AnyHashable> where T : Swift::Hashable { AppendedSuggestions(first: ErasedSuggestions(self), second: ErasedSuggestions(other)) }
  
}
@available(macOS 27.0, *)
extension AppKit::NSView {
  /// The typed form of `NSViewFrameDidChangeNotification`: what the notification carries, as properties.
  public struct FrameDidChangeMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSViewFrameDidChangeNotification") }
  }
    /// The view the notification carries.
    public var view: AppKit::NSView
    /// A message with these values.
    public init(view: AppKit::NSView) { self.view = view }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSView
  }
  /// The typed form of `NSViewBoundsDidChangeNotification`: what the notification carries, as properties.
  public struct BoundsDidChangeMessage {
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSViewBoundsDidChangeNotification") }
  }
    /// The view the notification carries.
    public var view: AppKit::NSView
    /// A message with these values.
    public init(view: AppKit::NSView) { self.view = view }
    @available(macOS 27.0, *)
    public typealias Subject = AppKit::NSView
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSView.AppKit::FrameDidChangeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var frameDidChange: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSView.AppKit::FrameDidChangeMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSView.AppKit::BoundsDidChangeMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var boundsDidChange: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSView.AppKit::BoundsDidChangeMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, macCatalyst 27.0, *)
extension AppKit::NSToolbar {
  /// The typed form of `NSToolbarWillAddItemNotification`: what the notification carries, as properties.
  public struct WillAddItemMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSToolbar
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSToolbarWillAddItemNotification") }
  }
    /// The toolbar the notification carries.
    public var toolbar: AppKit::NSToolbar
    /// The item the notification is about.
    public var item: AppKit::NSToolbarItem
    /// Where the item goes in the toolbar.
    public var newIndex: Swift::Int
    /// A message with these values.
    public init(toolbar: AppKit::NSToolbar, item: AppKit::NSToolbarItem, newIndex: Swift::Int) { self.toolbar = toolbar; self.item = item; self.newIndex = newIndex }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSToolbar.AppKit::WillAddItemMessage? {
      guard let toolbar = notification.object as? NSToolbar else { return nil }
      guard let item = notification.userInfo?["item"] as? NSToolbarItem else { return nil }
      guard let newIndex = notification.userInfo?["newIndex"] as? Int else { return nil }
      return Self(toolbar: toolbar, item: item, newIndex: newIndex)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSToolbar.AppKit::WillAddItemMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      info["item"] = message.item
      info["newIndex"] = message.newIndex
      return Notification(name: name, object: message.toolbar, userInfo: info.isEmpty ? nil : info)
    }
  }
  /// The typed form of `NSToolbarDidRemoveItemNotification`: what the notification carries, as properties.
  public struct DidRemoveItemMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSToolbar
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSToolbarDidRemoveItemNotification") }
  }
    /// The toolbar the notification carries.
    public var toolbar: AppKit::NSToolbar
    /// The item the notification is about.
    public var item: AppKit::NSToolbarItem
    /// A message with these values.
    public init(toolbar: AppKit::NSToolbar, item: AppKit::NSToolbarItem) { self.toolbar = toolbar; self.item = item }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSToolbar.AppKit::DidRemoveItemMessage? {
      guard let toolbar = notification.object as? NSToolbar else { return nil }
      guard let item = notification.userInfo?["item"] as? NSToolbarItem else { return nil }
      return Self(toolbar: toolbar, item: item)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSToolbar.AppKit::DidRemoveItemMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      info["item"] = message.item
      return Notification(name: name, object: message.toolbar, userInfo: info.isEmpty ? nil : info)
    }
  }
}
@available(macOS 27.0, macCatalyst 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSToolbar.AppKit::WillAddItemMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var willAddItem: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSToolbar.AppKit::WillAddItemMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, macCatalyst 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSToolbar.AppKit::DidRemoveItemMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var didRemoveItem: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSToolbar.AppKit::DidRemoveItemMessage> {
    get { .init() }
  }
}
@available(macOS 27.0, *)
extension AppKit::NSTextAlternatives {
  /// The typed form of `NSTextAlternativesSelectedAlternativeStringNotification`: what the notification carries, as properties.
  public struct SelectedAlternativeStringMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = AppKit::NSTextAlternatives
    /// The name of the notification this message is posted as.
    public static var name: Foundation::Notification.Foundation::Name {
    get { Notification.Name("NSTextAlternativesSelectedAlternativeStringNotification") }
  }
    /// The textAlternatives the notification carries.
    public var textAlternatives: AppKit::NSTextAlternatives
    /// The alternative the user picked.
    public var alternativeString: Swift::String
    /// A message with these values.
    public init(textAlternatives: AppKit::NSTextAlternatives, alternativeString: Swift::String) { self.textAlternatives = textAlternatives; self.alternativeString = alternativeString }
    /// Reads the message from a posted notification; nil when the notification lacks what the message needs.
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> AppKit::NSTextAlternatives.AppKit::SelectedAlternativeStringMessage? {
      guard let textAlternatives = notification.object as? NSTextAlternatives else { return nil }
      guard let alternativeString = notification.userInfo?["NSAlternativeString"] as? String else { return nil }
      return Self(textAlternatives: textAlternatives, alternativeString: alternativeString)
    }
    /// The notification that carries the message.
    @_Concurrency::MainActor public static func makeNotification(_ message: AppKit::NSTextAlternatives.AppKit::SelectedAlternativeStringMessage) -> Foundation::Notification {
      var info: [AnyHashable: Any] = [:]
      info["NSAlternativeString"] = message.alternativeString
      return Notification(name: name, object: message.textAlternatives, userInfo: info.isEmpty ? nil : info)
    }
  }
}
@available(macOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTextAlternatives.AppKit::SelectedAlternativeStringMessage> {
  /// Identifies the message when observing or listing messages.
  @_alwaysEmitIntoClient public static var selectedAlternativeString: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<AppKit::NSTextAlternatives.AppKit::SelectedAlternativeStringMessage> {
    get { .init() }
  }
}
@available(macOS 14.0, *)
extension AppKit::NSColor : CoreTransferable::Transferable {
  /// A color is sent and read as its keyed archive, under the pasteboard's color type.
  public static var transferRepresentation: some CoreTransferable::TransferRepresentation {
    get {
      DataRepresentation(contentType: UTType(exportedAs: NSPasteboard.PasteboardType.color.rawValue)) { color in
        try NSKeyedArchiver.archivedData(withRootObject: color, requiringSecureCoding: true)
      } importing: { data in
        guard let color = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSColor.self, from: data) else { throw CocoaError(.fileReadCorruptFile) }
        return color
      }
    }
  }
  @available(macOS 14.0, *)
  public typealias Representation = @_opaqueReturnTypeOf("$sSo7NSColorC6AppKitE22transferRepresentationQrvpZ", 0) __
}
extension AppKit::NSPasteboard {
  @available(macOS 15.4, *)
  /// How the app may read the pasteboard. This AppKit never asks the user before a read, so
  /// reads are always allowed.
  @objc dynamic public var accessBehavior: AppKit::NSPasteboard.AppKit::AccessBehavior {
    @objc get { .alwaysAllow }
  }
}
extension AppKit::NSPasteboard {
  /// What was found in pasteboard content for the patterns asked about. A pattern that was not
  /// found reads as empty: an empty string or array, or nil.
  @available(macOS 15.4, *)
  public struct DetectedValues {
    fileprivate var found: [Swift::PartialKeyPath<AppKit::NSPasteboard.AppKit::DetectedValues> : Any] = [:]
    fileprivate init(found: [Swift::PartialKeyPath<AppKit::NSPasteboard.AppKit::DetectedValues> : Any]) { self.found = found }
    private func list<T>(_ keyPath: Swift::PartialKeyPath<AppKit::NSPasteboard.AppKit::DetectedValues>) -> [T] {
      (found[keyPath] as? [Any])?.compactMap { $0 as? T } ?? []
    }
    /// The key paths of the patterns that were found.
    public var patterns: Swift::Set<Swift::PartialKeyPath<AppKit::NSPasteboard.AppKit::DetectedValues>> {
    get { Swift::Set(found.keys) }
  }
    /// The text that looks like a web address.
    public var probableWebURL: Swift::String {
    get { found[\.probableWebURL] as? Swift::String ?? "" }
  }
    /// The text that looks like something to search the web for.
    public var probableWebSearch: Swift::String {
    get { found[\.probableWebSearch] as? Swift::String ?? "" }
  }
    /// The number the content holds.
    public var number: Swift::Double? {
    get { (found[\.number] as? Foundation::NSNumber)?.doubleValue }
  }
    /// The links found.
    public var links: [DataDetection::DDMatchLink] {
    get { list(\.links) }
  }
    /// The phone numbers found.
    public var phoneNumbers: [DataDetection::DDMatchPhoneNumber] {
    get { list(\.phoneNumbers) }
  }
    /// The email addresses found.
    public var emailAddresses: [DataDetection::DDMatchEmailAddress] {
    get { list(\.emailAddresses) }
  }
    /// The postal addresses found.
    public var postalAddresses: [DataDetection::DDMatchPostalAddress] {
    get { list(\.postalAddresses) }
  }
    /// The calendar events found.
    public var calendarEvents: [DataDetection::DDMatchCalendarEvent] {
    get { list(\.calendarEvents) }
  }
    /// The shipment tracking numbers found.
    public var shipmentTrackingNumbers: [DataDetection::DDMatchShipmentTrackingNumber] {
    get { list(\.shipmentTrackingNumbers) }
  }
    /// The flight numbers found.
    public var flightNumbers: [DataDetection::DDMatchFlightNumber] {
    get { list(\.flightNumbers) }
  }
    /// The amounts of money found.
    public var moneyAmounts: [DataDetection::DDMatchMoneyAmount] {
    get { list(\.moneyAmounts) }
  }
  }
}
extension AppKit::NSPasteboard {
  /// What is known about pasteboard content without reading it, for the kinds asked about.
  @available(macOS 15.4, *)
  public struct DetectedMetadata {
    fileprivate var found: [Swift::PartialKeyPath<AppKit::NSPasteboard.AppKit::DetectedMetadata> : Any] = [:]
    fileprivate init(found: [Swift::PartialKeyPath<AppKit::NSPasteboard.AppKit::DetectedMetadata> : Any]) { self.found = found }
    /// The key paths of the kinds of metadata that were found.
    public var metadataTypes: Swift::Set<Swift::PartialKeyPath<AppKit::NSPasteboard.AppKit::DetectedMetadata>> {
    get { Swift::Set(found.keys) }
  }
    /// The type of the content, if it was found.
    public var contentType: UniformTypeIdentifiers::UTType? {
    get {
      switch found[\.contentType] {
      case let type as UniformTypeIdentifiers::UTType: type
      case let identifier as Swift::String: UniformTypeIdentifiers::UTType(identifier)
      default: nil
      }
    }
  }
  }
}
extension AppKit::NSPasteboard {
  /// Which of the patterns the pasteboard's content matches, without reading the content.
  @available(macOS 15.4, *)
  public func detectedPatterns(for keyPaths: Swift::Set<Swift::PartialKeyPath<AppKit::NSPasteboard.AppKit::DetectedValues>>) async throws -> Swift::Set<Swift::PartialKeyPath<AppKit::NSPasteboard.AppKit::DetectedValues>> {
    try await detectedPatternKeyPaths(keyPaths) { patterns, done in __detectPatterns(forPatterns: patterns, completionHandler: done) }
  }
  /// What the pasteboard's content holds for the patterns.
  @available(macOS 15.4, *)
  public func detectedValues(for keyPaths: Swift::Set<Swift::PartialKeyPath<AppKit::NSPasteboard.AppKit::DetectedValues>>) async throws -> AppKit::NSPasteboard.AppKit::DetectedValues {
    try await detectedPatternValues(keyPaths) { patterns, done in __detectValues(forPatterns: patterns, completionHandler: done) }
  }
  /// What is known about the pasteboard's content for the kinds of metadata.
  @available(macOS 15.4, *)
  public func detectedMetadata(for keyPaths: Swift::Set<Swift::PartialKeyPath<AppKit::NSPasteboard.AppKit::DetectedMetadata>>) async throws -> AppKit::NSPasteboard.AppKit::DetectedMetadata {
    try await detectedMetadataValues(keyPaths) { types, done in __detectMetadata(forTypes: types, completionHandler: done) }
  }
}
@available(macOS 26.0, *)
extension AppKit::NSToolbarItem {
  @available(macOS 26.0, *)
  /// The badge shown on the item; nil for none.
  @_Concurrency::MainActor @preconcurrency public var badge: AppKit::NSItemBadge? {
    get { (objc_getAssociatedObject(self, &toolbarItemBadgeKey) as? ItemBadgeBox)?.badge }
    set { objc_setAssociatedObject(self, &toolbarItemBadgeKey, newValue.map { ItemBadgeBox($0) }, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
  }
}
extension AppKit::NSPasteboardItem {
  @available(macOS 15.4, *)
  public typealias DetectedValues = AppKit::NSPasteboard.AppKit::DetectedValues
  @available(macOS 15.4, *)
  public typealias DetectedMetadata = AppKit::NSPasteboard.AppKit::DetectedMetadata
  /// Which of the patterns the item's content matches, without reading the content.
  @available(macOS 15.4, *)
  public func detectedPatterns(for keyPaths: Swift::Set<Swift::PartialKeyPath<AppKit::NSPasteboardItem.AppKit::DetectedValues>>) async throws -> Swift::Set<Swift::PartialKeyPath<AppKit::NSPasteboardItem.AppKit::DetectedValues>> {
    try await detectedPatternKeyPaths(keyPaths) { patterns, done in __detectPatterns(forPatterns: patterns, completionHandler: done) }
  }
  /// What the item's content holds for the patterns.
  @available(macOS 15.4, *)
  public func detectedValues(for keyPaths: Swift::Set<Swift::PartialKeyPath<AppKit::NSPasteboardItem.AppKit::DetectedValues>>) async throws -> AppKit::NSPasteboardItem.AppKit::DetectedValues {
    try await detectedPatternValues(keyPaths) { patterns, done in __detectValues(forPatterns: patterns, completionHandler: done) }
  }
  /// What is known about the item's content for the kinds of metadata.
  @available(macOS 15.4, *)
  public func detectedMetadata(for keyPaths: Swift::Set<Swift::PartialKeyPath<AppKit::NSPasteboardItem.AppKit::DetectedMetadata>>) async throws -> AppKit::NSPasteboardItem.AppKit::DetectedMetadata {
    try await detectedMetadataValues(keyPaths) { types, done in __detectMetadata(forTypes: types, completionHandler: done) }
  }
}
@available(macCatalyst 18.0, macOS 15.0, *)
extension AppKit::NSHorizontalDirection : Swift::Equatable {}
@available(macCatalyst 18.0, macOS 15.0, *)
extension AppKit::NSHorizontalDirection : Swift::Hashable {}
@available(macCatalyst 18.0, macOS 15.0, *)
extension AppKit::NSHorizontalDirection : Swift::RawRepresentable {}
@available(macCatalyst 18.0, macOS 15.0, *)
extension AppKit::NSHorizontalDirection : Swift::Sendable {}
@available(macCatalyst 18.0, macOS 15.0, *)
extension AppKit::NSHorizontalDirection : Swift::BitwiseCopyable {}
@available(macCatalyst 18.0, macOS 15.0, *)
extension AppKit::NSHorizontalDirection.AppKit::Set : Swift::Sendable {}
@available(macCatalyst 18.0, macOS 15.0, *)
extension AppKit::NSHorizontalDirection.AppKit::Set : Swift::BitwiseCopyable {}
@available(macCatalyst 18.0, macOS 15.0, *)
extension AppKit::NSVerticalDirection : Swift::Equatable {}
@available(macCatalyst 18.0, macOS 15.0, *)
extension AppKit::NSVerticalDirection : Swift::Hashable {}
@available(macCatalyst 18.0, macOS 15.0, *)
extension AppKit::NSVerticalDirection : Swift::RawRepresentable {}
@available(macCatalyst 18.0, macOS 15.0, *)
extension AppKit::NSVerticalDirection : Swift::Sendable {}
@available(macCatalyst 18.0, macOS 15.0, *)
extension AppKit::NSVerticalDirection : Swift::BitwiseCopyable {}
@available(macCatalyst 18.0, macOS 15.0, *)
extension AppKit::NSVerticalDirection.AppKit::Set : Swift::Sendable {}
@available(macCatalyst 18.0, macOS 15.0, *)
extension AppKit::NSVerticalDirection.AppKit::Set : Swift::BitwiseCopyable {}
@available(macOS 27.0, *)
extension AppKit::NSTextView.AppKit::DidBeginEditingMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSTextView.AppKit::DidChangeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSScrollView.AppKit::WillStartLiveMagnifyMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSScrollView.AppKit::DidEndLiveMagnifyMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSScrollView.AppKit::WillStartLiveScrollMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSScrollView.AppKit::DidLiveScrollMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSScrollView.AppKit::DidEndLiveScrollMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 26.0, *)
extension AppKit::NSView.AppKit::LayoutRegion.AppKit::AdaptivityAxis : Swift::Hashable {}
@available(macOS 27.0, *)
extension AppKit::NSSpellChecker.AppKit::DidChangeAutomaticSpellingCorrectionMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSSpellChecker.AppKit::DidChangeAutomaticTextReplacementMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSSpellChecker.AppKit::DidChangeAutomaticQuoteSubstitutionMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSSpellChecker.AppKit::DidChangeAutomaticDashSubstitutionMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSSpellChecker.AppKit::DidChangeAutomaticCapitalizationMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSSpellChecker.AppKit::DidChangeAutomaticPeriodSubstitutionMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSSpellChecker.AppKit::DidChangeAutomaticTextCompletionMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSSpellChecker.AppKit::DidChangeAutomaticInlinePredictionMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSOutlineView.AppKit::SelectionDidChangeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSOutlineView.AppKit::SelectionIsChangingMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSOutlineView.AppKit::ItemWillExpandMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSOutlineView.AppKit::ItemDidExpandMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSOutlineView.AppKit::ItemWillCollapseMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSOutlineView.AppKit::ItemDidCollapseMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macCatalyst 18.0, macOS 15.0, *)
extension AppKit::NSCursor.AppKit::FrameResizeDirection : Swift::Equatable {}
@available(macCatalyst 18.0, macOS 15.0, *)
extension AppKit::NSCursor.AppKit::FrameResizeDirection : Swift::Hashable {}
@available(macCatalyst 18.0, macOS 15.0, *)
extension AppKit::NSCursor.AppKit::FrameResizeDirection : Swift::RawRepresentable {}
@available(macOS 27.0, *)
extension AppKit::NSApplication.AppKit::DidBecomeActiveMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSApplication.AppKit::DidChangeOcclusionStateMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSApplication.AppKit::DidChangeScreenParametersMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSApplication.AppKit::DidFinishRestoringWindowsMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSApplication.AppKit::DidHideMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSApplication.AppKit::DidResignActiveMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSApplication.AppKit::DidUnhideMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSApplication.AppKit::DidUpdateWindowsMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSApplication.AppKit::WillBecomeActiveMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSApplication.AppKit::WillFinishLaunchingMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSApplication.AppKit::WillHideMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSApplication.AppKit::WillResignActiveMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSApplication.AppKit::WillTerminateMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSApplication.AppKit::WillUnhideMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSApplication.AppKit::WillUpdateWindowsMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSApplication.AppKit::ProtectedDataDidBecomeAvailableMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSApplication.AppKit::ProtectedDataWillBecomeUnavailableMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::FontAttribute : Swift::Sendable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::FontAttribute : Swift::BitwiseCopyable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::ParagraphStyleAttribute : Swift::Sendable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::ParagraphStyleAttribute : Swift::BitwiseCopyable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::ForegroundColorAttribute : Swift::Sendable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::ForegroundColorAttribute : Swift::BitwiseCopyable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::BackgroundColorAttribute : Swift::Sendable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::BackgroundColorAttribute : Swift::BitwiseCopyable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::LigatureAttribute : Swift::Sendable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::LigatureAttribute : Swift::BitwiseCopyable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::KernAttribute : Swift::Sendable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::KernAttribute : Swift::BitwiseCopyable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::TrackingAttribute : Swift::Sendable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::TrackingAttribute : Swift::BitwiseCopyable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::StrikethroughStyleAttribute : Swift::Sendable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::StrikethroughStyleAttribute : Swift::BitwiseCopyable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::UnderlineStyleAttribute : Swift::Sendable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::UnderlineStyleAttribute : Swift::BitwiseCopyable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::StrokeColorAttribute : Swift::Sendable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::StrokeColorAttribute : Swift::BitwiseCopyable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::StrokeWidthAttribute : Swift::Sendable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::StrokeWidthAttribute : Swift::BitwiseCopyable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::ShadowAttribute : Swift::Sendable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::ShadowAttribute : Swift::BitwiseCopyable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::TextEffectAttribute : Swift::Sendable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::TextEffectAttribute : Swift::BitwiseCopyable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::AttachmentAttribute : Swift::Sendable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::AttachmentAttribute : Swift::BitwiseCopyable {}
@available(macOS 12, iOS 15, tvOS 15, watchOS 8, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::BaselineOffsetAttribute : Swift::Sendable {}
@available(macOS 12, iOS 15, tvOS 15, watchOS 8, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::BaselineOffsetAttribute : Swift::BitwiseCopyable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::UnderlineColorAttribute : Swift::Sendable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::UnderlineColorAttribute : Swift::BitwiseCopyable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::StrikethroughColorAttribute : Swift::Sendable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::StrikethroughColorAttribute : Swift::BitwiseCopyable {}
@available(macOS, introduced: 12.0, deprecated: 100000.0, message: "This attribute is not supported with TextKit 2")
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::ObliquenessAttribute : Swift::Sendable {}
@available(macOS, introduced: 12.0, deprecated: 100000.0, message: "This attribute is not supported with TextKit 2")
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::ObliquenessAttribute : Swift::BitwiseCopyable {}
@available(macOS, introduced: 12.0, deprecated: 100000.0, message: "This attribute is not supported with TextKit 2")
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::ExpansionAttribute : Swift::Sendable {}
@available(macOS, introduced: 12.0, deprecated: 100000.0, message: "This attribute is not supported with TextKit 2")
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::ExpansionAttribute : Swift::BitwiseCopyable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::ToolTipAttribute : Swift::Sendable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::ToolTipAttribute : Swift::BitwiseCopyable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::MarkedClauseSegmentAttribute : Swift::Sendable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::MarkedClauseSegmentAttribute : Swift::BitwiseCopyable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::SuperscriptAttribute : Swift::Sendable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::SuperscriptAttribute : Swift::BitwiseCopyable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::TextAlternativesAttribute : Swift::Sendable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::TextAlternativesAttribute : Swift::BitwiseCopyable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::GlyphInfoAttribute : Swift::Sendable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::GlyphInfoAttribute : Swift::BitwiseCopyable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::CursorAttribute : Swift::Sendable {}
@available(macOS 12, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::CursorAttribute : Swift::BitwiseCopyable {}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
extension Foundation::AttributeScopes.AppKit::AppKitAttributes.AppKit::AdaptiveImageGlyphAttribute : Swift::BitwiseCopyable {}
@available(macOS 27.0, *)
extension AppKit::NSFont.AppKit::FontSetChangedMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSRuleEditor.AppKit::RowsDidChangeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSTableView.AppKit::SelectionDidChangeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSTableView.AppKit::SelectionIsChangingMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSPopover.AppKit::WillShowMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSPopover.AppKit::DidShowMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSPopover.AppKit::WillCloseMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSPopover.AppKit::DidCloseMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::DidBecomeKeyMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::DidBecomeMainMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::DidChangeScreenMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::DidDeminiaturizeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::DidMiniaturizeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::DidMoveMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::DidResignKeyMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::DidResignMainMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::DidResizeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::DidUpdateMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::WillCloseMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::WillMiniaturizeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::WillMoveMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::WillBeginSheetMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::DidEndSheetMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::DidChangeScreenProfileMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::WillStartLiveResizeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::DidEndLiveResizeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::WillEnterFullScreenMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::DidEnterFullScreenMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::WillExitFullScreenMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::WillEnterVersionBrowserMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::DidEnterVersionBrowserMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::WillExitVersionBrowserMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::DidExitVersionBrowserMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSWindow.AppKit::DidChangeOcclusionStateMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSMenu.AppKit::WillSendActionMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSMenu.AppKit::DidSendActionMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSMenu.AppKit::DidAddItemMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSMenu.AppKit::DidRemoveItemMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSMenu.AppKit::DidChangeItemMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSMenu.AppKit::DidBeginTrackingMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSMenu.AppKit::DidEndTrackingMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSControl.AppKit::TextDidBeginEditingMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSControl.AppKit::TextDidChangeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSControl.AppKit::TextDidEndEditingMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSComboBox.AppKit::SelectionDidChangeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSComboBox.AppKit::SelectionIsChangingMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSComboBox.AppKit::WillDismissMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSComboBox.AppKit::WillPopUpMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSView.AppKit::FrameDidChangeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}
@available(macOS 27.0, *)
extension AppKit::NSView.AppKit::BoundsDidChangeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {}


// The delegates that `appending` makes.

/// The suggestions of two delegates of one item type, the first's sections before the second's.
/// The combined response is sent once each delegate has answered, and again whenever either
/// answers again; it is final when both latest answers are. A completion or a choice goes to
/// the delegate whose latest answer holds a suggestion of the item's value, and to neither
/// when none does.
@MainActor private final class AppendedSuggestions<First: NSTextSuggestionsDelegate, Second: NSTextSuggestionsDelegate>: NSTextSuggestionsDelegate where First.SuggestionItemType == Second.SuggestionItemType, First.SuggestionItemType: Hashable {
  typealias SuggestionItemType = First.SuggestionItemType
  let first: First, second: Second
  /// Counts requests, so that answers to an earlier one are dropped.
  private var request = 0
  private var firstAnswer: ItemResponse?
  private var secondAnswer: ItemResponse?
  init(first: First, second: Second) { self.first = first; self.second = second }
  func textField(_ textField: NSTextField, provideUpdatedSuggestions responseHandler: @escaping (ItemResponse) -> Void) {
    request += 1
    let current = request
    firstAnswer = nil
    secondAnswer = nil
    first.textField(textField) { [self] response in
      guard current == request else { return }
      firstAnswer = response
      combine(responseHandler)
    }
    second.textField(textField) { [self] response in
      guard current == request else { return }
      secondAnswer = response
      combine(responseHandler)
    }
  }
  private func combine(_ responseHandler: (ItemResponse) -> Void) {
    guard let firstAnswer, let secondAnswer else { return }
    var response = ItemResponse(itemSections: firstAnswer.itemSections + secondAnswer.itemSections)
    response.phase = firstAnswer.phase == .final && secondAnswer.phase == .final ? .final : .intermediate
    response.preferredHighlight = firstAnswer.preferredHighlight
    responseHandler(response)
  }
  private static func holds(_ response: ItemResponse?, _ item: Item) -> Bool {
    response?.itemSections.contains { $0.items.contains { $0.representedValue == item.representedValue } } ?? false
  }
  func textField(_ textField: NSTextField, textCompletionFor item: Item) -> String? {
    if Self.holds(firstAnswer, item) { return first.textField(textField, textCompletionFor: item) }
    if Self.holds(secondAnswer, item) { return second.textField(textField, textCompletionFor: item) }
    return nil
  }
  func textField(_ textField: NSTextField, didSelect item: Item) {
    if Self.holds(firstAnswer, item) {
      first.textField(textField, didSelect: item)
    } else if Self.holds(secondAnswer, item) {
      second.textField(textField, didSelect: item)
    }
  }
}

/// A delegate's suggestions with their values wrapped in `AnyHashable`. Items handed back are
/// unwrapped for it; one whose value is not of its type is passed over.
@MainActor private final class ErasedSuggestions<Base: NSTextSuggestionsDelegate>: NSTextSuggestionsDelegate where Base.SuggestionItemType: Hashable {
  typealias SuggestionItemType = AnyHashable
  let base: Base
  init(_ base: Base) { self.base = base }
  private static func converted<From, To>(_ item: NSSuggestionItem<From>, _ value: To) -> NSSuggestionItem<To> {
    var copy = NSSuggestionItem(representedValue: value, attributedTitle: item.attributedTitle)
    copy.attributedSecondaryTitle = item.attributedSecondaryTitle
    copy.toolTip = item.toolTip
    copy.image = item.image
    return copy
  }
  private static func unwrapped(_ item: Item) -> Base.Item? {
    guard let value = item.representedValue.base as? Base.SuggestionItemType else { return nil }
    return converted(item, value)
  }
  func textField(_ textField: NSTextField, provideUpdatedSuggestions responseHandler: @escaping (ItemResponse) -> Void) {
    base.textField(textField) { response in
      var erased = ItemResponse(itemSections: response.itemSections.map { section in
        NSSuggestionItemSection(title: section.title, items: section.items.map { Self.converted($0, AnyHashable($0.representedValue)) })
      })
      erased.phase = response.phase == .final ? .final : .intermediate
      erased.preferredHighlight = response.preferredHighlight == .automatic ? .automatic : .firstSelectableItem
      responseHandler(erased)
    }
  }
  func textField(_ textField: NSTextField, textCompletionFor item: Item) -> String? {
    Self.unwrapped(item).flatMap { base.textField(textField, textCompletionFor: $0) }
  }
  func textField(_ textField: NSTextField, didSelect item: Item) {
    if let typed = Self.unwrapped(item) { base.textField(textField, didSelect: typed) }
  }
}

/// What the dynamic-member subscript of attribute lookup gives: it names attribute keys in key
/// paths, and the key types have no values, so reading one stops the program.
func attributeKeyPathOnly<T>() -> T {
  fatalError("Attribute scope members name attribute keys in key paths and have no value")
}

/// Whether text added after an adaptive image glyph takes the attribute.
nonisolated(unsafe) var adaptiveImageGlyphInheritedByAddedText = false

/// The text of a menu item badge: see `NSMenuItemBadge.stringValue`. The Objective-C class
/// works it out when the badge is made and keeps it as `_compatBadgeText`.
@available(macOS 14.0, *)
func menuItemBadgeText(_ badge: NSMenuItemBadge) -> String? {
  let selector = Selector(("_compatBadgeText"))
  guard badge.responds(to: selector) else { return nil }
  return badge.perform(selector)?.takeUnretainedValue() as? String
}

/// The string a badge was made with, which its Objective-C class keeps as `customString`:
/// `stringValue` itself is answered here, in Swift. Nil for a badge made with a count.
@available(macOS 14.0, *)
func menuItemBadgeOwnString(_ badge: NSMenuItemBadge) -> String? {
  let selector = Selector(("customString"))
  guard badge.responds(to: selector) else { return nil }
  return badge.perform(selector)?.takeUnretainedValue() as? String
}

@available(macOS 14.0, *)
extension MenuItemBadgeArchive: Encodable {
  private enum ArchiveKeys: String, CodingKey {
    case itemCount, usesPreferredLocalization, type, stringValue
  }

  /// What the badge is archived as.
  init(_ badge: NSMenuItemBadge) {
    self.init(itemCount: badge.itemCount, usesPreferredLocalization: false, type: badge.type,
              stringValue: badge.type.rawValue == 0 ? menuItemBadgeOwnString(badge) : nil)
  }

  /// Writes the four keys; a badge made with a count has a null stringValue.
  func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: ArchiveKeys.self)
    try container.encode(itemCount, forKey: .itemCount)
    try container.encode(usesPreferredLocalization, forKey: .usesPreferredLocalization)
    try container.encode(type.rawValue, forKey: .type)
    try container.encode(stringValue, forKey: .stringValue)
  }
}

/// The badge `NSItemBadge.indicator` gives: no text, no count.
@available(macOS 26.0, *)
nonisolated(unsafe) var itemBadgeIndicator = NSItemBadge.text("")

/// Runs the handler of `NSAnimationEffect.show` when the effect calls back.
private final class AnimationEffectEnding: NSObject {
  let handler: () -> Void
  init(_ handler: @escaping () -> Void) { self.handler = handler }
  /// The effect's end: `context` is this object, retained when the effect began.
  @objc func effectDidEnd(_ context: UnsafeMutableRawPointer?) {
    handler()
    if let context { Unmanaged<AnimationEffectEnding>.fromOpaque(context).release() }
  }
}

/// Stops the program: previews are made by Xcode's preview agent, through an initializer of
/// `Preview` that is not public.
func previewsNeedXcode(_ name: String?) -> Never {
  fatalError("The preview \(name.map { "'\($0)' " } ?? "")can only be made by Xcode's preview agent")
}

/// The stored properties of a value, by label, with optionals unwrapped (nil ones left out).
private func reflectedFields(_ value: Any) -> [String: Any] {
  var fields: [String: Any] = [:]
  for child in Mirror(reflecting: value).children {
    guard let label = child.label else { continue }
    let mirror = Mirror(reflecting: child.value)
    if mirror.displayStyle == .optional {
      if let wrapped = mirror.children.first?.value { fields[label] = wrapped }
    } else {
      fields[label] = child.value
    }
  }
  return fields
}

/// The case name of an enum value, for a reflected style.
private func caseName(_ value: Any?) -> String? {
  guard let value else { return nil }
  let mirror = Mirror(reflecting: value)
  if mirror.displayStyle == .enum, let payload = mirror.children.first { return payload.label }
  return "\(value)".split(separator: ".").last.map(String.init)
}

/// The Objective-C symbol effect of a Swift one, made from what the Swift value holds: its kind,
/// direction, style and whether it animates by layer.
@available(macOS 14.0, *)
func symbolEffectObject(_ effect: some SymbolEffect) -> __NSSymbolEffect {
  let fields = reflectedFields(effect)
  let up = fields["isUp"] as? Bool
  let layered = fields["isLayered"] as? Bool
  func layering<E: __NSSymbolEffect>(_ object: E, byLayer: (E) -> E, wholeSymbol: (E) -> E) -> E {
    switch layered {
    case true?: byLayer(object)
    case false?: wholeSymbol(object)
    case nil: object
    }
  }
  switch effect {
  case is BounceSymbolEffect:
    let base = up == true ? __NSSymbolBounceEffect.bounceUp() : up == false ? .bounceDown() : __NSSymbolBounceEffect()
    return layering(base, byLayer: { $0.withByLayer() }, wholeSymbol: { $0.withWholeSymbol() })
  case is PulseSymbolEffect:
    return layering(__NSSymbolPulseEffect(), byLayer: { $0.withByLayer() }, wholeSymbol: { $0.withWholeSymbol() })
  case is ScaleSymbolEffect:
    let base = up == true ? __NSSymbolScaleEffect.scaleUp() : up == false ? .scaleDown() : __NSSymbolScaleEffect()
    return layering(base, byLayer: { $0.withByLayer() }, wholeSymbol: { $0.withWholeSymbol() })
  case is AppearSymbolEffect:
    let base = up == true ? __NSSymbolAppearEffect.appearUp() : up == false ? .appearDown() : __NSSymbolAppearEffect()
    return layering(base, byLayer: { $0.withByLayer() }, wholeSymbol: { $0.withWholeSymbol() })
  case is DisappearSymbolEffect:
    let base = up == true ? __NSSymbolDisappearEffect.disappearUp() : up == false ? .disappearDown() : __NSSymbolDisappearEffect()
    return layering(base, byLayer: { $0.withByLayer() }, wholeSymbol: { $0.withWholeSymbol() })
  case is VariableColorSymbolEffect:
    var object = __NSSymbolVariableColorEffect()
    if let iterative = fields["isIterative"] as? Bool { object = iterative ? object.withIterative() : object.withCumulative() }
    if let reversing = fields["isReversing"] as? Bool { object = reversing ? object.withReversing() : object.withNonReversing() }
    if let reveal = fields["hasReveal"] as? Bool { object = reveal ? object.withHideInactiveLayers() : object.withDimInactiveLayers() }
    return object
  default:
    break
  }
  if #available(macOS 15.0, *) {
    switch effect {
    case is WiggleSymbolEffect:
      var base = __NSSymbolWiggleEffect()
      if let style = fields["style"], let mirror = Mirror(reflecting: style).children.first {
        if let clockwise = mirror.value as? Bool {
          base = clockwise ? .wiggleClockwise() : .wiggleCounterClockwise()
        } else if let angle = mirror.value as? Double {
          base = .wiggleCustomAngleEffect(angle)
        }
      }
      return layering(base, byLayer: { $0.withByLayer() }, wholeSymbol: { $0.withWholeSymbol() })
    case is RotateSymbolEffect:
      let clockwise = fields["isClockwise"] as? Bool
      let base = clockwise == true ? __NSSymbolRotateEffect.rotateClockwise() : clockwise == false ? .rotateCounterClockwise() : __NSSymbolRotateEffect()
      return layering(base, byLayer: { $0.withByLayer() }, wholeSymbol: { $0.withWholeSymbol() })
    case is BreatheSymbolEffect:
      let style = caseName(fields["style"])
      let base = style == nil ? __NSSymbolBreatheEffect() : style == "plain" ? .breathePlain() : .breathePulse()
      return layering(base, byLayer: { $0.withByLayer() }, wholeSymbol: { $0.withWholeSymbol() })
    default:
      break
    }
  }
  if #available(macOS 26.0, *) {
    switch effect {
    case is DrawOnSymbolEffect:
      var object = __NSSymbolDrawOnEffect()
      switch caseName(fields["layerBehavior"]) {
      case "byLayer": object = object.withByLayer()
      case "wholeSymbol": object = object.withWholeSymbol()
      case "individually": object = object.withIndividually()
      default: break
      }
      return object
    case is DrawOffSymbolEffect:
      var object = __NSSymbolDrawOffEffect()
      switch caseName(fields["layerBehavior"]) {
      case "byLayer": object = object.withByLayer()
      case "wholeSymbol": object = object.withWholeSymbol()
      case "individually": object = object.withIndividually()
      default: break
      }
      if let reversed = fields["isReversed"] as? Bool { object = reversed ? object.withReversed() : object.withNonReversed() }
      return object
    default:
      break
    }
  }
  // An effect of another kind: a plain bounce stands in, as the most general discrete effect.
  return __NSSymbolBounceEffect()
}

/// The Objective-C options of Swift symbol effect options: speed and how the effect repeats.
@available(macOS 14.0, *)
func symbolEffectOptionsObject(_ options: SymbolEffectOptions) -> __NSSymbolEffectOptions {
  let fields = reflectedFields(options)
  var object = __NSSymbolEffectOptions()
  if let speed = fields["speed"] as? Double, speed != 1 { object = object.withSpeed(speed) }
  let delay = fields["repeatDelay"] as? Double
  let continuous = fields["prefersContinuous"] as? Bool ?? false
  guard let repetition = fields["repeat"] else { return object }
  let count = Mirror(reflecting: repetition).children.first?.value as? Int
  if #available(macOS 15.0, *) {
    let behavior: __NSSymbolEffectOptionsRepeatBehavior
    switch (count, delay) {
    case (nil, _) where continuous: behavior = .behaviorContinuous()
    case let (count?, delay?): behavior = __NSSymbolEffectOptionsRepeatBehavior(periodicWithCount: count, delay: delay)
    case let (count?, nil): behavior = __NSSymbolEffectOptionsRepeatBehavior(periodicWithCount: count)
    case let (nil, delay?): behavior = __NSSymbolEffectOptionsRepeatBehavior(periodicWithDelay: delay)
    case (nil, nil): behavior = .behaviorPeriodic()
    }
    return object.withRepeatBehavior(behavior)
  }
  if let count { return count == 1 ? object.withNonRepeating() : object.withRepeatCount(count) }
  return object.withRepeating()
}

/// The Objective-C content transition of a Swift one: a replace transition with its style, or the automatic one.
@available(macOS 14.0, *)
func symbolContentTransitionObject(_ transition: some ContentTransitionSymbolEffect) -> __NSSymbolContentTransition {
  guard transition is ReplaceSymbolEffect else { return __NSSymbolAutomaticContentTransition() }
  let fields = reflectedFields(transition)
  var object: __NSSymbolReplaceContentTransition
  switch caseName(fields["style"]) {
  case "downUp": object = .replaceDownUp()
  case "upUp": object = .replaceUpUp()
  case "offUp": object = .replaceOffUp()
  default: object = __NSSymbolReplaceContentTransition()
  }
  switch fields["isLayered"] as? Bool {
  case true?: object = object.withByLayer()
  case false?: object = object.withWholeSymbol()
  case nil: break
  }
  return object
}

/// Holds an object weakly, for a weak property kept as an associated object.
private final class WeakReference {
  weak var object: AnyObject?
  init(_ object: AnyObject) { self.object = object }
}
nonisolated(unsafe) private var textSuggestionsDelegateKey: UInt8 = 0

/// Holds a toolbar item's badge as an associated object.
@available(macOS 26.0, *)
private final class ItemBadgeBox {
  let badge: NSItemBadge
  init(_ badge: NSItemBadge) { self.badge = badge }
}
nonisolated(unsafe) private var toolbarItemBadgeKey: UInt8 = 0

/// The Objective-C detection pattern of each key path of `NSPasteboard.DetectedValues`.
@available(macOS 15.4, *)
private let detectionPatterns: [(PartialKeyPath<NSPasteboard.DetectedValues>, NSPasteboardDetectionPattern)] = [
  (\.probableWebURL, .probableWebURL), (\.probableWebSearch, .probableWebSearch), (\.number, .number),
  (\.links, .link), (\.phoneNumbers, .phoneNumber), (\.emailAddresses, .emailAddress),
  (\.postalAddresses, .postalAddress), (\.calendarEvents, .calendarEvent),
  (\.shipmentTrackingNumbers, .shipmentTrackingNumber), (\.flightNumbers, .flightNumber),
  (\.moneyAmounts, .moneyAmount),
]

@available(macOS 15.4, *)
private func detectionPatternSet(_ keyPaths: Set<PartialKeyPath<NSPasteboard.DetectedValues>>) -> Set<NSPasteboardDetectionPattern> {
  Set(detectionPatterns.filter { keyPaths.contains($0.0) }.map(\.1))
}

/// Asks which patterns content matches, through the Objective-C detector, and answers in key paths.
@available(macOS 15.4, *)
func detectedPatternKeyPaths(_ keyPaths: Set<PartialKeyPath<NSPasteboard.DetectedValues>>,
                             _ detect: (Set<NSPasteboardDetectionPattern>, @escaping @Sendable (Set<NSPasteboardDetectionPattern>?, (any Error)?) -> Void) -> Void) async throws -> Set<PartialKeyPath<NSPasteboard.DetectedValues>> {
  let found = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Set<NSPasteboardDetectionPattern>, any Error>) in
    detect(detectionPatternSet(keyPaths)) { patterns, error in
      if let error { continuation.resume(throwing: error) } else { continuation.resume(returning: patterns ?? []) }
    }
  }
  return Set(detectionPatterns.filter { found.contains($0.1) }.map(\.0))
}

/// Asks what content holds for the patterns, through the Objective-C detector.
@available(macOS 15.4, *)
func detectedPatternValues(_ keyPaths: Set<PartialKeyPath<NSPasteboard.DetectedValues>>,
                           _ detect: (Set<NSPasteboardDetectionPattern>, @escaping @Sendable ([NSPasteboardDetectionPattern: Any]?, (any Error)?) -> Void) -> Void) async throws -> NSPasteboard.DetectedValues {
  let values = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<[NSPasteboardDetectionPattern: Any], any Error>) in
    detect(detectionPatternSet(keyPaths)) { values, error in
      if let error { continuation.resume(throwing: error) } else { continuation.resume(returning: values ?? [:]) }
    }
  }
  var found: [PartialKeyPath<NSPasteboard.DetectedValues>: Any] = [:]
  for (keyPath, pattern) in detectionPatterns { if let value = values[pattern] { found[keyPath] = value } }
  return NSPasteboard.DetectedValues(found: found)
}

/// Asks what is known about content for the kinds of metadata, through the Objective-C detector.
@available(macOS 15.4, *)
func detectedMetadataValues(_ keyPaths: Set<PartialKeyPath<NSPasteboard.DetectedMetadata>>,
                            _ detect: (Set<NSPasteboardMetadataType>, @escaping @Sendable ([NSPasteboardMetadataType: Any]?, (any Error)?) -> Void) -> Void) async throws -> NSPasteboard.DetectedMetadata {
  let kinds: [(PartialKeyPath<NSPasteboard.DetectedMetadata>, NSPasteboardMetadataType)] = [(\.contentType, .contentType)]
  let asked = Set(kinds.filter { keyPaths.contains($0.0) }.map(\.1))
  let values = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<[NSPasteboardMetadataType: Any], any Error>) in
    detect(asked) { values, error in
      if let error { continuation.resume(throwing: error) } else { continuation.resume(returning: values ?? [:]) }
    }
  }
  var found: [PartialKeyPath<NSPasteboard.DetectedMetadata>: Any] = [:]
  for (keyPath, kind) in kinds { if let value = values[kind] { found[keyPath] = value } }
  return NSPasteboard.DetectedMetadata(found: found)
}

@available(macOS 10.9, *)
extension AppKit::NSColor {
  /// The older name of `quinaryLabelColor`.
  @backDeployed(before: macOS 27.0)
  @available(*, deprecated, renamed: "quinaryLabelColor")
  public static var quinaryLabel: AppKit::NSColor {
    get { NSColor.quinaryLabelColor }
  }
}
