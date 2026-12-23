import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension __UIListSeparatorConfiguration {
    @nonobjc final var topVisibility = __UIListSeparatorVisibility.automatic
    @nonobjc final var bottomVisibility = __UIListSeparatorVisibility.automatic
    @nonobjc final var topInsets = __UIListSeparatorAutomaticInsets
    @nonobjc final var bottomInsets = __UIListSeparatorAutomaticInsets
    @nonobjc final var separatorColor: UIColor = .separator
    @nonobjc final var selectionColor: UIColor = .separator
    @nonobjc final var effect: UIVisualEffect?

    /// Separators as a list of any appearance shows them: shown as the list decides, with automatic
    /// insets, in the separator color, as observed on Mac Catalyst 27.0.
    @objc(initWithListAppearance:) init(listAppearance: __UICollectionLayoutListAppearance) {
        super.init()
    }

    /// Reads the visibilities and insets; the colors start as they do in a new configuration.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        topVisibility = __UIListSeparatorVisibility(rawValue: coder.decodeInteger(forKey: "topSeparatorVisibility")) ?? .automatic
        bottomVisibility = __UIListSeparatorVisibility(rawValue: coder.decodeInteger(forKey: "bottomSeparatorVisibility")) ?? .automatic
        if coder.containsValue(forKey: "topSeparatorInsets.top") { topInsets = Self.decodeInsets(coder, "topSeparatorInsets") }
        if coder.containsValue(forKey: "bottomSeparatorInsets.top") { bottomInsets = Self.decodeInsets(coder, "bottomSeparatorInsets") }
    }

    /// Writes the visibilities and insets.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(topVisibility.rawValue, forKey: "topSeparatorVisibility")
        coder.encode(bottomVisibility.rawValue, forKey: "bottomSeparatorVisibility")
        Self.encodeInsets(topInsets, coder, "topSeparatorInsets")
        Self.encodeInsets(bottomInsets, coder, "bottomSeparatorInsets")
    }

    /// Configurations can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// A copy with the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = __UIListSeparatorConfiguration(listAppearance: .plain)
        made.topVisibility = topVisibility
        made.bottomVisibility = bottomVisibility
        made.topInsets = topInsets
        made.bottomInsets = bottomInsets
        made.separatorColor = separatorColor
        made.selectionColor = selectionColor
        made.effect = effect
        return made
    }

    /// Equal when every value is.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? __UIListSeparatorConfiguration else { return false }
        return other.topVisibility == topVisibility && other.bottomVisibility == bottomVisibility
            && Self.same(other.topInsets, topInsets) && Self.same(other.bottomInsets, bottomInsets)
            && other.separatorColor.isEqual(separatorColor) && other.selectionColor.isEqual(selectionColor) && other.effect == effect
    }

    /// A hash that agrees with equality.
    @objc public override var hash: Int { topVisibility.rawValue &* 3 &+ bottomVisibility.rawValue }

    /// Whether the separator above a row is shown.
    @objc var topSeparatorVisibility: __UIListSeparatorVisibility {
        get { topVisibility }
        set { topVisibility = newValue }
    }

    /// Whether the separator below a row is shown.
    @objc var bottomSeparatorVisibility: __UIListSeparatorVisibility {
        get { bottomVisibility }
        set { bottomVisibility = newValue }
    }

    /// The insets of the separator above a row.
    @objc var topSeparatorInsets: NSDirectionalEdgeInsets {
        get { topInsets }
        set { topInsets = newValue }
    }

    /// The insets of the separator below a row.
    @objc var bottomSeparatorInsets: NSDirectionalEdgeInsets {
        get { bottomInsets }
        set { bottomInsets = newValue }
    }

    /// The separators' color.
    @objc var color: UIColor {
        get { separatorColor }
        set { separatorColor = newValue }
    }

    /// The separators' color while several rows are selected.
    @objc var multipleSelectionColor: UIColor {
        get { selectionColor }
        set { selectionColor = newValue }
    }

    /// An effect the separators are drawn with.
    @objc var visualEffect: UIVisualEffect? {
        get { effect }
        set { effect = newValue }
    }
}

