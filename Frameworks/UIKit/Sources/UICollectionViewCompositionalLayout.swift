import UIKitPrivate
import Foundation
import CoreGraphics
import QuartzCore

// The description classes of a compositional layout (sizes, items, groups, sections) are
// CollectionViewCore's, which keeps their values. The layout turns them into UIKitPrivate's model
// (`CompositionalLayout.swift`) when it is prepared, through their properties, and reads the frames back.

extension NSCollectionLayoutDimension {
    @nonobjc var model: CompositionalDimension {
        if isFractionalWidth { return .fractionalWidth(dimension) }
        if isFractionalHeight { return .fractionalHeight(dimension) }
        if isUniformAcrossSiblings { return .uniformAcrossSiblings(dimension) }
        if isEstimated { return .estimated(dimension) }
        return .absolute(dimension)
    }
}

extension NSCollectionLayoutSize {
    @nonobjc var model: CompositionalSize { CompositionalSize(width: widthDimension.model, height: heightDimension.model) }
}

extension NSCollectionLayoutSpacing {
    @nonobjc var model: CompositionalSpacing { isFlexible ? .flexible(spacing) : .fixed(spacing) }
}

extension NSCollectionLayoutEdgeSpacing {
    @nonobjc var model: CompositionalEdgeSpacing {
        CompositionalEdgeSpacing(leading: leading?.model, top: top?.model, trailing: trailing?.model, bottom: bottom?.model)
    }
}

extension NSCollectionLayoutAnchor {
    @nonobjc var model: CompositionalAnchor { CompositionalAnchor(edges: edges.rawValue, offset: offset, fractional: isFractionalOffset) }
}

extension NSCollectionLayoutItem {
    @nonobjc var insetsModel: CompositionalInsets {
        CompositionalInsets(top: contentInsets.top, leading: contentInsets.leading, bottom: contentInsets.bottom, trailing: contentInsets.trailing)
    }

    /// The item's part of a layout model; a custom group's block is called with an environment for
    /// its container.
    @nonobjc func node(environment: CompositionalEnvironment) -> CompositionalNode {
        let supplementaries = supplementaryItems.map(\.supplementaryModel)
        guard let group = self as? NSCollectionLayoutGroup else {
            return CompositionalNode(arrangement: .item, size: layoutSize.model, contentInsets: insetsModel, edgeSpacing: edgeSpacing?.model,
                                     supplementaries: supplementaries)
        }
        let arrangement: CompositionalNode.Arrangement
        switch group._compatArrangement {
        case 1: arrangement = .vertical
        case 2:
            let provider = group._compatItemProvider
            arrangement = .custom({ size in
                guard let provider else { return [] }
                let made = provider(environment.with(containerSize: size))
                return made.map { CompositionalCustomFrame(frame: $0.frame, zIndex: $0.zIndex) }
            })
        default: arrangement = .horizontal
        }
        let count = group._compatCount, countKind = group._compatCountKind
        return CompositionalNode(arrangement: arrangement, size: layoutSize.model, contentInsets: insetsModel, edgeSpacing: edgeSpacing?.model,
                                 supplementaries: supplementaries,
                                 subitems: group.subitems.map { $0.node(environment: environment) },
                                 equalCount: countKind == 1 ? count : nil, repeatCount: countKind == 2 ? count : nil,
                                 interItemSpacing: group.interItemSpacing?.model)
    }
}

extension NSCollectionLayoutSupplementaryItem {
    /// The view's part of a layout model. A boundary item has no container anchor, which then counts as one on no edge.
    @nonobjc var supplementaryModel: CompositionalSupplementary {
        let container = unsafeBitCast(containerAnchor, to: NSCollectionLayoutAnchor?.self)?.model ?? CompositionalAnchor(edges: 0, offset: .zero, fractional: false)
        return CompositionalSupplementary(size: layoutSize.model, kind: elementKind, containerAnchor: container, itemAnchor: itemAnchor?.model, zIndex: zIndex)
    }
}

