#if os(macOS)
import AppKitPrivate
import Foundation

// A compositional layout: the parts it is described with
// (NSCollectionLayoutParts.m) are read into the model of AppKitPrivate, which
// works out every frame; each frame's origin and size are rounded to the
// screen's pixels, and the frames are handed out as attributes.

/// What a compositional layout worked out, kept apart because its size is decided in AppKitPrivate.
final class CompositionalBox {
    var frames = CompositionalFrames()
}

/// The space a section or group is laid out in, as the blocks of a layout see it.
final class CompositionalEnvironment: NSObject, NSCollectionLayoutEnvironment, NSCollectionLayoutContainer {
    let size: NSSize
    let insets: NSDirectionalEdgeInsets

    init(size: NSSize, insets: NSDirectionalEdgeInsets = NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)) {
        self.size = size
        self.insets = insets
    }

    var container: NSCollectionLayoutContainer { self }
    var contentSize: NSSize { size }
    var effectiveContentSize: NSSize {
        NSSize(width: size.width - insets.leading - insets.trailing, height: size.height - insets.top - insets.bottom)
    }
    var contentInsets: NSDirectionalEdgeInsets { insets }
    var effectiveContentInsets: NSDirectionalEdgeInsets { insets }
}

@objc @implementation
extension NSCollectionViewCompositionalLayout {
    @nonobjc private final var sectionProvider: NSCollectionViewCompositionalLayoutSectionProvider
    @nonobjc private final var layoutConfiguration: NSCollectionViewCompositionalLayoutConfiguration
    @nonobjc private final let worked = CompositionalBox()

    /// Makes a layout whose sections all look like the one given.
    @objc(initWithSection:) init(section: NSCollectionLayoutSection) {
        sectionProvider = { _, _ in section }
        layoutConfiguration = NSCollectionViewCompositionalLayoutConfiguration()
        super.init()
    }

    /// Makes a layout whose sections all look like the one given, with the settings given.
    @objc(initWithSection:configuration:) init(section: NSCollectionLayoutSection, configuration: NSCollectionViewCompositionalLayoutConfiguration) {
        sectionProvider = { _, _ in section }
        layoutConfiguration = configuration.copy() as! NSCollectionViewCompositionalLayoutConfiguration
        super.init()
    }

    /// Makes a layout that asks the block for each section.
    @objc(initWithSectionProvider:) init(sectionProvider: @escaping NSCollectionViewCompositionalLayoutSectionProvider) {
        self.sectionProvider = sectionProvider
        layoutConfiguration = NSCollectionViewCompositionalLayoutConfiguration()
        super.init()
    }

    /// Makes a layout that asks the block for each section, with the settings given.
    @objc(initWithSectionProvider:configuration:) init(sectionProvider: @escaping NSCollectionViewCompositionalLayoutSectionProvider, configuration: NSCollectionViewCompositionalLayoutConfiguration) {
        self.sectionProvider = sectionProvider
        layoutConfiguration = configuration.copy() as! NSCollectionViewCompositionalLayoutConfiguration
        super.init()
    }

