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
@available(iOS 17.0, *)
@available(tvOS, unavailable)
extension UITextItem {
  /// What a text item is.
  public enum Content {
    /// A link to the URL.
    case link(Foundation.URL)
    /// An attachment in the text.
    case textAttachment(NSTextAttachment)
    /// A run of text tagged with the identifier.
    case tag(Swift.String)
  }
  /// What the item is, by its content type: its link, attachment or tag.
  @_Concurrency.MainActor @preconcurrency public var content: UITextItem.Content {
    get {
      switch __contentType {
      case .link: return .link(__link!)
      case .textAttachment: return .textAttachment(__textAttachment!)
      case .tag: return .tag(__tagIdentifier!)
      @unknown default: fatalError("Unknown text item content type \(__contentType.rawValue)")
      }
    }
  }
}
@available(iOS 17.0, *)
@available(tvOS, unavailable)
extension UITextItem.MenuConfiguration {
  /// The preview shown with a text item's menu.
  public enum Preview {
    /// The preview the text view chooses.
    case `default`
    /// A preview showing the view.
    case view(UIView)
  }
  /// A configuration of the menu with the preview, or with none when nil.
  @_Concurrency.MainActor @preconcurrency convenience public init(preview: UITextItem.MenuConfiguration.Preview? = .default, menu: UIMenu) {
    let shown: __UITextItemMenuPreview?
    switch preview {
    case .default?: shown = __UITextItemMenuPreview.default()
    case .view(let view)?: shown = __UITextItemMenuPreview(view: view)
    case nil: shown = nil
    }
    self.init(preview: shown, menu: menu)
  }
}