extension NSCollectionLayoutBoundarySupplementaryItem {
    @nonobjc var boundaryModel: CompositionalBoundary {
        CompositionalBoundary(size: layoutSize.model, kind: elementKind, alignment: alignment.rawValue, offset: offset, insets: insetsModel,
                              extendsBoundary: extendsBoundary, pinToVisibleBounds: pinToVisibleBounds, zIndex: zIndex)
    }
}

extension NSCollectionLayoutSection {
    @nonobjc func model(environment: CompositionalEnvironment) -> CompositionalSection {
        let node = _compatGroup?.node(environment: environment)
            ?? CompositionalNode(arrangement: .horizontal, size: CompositionalSize(width: .fractionalWidth(1), height: .absolute(0)))
        let insets = CompositionalInsets(top: contentInsets.top, leading: contentInsets.leading, bottom: contentInsets.bottom,
                                         trailing: contentInsets.trailing)
        var made = CompositionalSection(group: node, contentInsets: insets, interGroupSpacing: interGroupSpacing,
                                    orthogonalScrolling: CompositionalOrthogonalScrolling(rawValue: orthogonalScrollingBehavior.rawValue) ?? .none,
                                    boundaries: boundarySupplementaryItems.map(\.boundaryModel),
                                    decorations: decorationItems.map {
                                        CompositionalDecoration(kind: $0.elementKind, insets: $0.insetsModel, zIndex: $0.zIndex)
                                    },
                                    supplementariesFollowContentInsets: supplementariesFollowContentInsets)
        // What a section is measured from is the layout's choice until it makes its own, and its boundary items go by the section's.
        let reference = contentInsetsReference == .automatic ? environment.reference : contentInsetsReference
        let boundaryReference = supplementaryContentInsetsReference == .automatic ? reference : supplementaryContentInsetsReference
        made.margins = environment.margins(reference)
        made.boundaryMargins = environment.margins(boundaryReference)
        if let list = listConfiguration, list.headers != .none {
            let appearance = ListSectionMetrics.Appearance(rawValue: list.listAppearance.rawValue) ?? .plain
            made.spaceBefore = list.topPadding >= 0 ? list.topPadding : ListSectionMetrics.headerTopPadding(appearance)
        }
        return made
    }
}

@objc @implementation
extension UICollectionViewCompositionalLayoutConfiguration {
    /// Which way the layout scrolls; vertical by default.
    @objc var scrollDirection = UICollectionView.ScrollDirection.vertical
    /// The space between sections; 0 by default.
    @objc var interSectionSpacing: CGFloat = 0
    /// Headers and footers of the whole layout; none by default.
    @objc var boundarySupplementaryItems: [NSCollectionLayoutBoundarySupplementaryItem] = []
    /// Which insets sections are measured from; the safe area by default, as observed.
    @objc var contentInsetsReference = UIContentInsetsReference.safeArea

    /// A copy with the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = UICollectionViewCompositionalLayoutConfiguration()
        copy.scrollDirection = scrollDirection
        copy.interSectionSpacing = interSectionSpacing
        copy.boundarySupplementaryItems = boundarySupplementaryItems
        copy.contentInsetsReference = contentInsetsReference
        return copy
    }
}

@objc @implementation
extension UICollectionViewCompositionalLayout {
    @nonobjc final let compositional = CompositionalRecord()

    /// A layout whose every section has one description.
    @objc(initWithSection:) init(section: NSCollectionLayoutSection) {
        compositional.section = section
        super.init()
    }

    /// A layout whose every section has one description, with settings.
    @objc(initWithSection:configuration:) init(section: NSCollectionLayoutSection, configuration: UICollectionViewCompositionalLayoutConfiguration) {
        compositional.section = section
        compositional.configuration = configuration.copy() as! UICollectionViewCompositionalLayoutConfiguration
        super.init()
    }

    /// A layout that asks a block for each section's description.
    @objc(initWithSectionProvider:) init(sectionProvider: @escaping UICollectionViewCompositionalLayoutSectionProvider) {
        compositional.provider = sectionProvider
        super.init()
    }

