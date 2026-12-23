import Foundation

// The older names of the compositional layout's repeating groups.

@available(watchOS, unavailable)
extension NSCollectionLayoutGroup {
  /// A row of a number of copies of one item, an older name.
  @available(iOS, introduced: 16.0, deprecated: 16.0, renamed: "horizontal(layoutSize:repeatingSubitem:count:)")
  @_Concurrency.MainActor @preconcurrency public class func horizontalGroup(with size: NSCollectionLayoutSize, repeatingSubitem subitem: NSCollectionLayoutItem, count: Swift.Int) -> NSCollectionLayoutGroup {
    horizontal(layoutSize: size, repeatingSubitem: subitem, count: count)
  }
  /// A column of a number of copies of one item, an older name.
  @available(iOS, introduced: 16.0, deprecated: 16.0, renamed: "vertical(layoutSize:repeatingSubitem:count:)")
  @_Concurrency.MainActor @preconcurrency public class func verticalGroup(with size: NSCollectionLayoutSize, repeatingSubitem subitem: NSCollectionLayoutItem, count: Swift.Int) -> NSCollectionLayoutGroup {
    vertical(layoutSize: size, repeatingSubitem: subitem, count: count)
  }
}
