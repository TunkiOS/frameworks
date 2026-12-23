import Foundation
import UIKit

// Compositional layouts, the subclassing hooks of collection view layouts, interactive movement,
// swipe actions and drop proposals. Values marked as observed were recorded from the system's UIKit
// on Mac Catalyst 27.0, in 320 by 480 point collection views.

private final class CompositionalSource: NSObject, UICollectionViewDataSource {
    var counts: [Int]
    var moves: [String] = []
    init(_ counts: [Int]) { self.counts = counts }
    func numberOfSections(in collectionView: UICollectionView) -> Int { counts.count }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { counts[section] }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        collectionView.dequeueReusableCell(withReuseIdentifier: "c", for: indexPath)
    }
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String,
                        at indexPath: IndexPath) -> UICollectionReusableView {
        collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "s", for: indexPath)
    }
    func collectionView(_ collectionView: UICollectionView, moveItemAt sourceIndexPath: IndexPath, to destinationIndexPath: IndexPath) {
        moves.append("\(sourceIndexPath.item)>\(destinationIndexPath.item)")
    }
}

/// The data sources of the collection views made here, kept as a collection view holds its own weakly.
nonisolated(unsafe) private var keptSources: [CompositionalSource] = []

private func makeCollection(_ layout: UICollectionViewLayout, _ source: CompositionalSource) -> UICollectionView {
    keptSources.append(source)
    let collection = UICollectionView(frame: CGRect(x: 0, y: 0, width: 320, height: 480), collectionViewLayout: layout)
    collection.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "c")
    for kind in ["h", "f"] {
        collection.register(UICollectionReusableView.self, forSupplementaryViewOfKind: kind, withReuseIdentifier: "s")
    }
    collection.dataSource = source
    collection.layoutIfNeeded()
    return collection
}

private func listSection(_ height: CGFloat = 44) -> NSCollectionLayoutSection {
    let size = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1), heightDimension: .absolute(height))
    let item = NSCollectionLayoutItem(layoutSize: size)
    return NSCollectionLayoutSection(group: .horizontal(layoutSize: size, subitems: [item]))
}

private func path(_ section: Int, _ item: Int) -> IndexPath { IndexPath(item: item, section: section) }

func runCollectionsAndTablesTests() {
    runCompositionalDescriptionTests()
    runCompositionalFrameTests()
    runCompositionalProviderTests()
    runCollectionLayoutHookTests()
    runCollectionMovementTests()
    runSwipeActionTests()
    runDropProposalTests()
    runMoreCollectionsAndTablesTests()
}

