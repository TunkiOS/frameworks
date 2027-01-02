import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension __UIListSeparatorConfiguration {
    @nonobjc final var topVisibility = __UIListSeparatorVisibility.automatic
    @nonobjc final var bottomVisibility = __UIListSeparatorVisibility.automatic
    @nonobjc final var topInsets = __UIListSeparatorAutomaticInsets
    @nonobjc final var bottomInsets = __UIListSeparatorAutomaticInsets
    @nonobjc final var separatorColor: UIColor? = .separator
    @nonobjc final var selectionColor: UIColor? = .separator
    @nonobjc final var effect: UIVisualEffect?

    /// Separators as a list of any appearance shows them: shown as the list decides, with automatic
    /// insets, in the separator color, as observed on Mac Catalyst 27.0.
    @objc(initWithListAppearance:) init(listAppearance: __UICollectionLayoutListAppearance) {
        super.init()
    }

    /// The visibilities, and the bottom insets at the leading and trailing edges.
    /// QUIRK: the top insets are left out and there is no colon after the class; observed on Mac Catalyst 27.0, pinned by
    /// runMadeConfigurationTests.
    @objc public override var description: String {
        func name(_ visibility: __UIListSeparatorVisibility) -> String {
            visibility == .visible ? "visible" : visibility == .hidden ? "hidden" : "auto"
        }
        func name(_ inset: CGFloat) -> String { inset == .greatestFiniteMagnitude ? "auto" : String(format: "%g", Double(inset)) }
        return "<UIListSeparatorConfiguration \(addressText(self)) visibility: "
            + "{top: \(name(topVisibility)), bottom: \(name(bottomVisibility))}, "
            + "bottom insets: {l: \(name(bottomInsets.leading)), t: \(name(bottomInsets.trailing))}>"
    }

    /// Separators with insets of 0 and no colors of their own.
    /// QUIRK: the insets are not the automatic ones; observed on Mac Catalyst 27.0, pinned by runMadeConfigurationTests.
    /// The system's colors are then nil, though declared as never nil; here they read as the separator color.
    @objc override init() {
        super.init()
        topInsets = NSDirectionalEdgeInsets()
        bottomInsets = NSDirectionalEdgeInsets()
        separatorColor = nil
        selectionColor = nil
    }

    /// Reads what `encode(with:)` writes.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        topVisibility = __UIListSeparatorVisibility(rawValue: coder.decodeInteger(forKey: "topSepVisibility")) ?? .automatic
        bottomVisibility = __UIListSeparatorVisibility(rawValue: coder.decodeInteger(forKey: "bottomSepVisibility")) ?? .automatic
        if coder.containsValue(forKey: "topSepInsets") { topInsets = coder.decodeDirectionalEdgeInsets(forKey: "topSepInsets") }
        if coder.containsValue(forKey: "insets") { bottomInsets = coder.decodeDirectionalEdgeInsets(forKey: "insets") }
        separatorColor = coder.decodeObject(of: UIColor.self, forKey: "color")
        selectionColor = coder.decodeObject(of: UIColor.self, forKey: "multiSelectColor")
        effect = coder.decodeObject(of: UIVisualEffect.self, forKey: "visualEffect")
    }

    /// Writes every value, under the system's keys.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(topVisibility.rawValue, forKey: "topSepVisibility")
        coder.encode(bottomVisibility.rawValue, forKey: "bottomSepVisibility")
        coder.encode(topInsets, forKey: "topSepInsets")
        coder.encode(bottomInsets, forKey: "insets")
        coder.encode(separatorColor, forKey: "color")
        coder.encode(selectionColor, forKey: "multiSelectColor")
        coder.encode(effect, forKey: "visualEffect")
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
            && other.separatorColor == separatorColor && other.selectionColor == selectionColor && other.effect == effect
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
        get { separatorColor ?? .separator }
        set { separatorColor = newValue }
    }

    /// The separators' color while several rows are selected.
    @objc var multipleSelectionColor: UIColor {
        get { selectionColor ?? .separator }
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

    /// Raises: a list has to have an appearance, which `initWithAppearance:` takes.
    /// QUIRK: NSInvalidArgumentException; observed on Mac Catalyst 27.0, pinned by runMadeRaiseTests.
    @objc override init() {
        raiseForInit("UICollectionLayoutListConfiguration", .invalidArgumentException, use: "initWithAppearance:")
        listAppearance = .plain
        separators = true
        separatorStore = __UIListSeparatorConfiguration(listAppearance: .plain)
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
    /// Makes a section of full-width rows a list, with the appearance's insets and the configuration's
    /// headers and footers.
    @objc(_compatApplyListConfiguration:layoutEnvironment:)
    func _compatApplyListConfiguration(_ configuration: __UICollectionLayoutListConfiguration,
                                       layoutEnvironment: any NSCollectionLayoutEnvironment) {
        let environment = layoutEnvironment as? CompositionalEnvironment
        let appearance = ListSectionMetrics.Appearance(rawValue: configuration.listAppearance.rawValue) ?? .plain
        let hasHeader = configuration.headers != .none
        let hasFooter = configuration.footers == .supplementary
        var metrics = ListSectionMetrics.metrics(appearance, section: environment?.sectionIndex ?? 0,
                                                 sectionCount: environment?.sectionCount ?? 1,
                                                 width: layoutEnvironment.container.contentSize.width,
                                                 hasHeader: hasHeader, hasFooter: hasFooter)
        if appearance == .insetGrouped, let sides = environment?.groupInsets { (metrics.leading, metrics.trailing) = sides }
        // QUIRK: a list measures its sections from the view's sides, and adds what the layout leaves free there to the insets of the
        // appearances that have some; the rows of the others reach the sides. Observed on Mac Catalyst 27.0 with every appearance
        // and choice of insets, pinned by runContentInsetsReferenceTests.
        let kept = metrics.leading > 0 ? layoutEnvironment.container.contentInsets : .zero
        contentInsets = NSDirectionalEdgeInsets(top: metrics.top, leading: metrics.leading + kept.leading, bottom: metrics.bottom,
                                                trailing: metrics.trailing + kept.trailing)
        contentInsetsReference = .none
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
        listConfiguration = configuration
    }
}