    /// A layout that asks a block for each section's description, with settings.
    @objc(initWithSectionProvider:configuration:)
    init(sectionProvider: @escaping UICollectionViewCompositionalLayoutSectionProvider, configuration: UICollectionViewCompositionalLayoutConfiguration) {
        compositional.provider = sectionProvider
        compositional.configuration = configuration.copy() as! UICollectionViewCompositionalLayoutConfiguration
        super.init()
    }

    /// A layout with one empty section description.
    @objc override init() {
        super.init()
    }

    /// A layout with one empty section description; nothing is read from the archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    /// The layout's settings, a copy; setting them lays the collection view out again.
    @objc var configuration: UICollectionViewCompositionalLayoutConfiguration {
        get { compositional.configuration.copy() as! UICollectionViewCompositionalLayoutConfiguration }
        set {
            compositional.configuration = newValue.copy() as! UICollectionViewCompositionalLayoutConfiguration
            invalidateLayout()
        }
    }

    /// Asks for each section's description and works out every frame.
    @objc(prepareLayout) open override func prepare() {
        super.prepare()
        compositional.prepare(for: collectionView, layout: self)
    }

    /// The size of everything the layout places.
    @objc open override var collectionViewContentSize: CGSize { compositional.solution.contentSize }

    /// The attributes of the elements that meet a rectangle.
    @objc(layoutAttributesForElementsInRect:)
    open override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        compositional.attributes(in: rect, layout: self)
    }

    /// The attributes of an item's cell.
    @objc(layoutAttributesForItemAtIndexPath:)
    open override func layoutAttributesForItem(at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        compositional.itemAttributes(RowPath(indexPath), layout: self)
    }

    /// The attributes of a supplementary view.
    @objc(layoutAttributesForSupplementaryViewOfKind:atIndexPath:)
    open override func layoutAttributesForSupplementaryView(ofKind elementKind: String, at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        compositional.supplementaryAttributes(kind: elementKind, at: indexPath, layout: self)
    }

    /// The attributes of a decoration view.
    @objc(layoutAttributesForDecorationViewOfKind:atIndexPath:)
    open override func layoutAttributesForDecorationView(ofKind elementKind: String, at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        compositional.decorationAttributes(kind: elementKind, at: indexPath, layout: self)
    }

    /// Whether a new bounds needs the layout worked out again: a change of size does, and a scroll
    /// does while a header is pinned.
    @objc(shouldInvalidateLayoutForBoundsChange:) open override func shouldInvalidateLayout(forBoundsChange newBounds: CGRect) -> Bool {
        newBounds.size != compositional.preparedSize || compositional.hasPinnedElements
    }

    /// Whether a cell's preferred size changes an estimated item's size.
    @objc(shouldInvalidateLayoutForPreferredLayoutAttributes:withOriginalAttributes:)
    open override func shouldInvalidateLayout(forPreferredLayoutAttributes preferredAttributes: UICollectionViewLayoutAttributes,
                                         withOriginalAttributes originalAttributes: UICollectionViewLayoutAttributes) -> Bool {
        compositional.takeMeasurement(preferredAttributes, original: originalAttributes)
    }
}

extension UICollectionView {
    /// What a choice of insets leaves free at the sides across the scrolling direction: left and right, or top and bottom.
    ///
    /// QUIRK: in a view that runs from right to left the two sides are exchanged, while the sections still start at the left;
    /// observed on Mac Catalyst 27.0, pinned by runContentInsetsReferenceTests.
    @nonobjc func layoutMargins(for reference: UIContentInsetsReference, vertical: Bool) -> CompositionalMargins {
        let insets: UIEdgeInsets
        switch reference {
        case .safeArea: insets = safeAreaInsets
        case .layoutMargins: insets = layoutMargins
        case .readableContent: insets = readableInsets
        default: insets = .zero
        }
        guard vertical else { return CompositionalMargins(start: insets.top, end: insets.bottom) }
        return runsRightToLeft ? CompositionalMargins(start: insets.right, end: insets.left) : CompositionalMargins(start: insets.left, end: insets.right)
    }
}