extension __UIListSeparatorConfiguration {
    @nonobjc static func same(_ a: NSDirectionalEdgeInsets, _ b: NSDirectionalEdgeInsets) -> Bool {
        a.top == b.top && a.leading == b.leading && a.bottom == b.bottom && a.trailing == b.trailing
    }

    @nonobjc static func encodeInsets(_ insets: NSDirectionalEdgeInsets, _ coder: NSCoder, _ key: String) {
        coder.encode(Double(insets.top), forKey: key + ".top")
        coder.encode(Double(insets.leading), forKey: key + ".leading")
        coder.encode(Double(insets.bottom), forKey: key + ".bottom")
        coder.encode(Double(insets.trailing), forKey: key + ".trailing")
    }

    @nonobjc static func decodeInsets(_ coder: NSCoder, _ key: String) -> NSDirectionalEdgeInsets {
        NSDirectionalEdgeInsets(top: coder.decodeDouble(forKey: key + ".top"), leading: coder.decodeDouble(forKey: key + ".leading"),
                                bottom: coder.decodeDouble(forKey: key + ".bottom"), trailing: coder.decodeDouble(forKey: key + ".trailing"))
    }
}

@objc @implementation
extension __UICollectionLayoutListConfiguration {
    @nonobjc final var listAppearance: __UICollectionLayoutListAppearance
    @nonobjc final var separators: Bool
    @nonobjc final var separatorStore: __UIListSeparatorConfiguration
    @nonobjc final var separatorHandler: __UICollectionLayoutListItemSeparatorHandler?
    @nonobjc final var background: UIColor?
    @nonobjc final var leadingProvider: __UICollectionLayoutListSwipeActionsConfigurationProvider?
    @nonobjc final var trailingProvider: __UICollectionLayoutListSwipeActionsConfigurationProvider?
    @nonobjc final var headers = __UICollectionLayoutListHeaderMode.none
    @nonobjc final var footers = __UICollectionLayoutListFooterMode.none
    @nonobjc final var topPadding: CGFloat = -1
    @nonobjc final var hugging = __UICollectionLayoutListContentHuggingElements()
    /// The radius of the sections' corners; the largest value when none is set, as the
    /// system's configuration stores it on Mac Catalyst 27.0.
    @nonobjc final var cornerRadius = CGFloat.greatestFiniteMagnitude
    @nonobjc final var compactSectionSpacing = false
    @nonobjc final var willBeginSwiping: (() -> Void)?
    @nonobjc final var didEndSwiping: (() -> Void)?

    /// A configuration of an appearance: separators shown except in a sidebar, no headers or
    /// footers, and the appearance's background, as observed on Mac Catalyst 27.0.
    @objc(initWithAppearance:) init(appearance: __UICollectionLayoutListAppearance) {
        listAppearance = appearance
        separators = appearance != .sidebar
        separatorStore = __UIListSeparatorConfiguration(listAppearance: appearance)
        super.init()
    }

