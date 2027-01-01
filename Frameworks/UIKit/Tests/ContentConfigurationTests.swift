import Foundation
import UIKit

// Content configurations, cells' configurations and content-unavailable views, as observed on
// Mac Catalyst 27.0.

@MainActor func runContentConfigurationTests() {
    runListContentTests()
    runCellConfigurationTests()
    runContentUnavailableTests()
    runRegistrationAndListTests()
    runCellAccessoryTests()
    runObjectiveCBackgroundUpdateTests()
}

@MainActor func runListContentTests() {
    let cell = UIListContentConfiguration.cell()
    check(cell.directionalLayoutMargins == NSDirectionalEdgeInsets(top: 15, leading: 16, bottom: 15, trailing: 8)
          && cell.textProperties.numberOfLines == 0, "a cell's list content margins and lines")
    var content = cell
    content.text = "Title"
    let view = UIListContentView(configuration: content)
    let fitting = view.sizeThatFits(CGSize(width: 320, height: 0)).height
    check(fitting == 52, "the least height of a cell's content on a phone: \(fitting)")
    // As high as its text and its margins.
    view.frame = CGRect(x: 0, y: 0, width: 320, height: 30 + (view.subviews.compactMap { $0 as? UILabel }.first?.intrinsicContentSize.height ?? 0))
    view.layoutIfNeeded()
    // Guides exist only for the parts shown.
    check(view.textLayoutGuide != nil && view.secondaryTextLayoutGuide == nil && view.imageLayoutGuide == nil, "list content guides")
    let label = view.subviews.compactMap { $0 as? UILabel }.first
    check(view.subviews.count == 1 && label?.frame.minX == 16 && label?.frame.minY == 15, "the text sits in the margins")
    check(view.supports(UIListContentConfiguration.header()) && !view.supports(UIContentUnavailableConfiguration.empty()),
          "a list content view shows list content only")
    content.secondaryText = "Detail"
    view.configuration = content
    check(view.secondaryTextLayoutGuide != nil && (view.configuration as? UIListContentConfiguration) == content,
          "a new configuration adds the secondary text")
}

@MainActor func runCellConfigurationTests() {
    let cell = UICollectionViewCell(frame: CGRect(x: 0, y: 0, width: 320, height: 44))
    let original = cell.contentView
    check(cell.contentConfiguration == nil && cell.backgroundConfiguration == nil, "a collection cell starts with no configurations")
    check(cell.automaticallyUpdatesContentConfiguration && cell.automaticallyUpdatesBackgroundConfiguration, "updates are automatic")
    check(cell.defaultBackgroundConfiguration() == .clear(), "a collection cell's default background is clear")
    var content = UIListContentConfiguration.cell()
    content.text = "One"
    cell.contentConfiguration = content
    // The made view takes the content view's place.
    check(cell.contentView is UIListContentView && cell.contentView !== original && original.superview == nil
          && cell.contentView.superview === cell, "a content configuration replaces the content view")
    let made = cell.contentView
    content.text = "Two"
    cell.contentConfiguration = content
    check(cell.contentView === made, "a configuration of the same kind keeps the view")
    cell.contentConfiguration = nil
    check(!(cell.contentView is UIListContentView) && cell.contentView !== original && made.superview == nil,
          "taking the configuration away puts back a plain content view")

    cell.backgroundView = UIView()
    cell.backgroundConfiguration = .listCell()
    check(cell.backgroundView == nil && cell.backgroundConfiguration != nil, "a background configuration takes the view's place")
    cell.backgroundView = UIView()
    check(cell.backgroundConfiguration == nil, "a background view takes the configuration's place")

    var calls: [UICellConfigurationState] = []
    cell.configurationUpdateHandler = { _, state in calls.append(state) }
    check(calls.isEmpty, "setting the handler does not call it")
    cell.isSelected = true
    cell.layoutIfNeeded()
    check(calls.last?.isSelected == true, "the handler runs at layout after a change of state")

    let list = UICollectionViewListCell(frame: .zero)
    check(list.defaultContentConfiguration() == .cell() && list.defaultBackgroundConfiguration() == .listCell()
          && list.backgroundConfiguration != nil, "a list cell's defaults")
    check(list.indentationWidth == 10 && list.indentationLevel == 0 && list.indentsAccessories && list.accessories.isEmpty,
          "a list cell's indentation")
    check(list.separatorLayoutGuide.layoutFrame == CGRect(x: 0, y: -0.5, width: 0, height: 0.5), "the separator guide of an empty cell")

    let table = UITableViewCell(style: .subtitle, reuseIdentifier: nil)
    check(table.defaultContentConfiguration() == .subtitleCell(), "a subtitle cell's default content")
    check(UITableViewCell(style: .default, reuseIdentifier: nil).defaultContentConfiguration() == .cell(), "a default cell's content")
    check(table.defaultBackgroundConfiguration() == .listCell() && table.backgroundConfiguration == nil, "a table cell's backgrounds")
    _ = table.textLabel
    table.contentConfiguration = table.defaultContentConfiguration()
    check(table.contentView is UIListContentView && table.textLabel == nil, "a table cell's labels go with its content view")

    let header = UITableViewHeaderFooterView(reuseIdentifier: nil)
    check(header.defaultContentConfiguration() == .header() && header.defaultBackgroundConfiguration() == .listHeader()
          && header.backgroundConfiguration == nil, "a header's defaults")
}

