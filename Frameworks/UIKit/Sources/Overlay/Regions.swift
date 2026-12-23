// A view's layout regions and reserved regions as Swift values over the
// Objective-C region objects, which hold what each region asks for.
import Foundation
import CoreGraphics

@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UIView {
  /// A part of a view that layout can follow; regions that ask for the same thing are equal.
  @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct LayoutRegion : Swift.Hashable, Swift.Equatable {
    /// The axis along which a region clears a window's rounded corners.
    @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    @available(watchOS, unavailable)
    public enum AdaptivityAxis : Swift.Equatable {
      /// The region narrows.
      case horizontal
      /// The region shortens.
      case vertical
      public static func == (a: UIView.LayoutRegion.AdaptivityAxis, b: UIView.LayoutRegion.AdaptivityAxis) -> Swift.Bool {
        switch (a, b) {
        case (.horizontal, .horizontal), (.vertical, .vertical): return true
        default: return false
        }
      }
      public func hash(into hasher: inout Swift.Hasher) { hasher.combine(self == .horizontal ? 0 : 1) }
      public var hashValue: Swift.Int { _hashValue(for: self) }
    }

    let object: __UIViewLayoutRegion

    init(_ object: __UIViewLayoutRegion) { self.object = object }

    static func axis(_ axis: AdaptivityAxis?) -> __UIViewLayoutRegionAdaptivityAxis {
      switch axis {
      case .horizontal: return .horizontal
      case .vertical: return .vertical
      case nil: return .none
      }
    }

    /// The safe area.
    @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    @available(watchOS, unavailable)
    public static func safeArea(cornerAdaptation: UIView.LayoutRegion.AdaptivityAxis? = nil) -> UIView.LayoutRegion {
      LayoutRegion(__UIViewLayoutRegion.safeAreaLayoutRegion(withCornerAdaptation: axis(cornerAdaptation)))
    }
    /// The layout margins.
    @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    @available(watchOS, unavailable)
    public static func margins(cornerAdaptation: UIView.LayoutRegion.AdaptivityAxis? = nil) -> UIView.LayoutRegion {
      LayoutRegion(__UIViewLayoutRegion.marginsLayoutRegion(withCornerAdaptation: axis(cornerAdaptation)))
    }
    /// The readable content area.
    @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    @available(watchOS, unavailable)
    public static func readableContent(cornerAdaptation: UIView.LayoutRegion.AdaptivityAxis? = nil) -> UIView.LayoutRegion {
      LayoutRegion(__UIViewLayoutRegion.readableContentLayoutRegion(withCornerAdaptation: axis(cornerAdaptation)))
    }
    /// A bar's strip of a depth along an edge.
    @available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
    @available(watchOS, unavailable)
    public static func bar(onEdge edge: UIKit.UIRectEdge, extent: CoreFoundation.CGFloat) -> UIView.LayoutRegion {
      LayoutRegion(__UIViewLayoutRegion(forBarOn: edge, extent: extent))
    }
    /// A bar's strip of a depth along a directional edge.
    @available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
    @available(watchOS, unavailable)
    public static func bar(onEdge edge: NSDirectionalRectEdge, extent: CoreFoundation.CGFloat) -> UIView.LayoutRegion {
      LayoutRegion(__UIViewLayoutRegion(forBarOnDirectionalEdge: edge, extent: extent))
    }
    /// A toolbar-deep strip along an edge.
    @available(iOS 27.2, tvOS 27.2, visionOS 27.2, *)
    @available(watchOS, unavailable)
    public static func bar(onEdge edge: UIKit.UIRectEdge) -> UIView.LayoutRegion {
      LayoutRegion(__UIViewLayoutRegion.__layoutRegionForBar(onEdge: edge))
    }
    /// A toolbar-deep strip along a directional edge.
    @available(iOS 27.2, tvOS 27.2, visionOS 27.2, *)
    @available(watchOS, unavailable)
    public static func bar(onEdge edge: NSDirectionalRectEdge) -> UIView.LayoutRegion {
      LayoutRegion(__UIViewLayoutRegion.__layoutRegionForBar(onDirectionalEdge: edge))
    }
    public static func == (a: UIView.LayoutRegion, b: UIView.LayoutRegion) -> Swift.Bool { a.object.isEqual(b.object) }
    public func hash(into hasher: inout Swift.Hasher) { hasher.combine(object.hash) }
    public var hashValue: Swift.Int { _hashValue(for: self) }
  }
  /// The guide that follows a region.
  @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func layoutGuide(for region: UIView.LayoutRegion) -> UILayoutGuide {
    __layoutGuide(for: region.object)
  }
  /// A region's insets from the bounds.
  @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func edgeInsets(for region: UIView.LayoutRegion) -> UIEdgeInsets {
    __edgeInsets(for: region.object)
  }
  /// A region's insets in the layout direction.
  @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func directionalEdgeInsets(for region: UIView.LayoutRegion) -> NSDirectionalEdgeInsets {
    __directionalEdgeInsets(for: region.object)
  }
  @available(iOS, unavailable)
  @available(tvOS, unavailable)
  @available(visionOS, unavailable)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func _rect(for region: UIView.LayoutRegion) -> CoreFoundation.CGRect {
    let insets = edgeInsets(for: region)
    return CGRect(x: bounds.minX + insets.left, y: bounds.minY + insets.top,
                  width: bounds.width - insets.left - insets.right, height: bounds.height - insets.top - insets.bottom)
  }
}
@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UIView.LayoutRegion.AdaptivityAxis : Swift.Hashable {}