func runCompositionalDescriptionTests() {
    let fraction = NSCollectionLayoutDimension.fractionalWidth(0.5)
    check(fraction.isFractionalWidth && !fraction.isFractionalHeight && !fraction.isAbsolute && !fraction.isEstimated && fraction.dimension == 0.5,
          "a fractional width dimension")
    let estimate = NSCollectionLayoutDimension.estimated(44)
    check(estimate.isEstimated && !estimate.isAbsolute && estimate.dimension == 44, "an estimated dimension")
    let uniform = NSCollectionLayoutDimension.uniformAcrossSiblings(estimate: 30)
    check(uniform.isUniformAcrossSiblings && uniform.isEstimated, "a uniform dimension is an estimate")
    check(NSCollectionLayoutSpacing.flexible(4).isFlexible && NSCollectionLayoutSpacing.fixed(4).isFixed
          && NSCollectionLayoutSpacing.fixed(4).spacing == 4, "spacings")
    let edges = NSCollectionLayoutEdgeSpacing(leading: .fixed(1), top: nil, trailing: .flexible(2), bottom: nil)
    check(edges.leading?.spacing == 1 && edges.top == nil && edges.trailing?.isFlexible == true, "edge spacing keeps its sides")

    let anchor = NSCollectionLayoutAnchor(edges: [.top, .trailing])
    // Observed: an anchor's offset is zero and absolute by default.
    check(anchor.offset == .zero && anchor.isAbsoluteOffset && !anchor.isFractionalOffset && anchor.edges == [.top, .trailing], "anchor defaults")
    check(NSCollectionLayoutAnchor(edges: .bottom, fractionalOffset: CGPoint(x: 0.5, y: 0)).isFractionalOffset, "a fractional anchor")

    let size = NSCollectionLayoutSize(widthDimension: .absolute(10), heightDimension: .absolute(20))
    let item = NSCollectionLayoutItem(layoutSize: size)
    // Observed: an item's edge spacing is fixed spacing of 0 on every side, and a group's spacing fixed 0.
    check(item.contentInsets == .zero && item.edgeSpacing?.leading?.spacing == 0 && item.edgeSpacing?.bottom?.isFixed == true
          && item.supplementaryItems.isEmpty && item.layoutSize.widthDimension.dimension == 10, "item defaults")
    let group = NSCollectionLayoutGroup.vertical(layoutSize: size, subitems: [item])
    check(group.subitems.count == 1 && group.interItemSpacing?.isFixed == true && group.interItemSpacing?.spacing == 0
          && group.supplementaryItems.isEmpty, "group defaults")

    let header = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: size, elementKind: "h", alignment: .top)
    // Observed: boundary items extend the boundary, are not pinned and are at z 1.
    check(header.extendsBoundary && !header.pinToVisibleBounds && header.zIndex == 1 && header.alignment == .top && header.offset == .zero,
          "boundary item defaults")
    let background = NSCollectionLayoutDecorationItem.background(elementKind: "bg")
    // Observed: a background decoration fills its section and is at z 0.
    check(background.zIndex == 0 && background.layoutSize.widthDimension.isFractionalWidth && background.layoutSize.widthDimension.dimension == 1
          && background.layoutSize.heightDimension.isFractionalHeight, "background decoration defaults")

    let section = listSection()
    // Observed section defaults.
    check(section.interGroupSpacing == 0 && section.contentInsets == .zero && section.contentInsetsReference == .automatic
          && section.supplementaryContentInsetsReference == .automatic && section.orthogonalScrollingBehavior == .none
          && section.boundarySupplementaryItems.isEmpty && section.decorationItems.isEmpty, "section defaults")
    check(section.orthogonalScrollingProperties.bounce == .automatic
          && section.orthogonalScrollingProperties.decelerationRate == .automatic && UICollectionLayoutSectionOrthogonalScrollingProperties.DecelerationRate.automatic.rawValue == -1,
          "orthogonal scrolling defaults")

    let configuration = UICollectionViewCompositionalLayoutConfiguration()
    // Observed: the configuration is vertical with no spacing and measures sections from the safe area.
    check(configuration.scrollDirection == .vertical && configuration.interSectionSpacing == 0
          && configuration.contentInsetsReference == .safeArea && configuration.boundarySupplementaryItems.isEmpty, "configuration defaults")
    let layout = UICollectionViewCompositionalLayout(section: section, configuration: configuration)
    configuration.interSectionSpacing = 9
    check(layout.configuration.interSectionSpacing == 0, "the layout keeps a copy of its configuration")
}