    /// Makes a layout with no sections described; the archive is not read.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        sectionProvider = { _, _ in nil }
        layoutConfiguration = NSCollectionViewCompositionalLayoutConfiguration()
        super.init(coder: coder)
    }

    /// A copy of the settings; setting them lays the content out again.
    @objc var configuration: NSCollectionViewCompositionalLayoutConfiguration {
        get { layoutConfiguration.copy() as! NSCollectionViewCompositionalLayoutConfiguration }
        set {
            layoutConfiguration = newValue.copy() as! NSCollectionViewCompositionalLayoutConfiguration
            invalidateLayout()
        }
    }

    /// Works out every frame for the collection view's sections.
    @objc(prepareLayout) public override func prepare() {
        let container = compositionalContainer
        var model = CompositionalLayoutModel()
        model.horizontal = layoutConfiguration.scrollDirection == .horizontal
        model.interSectionSpacing = Double(layoutConfiguration.interSectionSpacing)
        model.boundaries = layoutConfiguration.boundarySupplementaryItems.map(Self.boundary(_:))
        let environment = CompositionalEnvironment(size: container.size)
        var described: [Int: CompositionalSection] = [:]
        let provider = sectionProvider
        worked.frames = model.layout(counts: sectionCounts, container: container) { index in
            if let section = described[index] { return section }
            let section = provider(index, environment).map(Self.section(_:))
                ?? CompositionalSection(group: CompositionalGroup(item: CompositionalItem(size: CompositionalSize(width: .absolute(0), height: .absolute(0))), kind: .horizontal, subitems: []))
            described[index] = section
            return section
        }
    }

    /// The attributes of every element that overlaps the rectangle.
    @objc(layoutAttributesForElementsInRect:) public override func layoutAttributesForElements(in rect: NSRect) -> [NSCollectionViewLayoutAttributes] {
        var result: [NSCollectionViewLayoutAttributes] = []
        let frames = worked.frames
        for (section, items) in frames.items.enumerated() {
            for index in items.indices {
                if let attributes = layoutAttributesForItem(at: IndexPath(indexes: [section, index])), attributes.frame.intersects(rect) {
                    result.append(attributes)
                }
            }
        }
        for (kind, placed) in frames.supplementaries {
            for path in placed.keys.sorted(by: { $0.lexicographicallyPrecedes($1) }) {
                if let attributes = layoutAttributesForSupplementaryView(ofKind: kind, at: IndexPath(indexes: path)), attributes.frame.intersects(rect) {
                    result.append(attributes)
                }
            }
        }
        for (kind, placed) in frames.decorations {
            for path in placed.keys.sorted(by: { $0.lexicographicallyPrecedes($1) }) {
                if let attributes = layoutAttributesForDecorationView(ofKind: kind, at: IndexPath(indexes: path)), attributes.frame.intersects(rect) {
                    result.append(attributes)
                }
            }
        }
        return result
    }

    /// The attributes of an item.
    @objc(layoutAttributesForItemAtIndexPath:) public override func layoutAttributesForItem(at indexPath: IndexPath) -> NSCollectionViewLayoutAttributes? {
        let frames = worked.frames
        guard indexPath.count == 2, frames.items.indices.contains(indexPath[0]), frames.items[indexPath[0]].indices.contains(indexPath[1]) else { return nil }
        let placed = frames.items[indexPath[0]][indexPath[1]]
        let attributes = attributesClass.makeForItem(with: indexPath)
        attributes.frame = pixelAligned(placed.rect)
        attributes.zIndex = placed.zIndex
        return attributes
    }

    /// The attributes of a header, footer or other supplementary view.
    @objc(layoutAttributesForSupplementaryViewOfKind:atIndexPath:) public override func layoutAttributesForSupplementaryView(ofKind elementKind: NSCollectionView.SupplementaryElementKind, at indexPath: IndexPath) -> NSCollectionViewLayoutAttributes? {
        guard let placed = worked.frames.supplementaries[elementKind]?[Array(indexPath)] else { return nil }
        let attributes = attributesClass.makeForSupplementaryView(ofKind: elementKind, with: indexPath)
        attributes.frame = pixelAligned(placed.rect)
        attributes.zIndex = placed.zIndex
        return attributes
    }

    /// The attributes of a section's background or other decoration.
    @objc(layoutAttributesForDecorationViewOfKind:atIndexPath:) public override func layoutAttributesForDecorationView(ofKind elementKind: NSCollectionView.DecorationElementKind, at indexPath: IndexPath) -> NSCollectionViewLayoutAttributes? {
        guard let placed = worked.frames.decorations[elementKind]?[Array(indexPath)] else { return nil }
        let attributes = attributesClass.makeForDecorationView(ofKind: elementKind, with: indexPath)
        attributes.frame = pixelAligned(placed.rect)
        attributes.zIndex = placed.zIndex
        return attributes
    }

    /// The size of everything laid out.
    @objc public override var collectionViewContentSize: NSSize { worked.frames.contentSize.size }

    /// A new width, or height when scrolling sideways, needs a new layout.
    @objc(shouldInvalidateLayoutForBoundsChange:) public override func shouldInvalidateLayout(forBoundsChange newBounds: NSRect) -> Bool {
        let old = compositionalContainer
        return layoutConfiguration.scrollDirection == .horizontal ? Double(newBounds.height) != old.height : Double(newBounds.width) != old.width
    }
}

extension NSCollectionViewCompositionalLayout {
    /// The class the attributes are made of.
    @nonobjc var attributesClass: NSCollectionViewLayoutAttributes.Type {
        (Swift.type(of: self).layoutAttributesClass as? NSCollectionViewLayoutAttributes.Type) ?? NSCollectionViewLayoutAttributes.self
    }

    /// The space the layout fills.
    @nonobjc var compositionalContainer: LayoutSize { visibleSize }

    /// A rectangle whose origin and size are each rounded to the pixels of the collection view's screen.
    ///
    /// QUIRK: the origin and the size are rounded apart, so neighbouring frames may overlap or leave
    /// a pixel between them; observed on macOS 27.0.1 on a screen of scale 2 through
    /// layoutAttributesForElements(in:), pinned by CollectionLayoutTests.
    @nonobjc func pixelAligned(_ rect: LayoutRect) -> NSRect {
        let scale = Double(collectionView?.window?.backingScaleFactor ?? NSScreen.main?.backingScaleFactor ?? 1)
        func round(_ value: Double) -> Double { (value * scale).rounded() / scale }
        return NSRect(x: round(rect.minX), y: round(rect.minY), width: round(rect.width), height: round(rect.height))
    }

