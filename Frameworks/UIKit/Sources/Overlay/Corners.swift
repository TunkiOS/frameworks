// Corner radii and corner configurations as Swift values, over UIKitPrivate's
// CornerSpecs, and the configuration a view keeps.
import Foundation
import UIKitPrivate

/// The radius of one corner of a view: a length, or the container's corner
/// less the distance to it.
@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
public struct UICornerRadius : Swift.Equatable, Swift.Hashable, Swift.ExpressibleByFloatLiteral, Swift.ExpressibleByIntegerLiteral, Swift.CustomStringConvertible {
  /// What the radius is; reflection shows it under this name, as the system's does.
  var representation: CornerRadiusSpec
  init(representation: CornerRadiusSpec) { self.representation = representation }
  /// A radius of the given length.
  public static func fixed(_ radius: Swift.Double) -> UIKit.UICornerRadius { UICornerRadius(representation: .fixed(radius: radius)) }
  /// A radius that follows the container's corner, never below the minimum (zero when none is given).
  public static func containerConcentric(minimum: CoreFoundation.CGFloat? = nil) -> UIKit.UICornerRadius {
    UICornerRadius(representation: .containerConcentric(minimumRadius: Swift.Double(minimum ?? 0)))
  }
  /// A fixed radius of the literal's length.
  public init(floatLiteral value: Swift.FloatLiteralType) { representation = .fixed(radius: value) }
  /// A fixed radius of the literal's length.
  public init(integerLiteral value: Swift.IntegerLiteralType) { representation = .fixed(radius: Swift.Double(value)) }
  /// `UICornerRadius.fixed(radius: 10.0)` and the like.
  public var description: Swift.String {
    get { "UICornerRadius.\(representation.text)" }
  }
  /// Equal when they are the same kind with the same length.
  public static func == (a: UIKit.UICornerRadius, b: UIKit.UICornerRadius) -> Swift.Bool { a.representation == b.representation }
  @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public typealias FloatLiteralType = Swift.FloatLiteralType
  @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public typealias IntegerLiteralType = Swift.IntegerLiteralType
  /// Hashes the kind and length.
  public func hash(into hasher: inout Swift.Hasher) { hasher.combine(representation) }
  /// The hash of the kind and length.
  public var hashValue: Swift.Int {
    get { representation.hashValue }
  }
}

/// The radii of a view's four corners, and which of them are kept the same.
@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
public struct UICornerConfiguration : Swift.Equatable, Swift.Hashable, Swift.CustomStringConvertible {
  // Reflection shows these, as the system's does.
  var topLeftRadius: UICornerRadius?
  var topRightRadius: UICornerRadius?
  var bottomLeftRadius: UICornerRadius?
  var bottomRightRadius: UICornerRadius?
  var uniformCorners: [UIRectCorner]

  init(_ specs: CornerSpecs) {
    topLeftRadius = specs.topLeft.map(UICornerRadius.init(representation:))
    topRightRadius = specs.topRight.map(UICornerRadius.init(representation:))
    bottomLeftRadius = specs.bottomLeft.map(UICornerRadius.init(representation:))
    bottomRightRadius = specs.bottomRight.map(UICornerRadius.init(representation:))
    uniformCorners = specs.uniformGroups.map { UIRectCorner(rawValue: $0) }
  }
  /// The corners as UIKitPrivate holds them.
  var _specs: CornerSpecs {
    CornerSpecs(topLeft: topLeftRadius?.representation, topRight: topRightRadius?.representation,
                bottomLeft: bottomLeftRadius?.representation, bottomRight: bottomRightRadius?.representation,
                uniformGroups: uniformCorners.map(\.rawValue))
  }

