// The Swift registrations of cells and supplementary views, over the Objective-C registrations
// that `UICollectionViewItemRegistration.swift` implements.
import Foundation

@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UICollectionView {
  #if compiler(>=5.3) && $TildeSendable
  /// A cell class or nib and the block that configures its cells for items.
  public struct CellRegistration<Cell, Item> : ~Swift.Sendable where Cell : UICollectionViewCell {
    /// A block that configures a cell for an item.
    public typealias Handler = (_ cell: Cell, _ indexPath: Foundation.IndexPath, _ itemIdentifier: Item) -> Swift.Void
    let _object: __UICollectionViewCellRegistration
    /// A registration of the cell class.
    public init(handler: @escaping UICollectionView.CellRegistration<Cell, Item>.Handler) {
      _object = __UICollectionViewCellRegistration(cellClass: Cell.self) { cell, indexPath, item in
        handler(cell as! Cell, indexPath, item as! Item)
      }
    }
    /// A registration of a nib holding the cell.
    @available(visionOS, introduced: 1.0, deprecated: 1.0, message: "Loading Interface Builder products will not be supported in a future version of visionOS.")
    public init(cellNib: UINib, handler: @escaping UICollectionView.CellRegistration<Cell, Item>.Handler) {
      _object = __UICollectionViewCellRegistration(cellNib: cellNib) { cell, indexPath, item in
        handler(cell as! Cell, indexPath, item as! Item)
      }
    }
  }
  #else
  /// A cell class or nib and the block that configures its cells for items.
  public struct CellRegistration<Cell, Item> where Cell : UICollectionViewCell {
    /// A block that configures a cell for an item.
    public typealias Handler = (_ cell: Cell, _ indexPath: Foundation.IndexPath, _ itemIdentifier: Item) -> Swift.Void
    let _object: __UICollectionViewCellRegistration
    /// A registration of the cell class.
    public init(handler: @escaping UICollectionView.CellRegistration<Cell, Item>.Handler) {
      _object = __UICollectionViewCellRegistration(cellClass: Cell.self) { cell, indexPath, item in
        handler(cell as! Cell, indexPath, item as! Item)
      }
    }
    /// A registration of a nib holding the cell.
    @available(visionOS, introduced: 1.0, deprecated: 1.0, message: "Loading Interface Builder products will not be supported in a future version of visionOS.")
    public init(cellNib: UINib, handler: @escaping UICollectionView.CellRegistration<Cell, Item>.Handler) {
      _object = __UICollectionViewCellRegistration(cellNib: cellNib) { cell, indexPath, item in
        handler(cell as! Cell, indexPath, item as! Item)
      }
    }
  }
  #endif
  #if compiler(>=5.3) && $TildeSendable
  /// A supplementary view class or nib, its kind and the block that configures its views.
  public struct SupplementaryRegistration<Supplementary> : ~Swift.Sendable where Supplementary : UICollectionReusableView {
    /// A block that configures a supplementary view.
    public typealias Handler = (_ supplementaryView: Supplementary, _ elementKind: Swift.String, _ indexPath: Foundation.IndexPath) -> Swift.Void
    let _object: __UICollectionViewSupplementaryRegistration
    /// A registration of the view class for a kind.
    public init(elementKind: Swift.String, handler: @escaping UICollectionView.SupplementaryRegistration<Supplementary>.Handler) {
      _object = __UICollectionViewSupplementaryRegistration(supplementaryClass: Supplementary.self, elementKind: elementKind) { view, kind, indexPath in
        handler(view as! Supplementary, kind, indexPath)
      }
    }
    /// A registration of a nib holding the view, for a kind.
    @available(visionOS, introduced: 1.0, deprecated: 1.0, message: "Loading Interface Builder products will not be supported in a future version of visionOS.")
    public init(supplementaryNib: UINib, elementKind: Swift.String, handler: @escaping UICollectionView.SupplementaryRegistration<Supplementary>.Handler) {
      _object = __UICollectionViewSupplementaryRegistration(supplementaryNib: supplementaryNib, elementKind: elementKind) { view, kind, indexPath in
        handler(view as! Supplementary, kind, indexPath)
      }
    }
  }
  #else
  /// A supplementary view class or nib, its kind and the block that configures its views.
  public struct SupplementaryRegistration<Supplementary> where Supplementary : UICollectionReusableView {
    /// A block that configures a supplementary view.
    public typealias Handler = (_ supplementaryView: Supplementary, _ elementKind: Swift.String, _ indexPath: Foundation.IndexPath) -> Swift.Void
    let _object: __UICollectionViewSupplementaryRegistration
    /// A registration of the view class for a kind.
    public init(elementKind: Swift.String, handler: @escaping UICollectionView.SupplementaryRegistration<Supplementary>.Handler) {
      _object = __UICollectionViewSupplementaryRegistration(supplementaryClass: Supplementary.self, elementKind: elementKind) { view, kind, indexPath in
        handler(view as! Supplementary, kind, indexPath)
      }
    }
    /// A registration of a nib holding the view, for a kind.
    @available(visionOS, introduced: 1.0, deprecated: 1.0, message: "Loading Interface Builder products will not be supported in a future version of visionOS.")
    public init(supplementaryNib: UINib, elementKind: Swift.String, handler: @escaping UICollectionView.SupplementaryRegistration<Supplementary>.Handler) {
      _object = __UICollectionViewSupplementaryRegistration(supplementaryNib: supplementaryNib, elementKind: elementKind) { view, kind, indexPath in
        handler(view as! Supplementary, kind, indexPath)
      }
    }
  }
  #endif
  /// A cell of the registration configured for an item; a nil item reaches the handler as `NSNull`,
  /// as observed on Mac Catalyst 27.0.
  @_Concurrency.MainActor @preconcurrency public func dequeueConfiguredReusableCell<Cell, Item>(using registration: UICollectionView.CellRegistration<Cell, Item>, for indexPath: Foundation.IndexPath, item: Item?) -> Cell where Cell : UICollectionViewCell {
    dequeueConfiguredReusableCell(with: registration._object, for: indexPath, item: item as Any) as! Cell
  }
  /// A supplementary view of the registration, configured.
  @_Concurrency.MainActor @preconcurrency public func dequeueConfiguredReusableSupplementary<Supplementary>(using registration: UICollectionView.SupplementaryRegistration<Supplementary>, for indexPath: Foundation.IndexPath) -> Supplementary where Supplementary : UICollectionReusableView {
    dequeueConfiguredReusableSupplementaryView(with: registration._object, for: indexPath) as! Supplementary
  }
}