func runCompositionalFrameTests() {
    // Three thirds with 10 points of spacing share 320 points less the spacing: 100 each (observed).
    let third = NSCollectionLayoutItem(layoutSize: NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0 / 3), heightDimension: .fractionalHeight(1)))
    let row = NSCollectionLayoutGroup.horizontal(layoutSize: NSCollectionLayoutSize(widthDimension: .fractionalWidth(1), heightDimension: .absolute(100)),
                                                 subitems: [third])
    row.interItemSpacing = .fixed(10)
    let grid = makeCollection(UICollectionViewCompositionalLayout(section: NSCollectionLayoutSection(group: row)), CompositionalSource([7]))
    let gridLayout = grid.collectionViewLayout
    check((0..<7).map { gridLayout.layoutAttributesForItem(at: path(0, $0))?.frame.minX } == [0, 110, 220, 0, 110, 220, 0], "a grid of thirds")
    check(gridLayout.layoutAttributesForItem(at: path(0, 4))?.frame == CGRect(x: 110, y: 100, width: 100, height: 100), "a grid item's frame")
    check(gridLayout.collectionViewContentSize == CGSize(width: 320, height: 300), "a grid's content size")
    check(grid.contentSize == CGSize(width: 320, height: 300), "the collection view takes the content size")

    // Insets and spacing between groups, with headers and footers (observed).
    let section = listSection()
    section.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 20, bottom: 10, trailing: 20)
    section.boundarySupplementaryItems = [
        NSCollectionLayoutBoundarySupplementaryItem(layoutSize: NSCollectionLayoutSize(widthDimension: .fractionalWidth(1), heightDimension: .absolute(30)),
                                                    elementKind: "h", alignment: .top),
        NSCollectionLayoutBoundarySupplementaryItem(layoutSize: NSCollectionLayoutSize(widthDimension: .fractionalWidth(0.5), heightDimension: .absolute(20)),
                                                    elementKind: "f", alignment: .bottom),
    ]
    let list = makeCollection(UICollectionViewCompositionalLayout(section: section), CompositionalSource([2, 1]))
    let layout = list.collectionViewLayout
    check(layout.layoutAttributesForItem(at: path(0, 0))?.frame == CGRect(x: 20, y: 40, width: 280, height: 44), "a list item below its header")
    check(layout.layoutAttributesForItem(at: path(0, 1))?.frame.minY == 84, "the second list item")
    let header = layout.layoutAttributesForSupplementaryView(ofKind: "h", at: path(0, 0))
    check(header?.frame == CGRect(x: 20, y: 0, width: 280, height: 30) && header?.zIndex == 1, "a header follows the content insets")
    check(layout.layoutAttributesForSupplementaryView(ofKind: "f", at: path(0, 0))?.frame == CGRect(x: 90, y: 138, width: 140, height: 20),
          "a footer is centered")
    check(layout.layoutAttributesForSupplementaryView(ofKind: "h", at: path(1, 0))?.frame.minY == 158, "the second section's header")
    check(layout.collectionViewContentSize.height == 272, "the list's content height")
    let all = layout.layoutAttributesForElements(in: CGRect(x: 0, y: 0, width: 320, height: 480)) ?? []
    check(all.filter { $0.representedElementCategory == .cell }.count == 3 && all.filter { $0.representedElementCategory == .supplementaryView }.count == 4,
          "every element meets the visible rectangle")

    // A pinned header stays in sight while its section is (observed z 1,000,000,001).
    let pinnedSection = listSection()
    let pinned = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: NSCollectionLayoutSize(widthDimension: .fractionalWidth(1), heightDimension: .absolute(30)),
                                                             elementKind: "h", alignment: .top)
    pinned.pinToVisibleBounds = true
    pinnedSection.boundarySupplementaryItems = [pinned]
    let pinnedList = makeCollection(UICollectionViewCompositionalLayout(section: pinnedSection), CompositionalSource([20]))
    check(pinnedList.collectionViewLayout.layoutAttributesForSupplementaryView(ofKind: "h", at: path(0, 0))?.zIndex == 1_000_000_001, "a pinned header's z")
    pinnedList.contentOffset = CGPoint(x: 0, y: 100)
    pinnedList.layoutIfNeeded()
    check(pinnedList.collectionViewLayout.layoutAttributesForSupplementaryView(ofKind: "h", at: path(0, 0))?.frame.minY == 100,
          "a pinned header follows the visible bounds")
}