extension UICollectionView {
    /// What every choice of insets leaves free.
    @nonobjc func referenceMargins(vertical: Bool) -> [CompositionalMargins] {
        [UIContentInsetsReference.safeArea, .layoutMargins, .readableContent].map { layoutMargins(for: $0, vertical: vertical) }
    }

    /// Lays everything out again once the safe area or the margins that the layout measures its sections from are others.
    @nonobjc func invalidateForMargins() {
        switch collectionViewLayout {
        case let layout as UICollectionViewCompositionalLayout:
            let record = layout.compositional
            if record.environment != nil, record.preparedMargins != referenceMargins(vertical: record.vertical) { layout.invalidateLayout() }
        case let layout as UICollectionViewFlowLayout:
            if layout.flow.sectionInsetReference != .fromContentInset, layout.flow.margins != layout.referenceMargins(in: self) { layout.invalidateLayout() }
        default: break
        }
    }
}

/// The section provider's environment and container.
final class CompositionalEnvironment: NSObject, NSCollectionLayoutEnvironment, NSCollectionLayoutContainer {
    let size: CGSize
    let insets: NSDirectionalEdgeInsets
    let traits: UITraitCollection
    /// What the layout measures its sections from, and what that leaves free at the sides, for each choice.
    var reference = UIContentInsetsReference.none
    var margins: (UIContentInsetsReference) -> CompositionalMargins = { _ in CompositionalMargins() }
    /// The section a provider is asked for, and how many there are; list sections read them.
    var sectionIndex = 0
    var sectionCount = 1
    /// How far an inset group is from the sides of a collection view, beside the safe area.
    var groupInsets: (leading: CGFloat, trailing: CGFloat)?

    init(size: CGSize, insets: NSDirectionalEdgeInsets, traits: UITraitCollection) {
        self.size = size
        self.insets = insets
        self.traits = traits
    }

    func with(containerSize: CGSize) -> CompositionalEnvironment {
        CompositionalEnvironment(size: containerSize, insets: NSDirectionalEdgeInsets(), traits: traits)
    }

    var container: any NSCollectionLayoutContainer { self }
    var traitCollection: UITraitCollection { traits }
    var contentSize: CGSize { size }
    var effectiveContentSize: CGSize {
        CGSize(width: max(0, size.width - insets.leading - insets.trailing), height: max(0, size.height - insets.top - insets.bottom))
    }
    var contentInsets: NSDirectionalEdgeInsets { insets }
    var effectiveContentInsets: NSDirectionalEdgeInsets { insets }
}

/// A visible item handed to a section's invalidation handler; changes go to the attributes.
final class CompositionalVisibleItem: NSObject, NSCollectionLayoutVisibleItem {
    let attributes: UICollectionViewLayoutAttributes

    init(_ attributes: UICollectionViewLayoutAttributes) {
        self.attributes = attributes
    }

    var transform3D: CATransform3D {
        get { attributes.transform3D }
        set { attributes.transform3D = newValue }
    }
    var transform: CGAffineTransform {
        get { attributes.transform }
        set { attributes.transform = newValue }
    }
    var center: CGPoint {
        get { attributes.center }
        set { attributes.center = newValue }
    }
    var zIndex: Int {
        get { attributes.zIndex }
        set { attributes.zIndex = newValue }
    }
    var alpha: CGFloat {
        get { attributes.alpha }
        set { attributes.alpha = newValue }
    }
    var isHidden: Bool {
        get { attributes.isHidden }
        set { attributes.isHidden = newValue }
    }
    var bounds: CGRect { attributes.bounds }
    var frame: CGRect { attributes.frame }
    var indexPath: IndexPath { attributes.indexPath }
    var name: String { attributes.representedElementKind ?? "UICollectionElementCategoryCell" }
    var representedElementKind: String? { attributes.representedElementKind }
    var representedElementCategory: UICollectionView.ElementCategory { attributes.representedElementCategory }
}