@available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
@available(watchOS, unavailable)
extension UIView {
  /// A part of a view that hardware takes up.
  @available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
  @available(watchOS, unavailable)
  public struct ReservedRegion : Swift.Equatable, Swift.Hashable, Swift.Identifiable {
    /// What tells the region apart.
    public let id: UIView.ReservedRegion.ID
    /// The region's kind.
    public let kind: UIView.ReservedRegion.Kind
    /// The region in the view's coordinates.
    public let frame: CoreFoundation.CGRect
    /// The space to keep around it.
    public let margins: UIEdgeInsets
    /// Whether it takes up space now.
    public let isActive: Swift.Bool

    init(object: __UIViewReservedRegion) {
      id = ID(object: object.identifier)
      kind = Kind(object: object.kind)
      frame = object.frame
      margins = object.margins
      isActive = object.isActive
    }
    public func hash(into hasher: inout Swift.Hasher) {
      hasher.combine(id)
      hasher.combine(kind)
      hasher.combine(isActive)
    }
    public static func == (a: UIView.ReservedRegion, b: UIView.ReservedRegion) -> Swift.Bool {
      a.id == b.id && a.kind == b.kind && a.frame == b.frame && a.isActive == b.isActive
        && a.margins.top == b.margins.top && a.margins.left == b.margins.left
        && a.margins.bottom == b.margins.bottom && a.margins.right == b.margins.right
    }
    public var hashValue: Swift.Int { _hashValue(for: self) }
  }
  /// The regions of a kind; a Mac has none.
  @available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func reservedRegions(kind: UIView.ReservedRegion.Kind, options: UIView.ReservedRegion.QueryOptions = []) -> [UIView.ReservedRegion] {
    __reservedRegions(of: kind.object, options: __UIViewReservedRegionQueryOptions(rawValue: options.rawValue))
      .map { ReservedRegion(object: $0) }
  }
}
@available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
@available(watchOS, unavailable)
extension UIView.ReservedRegion {
  /// The identity of a region.
  @available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
  @available(watchOS, unavailable)
  public struct ID : Swift.Equatable, Swift.Hashable {
    let object: __UIViewReservedRegionIdentifier
    public static func == (a: UIView.ReservedRegion.ID, b: UIView.ReservedRegion.ID) -> Swift.Bool { a.object.isEqual(b.object) }
    public func hash(into hasher: inout Swift.Hasher) { hasher.combine(object.hash) }
    public var hashValue: Swift.Int { _hashValue(for: self) }
  }
  /// A kind of region.
  @available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
  @available(watchOS, unavailable)
  public struct Kind : Swift.Equatable, Swift.Hashable {
    let object: __UIViewReservedRegionKind
    /// Hardware covering part of the screen.
    public static let occlusion: UIView.ReservedRegion.Kind = Kind(object: __UIViewReservedRegionKind.occlusion())
    /// A fold dividing the screen.
    public static let division: UIView.ReservedRegion.Kind = Kind(object: __UIViewReservedRegionKind.division())
    public static func == (a: UIView.ReservedRegion.Kind, b: UIView.ReservedRegion.Kind) -> Swift.Bool { a.object.isEqual(b.object) }
    public func hash(into hasher: inout Swift.Hasher) { hasher.combine(object.hash) }
    public var hashValue: Swift.Int { _hashValue(for: self) }
  }
  /// Which regions a query returns.
  @available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
  @available(watchOS, unavailable)
  public struct QueryOptions : Swift.OptionSet {
    /// Inactive regions too.
    public static let includeInactive: UIView.ReservedRegion.QueryOptions = QueryOptions(rawValue: 1)
    public init(rawValue: Swift.UInt) { self.rawValue = rawValue }
    public let rawValue: Swift.UInt
    @available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
    @available(watchOS, unavailable)
    public typealias ArrayLiteralElement = UIView.ReservedRegion.QueryOptions
    @available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
    @available(watchOS, unavailable)
    public typealias Element = UIView.ReservedRegion.QueryOptions
    @available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
    @available(watchOS, unavailable)
    public typealias RawValue = Swift.UInt
  }
}
@available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
@available(watchOS, unavailable)
extension UIView.ReservedRegion.ID : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  public var description: Swift.String { object.description }
  public var debugDescription: Swift.String { object.debugDescription }
  public var customMirror: Swift.Mirror { Mirror(self, children: []) }
}
@available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
@available(watchOS, unavailable)
extension UIView.ReservedRegion.Kind : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  public var description: Swift.String { object.description }
  public var debugDescription: Swift.String { "UIView.ReservedRegion.Kind." + object.description }
  public var customMirror: Swift.Mirror { Mirror(self, children: []) }
}