func runCompositionalProviderTests() {
    var asked: [Int] = []
    var container = CGSize.zero
    let layout = UICollectionViewCompositionalLayout { index, environment in
        asked.append(index)
        container = environment.container.contentSize
        return listSection(index == 0 ? 20 : 30)
    }
    let collection = makeCollection(layout, CompositionalSource([1, 2]))
    check(asked.sorted() == [0, 1], "the provider is asked for each section")
    // Observed: the environment's container is the collection view's size.
    check(container == CGSize(width: 320, height: 480), "the provider's container")
    check(collection.collectionViewLayout.layoutAttributesForItem(at: path(1, 1))?.frame == CGRect(x: 0, y: 50, width: 320, height: 30),
          "each section takes its own description")

    // A horizontal layout lays sections out side by side.
    let configuration = UICollectionViewCompositionalLayoutConfiguration()
    configuration.scrollDirection = .horizontal
    configuration.interSectionSpacing = 10
    let column = NSCollectionLayoutSize(widthDimension: .absolute(100), heightDimension: .fractionalHeight(1))
    let horizontalSection = NSCollectionLayoutSection(group: .vertical(layoutSize: column, subitems: [NSCollectionLayoutItem(layoutSize: column)]))
    let horizontal = makeCollection(UICollectionViewCompositionalLayout(section: horizontalSection, configuration: configuration), CompositionalSource([2, 1]))
    check(horizontal.collectionViewLayout.layoutAttributesForItem(at: path(1, 0))?.frame == CGRect(x: 210, y: 0, width: 100, height: 480),
          "a horizontal layout's second section")
    check(horizontal.collectionViewLayout.collectionViewContentSize == CGSize(width: 310, height: 480), "a horizontal layout's content size")
}

func runCollectionLayoutHookTests() {
    let base = UICollectionViewLayout()
    let index = path(0, 1)
    // Observed defaults of the subclassing hooks.
    check(UICollectionViewLayout.invalidationContextClass == UICollectionViewLayoutInvalidationContext.self
          && UICollectionViewFlowLayout.invalidationContextClass == UICollectionViewFlowLayoutInvalidationContext.self
          && UICollectionViewCompositionalLayout.invalidationContextClass == UICollectionViewLayoutInvalidationContext.self, "invalidation context classes")
    check(base.developmentLayoutDirection == .leftToRight && !base.flipsHorizontallyInOppositeLayoutDirection, "layout direction")
    check(base.initialLayoutAttributesForAppearingItem(at: index) == nil && base.finalLayoutAttributesForDisappearingItem(at: index) == nil
          && base.initialLayoutAttributesForAppearingSupplementaryElement(ofKind: "h", at: index) == nil, "no update animations here")
    check(base.indexPathsToDeleteForSupplementaryView(ofKind: "h").isEmpty && base.indexPathsToInsertForDecorationView(ofKind: "d").isEmpty,
          "no views to insert or delete")

    let context = UICollectionViewLayoutInvalidationContext()
    check(!context.invalidateEverything && !context.invalidateDataSourceCounts && context.invalidatedItemIndexPaths == nil
          && context.invalidatedSupplementaryIndexPaths == nil && context.contentOffsetAdjustment == .zero
          && context.interactiveMovementTarget == .zero, "a new context marks nothing")
    context.invalidateItems(at: [index])
    context.invalidateItems(at: [index, path(0, 2)])
    context.invalidateSupplementaryElements(ofKind: "h", at: [index])
    context.invalidateSupplementaryElements(ofKind: "h", at: [path(1, 0)])
    check(context.invalidatedItemIndexPaths == [index, path(0, 2)], "items are marked once each")
    check(context.invalidatedSupplementaryIndexPaths == ["h": [index, path(1, 0)]], "supplementary views are marked by kind")
    let flowContext = (UICollectionViewFlowLayout.invalidationContextClass as! NSObject.Type).init() as! UICollectionViewFlowLayoutInvalidationContext
    check(flowContext.invalidateFlowLayoutAttributes && flowContext.invalidateFlowLayoutDelegateMetrics, "a flow context's defaults")

    let small = UICollectionViewLayoutAttributes(forCellWith: index)
    small.frame = CGRect(x: 0, y: 0, width: 10, height: 10)
    let tall = UICollectionViewLayoutAttributes(forCellWith: index)
    tall.frame = CGRect(x: 0, y: 0, width: 10, height: 20)
    check(!base.shouldInvalidateLayout(forPreferredLayoutAttributes: tall, withOriginalAttributes: small), "a preferred size changes nothing here")
    let preferred = base.invalidationContext(forPreferredLayoutAttributes: tall, withOriginalAttributes: small)
    check(!preferred.invalidateEverything && preferred.invalidatedItemIndexPaths == nil, "a preferred size's context marks nothing")
    let moving = base.invalidationContext(forInteractivelyMovingItems: [index], withTargetPosition: CGPoint(x: 5, y: 6),
                                          previousIndexPaths: [path(0, 0)], previousPosition: CGPoint(x: 1, y: 2))
    check(moving.targetIndexPathsForInteractivelyMovingItems == [index] && moving.previousIndexPathsForInteractivelyMovingItems == [path(0, 0)]
          && moving.interactiveMovementTarget == CGPoint(x: 5, y: 6), "a moving context")
    let ending = base.invalidationContextForEndingInteractiveMovementOfItems(toFinalIndexPaths: [index], previousIndexPaths: [path(0, 0)],
                                                                             movementCancelled: false)
    check(ending.targetIndexPathsForInteractivelyMovingItems == [index] && ending.interactiveMovementTarget == .zero, "an ending context")
    check(base.targetIndexPath(forInteractivelyMovingItem: index, withPosition: CGPoint(x: 5, y: 5)) == index, "no move keeps the item's place")

    let flow = UICollectionViewFlowLayout()
    flow.itemSize = CGSize(width: 50, height: 50)
    let flowCollection = makeCollection(flow, CompositionalSource([10]))
    let lifted = flow.layoutAttributesForInteractivelyMovingItem(at: index, withTargetPosition: CGPoint(x: 50, y: 60))
    // Observed: the moving item is centered on the point, at z NSIntegerMax.
    check(lifted.frame == CGRect(x: 25, y: 35, width: 50, height: 50) && lifted.zIndex == Int.max && lifted.alpha == 1, "a moving item's attributes")
    let appearing = flow.initialLayoutAttributesForAppearingItem(at: index)
    // Observed: a flow layout's appearing item is at its place, transparent.
    check(appearing?.frame == flow.layoutAttributesForItem(at: index)?.frame && appearing?.alpha == 0, "a flow layout fades items in")
    check(flow.finalLayoutAttributesForDisappearingItem(at: index)?.alpha == 0, "a flow layout fades items out")
    withExtendedLifetime(flowCollection) {}

    let transition = UICollectionViewTransitionLayout(currentLayout: flow, nextLayout: UICollectionViewFlowLayout())
    check(transition.transitionProgress == 0 && transition.currentLayout === flow && transition.value(forAnimatedKey: "x") == 0, "transition defaults")
    transition.updateValue(3, forAnimatedKey: "x")
    // Observed: a transition layout no collection view uses keeps no values.
    check(transition.value(forAnimatedKey: "x") == 0, "a transition layout without a collection view")
}