/// What a compositional layout keeps between preparing and answering.
final class CompositionalRecord {
    var section: NSCollectionLayoutSection?
    var provider: UICollectionViewCompositionalLayoutSectionProvider?
    var configuration = UICollectionViewCompositionalLayoutConfiguration()
    var descriptions: [NSCollectionLayoutSection?] = []
    var solution = CompositionalLayoutSolution()
    var measured = CompositionalMeasurements()
    var preparedSize = CGSize.zero
    /// What each choice of insets left free when the sections were laid out.
    var preparedMargins: [CompositionalMargins] = []
    var hasPinnedElements = false
    var environment: CompositionalEnvironment?
    /// Whether elements ahead of the visible ones are asked for, which the sections' handlers are not told of.
    var looksAhead = false
    var vertical = true
    /// Where the text of the lists' rows on show starts, which the lines under them follow.
    var separatorStarts: [RowPath: CGFloat] = [:]
    /// Whether any item or header is estimated.
    var measuresItems: Bool { solution.sections.contains { !$0.estimatedItems.isEmpty || !$0.estimatedBoundaries.isEmpty } }
    /// Whether a list has actions for its rows.
    var hasSwipeActions: Bool {
        descriptions.contains { $0?.listConfiguration.map { $0.leadingProvider != nil || $0.trailingProvider != nil } ?? false }
    }

    func prepare(for collection: UICollectionView?, layout: UICollectionViewCompositionalLayout) {
        guard let collection else {
            solution = CompositionalLayoutSolution()
            descriptions = []
            return
        }
        let bounds = collection.bounds
        if preparedSize.width != bounds.width {
            // Rows of another width are measured again.
            measured = CompositionalMeasurements()
            for view in Array(collection.collection.visibleCells.values) { collection.collection.remeasured.insert(ObjectIdentifier(view)) }
            for view in collection.collection.visibleSupplementaryViews.values { collection.collection.remeasured.insert(ObjectIdentifier(view)) }
        }
        preparedSize = bounds.size
        vertical = configuration.scrollDirection == .vertical
        // QUIRK: sections are as wide as the view whatever its content inset is, and keep to the safe area by themselves; observed
        // on Mac Catalyst 27.0 with insets of the program's and of the safe area's, pinned by runContentInsetsReferenceTests.
        let down = vertical
        let margins = { [unowned collection] (reference: UIContentInsetsReference) in collection.layoutMargins(for: reference, vertical: down) }
        preparedMargins = collection.referenceMargins(vertical: vertical)
        let kept = margins(configuration.contentInsetsReference)
        let insets = vertical ? NSDirectionalEdgeInsets(top: 0, leading: kept.start, bottom: 0, trailing: kept.end)
                              : NSDirectionalEdgeInsets(top: kept.start, leading: 0, bottom: kept.end, trailing: 0)
        let environment = CompositionalEnvironment(size: bounds.size, insets: insets, traits: collection._stateTraits)
        (environment.reference, environment.margins) = (configuration.contentInsetsReference, margins)
        self.environment = environment
        let counts = (0..<collection.numberOfSections).map { collection.numberOfItems(inSection: $0) }
        environment.sectionCount = counts.count
        let sides = collection.widerListMargins
        environment.groupInsets = collection.runsRightToLeft ? (sides.right, sides.left) : (sides.left, sides.right)
        descriptions = counts.indices.map { index in
            if let provider {
                environment.sectionIndex = index
                let made = provider(index, environment)
                if made == nil && counts[index] > 0 {
                    NSException(name: .internalInconsistencyException,
                                reason: "Invalid section definition. Please specify a valid section definition when content is to be rendered for a section. This is a client error.",
                                userInfo: nil).raise()
                }
                return made
            }
            return section
        }
        let models: [CompositionalSection?] = descriptions.map { $0.map { $0.model(environment: environment) } }
        let traits = collection._stateTraits
        let scale = traits.displayScale > 0 ? traits.displayScale : (collection.window?.screen.scale ?? 2)
        var settings = CompositionalConfiguration(vertical: vertical, interSectionSpacing: configuration.interSectionSpacing,
                                                  boundaries: configuration.boundarySupplementaryItems.map(\.boundaryModel))
        settings.mirrorsBoundaries = collection.runsRightToLeft
        solution = CompositionalLayoutSolution(sections: models, counts: counts, container: bounds.size, configuration: settings,
                                               measured: measured, scale: scale)
        hasPinnedElements = solution.globals.contains(where: \.pinned) || solution.sections.contains { $0.boundaries.contains(where: \.pinned) }
    }

