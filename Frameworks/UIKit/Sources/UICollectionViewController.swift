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
        collectionController.clearsSelectionOnViewWillAppear = true
        collectionController.installsMovementGesture = true
    }

    /// Makes a controller with no layout: its collection view is to come from the nib, or from the program before the
    /// view is asked for.
    ///
    /// QUIRK: such a controller neither clears the selection nor has the gesture that moves items, where one with a
    /// layout does both; observed on Mac Catalyst 27.0, pinned by runCollectionControllerDefaultTests.
    @objc(initWithNibName:bundle:) override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }

    /// Reads a controller: the two flags, which are on when the archive has none, and a collection view that is its view.
    ///
    /// QUIRK: the keys, and that the collection view read gets no data source or delegate; observed on Mac Catalyst 27.0,
    /// pinned by runCollectionControllerDefaultTests.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        collectionController.collection = viewIfLoaded as? UICollectionView
        func flag(_ key: String) -> Bool { !coder.containsValue(forKey: key) || coder.decodeBool(forKey: key) }
        collectionController.clearsSelectionOnViewWillAppear = flag("UIClearsSelectionOnViewWillAppear")
        collectionController.installsMovementGesture = flag("UIInstallsStandardReorderingGesture")
    }

    /// Writes the flags that are off after a controller's own values.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        if !clearsSelectionOnViewWillAppear { coder.encode(false, forKey: "UIClearsSelectionOnViewWillAppear") }
        if !installsStandardGestureForInteractiveMovement { coder.encode(false, forKey: "UIInstallsStandardReorderingGesture") }
    }

    /// The collection view the controller manages; reading it loads the view first. Setting a
    /// collection view makes it the view and gives it the controller as data source and delegate
    /// where it has none; setting nil leaves the view as it is and answers nil until another is set.
    ///
    /// QUIRK: after the view loads, nil makes the getter answer nil without loading a new collection
    /// view; the view stays loaded and in place, and the old collection view drops the controller as
    /// data source and delegate, keeping any of its own. A collection view set over another, or
    /// after nil, takes the controller only where its data source or delegate is nil. Before the
    /// view loads, nil does nothing, and a collection view becomes the loaded view without `loadView`
    /// or `viewDidLoad` being called, then or later. Observed by a black-box program against the
    /// system UIKit on Mac Catalyst 27.0, pinned by `runCollectionControllerNilTests`. Mac Catalyst
    /// wraps the collection view in a view of its own; here, as iOS documents, the collection view is
    /// the view itself.
    @objc var collectionView: UICollectionView! {
        get {
            loadViewIfNeeded()
            return collectionController.cleared ? nil : collectionController.collection ?? view as? UICollectionView
        }
        set {
            let loaded = isViewLoaded
            if newValue == nil && !loaded { return }
            let shown = loaded && !collectionController.cleared ? viewIfLoaded as? UICollectionView : nil
            if let previous = collectionController.collection ?? shown, previous !== newValue {
                if previous.dataSource === self { previous.dataSource = nil }
                if previous.delegate === self { previous.delegate = nil }
            }
            collectionController.collection = newValue
            collectionController.cleared = newValue == nil
            guard let newValue else { return }
            if newValue.dataSource == nil { newValue.dataSource = self }
            if newValue.delegate == nil { newValue.delegate = self }
            if viewIfLoaded !== newValue { view = newValue }
        }
    }

    /// Whether the selection is cleared each time the view is about to appear; YES for a controller made with a layout.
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

    /// The layout the controller was made with.
    ///
    /// QUIRK: it stays that one when the collection view gets another layout or is replaced; observed on Mac Catalyst 27.0,
    /// pinned by runCollectionControllerDefaultTests. The system's is nil for a controller made without one, though declared
    /// as never nil; here it is then the collection view's, or a layout nothing uses.
    @objc var collectionViewLayout: UICollectionViewLayout {
        if let layout = collectionController.layout { return layout }
        if let shown = viewIfLoaded as? UICollectionView { return shown.collectionViewLayout }
        let unused = collectionController.unused ?? UICollectionViewLayout()
        collectionController.unused = unused
        return unused
    }

    /// Whether a long press moves items; YES for a controller made with a layout. Kept: no gesture is installed yet.
    @objc var installsStandardGestureForInteractiveMovement: Bool {
        get { collectionController.installsMovementGesture }
        set { collectionController.installsMovementGesture = newValue }
    }

    /// Makes a collection view with the controller's layout, the size of the screen, with the
    /// controller as its data source and delegate. A nib's is used when there is one; with neither a nib nor a layout
    /// this raises NSInvalidArgumentException.
    @objc open override func loadView() {
        guard let layout = collectionController.layout else {
            if loadViewFromNib() {
                collectionController.collection = viewIfLoaded as? UICollectionView
                return
            }
            // Asking again raises again.
            state.loading = false
            NSException(name: .invalidArgumentException, reason: "A collection view needs a layout, and this controller was made without one",
                        userInfo: nil).raise()
            return
        }
        // QUIRK: the view has no size until something gives it one, unlike a plain controller's; observed on Mac Catalyst
        // 27.0, pinned by runControllerTableTests.
        let collection = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collection.dataSource = self
        collection.delegate = self
        view = collection
        collectionController.collection = collection
        collectionController.cleared = false
    }

    /// Loads the items the first time, and clears the selection when asked to.
    @objc(viewWillAppear:) open override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        guard let collection = collectionView else { return }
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
    /// The layout given, if any, and what answers for it when there is none.
    var layout: UICollectionViewLayout?
    var unused: UICollectionViewLayout?
    var clearsSelectionOnViewWillAppear = false
    var layoutToLayout = false
    var installsMovementGesture = false
    var loadedData = false
    /// The collection view set or loaded, if any.
    var collection: UICollectionView?
    /// Whether nil was set after the view loaded.
    var cleared = false
}