    /// A copy with the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = __UICollectionLayoutListConfiguration(appearance: listAppearance)
        made.separators = separators
        made.separatorStore = separatorStore.copy() as! __UIListSeparatorConfiguration
        made.separatorHandler = separatorHandler
        made.background = background
        made.leadingProvider = leadingProvider
        made.trailingProvider = trailingProvider
        made.headers = headers
        made.footers = footers
        made.topPadding = topPadding
        made.hugging = hugging
        made.cornerRadius = cornerRadius
        made.compactSectionSpacing = compactSectionSpacing
        made.willBeginSwiping = willBeginSwiping
        made.didEndSwiping = didEndSwiping
        return made
    }

    /// The look of the list.
    @objc var appearance: __UICollectionLayoutListAppearance { listAppearance }

    /// Whether rows have separators.
    @objc var showsSeparators: Bool {
        get { separators }
        set { separators = newValue }
    }

    /// How the separators look.
    @objc var separatorConfiguration: __UIListSeparatorConfiguration {
        get { separatorStore }
        set { separatorStore = newValue.copy() as! __UIListSeparatorConfiguration }
    }

    /// A block giving each row's separators.
    @objc var itemSeparatorHandler: __UICollectionLayoutListItemSeparatorHandler? {
        get { separatorHandler }
        set { separatorHandler = newValue }
    }

    /// The list's background; nil for the appearance's.
    @objc var backgroundColor: UIColor? {
        get { background }
        set { background = newValue }
    }

    /// A block giving the swipe actions at a row's leading edge.
    @objc var leadingSwipeActionsConfigurationProvider: __UICollectionLayoutListSwipeActionsConfigurationProvider? {
        get { leadingProvider }
        set { leadingProvider = newValue }
    }

    /// A block giving the swipe actions at a row's trailing edge.
    @objc var trailingSwipeActionsConfigurationProvider: __UICollectionLayoutListSwipeActionsConfigurationProvider? {
        get { trailingProvider }
        set { trailingProvider = newValue }
    }

    /// Where section headers come from.
    @objc var headerMode: __UICollectionLayoutListHeaderMode {
        get { headers }
        set { headers = newValue }
    }

    /// Where section footers come from.
    @objc var footerMode: __UICollectionLayoutListFooterMode {
        get { footers }
        set { footers = newValue }
    }

    /// The space above each header; negative for the appearance's.
    @objc var headerTopPadding: CGFloat {
        get { topPadding }
        set { topPadding = newValue }
    }

    /// The parts that size to their content across.
    @objc var contentHuggingElements: __UICollectionLayoutListContentHuggingElements {
        get { hugging }
        set { hugging = newValue }
    }
}

@objc(UICollectionLayoutListSection) @implementation
extension NSCollectionLayoutSection {
    /// Makes the section a list: one full-width row per group, estimated at 44 points and measured
    /// from the cells, with the appearance's insets and the configuration's headers and footers.
    @objc(_compatApplyListConfiguration:layoutEnvironment:)
    func _compatApplyListConfiguration(_ configuration: __UICollectionLayoutListConfiguration,
                                       layoutEnvironment: any NSCollectionLayoutEnvironment) {
        let row = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1), heightDimension: .estimated(44))
        _compatConfigure(group: NSCollectionLayoutGroup.vertical(layoutSize: row, subitems: [NSCollectionLayoutItem(layoutSize: row)]))
        let environment = layoutEnvironment as? CompositionalEnvironment
        let appearance = ListSectionMetrics.Appearance(rawValue: configuration.listAppearance.rawValue) ?? .plain
        let hasHeader = configuration.headers != .none
        let hasFooter = configuration.footers == .supplementary
        let metrics = ListSectionMetrics.metrics(appearance, section: environment?.sectionIndex ?? 0,
                                                 sectionCount: environment?.sectionCount ?? 1,
                                                 width: layoutEnvironment.container.contentSize.width,
                                                 hasHeader: hasHeader, hasFooter: hasFooter)
        contentInsets = NSDirectionalEdgeInsets(top: metrics.top, leading: metrics.leading, bottom: metrics.bottom, trailing: metrics.trailing)
        supplementariesFollowContentInsets = metrics.boundaryItemsFollowInsets
        var boundary: [NSCollectionLayoutBoundarySupplementaryItem] = []
        let size = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1), heightDimension: .estimated(metrics.boundaryEstimate))
        if configuration.headers == .supplementary {
            let header = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: size, elementKind: UICollectionView.elementKindSectionHeader,
                                                                     alignment: .top)
            header.pinToVisibleBounds = metrics.pinsBoundaryItems
            boundary.append(header)
        }
        if hasFooter {
            let footer = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: size, elementKind: UICollectionView.elementKindSectionFooter,
                                                                     alignment: .bottom)
            footer.pinToVisibleBounds = metrics.pinsBoundaryItems
            boundary.append(footer)
        }
        boundarySupplementaryItems = boundary
    }
}