    func attributesClass(_ layout: UICollectionViewLayout) -> AnyClass { type(of: layout).layoutAttributesClass }

    func makeAttributes(_ layout: UICollectionViewLayout, indexPath: IndexPath, category: UICollectionView.ElementCategory, kind: String?,
                        frame: CGRect, zIndex: Int) -> UICollectionViewLayoutAttributes {
        let made = UICollectionViewLayoutAttributes.make(attributesClass(layout), indexPath: indexPath, category: category, kind: kind)
        made.frame = frame
        made.zIndex = zIndex
        return made
    }

    func visible(_ layout: UICollectionViewLayout) -> CGRect {
        layout.collectionView?.bounds ?? CGRect(origin: .zero, size: solution.contentSize)
    }

    func itemAttributes(_ path: RowPath, layout: UICollectionViewLayout) -> UICollectionViewLayoutAttributes? {
        guard solution.sections.indices.contains(path.section) else { return nil }
        let placed = solution.sections[path.section]
        guard placed.items.indices.contains(path.row) else { return nil }
        let made = makeAttributes(layout, indexPath: IndexPath(path), category: .cell, kind: nil, frame: placed.items[path.row],
                                  zIndex: placed.itemZIndex[path.row] + (list(path.section) == nil ? 0 : Self.rowZIndex))
        made.attributes.fitsWidth = placed.estimatedWidths.contains(path.row)
        made.attributes.fitsHeight = placed.estimatedHeights.contains(path.row)
        return made
    }

    func boundaryAttributes(_ element: CompositionalElement, section: Int?, layout: UICollectionViewLayout) -> UICollectionViewLayoutAttributes {
        let frame = solution.pinnedFrame(of: element, in: section, visible: visible(layout), vertical: vertical)
        let indexPath = section.map { IndexPath(indexes: [$0, element.index]) } ?? IndexPath(index: element.index)
        let made = makeAttributes(layout, indexPath: indexPath, category: .supplementaryView, kind: element.kind, frame: frame,
                                  zIndex: section.flatMap(list) == nil ? element.zIndex : Self.headerZIndex)
        let items = section.flatMap { descriptions[$0]?.boundarySupplementaryItems } ?? []
        if let size = items.first(where: { $0.elementKind == element.kind })?.layoutSize {
            made.attributes.fitsWidth = size.model.width.isEstimated
            made.attributes.fitsHeight = size.model.height.isEstimated
        }
        return made
    }

    func supplementaryAttributes(kind: String, at indexPath: IndexPath, layout: UICollectionViewLayout) -> UICollectionViewLayoutAttributes? {
        if indexPath.count == 1 {
            guard let element = solution.globals.first(where: { $0.kind == kind && $0.index == indexPath[0] }) else { return nil }
            return boundaryAttributes(element, section: nil, layout: layout)
        }
        guard indexPath.count >= 2, solution.sections.indices.contains(indexPath[0]) else { return nil }
        let placed = solution.sections[indexPath[0]]
        if let element = placed.boundaries.first(where: { $0.kind == kind && $0.index == indexPath[1] }) {
            return boundaryAttributes(element, section: indexPath[0], layout: layout)
        }
        if let element = placed.supplementaries.first(where: { $0.kind == kind && $0.index == indexPath[1] }) {
            return makeAttributes(layout, indexPath: indexPath, category: .supplementaryView, kind: kind, frame: element.frame, zIndex: element.zIndex)
        }
        return nil
    }