func runCollectionMovementTests() {
    let flow = UICollectionViewFlowLayout()
    flow.itemSize = CGSize(width: 50, height: 50)
    let source = CompositionalSource([10])
    let collection = makeCollection(flow, source)
    check(collection.presentationIndexPath(forDataSourceIndexPath: path(0, 1)) == path(0, 1)
          && collection.dataSourceIndexPath(forPresentationIndexPath: path(0, 50)) == path(0, 50)
          && collection.presentationSectionIndex(forDataSourceSectionIndex: 3) == 3, "presentation values are the data source's")
    var ran = false
    collection.performUsingPresentationValues { ran = true }
    check(ran, "presentation values run the block")
    check(collection.beginInteractiveMovementForItem(at: path(0, 0)), "a movable item begins moving")
    check(!collection.beginInteractiveMovementForItem(at: path(0, 1)), "one move at a time")
    let target = flow.layoutAttributesForItem(at: path(0, 3))!.center
    collection.updateInteractiveMovementTargetPosition(target)
    collection.endInteractiveMovement()
    check(source.moves == ["0>3"], "the data source hears of the move")

    let plain = UICollectionView(frame: CGRect(x: 0, y: 0, width: 320, height: 480), collectionViewLayout: UICollectionViewFlowLayout())
    final class Fixed: NSObject, UICollectionViewDataSource {
        func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { 3 }
        func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
            collectionView.dequeueReusableCell(withReuseIdentifier: "c", for: indexPath)
        }
    }
    let fixed = Fixed()
    plain.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "c")
    plain.dataSource = fixed
    // Observed: without collectionView:moveItemAtIndexPath:toIndexPath: nothing moves.
    check(!plain.beginInteractiveMovementForItem(at: path(0, 0)), "a data source that does not move items")

    let next = UICollectionViewFlowLayout()
    var result: [Bool] = []
    let transition = collection.startInteractiveTransition(to: next) { completed, finished in result = [completed, finished] }
    check(collection.collectionViewLayout === transition && transition.nextLayout === next, "a transition layout stands between")
    transition.updateValue(3, forAnimatedKey: "x")
    check(transition.value(forAnimatedKey: "x") == 3, "a transition layout in use keeps values")
    collection.finishInteractiveTransition()
    // The system finishes on the next turn of the run loop.
    RunLoop.main.run(until: Date().addingTimeInterval(1))
    check(collection.collectionViewLayout === next && result == [true, true], "finishing takes the new layout")
}

