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
extension CoreFoundation.CGRect {
  /// The rectangle with each side moved in by its inset, or out for a negative
  /// one. The arithmetic is plain: the rectangle is not standardized first, and
  /// the size may come out negative.
  ///
  /// Swift names `UIEdgeInsetsInsetRect` this way in the SDK, but the compiler
  /// imports a C function as a member of another module's type only from
  /// Apple's SDK, so the overlay declares it. It is emitted into each client,
  /// as an imported C function would be, and exports no symbol.
  @_alwaysEmitIntoClient
  public func inset(by insets: UIEdgeInsets) -> CoreFoundation.CGRect {
    CoreFoundation.CGRect(x: origin.x + insets.left, y: origin.y + insets.top,
                          width: size.width - (insets.left + insets.right),
                          height: size.height - (insets.top + insets.bottom))
  }
}
/// The C name of `CGRect.inset(by:)`, kept so that Swift points a caller to
/// the method, as the SDK's renaming of the C function does. The C function
/// itself is private to Swift here (see `UIKit.apinotes`).
@available(swift, obsoleted: 3, renamed: "CGRect.inset(self:by:)")
@_alwaysEmitIntoClient
public func UIEdgeInsetsInsetRect(_ rect: CoreFoundation.CGRect, _ insets: UIEdgeInsets) -> CoreFoundation.CGRect {
  rect.inset(by: insets)
}
extension Foundation.NSCoder {
  // The text forms of the geometry types. Swift names the C functions
  // (`NSStringFromCGRect`, `CGRectFromString` and the others) this way in the
  // SDK, but the compiler imports a C function as a member of another module's
  // type only from Apple's SDK, so the overlay declares them over the C
  // functions, which are private to Swift here (see `UIKit.apinotes`). They
  // are emitted into each client, as an imported C function would be, and
  // export no symbol.
  /// The text form of a point, `{x, y}`.
  @_alwaysEmitIntoClient
  public class func string(for value: CoreFoundation.CGPoint) -> Swift.String {
    __NSStringFromCGPoint(value)
  }
  /// The text form of a vector, `{dx, dy}`.
  @_alwaysEmitIntoClient
  public class func string(for value: CoreFoundation.CGVector) -> Swift.String {
    __NSStringFromCGVector(value)
  }
  /// The text form of a size, `{width, height}`.
  @_alwaysEmitIntoClient
  public class func string(for value: CoreFoundation.CGSize) -> Swift.String {
    __NSStringFromCGSize(value)
  }
  /// The text form of a rectangle, `{{x, y}, {width, height}}`.
  @_alwaysEmitIntoClient
  public class func string(for value: CoreFoundation.CGRect) -> Swift.String {
    __NSStringFromCGRect(value)
  }
  /// The text form of a transform, `[a, b, c, d, tx, ty]`.
  @_alwaysEmitIntoClient
  public class func string(for value: CoreFoundation.CGAffineTransform) -> Swift.String {
    __NSStringFromCGAffineTransform(value)
  }
  /// The text form of insets, `{top, left, bottom, right}`.
  @_alwaysEmitIntoClient
  public class func string(for value: UIEdgeInsets) -> Swift.String {
    __NSStringFromUIEdgeInsets(value)
  }
  /// The text form of directional insets, `{top, leading, bottom, trailing}`.
  @available(iOS 11.0, tvOS 11.0, *)
  @_alwaysEmitIntoClient
  public class func string(for value: NSDirectionalEdgeInsets) -> Swift.String {
    __NSStringFromDirectionalEdgeInsets(value)
  }
  /// The text form of an offset, `{horizontal, vertical}`.
  @_alwaysEmitIntoClient
  public class func string(for value: UIOffset) -> Swift.String {
    __NSStringFromUIOffset(value)
  }
  /// A point read from its text form, `{x, y}`; zero when the text does not parse.
  @_alwaysEmitIntoClient
  public class func cgPoint(for string: Swift.String) -> CoreFoundation.CGPoint {
    __CGPointFromString(string)
  }
  /// A vector read from its text form, `{dx, dy}`; zero when the text does not parse.
  @_alwaysEmitIntoClient
  public class func cgVector(for string: Swift.String) -> CoreFoundation.CGVector {
    __CGVectorFromString(string)
  }
  /// A size read from its text form, `{width, height}`; zero when the text does not parse.
  @_alwaysEmitIntoClient
  public class func cgSize(for string: Swift.String) -> CoreFoundation.CGSize {
    __CGSizeFromString(string)
  }
  /// A rectangle read from its text form, `{{x, y}, {width, height}}`; zero when the text does not parse.
  @_alwaysEmitIntoClient
  public class func cgRect(for string: Swift.String) -> CoreFoundation.CGRect {
    __CGRectFromString(string)
  }
  /// A transform read from its text form, `[a, b, c, d, tx, ty]`; the identity when the text does not parse.
  @_alwaysEmitIntoClient
  public class func cgAffineTransform(for string: Swift.String) -> CoreFoundation.CGAffineTransform {
    __CGAffineTransformFromString(string)
  }
  /// Insets read from its text form, `{top, left, bottom, right}`; zero when the text does not parse.
  @_alwaysEmitIntoClient
  public class func uiEdgeInsets(for string: Swift.String) -> UIEdgeInsets {
    __UIEdgeInsetsFromString(string)
  }
  /// Directional insets read from its text form, `{top, leading, bottom, trailing}`; zero when the text does not parse.
  @available(iOS 11.0, tvOS 11.0, *)
  @_alwaysEmitIntoClient
  public class func nsDirectionalEdgeInsets(for string: Swift.String) -> NSDirectionalEdgeInsets {
    __NSDirectionalEdgeInsetsFromString(string)
  }
  /// An offset read from its text form, `{horizontal, vertical}`; zero when the text does not parse.
  @_alwaysEmitIntoClient
  public class func uiOffset(for string: Swift.String) -> UIOffset {
    __UIOffsetFromString(string)
  }
}
// The C names of NSCoder's text forms, kept so that Swift points a caller to
// the members, as the SDK's renaming of the C functions does.
/// The C name of `NSCoder.string(for:)`; Swift points a caller to that member.
@available(swift, obsoleted: 3, renamed: "NSCoder.string(for:)")
@_alwaysEmitIntoClient
public func NSStringFromCGPoint(_ value: CoreFoundation.CGPoint) -> Swift.String {
  Foundation.NSCoder.string(for: value)
}
/// The C name of `NSCoder.string(for:)`; Swift points a caller to that member.
@available(swift, obsoleted: 3, renamed: "NSCoder.string(for:)")
@_alwaysEmitIntoClient
public func NSStringFromCGVector(_ value: CoreFoundation.CGVector) -> Swift.String {
  Foundation.NSCoder.string(for: value)
}
/// The C name of `NSCoder.string(for:)`; Swift points a caller to that member.
@available(swift, obsoleted: 3, renamed: "NSCoder.string(for:)")
@_alwaysEmitIntoClient
public func NSStringFromCGSize(_ value: CoreFoundation.CGSize) -> Swift.String {
  Foundation.NSCoder.string(for: value)
}
/// The C name of `NSCoder.string(for:)`; Swift points a caller to that member.
@available(swift, obsoleted: 3, renamed: "NSCoder.string(for:)")
@_alwaysEmitIntoClient
public func NSStringFromCGRect(_ value: CoreFoundation.CGRect) -> Swift.String {
  Foundation.NSCoder.string(for: value)
}
/// The C name of `NSCoder.string(for:)`; Swift points a caller to that member.
@available(swift, obsoleted: 3, renamed: "NSCoder.string(for:)")
@_alwaysEmitIntoClient
public func NSStringFromCGAffineTransform(_ value: CoreFoundation.CGAffineTransform) -> Swift.String {
  Foundation.NSCoder.string(for: value)
}
/// The C name of `NSCoder.string(for:)`; Swift points a caller to that member.
@available(swift, obsoleted: 3, renamed: "NSCoder.string(for:)")
@_alwaysEmitIntoClient
public func NSStringFromUIEdgeInsets(_ value: UIEdgeInsets) -> Swift.String {
  Foundation.NSCoder.string(for: value)
}
/// The C name of `NSCoder.string(for:)`; Swift points a caller to that member.
@available(iOS 11.0, tvOS 11.0, *)
@available(swift, obsoleted: 3, renamed: "NSCoder.string(for:)")
@_alwaysEmitIntoClient
public func NSStringFromDirectionalEdgeInsets(_ value: NSDirectionalEdgeInsets) -> Swift.String {
  Foundation.NSCoder.string(for: value)
}
/// The C name of `NSCoder.string(for:)`; Swift points a caller to that member.
@available(swift, obsoleted: 3, renamed: "NSCoder.string(for:)")
@_alwaysEmitIntoClient
public func NSStringFromUIOffset(_ value: UIOffset) -> Swift.String {
  Foundation.NSCoder.string(for: value)
}
/// The C name of `NSCoder.cgPoint(for:)`; Swift points a caller to that member.
@available(swift, obsoleted: 3, renamed: "NSCoder.cgPoint(for:)")
@_alwaysEmitIntoClient
public func CGPointFromString(_ string: Swift.String) -> CoreFoundation.CGPoint {
  Foundation.NSCoder.cgPoint(for: string)
}
/// The C name of `NSCoder.cgVector(for:)`; Swift points a caller to that member.
@available(swift, obsoleted: 3, renamed: "NSCoder.cgVector(for:)")
@_alwaysEmitIntoClient
public func CGVectorFromString(_ string: Swift.String) -> CoreFoundation.CGVector {
  Foundation.NSCoder.cgVector(for: string)
}
/// The C name of `NSCoder.cgSize(for:)`; Swift points a caller to that member.
@available(swift, obsoleted: 3, renamed: "NSCoder.cgSize(for:)")
@_alwaysEmitIntoClient
public func CGSizeFromString(_ string: Swift.String) -> CoreFoundation.CGSize {
  Foundation.NSCoder.cgSize(for: string)
}
/// The C name of `NSCoder.cgRect(for:)`; Swift points a caller to that member.
@available(swift, obsoleted: 3, renamed: "NSCoder.cgRect(for:)")
@_alwaysEmitIntoClient
public func CGRectFromString(_ string: Swift.String) -> CoreFoundation.CGRect {
  Foundation.NSCoder.cgRect(for: string)
}
/// The C name of `NSCoder.cgAffineTransform(for:)`; Swift points a caller to that member.
@available(swift, obsoleted: 3, renamed: "NSCoder.cgAffineTransform(for:)")
@_alwaysEmitIntoClient
public func CGAffineTransformFromString(_ string: Swift.String) -> CoreFoundation.CGAffineTransform {
  Foundation.NSCoder.cgAffineTransform(for: string)
}
/// The C name of `NSCoder.uiEdgeInsets(for:)`; Swift points a caller to that member.
@available(swift, obsoleted: 3, renamed: "NSCoder.uiEdgeInsets(for:)")
@_alwaysEmitIntoClient
public func UIEdgeInsetsFromString(_ string: Swift.String) -> UIEdgeInsets {
  Foundation.NSCoder.uiEdgeInsets(for: string)
}
/// The C name of `NSCoder.nsDirectionalEdgeInsets(for:)`; Swift points a caller to that member.
@available(iOS 11.0, tvOS 11.0, *)
@available(swift, obsoleted: 3, renamed: "NSCoder.nsDirectionalEdgeInsets(for:)")
@_alwaysEmitIntoClient
public func NSDirectionalEdgeInsetsFromString(_ string: Swift.String) -> NSDirectionalEdgeInsets {
  Foundation.NSCoder.nsDirectionalEdgeInsets(for: string)
}
/// The C name of `NSCoder.uiOffset(for:)`; Swift points a caller to that member.
@available(swift, obsoleted: 3, renamed: "NSCoder.uiOffset(for:)")
@_alwaysEmitIntoClient
public func UIOffsetFromString(_ string: Swift.String) -> UIOffset {
  Foundation.NSCoder.uiOffset(for: string)
}