@MainActor func runContentUnavailableTests() {
    let empty = UIContentUnavailableConfiguration.empty()
    check(empty.image == nil && empty.text == nil && empty.secondaryText == nil, "an empty configuration shows nothing")
    check(empty.textProperties.font.pointSize == 22 && empty.textProperties.color == .label && empty.textProperties.numberOfLines == 0
          && empty.textProperties.lineBreakMode == .byTruncatingTail, "the text's look")
    check(empty.secondaryTextProperties.font.pointSize == 15 && empty.secondaryTextProperties.color == .secondaryLabel,
          "the secondary text's look")
    check(empty.imageProperties.tintColor == .secondaryLabel && empty.imageProperties.cornerRadius == 0
          && empty.imageProperties.maximumSize == .zero, "the image's look")
    check(empty.directionalLayoutMargins == NSDirectionalEdgeInsets(top: 16, leading: 32, bottom: 16, trailing: 32)
          && empty.axesPreservingSuperviewLayoutMargins == .horizontal && empty.alignment == .center, "margins and alignment")
    check(empty.imageToTextPadding == 15 && empty.textToSecondaryTextPadding == 3 && empty.textToButtonPadding == 20
          && empty.buttonToSecondaryButtonPadding == 15, "paddings")
    check(empty.background == .clear() && empty.buttonProperties.isEnabled && empty.buttonProperties.role == .normal
          && empty.buttonProperties.primaryAction == nil, "background and button properties")

    let loading = UIContentUnavailableConfiguration.loading()
    check(loading.text == "Loading…" && loading.textProperties.font.pointSize == 15 && loading.imageToTextPadding == 8
          && loading.textProperties.color == .secondaryLabel, "the loading configuration")
    let search = UIContentUnavailableConfiguration.search()
    // The image is the magnifying glass symbol, where symbol images resolve.
    check((search.image != nil) == (UIImage(systemName: "magnifyingglass") != nil) && search.text == "No Results" && search.secondaryText == "Check the spelling or try a new search.",
          "the search configuration")

    var state = UIContentUnavailableConfigurationState(traitCollection: .current)
    check(state.searchText == nil, "a new state has no search text")
    state.searchText = "x"
    check(search.updated(for: state) == search, "the search configuration does not change with the search text")
    let key = UIConfigurationStateCustomKey("k")
    state[key] = 3
    check(state[key] == AnyHashable(3) && state != UIContentUnavailableConfigurationState(traitCollection: .current), "custom states")

    var copy = empty
    copy.text = "A"
    check(empty.text == nil && copy != empty, "configurations are values")

    let view = UIContentUnavailableView(configuration: loading)
    check(!view.isScrollEnabled && (view.configuration as? UIContentUnavailableConfiguration) == loading, "a new view")
    check(view.supports(UIContentUnavailableConfiguration.empty()) && !view.supports(UIListContentConfiguration.cell()),
          "a content-unavailable view shows its own configurations only")
    view.frame = CGRect(x: 0, y: 0, width: 320, height: 480)
    view.layoutIfNeeded()
    check(view.directionalLayoutMargins == empty.directionalLayoutMargins, "the view takes the configuration's margins")
    let parts = view.subviews.first?.subviews ?? []
    let indicator = parts.first as? UIActivityIndicatorView
    // The indicator and the text below it are centred as one stack: on Mac Catalyst 27.0 the
    // indicator was at (144, 210.5) with a 19-point label at 250.5; the label's height is the font's.
    let label = parts.compactMap { $0 as? UILabel }.first
    let stack = 32 + 8 + (label?.frame.height ?? 0)
    check(indicator?.isAnimating == true && indicator?.frame.size == CGSize(width: 32, height: 32) && indicator?.frame.minX == 144
          && indicator?.frame.minY == ((480 - stack) / 2 * 2).rounded() / 2,
          "the loading indicator \(String(describing: indicator?.frame))")
    check(label?.frame.minY == (indicator?.frame.maxY ?? 0) + 8 && label?.textAlignment == .center && label?.numberOfLines == 0,
          "the loading text")

    var natural = empty
    natural.text = "Left"
    natural.alignment = .natural
    view.configuration = natural
    view.layoutIfNeeded()
    let left = view.subviews.first?.subviews.compactMap { $0 as? UILabel }.first
    let spinning = view.subviews.first?.subviews.contains { $0 is UIActivityIndicatorView && !$0.isHidden } ?? true
    check(left?.frame.minX == 32 && !spinning,
          "a natural alignment starts at the leading margin")
    let bare = UIContentUnavailableView(configuration: .empty())
    check(bare.sizeThatFits(CGSize(width: 320, height: 0)) == CGSize(width: 64, height: 32), "an empty view fits its margins")
}

