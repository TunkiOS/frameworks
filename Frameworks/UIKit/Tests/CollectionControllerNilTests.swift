import Foundation
import UIKit

// A collection view controller given a nil collection view after its view loads. Observed by a
// black-box program against the system UIKit on Mac Catalyst 27.0; Mac Catalyst wraps the
// collection view in a view of its own, so the view is compared with itself, not with the
// collection view.

private final class NilControllerSource: NSObject, UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { 0 }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        UICollectionViewCell(frame: .zero)
    }
}

private final class CountingCollectionController: UICollectionViewController {
    var loadViewCalls = 0
    var viewDidLoadCalls = 0
    override func loadView() {
        loadViewCalls += 1
        super.loadView()
    }
    override func viewDidLoad() {
        viewDidLoadCalls += 1
        super.viewDidLoad()
    }
}

func runCollectionControllerNilTests() {
    let controller = UICollectionViewController(collectionViewLayout: UICollectionViewFlowLayout())
    let view = controller.view!
    let first = controller.collectionView!
    controller.collectionView = nil
    check(controller.collectionView == nil, "a nil collection view stays nil")
    check(controller.isViewLoaded && controller.view === view, "a nil collection view leaves the view in place")
    check(first.dataSource == nil && first.delegate == nil, "the old collection view drops the controller")

    let source = NilControllerSource()
    let second = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
    second.dataSource = source
    controller.collectionView = second
    check(controller.collectionView === second, "a collection view set after nil is kept")
    check(second.dataSource === source && second.delegate === controller,
          "a set collection view keeps its own data source and takes the controller as delegate")
    controller.collectionView = nil
    check(second.dataSource === source && second.delegate == nil, "only the controller is dropped from the old collection view")

    // A collection view set straight over the current one: the first drops the controller, the
    // second takes it only where it has nothing of its own.
    let replaced = UICollectionViewController(collectionViewLayout: UICollectionViewFlowLayout())
    let original = replaced.collectionView!
    check(original.dataSource === replaced && original.delegate === replaced, "a loaded collection view has the controller")
    let replacement = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
    replacement.delegate = source
    replaced.collectionView = replacement
    check(replaced.collectionView === replacement, "a collection view set over another is kept")
    check(original.dataSource == nil && original.delegate == nil, "a replaced collection view drops the controller")
    check(replacement.dataSource === replaced && replacement.delegate === source,
          "a replacing collection view takes the controller as data source and keeps its own delegate")
    replaced.collectionView = replacement
    check(replacement.dataSource === replaced && replacement.delegate === source,
          "setting the same collection view again changes nothing")

    // Before the view loads, a collection view becomes the loaded view; loadView and viewDidLoad
    // are not called, then or when the view is read.
    let unloaded = CountingCollectionController(collectionViewLayout: UICollectionViewFlowLayout())
    let third = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
    unloaded.collectionView = third
    check(unloaded.isViewLoaded, "setting a collection view before loading leaves the view loaded")
    check(unloaded.loadViewCalls == 0 && unloaded.viewDidLoadCalls == 0,
          "setting a collection view before loading calls neither loadView nor viewDidLoad")
    check(unloaded.collectionView === third, "a collection view set before loading is kept")
    check(third.dataSource === unloaded && third.delegate === unloaded, "a collection view with no data source takes the controller")
    _ = unloaded.view
    unloaded.loadViewIfNeeded()
    check(unloaded.loadViewCalls == 0 && unloaded.viewDidLoadCalls == 0,
          "reading the view after a collection view was set does not load again")
    check(unloaded.collectionView === third, "the collection view set before loading survives reading the view")

    // A counting controller left alone loads once.
    let counted = CountingCollectionController(collectionViewLayout: UICollectionViewFlowLayout())
    _ = counted.view
    check(counted.loadViewCalls == 1 && counted.viewDidLoadCalls == 1, "reading the view loads it once")

    // Nil set before the view loads does nothing; the view loads with a collection view later.
    let early = UICollectionViewController(collectionViewLayout: UICollectionViewFlowLayout())
    early.collectionView = nil
    check(!early.isViewLoaded, "nil set before loading does not load the view")
    check(early.collectionView != nil && early.isViewLoaded, "the view loads with a collection view after nil was set early")
}