    func decorationAttributes(kind: String, at indexPath: IndexPath, layout: UICollectionViewLayout) -> UICollectionViewLayoutAttributes? {
        if kind == Self.topSeparatorKind || kind == Self.bottomSeparatorKind { return separatorAttributes(kind: kind, at: indexPath, layout: layout) }
        if kind == Self.sectionBackgroundKind { return indexPath.count > 0 ? sectionBackgroundAttributes(indexPath[0], layout: layout) : nil }
        guard indexPath.count >= 2, solution.sections.indices.contains(indexPath[0]),
              let element = solution.sections[indexPath[0]].decorations.first(where: { $0.kind == kind && $0.index == indexPath[1] })
        else { return nil }
        return makeAttributes(layout, indexPath: indexPath, category: .decorationView, kind: kind, frame: element.frame, zIndex: element.zIndex)
    }

    func attributes(in rect: CGRect, layout: UICollectionViewLayout) -> [UICollectionViewLayoutAttributes] {
        var found: [UICollectionViewLayoutAttributes] = []
        for element in solution.globals {
            let attributes = boundaryAttributes(element, section: nil, layout: layout)
            if attributes.frame.intersects(rect) { found.append(attributes) }
        }
        for (section, placed) in solution.sections.enumerated() {
            var sectionFound: [UICollectionViewLayoutAttributes] = []
            for (item, frame) in placed.items.enumerated() where frame.intersects(rect) {
                if let made = itemAttributes(RowPath(section: section, row: item), layout: layout) { sectionFound.append(made) }
            }
            for element in placed.supplementaries where element.frame.intersects(rect) {
                sectionFound.append(makeAttributes(layout, indexPath: IndexPath(indexes: [section, element.index]), category: .supplementaryView,
                                                   kind: element.kind, frame: element.frame, zIndex: element.zIndex))
            }
            for element in placed.boundaries {
                let attributes = boundaryAttributes(element, section: section, layout: layout)
                if attributes.frame.intersects(rect) { sectionFound.append(attributes) }
            }
            for element in placed.decorations where element.frame.intersects(rect) {
                sectionFound.append(makeAttributes(layout, indexPath: IndexPath(indexes: [section, element.index]), category: .decorationView,
                                                   kind: element.kind, frame: element.frame, zIndex: element.zIndex))
            }
            sectionFound += listAttributes(in: rect, section: section, layout: layout)
            // A section that scrolls by itself has its handler told where it is shown.
            if !looksAhead, placed.scrollRoom == nil, section < descriptions.count, let handler = descriptions[section]?.visibleItemsInvalidationHandler, let environment,
               !sectionFound.isEmpty {
                handler(sectionFound.map(CompositionalVisibleItem.init), layout.collectionView?.contentOffset ?? .zero, environment)
            }
            found += sectionFound
        }
        return found
    }

    /// Keeps a self-sizing element's measured size; whether it changed the layout.
    func takeMeasurement(_ preferred: UICollectionViewLayoutAttributes, original: UICollectionViewLayoutAttributes) -> Bool {
        let path = original.indexPath
        guard path.count >= 2, solution.sections.indices.contains(path[0]) else { return false }
        let placed = solution.sections[path[0]]
        switch original.representedElementCategory {
        case .cell:
            guard placed.estimatedItems.contains(path[1]), preferred.size != original.size else { return false }
            let key = RowPath(section: path[0], row: path[1])
            guard measured.items[key] != preferred.size else { return false }
            measured.items[key] = preferred.size
            return true
        case .supplementaryView:
            guard let kind = original.representedElementKind, placed.estimatedBoundaries.contains(kind), preferred.size != original.size else { return false }
            let key = CompositionalMeasurements.boundaryKey(section: path[0], kind: kind)
            guard measured.boundaries[key] != preferred.size else { return false }
            measured.boundaries[key] = preferred.size
            return true
        default:
            return false
        }
    }
}
