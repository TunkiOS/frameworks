import UIKitPrivate
import Foundation
import CoreGraphics
import QuartzCore

// The description classes of a compositional layout keep their values; the layout turns them into
// UIKitPrivate's model (`CompositionalLayout.swift`) when it is prepared, and reads the frames back.

@objc @implementation
extension NSCollectionLayoutDimension {
    @nonobjc final var kind = 2
    @nonobjc final var value: CGFloat = 0

    /// Gives a new dimension its kind and value.
    @objc(_compatConfigureWithKind:value:) func _compatConfigure(kind: Int, value: CGFloat) {
        self.kind = kind
        self.value = value
    }

    /// Whether the length is a fraction of the container's width.
    @objc var isFractionalWidth: Bool { kind == 0 }
    /// Whether the length is a fraction of the container's height.
    @objc var isFractionalHeight: Bool { kind == 1 }
    /// Whether the length is in points.
    @objc var isAbsolute: Bool { kind == 2 }
    /// Whether the length is an estimate; a uniform one is too.
    @objc var isEstimated: Bool { kind == 3 || kind == 4 }
    /// Whether the length is an estimate siblings share.
    @objc var isUniformAcrossSiblings: Bool { kind == 4 }
    /// The fraction or the points.
    @objc var dimension: CGFloat { value }

    /// The dimension itself: it cannot change.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    @nonobjc final var model: CompositionalDimension {
        switch kind {
        case 0: return .fractionalWidth(value)
        case 1: return .fractionalHeight(value)
        case 3: return .estimated(value)
        case 4: return .uniformAcrossSiblings(value)
        default: return .absolute(value)
        }
    }
}

@objc @implementation
extension NSCollectionLayoutSize {
    @nonobjc final var width: NSCollectionLayoutDimension?
    @nonobjc final var height: NSCollectionLayoutDimension?

    /// Gives a new size its dimensions.
    @objc(_compatConfigureWithWidth:height:) func _compatConfigure(width: NSCollectionLayoutDimension, height: NSCollectionLayoutDimension) {
        self.width = width
        self.height = height
    }

    /// The width.
    @objc var widthDimension: NSCollectionLayoutDimension { width ?? .absolute(0) }
    /// The height.
    @objc var heightDimension: NSCollectionLayoutDimension { height ?? .absolute(0) }

    /// The size itself: it cannot change.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    @nonobjc final var model: CompositionalSize {
        CompositionalSize(width: width?.model ?? .absolute(0), height: height?.model ?? .absolute(0))
    }
}

@objc @implementation
extension NSCollectionLayoutSpacing {
    @nonobjc final var points: CGFloat = 0
    @nonobjc final var flexible = false

    /// Gives a new spacing its points and kind.
    @objc(_compatConfigureWithSpacing:flexible:) func _compatConfigure(spacing: CGFloat, flexible: Bool) {
        points = spacing
        self.flexible = flexible
    }

    /// The points.
    @objc var spacing: CGFloat { points }
    /// Whether the spacing is a least.
    @objc(isFlexibleSpacing) var isFlexible: Bool { flexible }
    /// Whether the spacing is exact.
    @objc(isFixedSpacing) var isFixed: Bool { !flexible }

    /// The spacing itself: it cannot change.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    @nonobjc final var model: CompositionalSpacing { flexible ? .flexible(points) : .fixed(points) }
}

@objc @implementation
extension NSCollectionLayoutEdgeSpacing {
    @nonobjc final var sides: [NSCollectionLayoutSpacing?] = [nil, nil, nil, nil]

    /// Gives new edge spacing its sides.
    @objc(_compatConfigureWithLeading:top:trailing:bottom:)
    func _compatConfigure(leading: NSCollectionLayoutSpacing?, top: NSCollectionLayoutSpacing?, trailing: NSCollectionLayoutSpacing?,
                          bottom: NSCollectionLayoutSpacing?) {
        sides = [leading, top, trailing, bottom]
    }

    /// Before the item along a row.
    @objc var leading: NSCollectionLayoutSpacing? { sides[0] }
    /// Above the item.
    @objc var top: NSCollectionLayoutSpacing? { sides[1] }
    /// After the item along a row.
    @objc var trailing: NSCollectionLayoutSpacing? { sides[2] }
    /// Below the item.
    @objc var bottom: NSCollectionLayoutSpacing? { sides[3] }

