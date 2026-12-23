// The Swift initializers of the old alert view and action sheet, which take
// their other buttons as a variadic list where Objective-C takes a list
// ended by nil.
import Foundation

@available(iOS, introduced: 2.0, deprecated: 8.3, message: "UIActionSheet is deprecated. Use UIAlertController with a preferredStyle of UIAlertControllerStyleActionSheet instead")
@available(visionOS, unavailable)
extension UIActionSheet {
  /// A sheet with the title, the destructive button, the cancel button and
  /// then the other buttons, in that order.
  ///
  /// QUIRK: the other buttons are added after the cancel button, and the
  /// first of them is not recorded as the first other button (its index
  /// stays -1); observed on Mac Catalyst 27.0, pinned by SwiftOverlayGapTests.
  @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String?, delegate: (any UIActionSheetDelegate)?, cancelButtonTitle: Swift.String?, destructiveButtonTitle: Swift.String?, otherButtonTitles firstButtonTitle: Swift.String, _ moreButtonTitles: Swift.String...) {
    self.init(frame: .zero)
    if let title { self.title = title }
    self.delegate = delegate
    if let destructiveButtonTitle { destructiveButtonIndex = addButton(withTitle: destructiveButtonTitle) }
    if let cancelButtonTitle { cancelButtonIndex = addButton(withTitle: cancelButtonTitle) }
    for other in [firstButtonTitle] + moreButtonTitles { addButton(withTitle: other) }
  }
}

@available(iOS, introduced: 2.0, deprecated: 9.0, message: "UIAlertView is deprecated. Use UIAlertController with a preferredStyle of UIAlertControllerStyleAlert instead")
@available(visionOS, unavailable)
extension UIAlertView {
  /// An alert with the title and message, the cancel button and then the
  /// other buttons, in that order.
  ///
  /// QUIRK: the first of the other buttons is not recorded as the first other
  /// button (its index stays -1); observed on Mac Catalyst 27.0, pinned by
  /// SwiftOverlayGapTests.
  @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String, message: Swift.String, delegate: (any UIAlertViewDelegate)?, cancelButtonTitle: Swift.String?, otherButtonTitles firstButtonTitle: Swift.String, _ moreButtonTitles: Swift.String...) {
    self.init(frame: .zero)
    self.title = title
    self.message = message
    self.delegate = delegate
    if let cancelButtonTitle { cancelButtonIndex = addButton(withTitle: cancelButtonTitle) }
    for other in [firstButtonTitle] + moreButtonTitles { addButton(withTitle: other) }
  }
}