    /// The model of a dimension.
    @nonobjc static func dimension(_ d: NSCollectionLayoutDimension) -> CompositionalDimension {
        let value = Double(d.dimension)
        if d.isFractionalWidth { return .fractionalWidth(value) }
        if d.isFractionalHeight { return .fractionalHeight(value) }
        if d.isEstimated { return .estimated(value) }
        return .absolute(value)
    }

    /// The model of a size.
    @nonobjc static func size(_ s: NSCollectionLayoutSize) -> CompositionalSize {
        CompositionalSize(width: dimension(s.widthDimension), height: dimension(s.heightDimension))
    }

    /// The model of insets.
    @nonobjc static func insets(_ i: NSDirectionalEdgeInsets) -> DirectionalInsets {
        DirectionalInsets(top: Double(i.top), leading: Double(i.leading), bottom: Double(i.bottom), trailing: Double(i.trailing))
    }

    /// The model of spacing.
    @nonobjc static func spacing(_ s: NSCollectionLayoutSpacing?) -> CompositionalSpacing? {
        guard let s else { return nil }
        return s.isFlexible ? .flexible(Double(s.spacing)) : .fixed(Double(s.spacing))
    }

    /// The model of an anchor.
    @nonobjc static func anchor(_ a: NSCollectionLayoutAnchor) -> CompositionalAnchor {
        CompositionalAnchor(edges: DirectionalEdges(rawValue: a.edges.rawValue), offset: (Double(a.offset.x), Double(a.offset.y)), fractional: a.isFractionalOffset)
    }

    /// The model of an item's own settings.
    @nonobjc static func item(_ i: NSCollectionLayoutItem) -> CompositionalItem {
        var item = CompositionalItem(size: size(i.layoutSize))
        item.contentInsets = insets(i.contentInsets)
        if let edges = i.edgeSpacing {
            item.edgeSpacing = [spacing(edges.leading), spacing(edges.top), spacing(edges.trailing), spacing(edges.bottom)]
        }
        item.supplementaries = i.supplementaryItems.map { s in
            CompositionalSupplementary(size: size(s.layoutSize), kind: s.elementKind, containerAnchor: anchor(s.containerAnchor),
                                       itemAnchor: s.itemAnchor.map(anchor(_:)), zIndex: s.zIndex)
        }
        return item
    }

    /// The model of an item or a group.
    @nonobjc static func element(_ i: NSCollectionLayoutItem) -> CompositionalElement {
        guard let g = i as? NSCollectionLayoutGroup else { return .item(item(i)) }
        return .group(group(g))
    }

    /// The model of a group.
    @nonobjc static func group(_ g: NSCollectionLayoutGroup) -> CompositionalGroup {
        let kind = (g.value(forKey: "appKitGroupKind") as? Int) ?? 0
        let count = (g.value(forKey: "appKitGroupCount") as? Int) ?? 0
        var model = CompositionalGroup(item: item(g), kind: kind == 1 ? .vertical : kind == 2 ? .custom : .horizontal,
                                       subitems: g.subitems.map(element(_:)), count: count > 0 ? count : nil,
                                       interItemSpacing: spacing(g.interItemSpacing))
        if kind == 2, let provider = g.value(forKey: "appKitItemProvider") as AnyObject? {
            typealias Provider = @convention(block) (any NSCollectionLayoutEnvironment) -> [NSCollectionLayoutGroupCustomItem]
            let block = unsafeBitCast(provider, to: Provider.self)
            model.customFrames = { size in
                block(CompositionalEnvironment(size: size.size)).map {
                    CompositionalCustomFrame(frame: LayoutRect($0.frame), zIndex: $0.zIndex)
                }
            }
        }
        return model
    }

    /// The model of a header or footer.
    @nonobjc static func boundary(_ b: NSCollectionLayoutBoundarySupplementaryItem) -> CompositionalBoundary {
        CompositionalBoundary(alignment: b.alignment.rawValue, size: size(b.layoutSize), kind: b.elementKind,
                              offset: (Double(b.offset.x), Double(b.offset.y)), extendsBoundary: b.extendsBoundary, zIndex: b.zIndex)
    }

    /// The model of a section.
    @nonobjc static func section(_ s: NSCollectionLayoutSection) -> CompositionalSection {
        let g = s.value(forKey: "appKitGroup") as! NSCollectionLayoutGroup
        var model = CompositionalSection(group: group(g))
        model.contentInsets = insets(s.contentInsets)
        model.interGroupSpacing = Double(s.interGroupSpacing)
        model.orthogonal = s.orthogonalScrollingBehavior != .none
        model.boundaries = s.boundarySupplementaryItems.map(boundary(_:))
        model.supplementariesFollowContentInsets = s.supplementariesFollowContentInsets
        model.decorations = s.decorationItems.map { ($0.elementKind, $0.zIndex, insets($0.contentInsets)) }
        return model
    }
}
#endif