  /// Every corner with the radius.
  public static func corners(radius: UIKit.UICornerRadius) -> UIKit.UICornerConfiguration { UICornerConfiguration(.all(radius.representation)) }
  /// Each corner with its own radius; nil leaves a corner unspecified.
  public static func corners(topLeftRadius: UIKit.UICornerRadius?, topRightRadius: UIKit.UICornerRadius?, bottomLeftRadius: UIKit.UICornerRadius?, bottomRightRadius: UIKit.UICornerRadius?) -> UIKit.UICornerConfiguration {
    UICornerConfiguration(CornerSpecs(topLeft: topLeftRadius?.representation, topRight: topRightRadius?.representation,
                                      bottomLeft: bottomLeftRadius?.representation, bottomRight: bottomRightRadius?.representation))
  }
  /// Half the shorter side at every corner; with a largest radius, that radius at every corner.
  public static func capsule(maximumRadius: Swift.Double? = nil) -> UIKit.UICornerConfiguration { UICornerConfiguration(.capsule(maximumRadius: maximumRadius)) }
  /// Every corner with the radius, kept the same.
  public static func uniformCorners(radius: UIKit.UICornerRadius) -> UIKit.UICornerConfiguration { UICornerConfiguration(.uniform(radius.representation)) }
  /// The top corners kept the same, and the bottom ones.
  public static func uniformEdges(topRadius: UIKit.UICornerRadius, bottomRadius: UIKit.UICornerRadius) -> UIKit.UICornerConfiguration {
    UICornerConfiguration(.edges(top: topRadius.representation, bottom: bottomRadius.representation))
  }
  /// The left corners kept the same, and the right ones.
  public static func uniformEdges(leftRadius: UIKit.UICornerRadius, rightRadius: UIKit.UICornerRadius) -> UIKit.UICornerConfiguration {
    UICornerConfiguration(.edges(left: leftRadius.representation, right: rightRadius.representation))
  }
  /// The top corners kept the same; the bottom ones as given.
  public static func uniformTopRadius(_ topRadius: UIKit.UICornerRadius, bottomLeftRadius: UIKit.UICornerRadius? = nil, bottomRightRadius: UIKit.UICornerRadius? = nil) -> UIKit.UICornerConfiguration {
    UICornerConfiguration(.edge(CornerSpecs.top, topRadius.representation, bottomLeftRadius?.representation, bottomRightRadius?.representation))
  }
  /// The bottom corners kept the same; the top ones as given.
  public static func uniformBottomRadius(_ bottomRadius: UIKit.UICornerRadius, topLeftRadius: UIKit.UICornerRadius? = nil, topRightRadius: UIKit.UICornerRadius? = nil) -> UIKit.UICornerConfiguration {
    UICornerConfiguration(.edge(CornerSpecs.bottom, bottomRadius.representation, topLeftRadius?.representation, topRightRadius?.representation))
  }
  /// The left corners kept the same; the right ones as given.
  public static func uniformLeftRadius(_ leftRadius: UIKit.UICornerRadius, topRightRadius: UIKit.UICornerRadius? = nil, bottomRightRadius: UIKit.UICornerRadius? = nil) -> UIKit.UICornerConfiguration {
    UICornerConfiguration(.edge(CornerSpecs.left, leftRadius.representation, topRightRadius?.representation, bottomRightRadius?.representation))
  }
  /// The right corners kept the same; the left ones as given.
  public static func uniformRightRadius(_ rightRadius: UIKit.UICornerRadius, topLeftRadius: UIKit.UICornerRadius? = nil, bottomLeftRadius: UIKit.UICornerRadius? = nil) -> UIKit.UICornerConfiguration {
    UICornerConfiguration(.edge(CornerSpecs.right, rightRadius.representation, topLeftRadius?.representation, bottomLeftRadius?.representation))
  }
  /// Hashes the corners and the groups kept the same.
  public func hash(into hasher: inout Swift.Hasher) { hasher.combine(_specs) }
  /// `UICornerConfiguration(topLeftRadius: .fixed(radius: 8.0), …)`, with `.unspecified` for a corner not given.
  public var description: Swift.String {
    get { _specs.swiftDescription }
  }
  /// Equal when every corner and the groups kept the same are.
  public static func == (a: UIKit.UICornerConfiguration, b: UIKit.UICornerConfiguration) -> Swift.Bool { a._specs == b._specs }
  /// The hash of the corners and groups.
  public var hashValue: Swift.Int {
    get { _specs.hashValue }
  }
}

@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UIView {
  /// The view's corners; every corner unspecified until set.
  @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var cornerConfiguration: UIKit.UICornerConfiguration {
    get { UICornerConfiguration(__cornerConfiguration.specs) }
    set { __cornerConfiguration = .make(newValue._specs) }
  }
}