    /// The spacing itself: it cannot change.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    @nonobjc final var model: CompositionalEdgeSpacing {
        CompositionalEdgeSpacing(leading: sides[0]?.model, top: sides[1]?.model, trailing: sides[2]?.model, bottom: sides[3]?.model)
    }
}

@objc @implementation
extension NSCollectionLayoutAnchor {
    @nonobjc final var anchorEdges: UInt = 0
    @nonobjc final var anchorOffset = CGPoint.zero
    @nonobjc final var fractional = false

    /// Gives a new anchor its edges and offset.
    @objc(_compatConfigureWithEdges:offset:fractional:) func _compatConfigure(edges: NSDirectionalRectEdge, offset: CGPoint, fractional: Bool) {
        anchorEdges = edges.rawValue
        anchorOffset = offset
        self.fractional = fractional
    }

    /// The edges.
    @objc var edges: NSDirectionalRectEdge { NSDirectionalRectEdge(rawValue: anchorEdges) }
    /// The offset.
    @objc var offset: CGPoint { anchorOffset }
    /// Whether the offset is in points.
    @objc var isAbsoluteOffset: Bool { !fractional }
    /// Whether the offset is a fraction of the fastened view's size.
    @objc var isFractionalOffset: Bool { fractional }

    /// The anchor itself: it cannot change.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    @nonobjc final var model: CompositionalAnchor { CompositionalAnchor(edges: anchorEdges, offset: anchorOffset, fractional: fractional) }
}

@objc @implementation
extension NSCollectionLayoutItem {
    @nonobjc final var size: NSCollectionLayoutSize?
    @nonobjc final var attached: [NSCollectionLayoutSupplementaryItem] = []
    @nonobjc final var storedEdgeSpacing: NSCollectionLayoutEdgeSpacing?

    /// Gives a new item its size and supplementary items.
    @objc(_compatConfigureWithLayoutSize:supplementaryItems:)
    func _compatConfigure(layoutSize: NSCollectionLayoutSize, supplementaryItems: [NSCollectionLayoutSupplementaryItem]) {
        size = layoutSize
        attached = supplementaryItems
    }

    /// The insets of the cell inside the item's space; none by default.
    @objc var contentInsets = NSDirectionalEdgeInsets()

    /// The spacing around the item in its group; fixed spacing of 0 on every side by default, as observed.
    @objc var edgeSpacing: NSCollectionLayoutEdgeSpacing? {
        get { storedEdgeSpacing ?? NSCollectionLayoutEdgeSpacing(leading: .fixed(0), top: .fixed(0), trailing: .fixed(0), bottom: .fixed(0)) }
        set { storedEdgeSpacing = newValue }
    }

    /// The item's size.
    @objc var layoutSize: NSCollectionLayoutSize { size ?? NSCollectionLayoutSize(widthDimension: .absolute(0), heightDimension: .absolute(0)) }

    /// The supplementary views fastened to the item.
    @objc var supplementaryItems: [NSCollectionLayoutSupplementaryItem] { attached }

    /// A copy with the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = (type(of: self) as NSObject.Type).init() as! NSCollectionLayoutItem
        copy.takeItemValues(of: self)
        return copy
    }
}

extension NSCollectionLayoutItem {
    @nonobjc func takeItemValues(of other: NSCollectionLayoutItem) {
        size = other.size
        attached = other.attached
        contentInsets = other.contentInsets
        storedEdgeSpacing = other.storedEdgeSpacing
        if let group = self as? NSCollectionLayoutGroup, let source = other as? NSCollectionLayoutGroup {
            group.groupValues = source.groupValues
            group.storedSpacing = source.storedSpacing
        }
        if let supplementary = self as? NSCollectionLayoutSupplementaryItem, let source = other as? NSCollectionLayoutSupplementaryItem {
            supplementary.supplementaryValues = source.supplementaryValues
            supplementary.zIndex = source.zIndex
        }
        if let boundary = self as? NSCollectionLayoutBoundarySupplementaryItem, let source = other as? NSCollectionLayoutBoundarySupplementaryItem {
            boundary.boundaryValues = source.boundaryValues
            boundary.extendsBoundary = source.extendsBoundary
            boundary.pinToVisibleBounds = source.pinToVisibleBounds
        }
        if let decoration = self as? NSCollectionLayoutDecorationItem, let source = other as? NSCollectionLayoutDecorationItem {
            decoration.decorationKind = source.decorationKind
            decoration.zIndex = source.zIndex
        }
    }

