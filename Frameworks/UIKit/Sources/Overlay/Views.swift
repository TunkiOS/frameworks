// Views in Swift: spring animations, boundary regions, and playground quick looks.
import Foundation
import QuartzCore

@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
@available(watchOS, unavailable)
extension UIView {
  @available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
  @available(watchOS, unavailable)
  /// Animates the changes with a spring that settles in about the duration;
  /// a bounce above 0 overshoots, one below 0 settles more slowly.
  @_Concurrency.MainActor @preconcurrency public class func animate(springDuration duration: Foundation.TimeInterval = 0.5, bounce: CoreFoundation.CGFloat = 0.0, initialSpringVelocity: CoreFoundation.CGFloat = 0.0, delay: Foundation.TimeInterval = 0.0, options: UIView.AnimationOptions = [], animations: () -> Swift.Void, completion: ((Swift.Bool) -> Swift.Void)? = nil) {
    withoutActuallyEscaping(animations) { animations in
      animate(withDuration: duration, delay: delay, usingSpringWithDamping: _UISpring.damping(bounce: bounce),
              initialSpringVelocity: initialSpringVelocity, options: options, animations: animations, completion: completion)
    }
  }
}
@available(iOS, unavailable)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
@available(watchOS, unavailable)
extension UIView {
  @available(iOS, unavailable)
  @available(tvOS, unavailable)
  @available(visionOS, unavailable)
  @available(watchOS, unavailable)
  @available(iOS, deprecated: 27.0, message: "Use reservedRegions(kind:) with .division instead")
  @available(tvOS, deprecated: 27.0, message: "Use reservedRegions(kind:) with .division instead")
  @available(visionOS, deprecated: 27.0, message: "Use reservedRegions(kind:) with .division instead")
  @available(watchOS, deprecated: 27.0, message: "Use reservedRegions(kind:) with .division instead")
  /// The regions bounding the view's divisions; there are none here.
  @_Concurrency.MainActor @preconcurrency public var _boundaryLayoutRegions: [UIView.LayoutRegion] {
    get { [] }
  }
}
@available(iOS 7.0, *)
extension UIView : Swift.__DefaultCustomPlaygroundQuickLookable {
  @available(*, deprecated, message: "UIView._defaultCustomPlaygroundQuickLook will be removed in a future Swift version")
  /// A picture of the view, for a playground's quick look.
  @_Concurrency.MainActor @preconcurrency public var _defaultCustomPlaygroundQuickLook: Swift.PlaygroundQuickLook {
    get {
      let renderer = UIGraphicsImageRenderer(bounds: bounds)
      return .view(renderer.image { context in layer.render(in: context.cgContext) })
    }
  }
}

/// The damping ratio of a spring with a bounce: 1 - bounce for a bounce
/// from 0 up, 1 / (1 + bounce) below, so a negative bounce damps more
/// than critically.
enum _UISpring {
  static func damping(bounce: CGFloat) -> CGFloat {
    bounce >= 0 ? 1 - bounce : 1 / (1 + max(bounce, -0.99))
  }
}
