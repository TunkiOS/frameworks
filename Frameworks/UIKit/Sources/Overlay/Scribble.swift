// Handwriting over views that are not text inputs, in Swift: an interaction generic over its delegate,
// whose elements are named by the delegate's own hashable identifiers. There is no handwriting
// recognition here, so writing never begins and the delegate is only asked by the program itself.
import Foundation
import CoreGraphics

/// Lets handwriting start over a view that is not itself a text input, by having the delegate name the
/// elements written in and focus their inputs. It is a Swift class of its own, not the Objective-C
/// interaction, as the system's is.
@available(iOS 14.0, *)
@_Concurrency.MainActor @preconcurrency open class UIIndirectScribbleInteraction<Delegate> : ObjectiveC.NSObject, UIInteraction where Delegate : UIKit.UIIndirectScribbleInteractionDelegate {
  /// The view the interaction was added to; not retained. It is set once the interaction has moved.
  @_Concurrency.MainActor @preconcurrency @objc weak public private(set) var view: UIView?
  /// The object that names elements; not retained.
  @_Concurrency.MainActor @preconcurrency weak public private(set) var delegate: Delegate?
  /// The interaction is about to move to a view; its view is not yet that view.
  @_Concurrency.MainActor @preconcurrency @objc public func willMove(to view: UIView?) {}
  /// The interaction moved to a view, or off its view for nil.
  @_Concurrency.MainActor @preconcurrency @objc public func didMove(to view: UIView?) { self.view = view }
  /// An interaction with the delegate.
  @_Concurrency.MainActor @preconcurrency public init(delegate: Delegate) {
    self.delegate = delegate
    super.init()
  }
  /// Whether the user is writing in an element; never here.
  @_Concurrency.MainActor @preconcurrency public var isHandlingWriting: Swift.Bool {
    get { false }
  }
}
/// Names and focuses the elements an indirect scribble interaction writes in.
@available(iOS 14.0, *)
public protocol UIIndirectScribbleInteractionDelegate : ObjectiveC.NSObjectProtocol {
  /// What names an element.
  associatedtype ElementIdentifier : Swift.Hashable = Swift.String
  /// Gives the elements in a rectangle of the view.
  func indirectScribbleInteraction(_ interaction: any UIInteraction, requestElementsIn rect: CoreFoundation.CGRect, completion: @escaping ([Self.ElementIdentifier]) -> Swift.Void)
  /// Gives the elements in a rectangle of the view, awaited.
  @available(iOS 15.0, *)
  @_Concurrency.MainActor func indirectScribbleInteraction(_ interaction: any UIInteraction, requestElementsIn rect: CoreFoundation.CGRect) async -> [Self.ElementIdentifier]
  /// Whether the element's input holds focus.
  func indirectScribbleInteraction(_ interaction: any UIInteraction, isElementFocused elementIdentifier: Self.ElementIdentifier) -> Swift.Bool
  /// The element's frame in the view.
  func indirectScribbleInteraction(_ interaction: any UIInteraction, frameForElement elementIdentifier: Self.ElementIdentifier) -> CoreFoundation.CGRect
  /// Focuses the element's input and gives it.
  func indirectScribbleInteraction(_ interaction: any UIInteraction, focusElementIfNeeded elementIdentifier: Self.ElementIdentifier, referencePoint focusReferencePoint: CoreFoundation.CGPoint, completion: @escaping ((any UIResponder & UITextInput)?) -> Swift.Void)
  /// Focuses the element's input and gives it, awaited.
  @available(iOS 15.0, *)
  @_Concurrency.MainActor func indirectScribbleInteraction(_ interaction: any UIInteraction, focusElementIfNeeded elementIdentifier: Self.ElementIdentifier, referencePoint focusReferencePoint: CoreFoundation.CGPoint) async -> (any UIResponder & UITextInput)?
  /// Whether focusing the element waits until writing pauses.
  func indirectScribbleInteraction(_ interaction: any UIInteraction, shouldDelayFocusForElement elementIdentifier: Self.ElementIdentifier) -> Swift.Bool
  /// Writing is about to begin in the element.
  func indirectScribbleInteraction(_ interaction: any UIInteraction, willBeginWritingInElement elementIdentifier: Self.ElementIdentifier)
  /// Writing in the element finished.
  func indirectScribbleInteraction(_ interaction: any UIInteraction, didFinishWritingInElement elementIdentifier: Self.ElementIdentifier)
}
@available(iOS 14.0, *)
extension UIKit.UIIndirectScribbleInteractionDelegate {
  /// Nothing is done as writing begins.
  public func indirectScribbleInteraction(_ interaction: any UIInteraction, willBeginWritingInElement elementIdentifier: Self.ElementIdentifier) {}
  /// Nothing is done as writing finishes.
  public func indirectScribbleInteraction(_ interaction: any UIInteraction, didFinishWritingInElement elementIdentifier: Self.ElementIdentifier) {}
  /// Focus does not wait for writing to pause.
  public func indirectScribbleInteraction(_ interaction: any UIInteraction, shouldDelayFocusForElement elementIdentifier: Self.ElementIdentifier) -> Swift.Bool { false }
}
@available(iOS 15.0, *)
extension UIKit.UIIndirectScribbleInteractionDelegate {
  /// Asks the completion handler form and waits for its answer.
  @_Concurrency.MainActor public func indirectScribbleInteraction(_ interaction: any UIInteraction, requestElementsIn rect: CoreFoundation.CGRect) async -> [Self.ElementIdentifier] {
    await withCheckedContinuation { continuation in
      indirectScribbleInteraction(interaction, requestElementsIn: rect) { continuation.resume(returning: $0) }
    }
  }
  /// Asks the completion handler form and waits for its answer.
  @_Concurrency.MainActor public func indirectScribbleInteraction(_ interaction: any UIInteraction, focusElementIfNeeded elementIdentifier: Self.ElementIdentifier, referencePoint focusReferencePoint: CoreFoundation.CGPoint) async -> (any UIResponder & UITextInput)? {
    await withCheckedContinuation { continuation in
      indirectScribbleInteraction(interaction, focusElementIfNeeded: elementIdentifier, referencePoint: focusReferencePoint) { continuation.resume(returning: $0) }
    }
  }
}
