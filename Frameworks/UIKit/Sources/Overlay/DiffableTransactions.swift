import Foundation

// What a diffable data source hands its reordering handlers: the snapshots
// before and after a change, and, per Apple's documentation, the difference
// between their items, as a whole and for each section.

@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
@preconcurrency public struct NSDiffableDataSourceSectionTransaction<SectionIdentifierType, ItemIdentifierType> : @unchecked Swift.Sendable where SectionIdentifierType : Swift.Hashable, SectionIdentifierType : Swift.Sendable, ItemIdentifierType : Swift.Hashable, ItemIdentifierType : Swift.Sendable {
  internal let _sectionIdentifier: SectionIdentifierType
  internal let _initialSnapshot: UIKit.NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>
  internal let _finalSnapshot: UIKit.NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>
  /// A transaction of a section, its difference worked out from the
  /// snapshots' items.
  internal init(sectionIdentifier: SectionIdentifierType, initialSnapshot: UIKit.NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>, finalSnapshot: UIKit.NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>) {
    _sectionIdentifier = sectionIdentifier
    _initialSnapshot = initialSnapshot
    _finalSnapshot = finalSnapshot
  }
  /// The section that changed.
  public var sectionIdentifier: SectionIdentifierType {
    get { _sectionIdentifier }
  }
  /// The section's items before the change.
  public var initialSnapshot: UIKit.NSDiffableDataSourceSectionSnapshot<ItemIdentifierType> {
    get { _initialSnapshot }
  }
  /// The section's items after the change.
  public var finalSnapshot: UIKit.NSDiffableDataSourceSectionSnapshot<ItemIdentifierType> {
    get { _finalSnapshot }
  }
  /// The insertions and removals that take the section's items from before to after.
  public var difference: Swift.CollectionDifference<ItemIdentifierType> {
    get { _finalSnapshot.items.difference(from: _initialSnapshot.items) }
  }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
@preconcurrency public struct NSDiffableDataSourceTransaction<SectionIdentifierType, ItemIdentifierType> : @unchecked Swift.Sendable where SectionIdentifierType : Swift.Hashable, SectionIdentifierType : Swift.Sendable, ItemIdentifierType : Swift.Hashable, ItemIdentifierType : Swift.Sendable {
  internal let _initialSnapshot: UIKit.NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>
  internal let _finalSnapshot: UIKit.NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>
  internal let _sectionTransactions: [UIKit.NSDiffableDataSourceSectionTransaction<SectionIdentifierType, ItemIdentifierType>]
  /// A transaction between two snapshots, with its part in each section that changed.
  internal init(initialSnapshot: UIKit.NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>, finalSnapshot: UIKit.NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>, sectionTransactions: [UIKit.NSDiffableDataSourceSectionTransaction<SectionIdentifierType, ItemIdentifierType>]) {
    _sectionTransactions = sectionTransactions
    _initialSnapshot = initialSnapshot
    _finalSnapshot = finalSnapshot
  }
  /// The items before the change.
  public var initialSnapshot: UIKit.NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType> {
    get { _initialSnapshot }
  }
  /// The items after the change.
  public var finalSnapshot: UIKit.NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType> {
    get { _finalSnapshot }
  }
  /// The insertions and removals that take all the items from before to after.
  public var difference: Swift.CollectionDifference<ItemIdentifierType> {
    get { _finalSnapshot.itemIdentifiers.difference(from: _initialSnapshot.itemIdentifiers) }
  }
  /// A transaction for each section whose items changed, in the final snapshot's order.
  public var sectionTransactions: [UIKit.NSDiffableDataSourceSectionTransaction<SectionIdentifierType, ItemIdentifierType>] {
    get { _sectionTransactions }
  }
}
