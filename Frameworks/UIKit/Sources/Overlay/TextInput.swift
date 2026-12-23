import Foundation

@available(iOS 7.0, *)
extension UITextDirection {
  /// The direction of moving through the text's storage, forward or backward, as a text direction.
  public static func storage(_ direction: UITextStorageDirection) -> UITextDirection { UITextDirection(rawValue: direction.rawValue) }
  /// The direction of moving across the laid-out text, as a text direction.
  public static func layout(_ direction: UITextLayoutDirection) -> UITextDirection { UITextDirection(rawValue: direction.rawValue) }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UITextView {
  /// The ranges of the selection. The selection itself runs from the first range's start to the last
  /// range's end; an empty list leaves an insertion point at the selection's end.
  @_Concurrency.MainActor @preconcurrency public var selectedRanges: [Foundation.NSRange] {
    get { __selectedRanges.map(\.rangeValue) }
    set { __selectedRanges = newValue.map { NSValue(range: $0) } }
  }
}