    @nonobjc var insetsModel: CompositionalInsets {
        CompositionalInsets(top: contentInsets.top, leading: contentInsets.leading, bottom: contentInsets.bottom, trailing: contentInsets.trailing)
    }

    /// The item's part of a layout model; a custom group's block is called with an environment for
    /// its container.
    @nonobjc func node(environment: CompositionalEnvironment) -> CompositionalNode {
        let supplementaries = attached.map(\.supplementaryModel)
        guard let group = self as? NSCollectionLayoutGroup else {
            return CompositionalNode(arrangement: .item, size: layoutSize.model, contentInsets: insetsModel, edgeSpacing: storedEdgeSpacing?.model,
                                     supplementaries: supplementaries)
        }
        let values = group.groupValues
        let arrangement: CompositionalNode.Arrangement
        switch values.arrangement {
        case 1: arrangement = .vertical
        case 2:
            let provider = values.provider
            arrangement = .custom({ size in
                guard let provider else { return [] }
                let made = provider(environment.with(containerSize: size))
                return made.map { CompositionalCustomFrame(frame: $0.frame, zIndex: $0.zIndex) }
            })
        default: arrangement = .horizontal
        }
        return CompositionalNode(arrangement: arrangement, size: layoutSize.model, contentInsets: insetsModel, edgeSpacing: storedEdgeSpacing?.model,
                                 supplementaries: group.supplementaryItems.map(\.supplementaryModel),
                                 subitems: values.subitems.map { $0.node(environment: environment) },
                                 equalCount: values.countKind == 1 ? values.count : nil, repeatCount: values.countKind == 2 ? values.count : nil,
                                 interItemSpacing: group.storedSpacing?.model)
    }
}

/// What a group was made with.
struct GroupValues {
    var arrangement = 0
    var subitems: [NSCollectionLayoutItem] = []
    var count = 0
    var countKind = 0
    var provider: NSCollectionLayoutGroupCustomItemProvider?
}

@objc @implementation
extension NSCollectionLayoutGroup {
    @nonobjc final var groupValues = GroupValues()
    @nonobjc final var groupSupplementaries: [NSCollectionLayoutSupplementaryItem]?
    @nonobjc final var storedSpacing: NSCollectionLayoutSpacing?

    /// Gives a new group its arrangement, children and count.
    @objc(_compatConfigureWithArrangement:subitems:count:countKind:itemProvider:)
    func _compatConfigure(arrangement: Int, subitems: [NSCollectionLayoutItem], count: Int, countKind: Int,
                          itemProvider: NSCollectionLayoutGroupCustomItemProvider?) {
        groupValues = GroupValues(arrangement: arrangement, subitems: subitems, count: count, countKind: countKind, provider: itemProvider)
    }

    /// The supplementary views fastened to the group.
    @objc open override var supplementaryItems: [NSCollectionLayoutSupplementaryItem] {
        get { groupSupplementaries ?? super.supplementaryItems }
        set { groupSupplementaries = newValue }
    }

    /// The space between the group's children; fixed spacing of 0 by default, as observed.
    @objc var interItemSpacing: NSCollectionLayoutSpacing? {
        get { storedSpacing ?? .fixed(0) }
        set { storedSpacing = newValue }
    }

    /// The group's children.
    @objc var subitems: [NSCollectionLayoutItem] { groupValues.subitems }