final class RegistrationSource: NSObject, UICollectionViewDataSource {
    var calls: [String] = []
    var identifiers: [String?] = []
    var sections = 1
    var cells: UICollectionView.CellRegistration<UICollectionViewListCell, String>!
    var headers: UICollectionView.SupplementaryRegistration<UICollectionReusableView>!
    // Registrations are made up front: the system raises when one is first made while a cell is asked for.
    override init() {
        super.init()
        cells = UICollectionView.CellRegistration<UICollectionViewListCell, String> { [unowned self] _, path, item in
            calls.append("\(path.section).\(path.item):\(item)")
        }
        headers = UICollectionView.SupplementaryRegistration<UICollectionReusableView>(
            elementKind: UICollectionView.elementKindSectionHeader) { [unowned self] _, kind, path in
            calls.append("\(kind == UICollectionView.elementKindSectionHeader ? "header" : kind) \(path.section)")
        }
    }
    func numberOfSections(in collectionView: UICollectionView) -> Int { sections }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { 2 }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueConfiguredReusableCell(using: cells, for: indexPath, item: indexPath.item == 0 ? "a" : "b")
        identifiers.append(cell.reuseIdentifier)
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String,
                        at indexPath: IndexPath) -> UICollectionReusableView {
        collectionView.dequeueConfiguredReusableSupplementary(using: headers, for: indexPath)
    }
}

