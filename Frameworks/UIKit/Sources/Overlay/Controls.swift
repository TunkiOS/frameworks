// Controls in Swift: their event handlers as Swift values.
import Foundation
import ObjectiveC

extension UIControl {
  /// Calls the iterator once for each handler the control has, in the order
  /// they were added: an action, or a target and selector (the target nil
  /// when the action goes up the responder chain), with the events it is
  /// for. Setting the last argument to true stops the enumeration.
  @available(iOS 14.0, tvOS 14.0, *)
  @_Concurrency.MainActor @preconcurrency public func enumerateEventHandlers(_ iterator: (UIAction?, (Any?, ObjectiveC.Selector)?, UIControl.Event, inout Swift.Bool) -> Swift.Void) {
    __enumerateEventHandlers { action, target, selector, events, stop in
      var stopping = false
      iterator(action, selector.map { (target, $0) }, events, &stopping)
      if stopping { stop.pointee = true }
    }
  }
}