    /// A text picture of the group: its kind, size and children, one to a line.
    @objc func visualDescription() -> String {
        func line(_ item: NSCollectionLayoutItem, depth: Int) -> [String] {
            let pad = String(repeating: "  ", count: depth)
            let size = item.layoutSize
            func text(_ d: NSCollectionLayoutDimension) -> String {
                switch d.kind {
                case 0: return "\(d.value)w"
                case 1: return "\(d.value)h"
                case 3: return "~\(d.value)"
                case 4: return "~=\(d.value)"
                default: return "\(d.value)"
                }
            }
            let dimensions = "\(text(size.widthDimension)) x \(text(size.heightDimension))"
            guard let group = item as? NSCollectionLayoutGroup else { return ["\(pad)item \(dimensions)"] }
            let name = ["horizontal", "vertical", "custom"][min(max(group.groupValues.arrangement, 0), 2)]
            return ["\(pad)\(name) group \(dimensions)"] + group.groupValues.subitems.flatMap { line($0, depth: depth + 1) }
        }
        return line(self, depth: 0).joined(separator: "\n")
    }
}

/// A supplementary item's own values.
struct SupplementaryValues {
    var kind = ""
    var containerAnchor: NSCollectionLayoutAnchor?
    var itemAnchor: NSCollectionLayoutAnchor?
}

@objc @implementation
extension NSCollectionLayoutSupplementaryItem {
    @nonobjc final var supplementaryValues = SupplementaryValues()

    /// Gives a new supplementary item its kind and anchors.
    @objc(_compatConfigureWithElementKind:containerAnchor:itemAnchor:)
    func _compatConfigure(elementKind: String, containerAnchor: NSCollectionLayoutAnchor?, itemAnchor: NSCollectionLayoutAnchor?) {
        supplementaryValues = SupplementaryValues(kind: elementKind, containerAnchor: containerAnchor, itemAnchor: itemAnchor)
    }

    /// The view's place among overlapping elements; 1 by default, as observed.
    @objc var zIndex = 1

    /// The view's kind.
    @objc var elementKind: String { supplementaryValues.kind }

    /// The point of the item the view is fastened to.
    @objc var containerAnchor: NSCollectionLayoutAnchor { supplementaryValues.containerAnchor ?? .init(edges: []) }

    /// The point of the view that is fastened.
    @objc var itemAnchor: NSCollectionLayoutAnchor? { supplementaryValues.itemAnchor }
}

extension NSCollectionLayoutSupplementaryItem {
    @nonobjc var supplementaryModel: CompositionalSupplementary {
        CompositionalSupplementary(size: layoutSize.model, kind: elementKind, containerAnchor: containerAnchor.model, itemAnchor: itemAnchor?.model,
                                   zIndex: zIndex)
    }
}

@objc @implementation
extension NSCollectionLayoutBoundarySupplementaryItem {
    @nonobjc final var boundaryValues: (alignment: Int, offset: CGPoint) = (0, .zero)

    /// Gives a new boundary item its alignment and offset.
    @objc(_compatConfigureWithAlignment:offset:) func _compatConfigure(alignment: NSRectAlignment, offset: CGPoint) {
        boundaryValues = (alignment.rawValue, offset)
    }

    /// Whether the view moves the content after it; YES by default.
    @objc var extendsBoundary = true

    /// Whether the view stays in sight while its section is; NO by default.
    @objc var pinToVisibleBounds = false

    /// The edge or corner the view is on.
    @objc var alignment: NSRectAlignment { NSRectAlignment(rawValue: boundaryValues.alignment) ?? .none }

    /// The view's offset from its place.
    @objc var offset: CGPoint { boundaryValues.offset }
}

extension NSCollectionLayoutBoundarySupplementaryItem {
    @nonobjc var boundaryModel: CompositionalBoundary {
        CompositionalBoundary(size: layoutSize.model, kind: elementKind, alignment: boundaryValues.alignment, offset: boundaryValues.offset,
                              extendsBoundary: extendsBoundary, pinToVisibleBounds: pinToVisibleBounds, zIndex: zIndex)
    }
}

@objc @implementation
extension NSCollectionLayoutDecorationItem {
    @nonobjc final var decorationKind = ""

    /// Gives a new decoration item its kind.
    @objc(_compatConfigureWithElementKind:) func _compatConfigure(elementKind: String) {
        decorationKind = elementKind
    }

    /// The view's place among overlapping elements; 0 by default.
    @objc var zIndex = 0

    /// The view's kind.
    @objc var elementKind: String { decorationKind }
}

