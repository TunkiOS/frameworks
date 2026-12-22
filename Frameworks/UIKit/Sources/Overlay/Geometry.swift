// UIKit's geometry structures as Swift values: equality, Codable as an
// unkeyed list of their fields, and bridging to the NSValue boxes
// Objective-C code keeps them in.
import Foundation

@available(iOS 2.0, *)
extension UIEdgeInsets : Swift._ObjectiveCBridgeable {
  /// The value boxed in an `NSValue`, typed the way UIKit's Objective-C side boxes it.
  public func _bridgeToObjectiveC() -> Foundation.NSValue {
    var copy = self
    return Foundation.NSValue(bytes: &copy, objCType: UIEdgeInsets._compatEncoding)
  }
  /// Unboxes a value; the box must hold this type.
  public static func _forceBridgeFromObjectiveC(_ source: Foundation.NSValue, result: inout UIEdgeInsets?) {
    precondition(_conditionallyBridgeFromObjectiveC(source, result: &result), "the NSValue does not hold a UIEdgeInsets")
  }
  /// Unboxes a value when the box holds this type, and reports whether it did.
  public static func _conditionallyBridgeFromObjectiveC(_ source: Foundation.NSValue, result: inout UIEdgeInsets?) -> Swift.Bool {
    // QUIRK: a box of another type does not bridge (`as?` gives nil); observed with an
    // NSValue holding an NSRange on Mac Catalyst 27.0, pinned by OverlayTests.
    guard Swift.String(cString: source.objCType) == Swift.String(cString: UIEdgeInsets._compatEncoding) else {
      result = nil
      return false
    }
    var value = UIEdgeInsets()
    source.getValue(&value, size: Swift.MemoryLayout<UIEdgeInsets>.size)
    result = value
    return true
  }
  /// Unboxes a value, or gives zero for no box.
  public static func _unconditionallyBridgeFromObjectiveC(_ source: Foundation.NSValue?) -> UIEdgeInsets {
    var result: UIEdgeInsets?
    if let source { _forceBridgeFromObjectiveC(source, result: &result) }
    return result ?? UIEdgeInsets()
  }
  /// The box's type.
  @available(iOS 2.0, *)
  public typealias _ObjectiveCType = Foundation.NSValue
  /// The Objective-C type encoding of the boxed structure.
  private static let _compatEncoding: Swift.UnsafePointer<CChar> = {
    let text = "{UIEdgeInsets=dddd}"
    let buffer = Swift.UnsafeMutablePointer<CChar>.allocate(capacity: text.utf8.count + 1)
    text.withCString { buffer.initialize(from: $0, count: text.utf8.count + 1) }
    return Swift.UnsafePointer(buffer)
  }()
}
@available(iOS 11.0, tvOS 11.0, watchOS 4.0, *)
extension NSDirectionalEdgeInsets : Swift._ObjectiveCBridgeable {
  /// The value boxed in an `NSValue`, typed the way UIKit's Objective-C side boxes it.
  public func _bridgeToObjectiveC() -> Foundation.NSValue {
    var copy = self
    return Foundation.NSValue(bytes: &copy, objCType: NSDirectionalEdgeInsets._compatEncoding)
  }
  /// Unboxes a value; the box must hold this type.
  public static func _forceBridgeFromObjectiveC(_ source: Foundation.NSValue, result: inout NSDirectionalEdgeInsets?) {
    precondition(_conditionallyBridgeFromObjectiveC(source, result: &result), "the NSValue does not hold a NSDirectionalEdgeInsets")
  }
  /// Unboxes a value when the box holds this type, and reports whether it did.
  public static func _conditionallyBridgeFromObjectiveC(_ source: Foundation.NSValue, result: inout NSDirectionalEdgeInsets?) -> Swift.Bool {
    // QUIRK: a box of another type does not bridge (`as?` gives nil); observed with an
    // NSValue holding an NSRange on Mac Catalyst 27.0, pinned by OverlayTests.
    guard Swift.String(cString: source.objCType) == Swift.String(cString: NSDirectionalEdgeInsets._compatEncoding) else {
      result = nil
      return false
    }
    var value = NSDirectionalEdgeInsets()
    source.getValue(&value, size: Swift.MemoryLayout<NSDirectionalEdgeInsets>.size)
    result = value
    return true
  }
  /// Unboxes a value, or gives zero for no box.
  public static func _unconditionallyBridgeFromObjectiveC(_ source: Foundation.NSValue?) -> NSDirectionalEdgeInsets {
    var result: NSDirectionalEdgeInsets?
    if let source { _forceBridgeFromObjectiveC(source, result: &result) }
    return result ?? NSDirectionalEdgeInsets()
  }
  /// The box's type.
  @available(iOS 11.0, tvOS 11.0, watchOS 4.0, *)
  public typealias _ObjectiveCType = Foundation.NSValue
  /// The Objective-C type encoding of the boxed structure.
  private static let _compatEncoding: Swift.UnsafePointer<CChar> = {
    let text = "{NSDirectionalEdgeInsets=dddd}"
    let buffer = Swift.UnsafeMutablePointer<CChar>.allocate(capacity: text.utf8.count + 1)
    text.withCString { buffer.initialize(from: $0, count: text.utf8.count + 1) }
    return Swift.UnsafePointer(buffer)
  }()
}
@available(iOS 5.0, *)
extension UIOffset : Swift._ObjectiveCBridgeable {
  /// The value boxed in an `NSValue`, typed the way UIKit's Objective-C side boxes it.
  public func _bridgeToObjectiveC() -> Foundation.NSValue {
    var copy = self
    return Foundation.NSValue(bytes: &copy, objCType: UIOffset._compatEncoding)
  }
  /// Unboxes a value; the box must hold this type.
  public static func _forceBridgeFromObjectiveC(_ source: Foundation.NSValue, result: inout UIOffset?) {
    precondition(_conditionallyBridgeFromObjectiveC(source, result: &result), "the NSValue does not hold a UIOffset")
  }
  /// Unboxes a value when the box holds this type, and reports whether it did.
  public static func _conditionallyBridgeFromObjectiveC(_ source: Foundation.NSValue, result: inout UIOffset?) -> Swift.Bool {
    // QUIRK: a box of another type does not bridge (`as?` gives nil); observed with an
    // NSValue holding an NSRange on Mac Catalyst 27.0, pinned by OverlayTests.
    guard Swift.String(cString: source.objCType) == Swift.String(cString: UIOffset._compatEncoding) else {
      result = nil
      return false
    }
    var value = UIOffset()
    source.getValue(&value, size: Swift.MemoryLayout<UIOffset>.size)
    result = value
    return true
  }
  /// Unboxes a value, or gives zero for no box.
  public static func _unconditionallyBridgeFromObjectiveC(_ source: Foundation.NSValue?) -> UIOffset {
    var result: UIOffset?
    if let source { _forceBridgeFromObjectiveC(source, result: &result) }
    return result ?? UIOffset()
  }
  /// The box's type.
  @available(iOS 5.0, *)
  public typealias _ObjectiveCType = Foundation.NSValue
  /// The Objective-C type encoding of the boxed structure.
  private static let _compatEncoding: Swift.UnsafePointer<CChar> = {
    let text = "{UIOffset=dd}"
    let buffer = Swift.UnsafeMutablePointer<CChar>.allocate(capacity: text.utf8.count + 1)
    text.withCString { buffer.initialize(from: $0, count: text.utf8.count + 1) }
    return Swift.UnsafePointer(buffer)
  }()
}
@available(iOS 7.0, *)
extension UIEdgeInsets : Swift.Equatable {
  /// Whether every field is equal.
  @_transparent public static func == (lhs: UIEdgeInsets, rhs: UIEdgeInsets) -> Swift.Bool {
    lhs.top == rhs.top && lhs.left == rhs.left && lhs.bottom == rhs.bottom && lhs.right == rhs.right
  }
}
@available(iOS 11.0, tvOS 11.0, watchOS 4.0, *)
extension NSDirectionalEdgeInsets : Swift.Equatable {
  /// Whether every field is equal.
  @_transparent public static func == (lhs: NSDirectionalEdgeInsets, rhs: NSDirectionalEdgeInsets) -> Swift.Bool {
    lhs.top == rhs.top && lhs.leading == rhs.leading && lhs.bottom == rhs.bottom && lhs.trailing == rhs.trailing
  }
}
@available(iOS 7.0, *)
extension UIOffset : Swift.Equatable {
  /// Whether every field is equal.
  @_transparent public static func == (lhs: UIOffset, rhs: UIOffset) -> Swift.Bool {
    lhs.horizontal == rhs.horizontal && lhs.vertical == rhs.vertical
  }
}
@available(iOS 9.0, *)
extension UIFloatRange : Swift.Equatable {
  /// Whether every field is equal.
  @_transparent public static func == (lhs: UIFloatRange, rhs: UIFloatRange) -> Swift.Bool {
    lhs.minimum == rhs.minimum && lhs.maximum == rhs.maximum
  }
}
@available(swift, introduced: 1.0, deprecated: 4.2, message: "Use == operator instead.")
@available(iOS, introduced: 7.0, deprecated: 12.0, message: "Use == operator instead.")
@available(watchOS, introduced: 2.0, deprecated: 5.0, message: "Use == operator instead.")
/// Whether two sets of insets are equal; the `==` operator.
public func UIEdgeInsetsEqualToEdgeInsets(_ insets1: UIEdgeInsets, _ insets2: UIEdgeInsets) -> Swift.Bool {
  insets1 == insets2
}
@available(swift, introduced: 1.0, deprecated: 4.2, message: "Use == operator instead.")
@available(iOS, introduced: 7.0, deprecated: 12.0, message: "Use == operator instead.")
@available(watchOS, introduced: 2.0, deprecated: 5.0, message: "Use == operator instead.")
/// Whether two offsets are equal; the `==` operator.
public func UIOffsetEqualToOffset(_ offset1: UIOffset, _ offset2: UIOffset) -> Swift.Bool {
  offset1 == offset2
}
@available(swift, introduced: 1.0, deprecated: 4.2, message: "Use == operator instead.")
@available(iOS, introduced: 7.0, deprecated: 12.0, message: "Use == operator instead.")
/// Whether two ranges are equal; the `==` operator.
public func UIFloatRangeIsEqualToRange(_ range: UIFloatRange, _ otherRange: UIFloatRange) -> Swift.Bool {
  range == otherRange
}
@available(iOS 7.0, *)
extension UIEdgeInsets : Swift.Codable {
  /// Reads the fields in order from an unkeyed container.
  public init(from decoder: any Swift.Decoder) throws {
    var container = try decoder.unkeyedContainer()
    let top = try container.decode(CoreFoundation.CGFloat.self)
    let left = try container.decode(CoreFoundation.CGFloat.self)
    let bottom = try container.decode(CoreFoundation.CGFloat.self)
    let right = try container.decode(CoreFoundation.CGFloat.self)
    self.init(top: top, left: left, bottom: bottom, right: right)
  }
  /// Writes the fields in order to an unkeyed container.
  public func encode(to encoder: any Swift.Encoder) throws {
    var container = encoder.unkeyedContainer()
    try container.encode(top)
    try container.encode(left)
    try container.encode(bottom)
    try container.encode(right)
  }
}
@available(iOS 11.0, tvOS 11.0, watchOS 4.0, *)
extension NSDirectionalEdgeInsets : Swift.Codable {
  /// Reads the fields in order from an unkeyed container.
  public init(from decoder: any Swift.Decoder) throws {
    var container = try decoder.unkeyedContainer()
    let top = try container.decode(CoreFoundation.CGFloat.self)
    let leading = try container.decode(CoreFoundation.CGFloat.self)
    let bottom = try container.decode(CoreFoundation.CGFloat.self)
    let trailing = try container.decode(CoreFoundation.CGFloat.self)
    self.init(top: top, leading: leading, bottom: bottom, trailing: trailing)
  }
  /// Writes the fields in order to an unkeyed container.
  public func encode(to encoder: any Swift.Encoder) throws {
    var container = encoder.unkeyedContainer()
    try container.encode(top)
    try container.encode(leading)
    try container.encode(bottom)
    try container.encode(trailing)
  }
}
@available(iOS 7.0, *)
extension UIOffset : Swift.Codable {
  /// Reads the fields in order from an unkeyed container.
  public init(from decoder: any Swift.Decoder) throws {
    var container = try decoder.unkeyedContainer()
    let horizontal = try container.decode(CoreFoundation.CGFloat.self)
    let vertical = try container.decode(CoreFoundation.CGFloat.self)
    self.init(horizontal: horizontal, vertical: vertical)
  }
  /// Writes the fields in order to an unkeyed container.
  public func encode(to encoder: any Swift.Encoder) throws {
    var container = encoder.unkeyedContainer()
    try container.encode(horizontal)
    try container.encode(vertical)
  }
}
@available(iOS 7.0, *)
extension UIFloatRange : Swift.Codable {
  /// Reads the fields in order from an unkeyed container.
  public init(from decoder: any Swift.Decoder) throws {
    var container = try decoder.unkeyedContainer()
    let minimum = try container.decode(CoreFoundation.CGFloat.self)
    let maximum = try container.decode(CoreFoundation.CGFloat.self)
    self.init(minimum: minimum, maximum: maximum)
  }
  /// Writes the fields in order to an unkeyed container.
  public func encode(to encoder: any Swift.Encoder) throws {
    var container = encoder.unkeyedContainer()
    try container.encode(minimum)
    try container.encode(maximum)
  }
}
