// A calendar view's decorations in Swift, over the Objective-C initializer.
import Foundation

@available(iOS 16.0, *)
@available(tvOS, unavailable)
extension UICalendarView.Decoration {
  /// A dot in a color, or the default color, and a size.
  @_Concurrency.MainActor @preconcurrency public static func `default`(color: UIColor? = nil, size: UICalendarView.DecorationSize = .medium) -> UICalendarView.Decoration {
    UICalendarView.Decoration(__image: nil, color: color, size: size)
  }

  /// An image in a color, or the default color, and a size.
  @_Concurrency.MainActor @preconcurrency public static func image(_ image: UIImage?, color: UIColor? = nil, size: UICalendarView.DecorationSize = .medium) -> UICalendarView.Decoration {
    UICalendarView.Decoration(__image: image, color: color, size: size)
  }
}