@objc @implementation
extension NSCollectionLayoutGroupCustomItem {
    @nonobjc final var customFrame = CGRect.zero
    @nonobjc final var customZIndex = 0

    /// Gives a new custom item its frame and depth.
    @objc(_compatConfigureWithFrame:zIndex:) func _compatConfigure(frame: CGRect, zIndex: Int) {
        customFrame = frame
        customZIndex = zIndex
    }

    /// The frame, in the group's space.
    @objc var frame: CGRect { customFrame }
    /// The item's place among overlapping elements.
    @objc var zIndex: Int { customZIndex }

    /// The item itself: it cannot change.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }
}

@objc @implementation
extension UICollectionLayoutSectionOrthogonalScrollingProperties {
    /// How fast the section slows down; automatic by default.
    @objc var decelerationRate: UICollectionLayoutSectionOrthogonalScrollingProperties.DecelerationRate = .automatic

    /// Whether the section bounces; automatic by default.
    @objc var bounce: UICollectionLayoutSectionOrthogonalScrollingProperties.Bounce = .automatic

    /// A copy with the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = UICollectionLayoutSectionOrthogonalScrollingProperties()
        copy.decelerationRate = decelerationRate
        copy.bounce = bounce
        return copy
    }
}

@objc @implementation
extension NSCollectionLayoutSection {
    @nonobjc final var group: NSCollectionLayoutGroup?
    @nonobjc final var scrollingProperties = UICollectionLayoutSectionOrthogonalScrollingProperties()

    /// Gives a new section its group.
    @objc(_compatConfigureWithGroup:) func _compatConfigure(group: NSCollectionLayoutGroup) {
        self.group = group
    }

    /// The insets around the section's groups; none by default.
    @objc var contentInsets = NSDirectionalEdgeInsets()
    /// The space between groups; 0 by default.
    @objc var interGroupSpacing: CGFloat = 0
    /// Which insets the content insets are measured from; automatic by default.
    @objc var contentInsetsReference = UIContentInsetsReference.automatic
    /// Which insets the boundary items are measured from; automatic by default.
    @objc var supplementaryContentInsetsReference = UIContentInsetsReference.automatic
    /// How the section scrolls across the layout's direction; not at all by default.
    @objc var orthogonalScrollingBehavior = UICollectionLayoutSectionOrthogonalScrollingBehavior.none
    /// How the section scrolls when it scrolls across.
    @objc var orthogonalScrollingProperties: UICollectionLayoutSectionOrthogonalScrollingProperties { scrollingProperties }
    /// The section's headers and footers; none by default.
    @objc var boundarySupplementaryItems: [NSCollectionLayoutBoundarySupplementaryItem] = []
    /// A block called with the visible items as the section is laid out.
    @objc var visibleItemsInvalidationHandler: NSCollectionLayoutSectionVisibleItemsInvalidationHandler?
    /// The views behind the section; none by default.
    @objc var decorationItems: [NSCollectionLayoutDecorationItem] = []
    /// Whether the boundary items follow the content insets; YES by default.
    @objc var supplementariesFollowContentInsets = true

    /// A copy with the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = NSCollectionLayoutSection()
        copy.group = group
        copy.contentInsets = contentInsets
        copy.interGroupSpacing = interGroupSpacing
        copy.contentInsetsReference = contentInsetsReference
        copy.supplementaryContentInsetsReference = supplementaryContentInsetsReference
        copy.orthogonalScrollingBehavior = orthogonalScrollingBehavior
        copy.scrollingProperties = scrollingProperties.copy() as! UICollectionLayoutSectionOrthogonalScrollingProperties
        copy.boundarySupplementaryItems = boundarySupplementaryItems
        copy.visibleItemsInvalidationHandler = visibleItemsInvalidationHandler
        copy.decorationItems = decorationItems
        copy.supplementariesFollowContentInsets = supplementariesFollowContentInsets
        return copy
    }
}