@MainActor func runRegistrationAndListTests() {
    let source = RegistrationSource()
    let flow = UICollectionViewFlowLayout()
    flow.headerReferenceSize = CGSize(width: 10, height: 10)
    let collection = UICollectionView(frame: CGRect(x: 0, y: 0, width: 320, height: 480), collectionViewLayout: flow)
    collection.dataSource = source
    collection.layoutIfNeeded()
    check(source.calls.contains("0.0:a") && source.calls.contains("0.1:b") && source.calls.contains("header 0"),
          "registrations configure their views \(source.calls)")
    check(source.identifiers.count == 2 && source.identifiers[0] != nil && source.identifiers[0] == source.identifiers[1],
          "a registration's cells share a reuse identifier of its own")

    for appearance in [UICollectionLayoutListConfiguration.Appearance.plain, .grouped, .insetGrouped, .sidebar, .sidebarPlain] {
        let list = UICollectionLayoutListConfiguration(appearance: appearance)
        check(list.appearance == appearance && list.showsSeparators == (appearance != .sidebar) && list.backgroundColor == nil
              && list.headerMode == .none && list.footerMode == .none && list.headerTopPadding == nil
              && list.contentHuggingElements.isEmpty && list.itemSeparatorHandler == nil, "list defaults \(appearance)")
        let separators = list.separatorConfiguration
        check(separators.topSeparatorVisibility == .automatic && separators.bottomSeparatorVisibility == .automatic
              && separators.topSeparatorInsets == UIListSeparatorConfiguration.automaticInsets && separators.visualEffect == nil
              && separators == UIListSeparatorConfiguration(listAppearance: appearance), "separator defaults \(appearance)")
    }
    check(UIListSeparatorConfiguration.automaticInsets.leading == .greatestFiniteMagnitude
          && UIListSeparatorConfiguration.automaticInsets.top == 0, "automatic separator insets")

    func sections(_ list: UICollectionLayoutListConfiguration, width: CGFloat) -> [NSCollectionLayoutSection] {
        var made: [NSCollectionLayoutSection] = []
        let layout = UICollectionViewCompositionalLayout { _, environment in
            let section = NSCollectionLayoutSection.list(using: list, layoutEnvironment: environment)
            made.append(section)
            return section
        }
        let view = UICollectionView(frame: CGRect(x: 0, y: 0, width: width, height: 600), collectionViewLayout: layout)
        let rows = RegistrationSource()
        rows.sections = 3
        view.dataSource = rows
        view.layoutIfNeeded()
        return Array(made.suffix(3))
    }
    let grouped = sections(UICollectionLayoutListConfiguration(appearance: .grouped), width: 320)
    check(grouped.map(\.contentInsets.top) == [35, 17.5, 17.5] && grouped.map(\.contentInsets.bottom) == [17.5, 17.5, 20],
          "grouped sections are spaced apart")
    check(sections(UICollectionLayoutListConfiguration(appearance: .insetGrouped), width: 320).first?.contentInsets.leading == 16
          && sections(UICollectionLayoutListConfiguration(appearance: .insetGrouped), width: 640).first?.contentInsets.leading == 20,
          "inset grouped sides")
    var plain = UICollectionLayoutListConfiguration(appearance: .plain)
    plain.headerMode = .supplementary
    let header = sections(plain, width: 320).first?.boundarySupplementaryItems.first
    check(header?.elementKind == UICollectionView.elementKindSectionHeader && header?.pinToVisibleBounds == true
          && header?.layoutSize.heightDimension.isEstimated == true && header?.layoutSize.heightDimension.dimension == 28,
          "a plain list's pinned headers")
    var groupedHeaders = UICollectionLayoutListConfiguration(appearance: .grouped)
    groupedHeaders.headerMode = .supplementary
    let groupedSection = sections(groupedHeaders, width: 320).first
    check(groupedSection?.contentInsets.top == 0 && groupedSection?.boundarySupplementaryItems.first?.pinToVisibleBounds == false
          && groupedSection?.boundarySupplementaryItems.first?.layoutSize.heightDimension.dimension == 17.5, "a grouped list's headers")

    let inset = UICollectionView(frame: CGRect(x: 0, y: 0, width: 320, height: 600),
                                 collectionViewLayout: UICollectionViewCompositionalLayout.list(using: UICollectionLayoutListConfiguration(appearance: .insetGrouped)))
    let rows = RegistrationSource()
    inset.dataSource = rows
    inset.layoutIfNeeded()
    let first = inset.collectionViewLayout.layoutAttributesForItem(at: IndexPath(item: 0, section: 0))?.frame
    check(first?.minX == 16 && first?.width == 288 && first?.minY == 35, "an inset grouped list's first row \(String(describing: first))")
}