func runSwipeActionTests() {
    var handled = false
    let delete = UIContextualAction(style: .destructive, title: "Delete") { _, _, done in
        handled = true
        done(true)
    }
    // Observed: a destructive action is red and a normal one gray.
    check(delete.backgroundColor == .systemRed && delete.style == .destructive && delete.title == "Delete" && delete.image == nil, "a destructive action")
    let normal = UIContextualAction(style: .normal, title: nil) { _, _, _ in }
    check(normal.backgroundColor == .systemGray3, "a normal action is gray")
    normal.backgroundColor = .blue
    normal.backgroundColor = nil
    check(normal.backgroundColor == .systemGray3, "a nil background takes the default back")
    delete.handler(delete, UIView()) { _ in }
    check(handled, "the handler is kept")
    let configuration = UISwipeActionsConfiguration(actions: [delete, normal])
    // Observed: the first action runs on a full swipe by default.
    check(configuration.actions.count == 2 && configuration.performsFirstActionWithFullSwipe, "a swipe configuration")

    let row = UITableViewRowAction(style: .default, title: "Remove") { _, _ in }
    check(row.backgroundColor == .systemRed && row.title == "Remove", "a default row action is red")
    let copy = row.copy() as! UITableViewRowAction
    check(copy !== row && copy.title == "Remove", "a row action copies")
}

func runDropProposalTests() {
    let proposal = UIDropProposal(operation: .copy)
    // Observed: a proposal is not precise and prefers a full-size preview.
    check(proposal.operation == .copy && !proposal.isPrecise && proposal.prefersFullSizePreview, "drop proposal defaults")
    proposal.isPrecise = true
    let copy = proposal.copy() as! UIDropProposal
    check(copy !== proposal && copy.isPrecise && copy.operation == .copy, "a proposal copies")
    check(UICollectionViewDropProposal(operation: .move).intent == .unspecified, "a collection proposal's intent")
    let into = UICollectionViewDropProposal(operation: .move, intent: .insertIntoDestinationIndexPath)
    check(into.operation == .move && into.intent == .insertIntoDestinationIndexPath, "a collection proposal keeps its intent")
    // Observed: a copy keeps the class, operation and precision, but not the intent.
    let intoCopy = into.copy() as! UICollectionViewDropProposal
    check(intoCopy.operation == .move && intoCopy.intent == .unspecified, "a collection proposal's copy has no intent")
    check(UITableViewDropProposal(operation: .copy).intent == .unspecified, "a table proposal's intent")
    let placeholder = UICollectionViewDropPlaceholder(insertionIndexPath: path(0, 0), reuseIdentifier: "c")
    check(placeholder.cellUpdateHandler == nil && placeholder.previewParametersProvider == nil, "a placeholder has no handlers")
    let rowPlaceholder = UITableViewDropPlaceholder(insertionIndexPath: path(0, 0), reuseIdentifier: "c", rowHeight: 44)
    check(rowPlaceholder.cellUpdateHandler == nil, "a table placeholder has no handlers")
}