extension NSCollectionLayoutSection {
    @nonobjc func model(environment: CompositionalEnvironment) -> CompositionalSection {
        let node = group?.node(environment: environment)
            ?? CompositionalNode(arrangement: .horizontal, size: CompositionalSize(width: .fractionalWidth(1), height: .absolute(0)))
        let insets = CompositionalInsets(top: contentInsets.top, leading: contentInsets.leading, bottom: contentInsets.bottom,
                                         trailing: contentInsets.trailing)
        return CompositionalSection(group: node, contentInsets: insets, interGroupSpacing: interGroupSpacing,
                                    orthogonalScrolling: CompositionalOrthogonalScrolling(rawValue: orthogonalScrollingBehavior.rawValue) ?? .none,
                                    boundaries: boundarySupplementaryItems.map(\.boundaryModel),
                                    decorations: decorationItems.map {
                                        CompositionalDecoration(kind: $0.elementKind, insets: $0.insetsModel, zIndex: $0.zIndex)
                                    },
                                    supplementariesFollowContentInsets: supplementariesFollowContentInsets)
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

/// The section provider's environment and container.
final class CompositionalEnvironment: NSObject, NSCollectionLayoutEnvironment, NSCollectionLayoutContainer {
    let size: CGSize
    let insets: NSDirectionalEdgeInsets
    let traits: UITraitCollection
    /// The section a provider is asked for, and how many there are; list sections read them.
    var sectionIndex = 0
    var sectionCount = 1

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
    var alpha: Double {
        get { Double(attributes.alpha) }
        set { attributes.alpha = CGFloat(newValue) }
    }
    var isHidden: Bool {
        get { attributes.isHidden }
        set { attributes.isHidden = newValue }
    }
    var bounds: CGRect { attributes.bounds }
    var frame: CGRect { attributes.frame }
    var indexPath: IndexPath { attributes.indexPath }
    var name: String { attributes.representedElementKind ?? "UICollectionElementCategoryCell" }
    var representedElementKind: String { attributes.representedElementKind ?? "" }
    var representedElementCategory: UInt { attributes.representedElementCategory.rawValue }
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
    var hasPinnedElements = false
    var environment: CompositionalEnvironment?
    var vertical = true

    func prepare(for collection: UICollectionView?, layout: UICollectionViewCompositionalLayout) {
        guard let collection else {
            solution = CompositionalLayoutSolution()
            descriptions = []
            return
        }
        let bounds = collection.bounds
        let inset = collection.adjustedContentInset
        preparedSize = bounds.size
        vertical = configuration.scrollDirection == .vertical
        let container = vertical ? CGSize(width: bounds.width - inset.left - inset.right, height: bounds.height)
                                 : CGSize(width: bounds.width, height: bounds.height - inset.top - inset.bottom)
        let environment = CompositionalEnvironment(size: bounds.size, insets: NSDirectionalEdgeInsets(), traits: collection._stateTraits)
        self.environment = environment
        let counts = (0..<collection.numberOfSections).map { collection.numberOfItems(inSection: $0) }
        environment.sectionCount = counts.count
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
        solution = CompositionalLayoutSolution(sections: models, counts: counts, container: container,
                                               configuration: CompositionalConfiguration(vertical: vertical,
                                                                                         interSectionSpacing: configuration.interSectionSpacing,
                                                                                         boundaries: configuration.boundarySupplementaryItems.map(\.boundaryModel)),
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
        return makeAttributes(layout, indexPath: IndexPath(path), category: .cell, kind: nil,
                              frame: placed.items[path.row], zIndex: placed.itemZIndex[path.row])
    }

    func boundaryAttributes(_ element: CompositionalElement, section: Int?, layout: UICollectionViewLayout) -> UICollectionViewLayoutAttributes {
        let sectionFrame = section.map { solution.sections[$0].frame }
        let frame = solution.pinnedFrame(of: element, in: sectionFrame, visible: visible(layout), vertical: vertical)
        let indexPath = section.map { IndexPath(indexes: [$0, element.index]) } ?? IndexPath(index: element.index)
        return makeAttributes(layout, indexPath: indexPath, category: .supplementaryView, kind: element.kind, frame: frame, zIndex: element.zIndex)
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
                sectionFound.append(makeAttributes(layout, indexPath: IndexPath(indexes: [section, item]), category: .cell, kind: nil,
                                                   frame: frame, zIndex: placed.itemZIndex[item]))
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
            if section < descriptions.count, let handler = descriptions[section]?.visibleItemsInvalidationHandler, let environment,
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
