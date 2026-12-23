// Small value types of UIKit's Swift API: index paths for tables and
// collections, content size ordering, numeric raw-value arithmetic, and the
// thumbnails of file resource values.
import Foundation

@available(iOS 7.0, watchOS 2.0, *)
extension Foundation.IndexPath {
  /// A path to a row of a table section.
  public init(row: Swift.Int, section: Swift.Int) { self.init(indexes: [section, row]) }
  /// A path to an item of a collection view section.
  public init(item: Swift.Int, section: Swift.Int) { self.init(indexes: [section, item]) }
  /// The section: the first of the two indexes.
  public var section: Swift.Int {
    get {
      precondition(count == 2, "Invalid index path for use with UITableView or UICollectionView.")
      return self[0]
    }
    set {
      precondition(count == 2, "Invalid index path for use with UITableView or UICollectionView.")
      self[0] = newValue
    }
  }
  /// The row in the section: the second of the two indexes.
  public var row: Swift.Int {
    get {
      precondition(count == 2, "Invalid index path for use with UITableView or UICollectionView.")
      return self[1]
    }
    set {
      precondition(count == 2, "Invalid index path for use with UITableView or UICollectionView.")
      self[1] = newValue
    }
  }
  /// The item in the section: the second of the two indexes.
  public var item: Swift.Int {
    get {
      precondition(count == 2, "Invalid index path for use with UITableView or UICollectionView.")
      return self[1]
    }
    set {
      precondition(count == 2, "Invalid index path for use with UITableView or UICollectionView.")
      self[1] = newValue
    }
  }
}
@available(iOS 11.0, tvOS 11.0, *)
extension UIContentSizeCategory {
  /// Whether the category is one of the larger accessibility sizes.
  public var isAccessibilityCategory: Swift.Bool {
    get { __UIContentSizeCategoryIsAccessibilityCategory(self) }
  }
  /// Orders categories from smallest to largest.
  public static func < (left: UIContentSizeCategory, right: UIContentSizeCategory) -> Swift.Bool {
    __UIContentSizeCategoryCompareToCategory(left, right) == .orderedAscending
  }
  /// Orders categories from smallest to largest.
  public static func <= (left: UIContentSizeCategory, right: UIContentSizeCategory) -> Swift.Bool {
    __UIContentSizeCategoryCompareToCategory(left, right) != .orderedDescending
  }
  /// Orders categories from smallest to largest.
  public static func > (left: UIContentSizeCategory, right: UIContentSizeCategory) -> Swift.Bool {
    __UIContentSizeCategoryCompareToCategory(left, right) == .orderedDescending
  }
  /// Orders categories from smallest to largest.
  public static func >= (left: UIContentSizeCategory, right: UIContentSizeCategory) -> Swift.Bool {
    __UIContentSizeCategoryCompareToCategory(left, right) != .orderedAscending
  }
}
@available(swift 4)
@available(iOS 7.0, *)
/// A raw-value type that compares and does arithmetic through its raw value.
public protocol _UIKitNumericRawRepresentable : Swift.Comparable, Swift.RawRepresentable where Self.RawValue : Swift.Comparable, Self.RawValue : Swift.Numeric {
}
@available(swift 4)
@available(iOS 7.0, *)
extension UIKit._UIKitNumericRawRepresentable {
  /// Orders values by their raw values.
  public static func < (lhs: Self, rhs: Self) -> Swift.Bool { lhs.rawValue < rhs.rawValue }
  /// The value raised by an amount.
  public static func + (lhs: Self, rhs: Self.RawValue) -> Self { Self(rawValue: lhs.rawValue + rhs)! }
  /// The value raised by an amount.
  public static func + (lhs: Self.RawValue, rhs: Self) -> Self { Self(rawValue: lhs + rhs.rawValue)! }
  /// The value lowered by an amount.
  public static func - (lhs: Self, rhs: Self.RawValue) -> Self { Self(rawValue: lhs.rawValue - rhs)! }
  /// The distance between two values.
  public static func - (lhs: Self, rhs: Self) -> Self.RawValue { lhs.rawValue - rhs.rawValue }
  /// Raises the value by an amount.
  public static func += (lhs: inout Self, rhs: Self.RawValue) { lhs = lhs + rhs }
  /// Lowers the value by an amount.
  public static func -= (lhs: inout Self, rhs: Self.RawValue) { lhs = lhs - rhs }
}
@available(iOS 11.0, *)
extension UIFont.Weight : UIKit._UIKitNumericRawRepresentable {
}
@available(iOS 11.0, *)
extension UIFont.Width : UIKit._UIKitNumericRawRepresentable {
}
@available(iOS 7.0, *)
extension UILayoutPriority : UIKit._UIKitNumericRawRepresentable {
}
@available(iOS 7.0, *)
extension UIWindow.Level : UIKit._UIKitNumericRawRepresentable {
}
extension Foundation.URLResourceValues {
  /// The file's thumbnails, by size, when they were asked for and the file
  /// has them; nil otherwise.
  @available(iOS, introduced: 8.0, deprecated: 15.0, message: "Use the QuickLookThumbnailing framework and extension point instead")
  @available(watchOS, introduced: 2.0, deprecated: 8.0, message: "Use the QuickLookThumbnailing framework and extension point instead")
  @available(visionOS, introduced: 1.0, deprecated: 1.0, message: "Use the QuickLookThumbnailing framework and extension point instead")
  public var thumbnailDictionary: [Foundation.URLThumbnailDictionaryItem : UIImage]? {
    get { allValues[.thumbnailDictionaryKey] as? [Foundation.URLThumbnailDictionaryItem : UIImage] }
  }
}