@MainActor func runCellAccessoryTests() {
    // Observed on Mac Catalyst 27.0: the standard width, and each kind's defaults.
    check(__UICellAccessoryStandardDimension == -CGFloat.greatestFiniteMagnitude, "the standard accessory width")
    let kinds: [(__UICellAccessory, Int, CGFloat)] = [
        (__UICellAccessory(), 0, __UICellAccessoryStandardDimension),
        (__UICellAccessoryDisclosureIndicator(), 0, 0), (__UICellAccessoryDetail(), 0, __UICellAccessoryStandardDimension),
        (__UICellAccessoryCheckmark(), 0, __UICellAccessoryStandardDimension), (__UICellAccessoryDelete(), 1, __UICellAccessoryStandardDimension),
        (__UICellAccessoryInsert(), 1, __UICellAccessoryStandardDimension), (__UICellAccessoryReorder(), 1, __UICellAccessoryStandardDimension),
        (__UICellAccessoryMultiselect(), 1, __UICellAccessoryStandardDimension), (__UICellAccessoryOutlineDisclosure(), 0, 0),
        (__UICellAccessoryLabel(text: "x"), 0, 0), (__UICellAccessoryPopUpMenu(menu: makeMenu("", identifier: nil, children: [])), 0, 0),
        (__UICellAccessoryCustomView(customView: UIView(), placement: .trailing), 0, __UICellAccessoryStandardDimension),
    ]
    for (accessory, state, width) in kinds {
        check(accessory.displayedState.rawValue == state && accessory.reservedLayoutWidth == width && !accessory.isHidden
              && accessory.tintColor == nil, "\(type(of: accessory)) defaults")
    }
    let delete = __UICellAccessoryDelete()
    check(delete.backgroundColor == nil && delete.actionHandler == nil && __UICellAccessoryReorder().showsVerticalSeparator
          && __UICellAccessoryOutlineDisclosure().style == .automatic, "accessory property defaults")
    let label = __UICellAccessoryLabel(text: "x")
    check(label.adjustsFontForContentSizeCategory && label.font == UIFont.preferredFont(forTextStyle: UIFont.TextStyle(rawValue: "UICTFontTextStyleBody")), "a label's defaults")

    // Positions among an edge's accessories.
    let custom = __UICellAccessoryCustomView(customView: UIView(), placement: .leading)
    let list: [__UICellAccessory] = [__UICellAccessoryCheckmark(), __UICellAccessoryDelete(), __UICellAccessoryCheckmark(),
                                     __UICellAccessoryLabel(text: "y")]
    check(!custom.maintainsFixedSize && custom.placement == .leading && custom.position(list) == 4
          && __UICellAccessoryCustomView(customView: UIView(), placement: .trailing).position(list) == 0, "a custom view's default position")
    check(__UICellAccessoryPositionBeforeAccessoryOfClass(__UICellAccessoryCheckmark.self)(list) == 0
          && __UICellAccessoryPositionAfterAccessoryOfClass(__UICellAccessoryCheckmark.self)(list) == 3
          && __UICellAccessoryPositionBeforeAccessoryOfClass(__UICellAccessoryReorder.self)(list) == 0
          && __UICellAccessoryPositionAfterAccessoryOfClass(__UICellAccessoryReorder.self)(list) == 4, "positions by class")

    // Accessories are values.
    let first = __UICellAccessoryCheckmark(), second = __UICellAccessoryCheckmark()
    check(first.isEqual(second) && (first.copy() as AnyObject) !== first && (first.copy() as AnyObject).isEqual(first)
          && !first.isEqual(__UICellAccessoryDisclosureIndicator()), "equal accessories")
    second.tintColor = .red
    let handled = __UICellAccessoryDelete()
    handled.actionHandler = {}
    check(!first.isEqual(second) && !__UICellAccessoryLabel(text: "a").isEqual(__UICellAccessoryLabel(text: "b"))
          && !handled.isEqual(__UICellAccessoryDelete()), "unequal accessories")
    let archived = __UICellAccessoryLabel(text: "hello")
    archived.isHidden = true
    archived.reservedLayoutWidth = 7
    archived.displayedState = .whenEditing
    let data = try? NSKeyedArchiver.archivedData(withRootObject: archived, requiringSecureCoding: true)
    let back = data.flatMap { try? NSKeyedUnarchiver.unarchivedObject(ofClass: __UICellAccessoryLabel.self, from: $0) }
    check(__UICellAccessory.supportsSecureCoding && back?.text == "hello" && back?.isHidden == true && back?.reservedLayoutWidth == 7
          && back?.displayedState == .whenEditing && back?.isEqual(archived) == true, "an archived accessory")

    // The Swift values and the Objective-C accessories a list cell keeps.
    let view = UIView()
    let values: [UICellAccessory] = [.disclosureIndicator(), .checkmark(), .delete(), .insert(), .reorder(), .multiselect(),
                                     .outlineDisclosure(), .label(text: "z"), .detail(), .popUpMenu(makeMenu("", identifier: nil, children: [])),
                                     .customView(configuration: .init(customView: view, placement: .leading()))]
    check(values.map(\.accessoryType) == [.disclosureIndicator, .checkmark, .delete, .insert, .reorder, .multiselect,
                                          .outlineDisclosure, .label, .detail, .popUpMenu, .customView(view)], "accessory kinds")
    let cell = UICollectionViewListCell()
    var options = UICellAccessory.DeleteOptions()
    var standard = false
    if case .standard = options.reservedLayoutWidth { standard = true }
    check(standard && !options.isHidden && UICellAccessory.LabelOptions().adjustsFontForContentSizeCategory
          && UICellAccessory.ReorderOptions().showsVerticalSeparator && UICellAccessory.OutlineDisclosureOptions().style == .automatic
          && !UICellAccessory.CustomViewConfiguration(customView: view, placement: .trailing()).maintainsFixedSize, "option defaults")
    options.reservedLayoutWidth = .custom(12)
    options.backgroundColor = .blue
    cell.accessories = [.delete(options: options), .label(text: "q", options: .init(reservedLayoutWidth: .actual)),
                        .checkmark(displayed: .whenNotEditing, options: .init(reservedLayoutWidth: .standard)), .reorder()]
    let objects = cell.value(forKey: "accessories") as? [__UICellAccessory] ?? []
    check(objects.map(\.displayedState.rawValue) == [1, 0, 2, 1] && objects.map(\.reservedLayoutWidth) == [12, 0, __UICellAccessoryStandardDimension, __UICellAccessoryStandardDimension]
          && (objects.first as? __UICellAccessoryDelete)?.backgroundColor == .blue
          && (objects.first as? __UICellAccessoryDelete)?.actionHandler == nil, "accessories bridged to Objective-C")
    check(cell.accessories.map(\.accessoryType) == [.delete, .label, .checkmark, .reorder], "accessories read back")
    let placed = UICellAccessory.customView(configuration: .init(customView: view, placement: .trailing(displayed: .whenEditing, at: { _ in 5 })))
    cell.accessories = [placed]
    let placedObject = (cell.value(forKey: "accessories") as? [__UICellAccessory])?.first as? __UICellAccessoryCustomView
    check(placedObject?.displayedState == .whenEditing && placedObject?.placement == .trailing && placedObject?.position([]) == 5,
          "a custom view's placement bridged")
    cell.setValue([__UICellAccessoryDetail(), __UICellAccessoryOutlineDisclosure()], forKey: "accessories")
    check(cell.accessories.map(\.accessoryType) == [.detail, .outlineDisclosure], "accessories set from Objective-C")
}

@MainActor func runObjectiveCBackgroundUpdateTests() {
    var state = UICellConfigurationState(traitCollection: .current)
    state.isSelected = true
    let swift = UIBackgroundConfiguration.listCell().updated(for: state)
    let updated = __UIBackgroundConfiguration.listCell().updatedConfiguration(for: state as __UICellConfigurationState)
    check(updated.backgroundColor == swift.backgroundColor && updated.cornerRadius == swift.cornerRadius
          && !updated.isEqual(__UIBackgroundConfiguration.listCell()), "a background updated from Objective-C matches the Swift update")
    let clear = __UIBackgroundConfiguration.clear()
    check(clear.updatedConfiguration(for: state as __UICellConfigurationState).isEqual(clear),
          "a custom background is not changed by a state")
}
