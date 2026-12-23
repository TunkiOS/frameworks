import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UICollectionViewController {
    @nonobjc final let collectionController = CollectionControllerRecord()

    /// Makes a controller whose collection view is placed by a layout.
    @objc(initWithCollectionViewLayout:) init(collectionViewLayout layout: UICollectionViewLayout) {
        collectionController.layout = layout
        super.init(nibName: nil, bundle: nil)
    }

    /// Makes a controller with a flow layout.
    @objc(initWithNibName:bundle:) override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }

    /// Makes a controller with a flow layout; nothing is read from the archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(nibName: nil, bundle: nil)
    }

    /// Makes a controller with a flow layout.
    @objc override init() {
        super.init(nibName: nil, bundle: nil)
    }

    /// The collection view, which is the view; setting nil makes a new one on next use.
    @objc var collectionView: UICollectionView! {
        get { view as? UICollectionView }
        set { view = newValue }
    }

    /// Whether the selection is cleared each time the view is about to appear; YES by default.
    @objc var clearsSelectionOnViewWillAppear: Bool {
        get { collectionController.clearsSelectionOnViewWillAppear }
        set { collectionController.clearsSelectionOnViewWillAppear = newValue }
    }

    /// Whether pushes change the layout of the controller below; NO by default. Kept: navigation does
    /// not read it yet.
    @objc var useLayoutToLayoutNavigationTransitions: Bool {
        get { collectionController.layoutToLayout }
        set { collectionController.layoutToLayout = newValue }
    }

    /// The collection view's layout once it is loaded, the controller's own before.
    @objc var collectionViewLayout: UICollectionViewLayout {
        if isViewLoaded, let collection = view as? UICollectionView { return collection.collectionViewLayout }
        return collectionController.layout
    }

    /// Whether a long press moves items; YES by default, as observed on Mac Catalyst 27.0. Kept: no
    /// gesture is installed yet.
    @objc var installsStandardGestureForInteractiveMovement: Bool {
        get { collectionController.installsMovementGesture }
        set { collectionController.installsMovementGesture = newValue }
    }

    /// Makes a collection view with the controller's layout, the size of the screen, with the
    /// controller as its data source and delegate.
    @objc open override func loadView() {
        let collection = UICollectionView(frame: UIScreen.main.bounds, collectionViewLayout: collectionController.layout)
        collection.dataSource = self
        collection.delegate = self
        view = collection
    }

    /// Loads the items the first time, and clears the selection when asked to.
    @objc(viewWillAppear:) open override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        guard let collection = view as? UICollectionView else { return }
        if !collectionController.loadedData {
            collectionController.loadedData = true
            collection.reloadData()
        } else if collectionController.clearsSelectionOnViewWillAppear {
            for path in collection.indexPathsForSelectedItems ?? [] { collection.deselectItem(at: path, animated: animated) }
        }
    }

    /// No items; subclasses give their own count.
    @objc(collectionView:numberOfItemsInSection:) func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { 0 }

    /// An empty cell; subclasses give their own.
    @objc(collectionView:cellForItemAtIndexPath:)
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        UICollectionViewCell(frame: .zero)
    }
}

/// The state of a collection view controller.
final class CollectionControllerRecord {
    var layout: UICollectionViewLayout = UICollectionViewFlowLayout()
    var clearsSelectionOnViewWillAppear = true
    var layoutToLayout = false
    var installsMovementGesture = true
    var loadedData = false
}
