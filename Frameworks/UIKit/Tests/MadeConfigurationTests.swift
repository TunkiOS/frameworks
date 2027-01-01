import Foundation
import ObjectiveC
import UIKit

// Data sources, tabs, selections, accessories, states and configurations made with init, then used as a program would
// use them, copied and archived; and the classes whose init raises. What the system does was recorded on Mac Catalyst
// 27.0 by doing the same there.

/// Whether init of a class calls another initializer of one argument, asked of a subclass made at run time: a Swift
/// subclass has no init of its own to call where the header marks it unavailable.
private func initCalls(_ name: String, of type: NSObject.Type) -> Bool {
    final class Calls { var count = 0 }
    let calls = Calls(), selector = NSSelectorFromString(name)
    guard let subclass = objc_allocateClassPair(type, "Probe" + NSStringFromClass(type), 0) as? NSObject.Type,
          let original = class_getInstanceMethod(type, selector) else { return false }
    typealias Initializer = @convention(c) (UnsafeMutableRawPointer, Selector, UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?
    let initialize = unsafeBitCast(method_getImplementation(original), to: Initializer.self)
    let block: @convention(block) (UnsafeMutableRawPointer, UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? = { object, argument in
        calls.count += 1
        return initialize(object, selector, argument)
    }
    class_addMethod(subclass, selector, imp_implementationWithBlock(block), method_getTypeEncoding(original))
    objc_registerClassPair(subclass)
    _ = subclass.init()
    return calls.count == 1
}

/// An object's description with its addresses taken out.
private func described(_ object: NSObject) -> String {
    object.description.replacingOccurrences(of: "0x[0-9a-f]+", with: "P", options: .regularExpression)
}

@MainActor func runMadeConfigurationTests() {
    testMadeDataSources()
    testMadeTabs()
    testMadeStates()
    testMadeAccessories()
    testMadeUnavailableConfiguration()
    testMadeSeparators()

    // Placeholders, tokens, item groups and selections.
    check(madeWithInit(UITableViewPlaceholder.self).cellUpdateHandler == nil && madeWithInit(UITableViewDropPlaceholder.self).previewParametersProvider == nil
        && madeWithInit(UICollectionViewPlaceholder.self).cellUpdateHandler == nil
        && madeWithInit(UICollectionViewDropPlaceholder.self).previewParametersProvider == nil, "placeholders made with init have no handlers")
    let field = UISearchTextField(frame: .zero), token = madeWithInit(UISearchToken.self)
    field.insertToken(token, at: 0)
    check(token.representedObject == nil && field.tokens == [token], "a token made with init can be put in a field")
    let group = madeWithInit(UIBarButtonItemGroup.self), item = UIBarButtonItem()
    check(group.barButtonItems.isEmpty && group.representativeItem == nil && !group.isDisplayingRepresentativeItem, "an item group made with init is empty")
    group.barButtonItems = [item]
    check(group.barButtonItems == [item] && item.buttonGroup === group, "and takes items")

    let calendar = UICalendarView()
    let days = madeWithInit(UICalendarSelectionMultiDate.self)
    check(initCalls("initWithDelegate:", of: UICalendarSelectionMultiDate.self) && !initCalls("initWithDelegate:", of: UICalendarSelectionSingleDate.self) && days.selectedDates.isEmpty && days.delegate == nil, "QUIRK: init of a selection of dates goes through init(delegate:)")
    calendar.selectionBehavior = days
    days.selectedDates = [DateComponents(year: 2024, month: 5, day: 6)]
    check(days.selectedDates.count == 1, "and it works in a calendar")
    let day = madeWithInit(UICalendarSelectionSingleDate.self)
    calendar.selectionBehavior = day
    day.selectedDate = DateComponents(year: 2024, month: 5, day: 6)
    check(day.selectedDate?.day == 6 && day.delegate == nil, "so does a selection of one date")
    if #available(iOS 18.0, macCatalyst 18.0, *) {
        let week = madeWithInit(UICalendarSelectionWeekOfYear.self)
        calendar.selectionBehavior = week
        check(week.selectedWeekOfYear == nil && week.delegate == nil, "and of a week")
    }

    // A timer progress with no time per page.
    let timer = madeWithInit(UIPageControlTimerProgress.self)
    check(timer.preferredDuration == 0 && timer.duration(forPage: 3) == 0 && !timer.isRunning, "QUIRK: a timer progress made with init has no duration")
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100)), pages = UIPageControl(frame: CGRect(x: 0, y: 0, width: 100, height: 20))
    pages.numberOfPages = 3
    pages.progress = timer
    window.addSubview(pages)
    timer.resumeTimer()
    check(!timer.isRunning && pages.currentPage == 0, "and does not run")
    timer.preferredDuration = 2
    check(timer.duration(forPage: 3) == 2 && timer.isRunning, "until it is given one")
    timer.pauseTimer()

    // One with a time for the second page only.
    let second = madeWithInit(UIPageControlTimerProgress.self)
    second.setDuration(5, forPage: 1)
    pages.progress = second
    second.resumeTimer()
    check(!second.isRunning, "a timer does not run on a page with no duration")
    pages.currentPage = 1
    check(second.isRunning, "and starts on one that has a duration")
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.2))
    check(second.currentProgress > 0 && second.currentProgress < 1 && pages.currentPage == 1, "where it moves the progress")
    pages.currentPage = 2
    check(!second.isRunning && second.currentProgress == 0, "and stops again on the next page")
    pages.currentPage = 1
    second.pauseTimer()
    pages.currentPage = 0
    pages.currentPage = 1
    check(!second.isRunning, "a paused one is not started by a new page")
}

@MainActor private func testMadeDataSources() {
    let snapshot = NSDiffableDataSourceSnapshotReference()
    snapshot.appendSections(withIdentifiers: ["s"])
    snapshot.appendItems(withIdentifiers: ["a", "b"])

    let table = UITableView(frame: CGRect(x: 0, y: 0, width: 100, height: 100)), rows = madeWithInit(UITableViewDiffableDataSourceReference.self)
    check(rows.snapshot().numberOfSections == 0 && rows.itemIdentifier(for: IndexPath(row: 0, section: 0)) == nil && rows.defaultRowAnimation == .fade,
          "a table's data source made with init is empty")
    table.dataSource = rows
    var finished = false
    rows.applySnapshot(snapshot, animatingDifferences: false) { finished = true }
    rows.applySnapshot(usingReloadData: snapshot)
    table.layoutIfNeeded()
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
    check(rows.snapshot().numberOfItems == 0 && table.numberOfSections == 0 && finished, "QUIRK: and keeps nothing it is given")

    let collection = UICollectionView(frame: CGRect(x: 0, y: 0, width: 100, height: 100), collectionViewLayout: UICollectionViewFlowLayout())
    let items = madeWithInit(UICollectionViewDiffableDataSourceReference.self)
    check(items.snapshot().numberOfSections == 0 && items.supplementaryViewProvider == nil, "a collection view's data source made with init is empty")
    collection.dataSource = items
    items.applySnapshot(snapshot, animatingDifferences: true)
    items.applySnapshot(usingReloadData: snapshot)
    collection.layoutIfNeeded()
    check(items.snapshot().numberOfItems == 0 && collection.numberOfSections == 0, "QUIRK: and keeps nothing it is given")
}

@MainActor private func testMadeTabs() {
    guard #available(iOS 26.0, macCatalyst 26.0, *) else { return }
    let tab = madeWithInit(UITab.self)
    check(!tab.isEnabled && tab.viewController == nil && tab.image == nil && tab.parent == nil && tab.preferredPlacement == .automatic && !tab.isHidden,
          "QUIRK: a tab made with init is disabled and has no controller")
    check(tab.title.isEmpty && tab.identifier.isEmpty, "its title and identifier are empty")
    tab.title = "x"
    check(described(tab) == "<UITab: P: identifier=, title=x, placement=.automatic>", "it is described by them")

    let full = UITab(title: "A", image: UIImage(), identifier: "i") { _ in UIViewController() }
    check(described(full) == "<UITab: P: identifier=i, title=A, image=<UIImage: P>, placement=.automatic, enabled=YES>", "QUIRK: a tab is described by what it has")
    (full.subtitle, full.badgeValue, full.preferredPlacement, full.isHidden, full.isEnabled, full.allowsHiding) = ("s", "3", .sidebarOnly, true, false, true)
    _ = full.viewController
    check(described(full) == "<UITab: P: identifier=i, title=A, subtitle=s, image=<UIImage: P>, badgeValue=3, placement=.sidebarOnly, hidden=YES, "
        + "allowsHiding=YES, viewController=<UIViewController: P>>", "in this order")
    full.preferredPlacement = .movable
    check(described(full).contains("placement=<unknown>(3)"), "QUIRK: a movable tab's placement has no name")

    let search = madeWithInit(UISearchTab.self)
    check(search.title.isEmpty && search.image == nil && search.preferredPlacement == .automatic && !search.automaticallyActivatesSearch,
          "QUIRK: a search tab made with init has none of a search tab's own title, image and place")
    let group = madeWithInit(UITabGroup.self)
    check(group.children.isEmpty && group.selectedChild == nil && group.displayOrder.isEmpty && !group.isSidebarDestination, "a tab group made with init is empty")
    group.children = [full]
    check(group.children == [full] && full.parent === group && described(group).contains("children=<"), "and takes children")
    let accessory = madeWithInit(UITabAccessory.self), bar = UITabBarController()
    bar.bottomAccessory = accessory
    check(bar.bottomAccessory === accessory && accessory.contentView.subviews.isEmpty, "an accessory made with init can be a controller's and shows nothing")
    let sidebar = madeWithInit(UITabBarController.Sidebar.self)
    sidebar.isHidden = true
    sidebar.preferredLayout = .overlap
    sidebar.reconfigureItem(for: tab)
    check(sidebar.isHidden && sidebar.preferredLayout == .overlap && sidebar.delegate == nil, "a sidebar made with init keeps its values")
    let request = (NSClassFromString("UITabSidebarItemRequest") as! NSObject.Type).init()
    check(request.value(forKey: "tab") == nil && request.value(forKey: "action") == nil, "a sidebar item's request made with init is for nothing")
}

@MainActor private func testMadeStates() {
    let light = UITraitCollection(userInterfaceStyle: .light)
    for name in ["UIViewConfigurationState", "UICellConfigurationState", "UIContentUnavailableConfigurationState"] {
        let type = NSClassFromString(name) as! NSObject.Type
        let state = type.init()
        check(state.value(forKey: "traitCollection") != nil && state.isEqual(type.init()), "a \(name) made with init has the current traits")
        check(described(state) == "<\(name): P; traitCollection = (null)>", "QUIRK: and is described with none")
        check(readBack(state) == nil, "QUIRK: and does not come back from an archive")
        check(exceptionNameInChild { _ = state.copy() } == "NSInternalInconsistencyException", "QUIRK: nor can it be copied")
        state.setValue(light, forKey: "traitCollection")
        check((state.copy() as! NSObject).isEqual(state), "until it has traits")
        let read = readBack(state)
        check(read?.isEqual(state) == true && (read?.value(forKey: "traitCollection") as? UITraitCollection)?.userInterfaceStyle == .light,
              "which are archived")
        // Custom states of any kind, a secure archive's included.
        let secure = readBackSecurely(state)
        check(secure?.isEqual(state) == true && (secure?.value(forKey: "traitCollection") as? UITraitCollection)?.userInterfaceStyle == .light,
              "securely too")
        let set = NSSelectorFromString("setCustomState:forKey:"), get = NSSelectorFromString("customStateForKey:")
        for value in ["v", 3, UIColor.red, NSUUID()] as [Any] {
            let plain = state.copy() as! NSObject
            plain.perform(set, with: value, with: "k")
            check((readBack(plain)?.perform(get, with: "k")?.takeUnretainedValue() as? NSObject)?.isEqual(value) == true, "a custom state is archived")
            let read = readBackSecurely(plain)
            check(read != nil && read?.perform(get, with: "k") == nil && read?.isEqual(state) == true, "QUIRK: but not in a secure archive")
        }
        state.perform(set, with: NSObject(), with: "k")
        check(readBackSecurely(state) != nil, "QUIRK: so that one which cannot be archived is no trouble there")
        state.perform(set, with: "v", with: "k")
        let data = try! NSKeyedArchiver.archivedData(withRootObject: state, requiringSecureCoding: false)
        let read2 = (try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [type], from: data)) as? NSObject
        check(read2 != nil && read2?.perform(get, with: "k") == nil, "QUIRK: nor does a secure reader give those of another archive")
    }
    let cell = __UICellConfigurationState(traitCollection: light)
    (cell.isDisabled, cell.isSelected, cell.isEditing, cell.isSwiped) = (true, true, true, true)
    cell.setValue(2, forKey: "cellDragState")
    cell.setValue(1, forKey: "cellDropState")
    cell.perform(NSSelectorFromString("setCustomState:forKey:"), with: "v", with: "k")
    let read = readBack(cell)
    check(read?.isEqual(cell) == true && read?.isEditing == true && read?.isSwiped == true && read?.value(forKey: "cellDragState") as? Int == 2
        && read?.perform(NSSelectorFromString("customStateForKey:"), with: "k")?.takeUnretainedValue() as? String == "v", "a cell's state is archived with its flags and custom states")
    let text = described(cell)
    check(text.hasPrefix("<UICellConfigurationState: P; traitCollection = <UITraitCollection: P")
        && text.contains("; Disabled; Selected; Editing; Swiped; cellDragState = Dragging; cellDropState = Not Targeted; Custom = {"),
          "QUIRK: a state is described by the flags that are on")
}

@MainActor private func testMadeAccessories() {
    let standard = __UICellAccessoryStandardDimension
    let label = madeWithInit(__UICellAccessoryLabel.self), custom = madeWithInit(__UICellAccessoryCustomView.self), menu = madeWithInit(__UICellAccessoryPopUpMenu.self)
    for accessory in [label, custom, menu] as [__UICellAccessory] {
        let name = NSStringFromClass(type(of: accessory))
        check(accessory.reservedLayoutWidth == standard && accessory.isEqual((type(of: accessory) as NSObject.Type).init()), "QUIRK: \(name) made with init has the standard width")
        check((accessory.copy() as! NSObject).isEqual(accessory) && readBack(accessory) == nil, "QUIRK: \(name) is copied, but not archived")
    }
    check(label.text.isEmpty && !label.adjustsFontForContentSizeCategory && menu.menu.children.isEmpty && custom.placement == .leading && custom.customView === custom.customView,
          "they show nothing")
    label.font = .systemFont(ofSize: 9)
    check((label.copy() as! __UICellAccessoryLabel).font.pointSize == 9, "and keep what they are given")
    let cell = UICollectionViewListCell(frame: CGRect(x: 0, y: 0, width: 300, height: 44))
    cell.__accessories = [label, custom, menu]
    cell.layoutIfNeeded()
    check(cell.__accessories.count == 3, "a cell takes them")

    let given = __UICellAccessoryLabel(text: "x")
    (given.font, given.adjustsFontForContentSizeCategory, given.tintColor, given.isHidden, given.reservedLayoutWidth) = (.systemFont(ofSize: 9), false, .red, true, 30)
    let givenRead = readBack(given)
    check(givenRead?.isEqual(given) == true && givenRead?.text == "x" && givenRead?.tintColor == .red && givenRead?.font.pointSize == 9, "a label accessory is archived")
    let shown = UILabel()
    shown.text = "hi"
    let view = __UICellAccessoryCustomView(customView: shown, placement: .trailing)
    view.maintainsFixedSize = true
    let viewRead = readBack(view)
    check((viewRead?.customView as? UILabel)?.text == "hi" && viewRead?.placement == .trailing && viewRead?.maintainsFixedSize == true, "so is a view's")
    check(readBack(__UICellAccessoryPopUpMenu(menu: UIMenu(title: "m")))?.menu.title == "m", "and a menu's")
    let delete = __UICellAccessoryDelete()
    delete.backgroundColor = .red
    let reorder = __UICellAccessoryReorder(), outline = __UICellAccessoryOutlineDisclosure()
    reorder.showsVerticalSeparator = false
    outline.style = .header
    check(readBack(delete)?.backgroundColor == .red && readBack(reorder)?.showsVerticalSeparator == false && readBack(outline)?.style == .header,
          "and the others' own values")
    check(readBackSecurely(delete)?.backgroundColor == .red && readBackSecurely(reorder)?.showsVerticalSeparator == false
        && readBackSecurely(outline)?.style == .header, "securely too")
    for accessory in [__UICellAccessoryDelete(), __UICellAccessoryInsert(), __UICellAccessoryReorder(), __UICellAccessoryMultiselect(),
                      __UICellAccessoryOutlineDisclosure(), __UICellAccessoryCheckmark(), __UICellAccessoryDisclosureIndicator(),
                      __UICellAccessoryDetail(), given, __UICellAccessoryPopUpMenu(menu: UIMenu(title: "m"))] as [__UICellAccessory] {
        accessory.tintColor = .red
        let read = readBackSecurely(accessory)
        check(read?.tintColor == .red && read?.displayedState == accessory.displayedState && read?.reservedLayoutWidth == accessory.reservedLayoutWidth,
              "a secure archive has a \(NSStringFromClass(type(of: accessory)))")
    }
}

/// What the configuration for a state has of one made with init: an empty one's measures where none was given.
@MainActor private func runUpdatedConfigurationTests() {
    typealias Configuration = __UIContentUnavailableConfiguration
    func measures(_ value: Configuration) -> [CGFloat] {
        let margins = value.directionalLayoutMargins
        return [value.imageToTextPadding, value.textToSecondaryTextPadding, value.textToButtonPadding, value.buttonToSecondaryButtonPadding,
                margins.top, margins.leading, margins.bottom, margins.trailing, CGFloat(value.axesPreservingSuperviewLayoutMargins.rawValue)]
    }
    let state = __UIViewConfigurationState(traitCollection: UITraitCollection())
    func updated(copied: Bool = false, _ change: (Configuration) -> Void) -> [CGFloat] {
        var made = (NSClassFromString("UIContentUnavailableConfiguration") as! NSObject.Type).init() as! Configuration
        change(made)
        if copied { made = made.copy() as! Configuration }
        return measures(made.updatedConfiguration(for: state))
    }
    let usual = [15, 3, 20, 15, 16, 32, 16, 32, 1] as [CGFloat]
    func changed(_ places: [Int: CGFloat]) -> [CGFloat] { usual.enumerated().map { places[$0.offset] ?? $0.element } }
    check(updated { _ in } == usual, "QUIRK: measures that were not given are an empty configuration's: \(updated { _ in })")
    for copied in [false, true] {
        for (expected, change) in [
            ([0: 0], { $0.imageToTextPadding = 0 }), ([1: 7], { $0.textToSecondaryTextPadding = 7 }), ([2: 0], { $0.textToButtonPadding = 0 }),
            ([3: 9], { $0.buttonToSecondaryButtonPadding = 9 }), ([4: 0, 5: 0, 6: 0, 7: 0], { $0.directionalLayoutMargins = NSDirectionalEdgeInsets() }),
            ([8: 0], { $0.axesPreservingSuperviewLayoutMargins = [] }),
        ] as [([Int: CGFloat], (Configuration) -> Void)] {
            check(updated(copied: copied, change) == changed(expected), "QUIRK: one that was given stays, zero too: \(updated(copied: copied, change)) for \(expected)")
        }
    }
    let empty = Configuration.empty()
    empty.imageToTextPadding = 0
    check(measures(empty.updatedConfiguration(for: state))[0] == 0, "an empty configuration keeps all it has")
}

@MainActor private func testMadeUnavailableConfiguration() {
    let made = (NSClassFromString("UIContentUnavailableConfiguration") as! NSObject.Type).init() as! __UIContentUnavailableConfiguration
    check(made.imageToTextPadding == 0 && made.textToSecondaryTextPadding == 0 && made.textToButtonPadding == 0 && made.buttonToSecondaryButtonPadding == 0
        && made.directionalLayoutMargins == NSDirectionalEdgeInsets() && made.axesPreservingSuperviewLayoutMargins == [] && made.text == nil && made.image == nil,
          "QUIRK: a configuration made with init has no margins or paddings")
    made.text = "t"
    check(made.text == "t" && (made.copy() as! NSObject).isEqual(made) && (made.makeContentView() as UIView).subviews.count == 1, "it keeps and shows a text")

    runUpdatedConfigurationTests()

    let full = __UIContentUnavailableConfiguration.empty()
    check(described(full).hasPrefix("<UIContentUnavailableConfiguration: P; buttonProperties = none; secondaryButtonProperties = none; Base Style = Empty; "
        + "axesPreservingSuperviewLayoutMargins = [Horizontal]; directionalLayoutMargins = {16, 32, 16, 32}; imageToTextPadding = 15; "
        + "textToSecondaryTextPadding = 3; textToButtonPadding = 20; buttonToSecondaryButtonPadding = 15; background = <UIBackgroundConfiguration: P"),
          "QUIRK: a configuration is described by its parts and measures")
    full.image = UIImage(systemName: "star")
    full.text = "a"
    full.secondaryAttributedText = NSAttributedString(string: "b")
    full.alignment = .natural
    full.imageToTextPadding = 2.5
    full.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4)
    full.axesPreservingSuperviewLayoutMargins = .both
    full.textProperties.color = .red
    full.imageProperties.cornerRadius = 4
    full.imageProperties.maximumSize = CGSize(width: 5, height: 6)
    full.button.title = "q"
    full.buttonProperties.isEnabled = false
    check(described(full).contains("text = \"a\"; secondaryText = b{") && described(full).contains("axesPreservingSuperviewLayoutMargins = Both; directionalLayoutMargins = {1, 2, 3, 4}; imageToTextPadding = 2.5;"),
          "with what it is given")
    let read = readBack(full)
    check(read?.image != nil && read?.text == "a" && read?.secondaryAttributedText?.string == "b" && read?.alignment == .natural && read?.imageToTextPadding == 2.5,
          "a configuration is archived with its image, texts and alignment")
    check(read?.directionalLayoutMargins == full.directionalLayoutMargins && read?.axesPreservingSuperviewLayoutMargins == .both, "its margins")
    check(read?.textProperties.color == .red && read?.imageProperties.cornerRadius == 4 && read?.imageProperties.maximumSize == CGSize(width: 5, height: 6)
        && read?.button.title == "q" && read?.buttonProperties.isEnabled == false, "and its parts' properties")
    let secure = readBackSecurely(full)
    check(secure?.image != nil && secure?.text == "a" && secure?.secondaryAttributedText?.string == "b" && secure?.button.title == "q"
        && secure?.alignment == .natural && secure?.textProperties.color == .red, "securely too")
    testUnavailableProperties()
}

/// The values of a configuration's parts are apart from the text, the image and the button that go with them.
@MainActor private func testUnavailableProperties() {
    var kept = UIContentUnavailableConfiguration.empty()
    (kept.text, kept.secondaryText, kept.image) = ("B", "b", UIImage(systemName: "star"))
    var main = kept.textProperties, secondary = kept.secondaryTextProperties, image = kept.imageProperties
    var button = kept.buttonProperties, second = kept.secondaryButtonProperties
    (main.color, secondary.color, image.cornerRadius, button.isEnabled, second.role) = (.red, .green, 3, false, .destructive)
    let star = UIImage(systemName: "circle")
    (kept.text, kept.secondaryAttributedText, kept.image) = ("C", NSAttributedString(string: "c"), star)
    kept.button.title = "go"
    kept.secondaryButton.title = "stay"
    (kept.textProperties, kept.secondaryTextProperties, kept.imageProperties) = (main, secondary, image)
    (kept.buttonProperties, kept.secondaryButtonProperties) = (button, second)
    check(kept.text == "C" && kept.secondaryAttributedText?.string == "c" && kept.image == star && kept.button.title == "go" && kept.secondaryButton.title == "stay",
          "setting properties taken earlier keeps the texts, image and buttons set since")
    check(kept.textProperties.color == .red && kept.secondaryTextProperties.color == .green && kept.imageProperties.cornerRadius == 3
        && !kept.buttonProperties.isEnabled && kept.secondaryButtonProperties.role == .destructive, "and takes the properties")

    var other = UIContentUnavailableConfiguration.empty()
    (other.text, other.image, other.alignment) = ("mine", nil, .center)
    kept.alignment = .natural
    other.textProperties = kept.textProperties
    other.secondaryTextProperties = kept.secondaryTextProperties
    other.imageProperties = kept.imageProperties
    other.buttonProperties = kept.buttonProperties
    other.secondaryButtonProperties = kept.secondaryButtonProperties
    check(other.text == "mine" && other.secondaryText == nil && other.image == nil && other.button.title == nil && other.secondaryButton.title == nil,
          "another configuration's properties bring none of its texts, image or buttons")
    check(other.textProperties.color == .red && other.imageProperties.cornerRadius == 3 && !other.buttonProperties.isEnabled, "only themselves")
    check(other.alignment == .natural, "QUIRK: and the alignment, which is the main text's")

    // Equality.
    var one = UIContentUnavailableConfiguration.empty(), two = one
    (one.text, one.image) = ("x", star)
    two.attributedText = NSAttributedString(string: "y")
    check(one.textProperties == two.textProperties && one.imageProperties == two.imageProperties && one != two, "properties are equal whatever the text and image")
    check(one.textProperties.hashValue == two.textProperties.hashValue && one.imageProperties.hashValue == two.imageProperties.hashValue, "and hash so")
    let centered = one.textProperties, plain = one.buttonProperties
    one.alignment = .natural
    one.button.title = "t"
    check(one.textProperties != centered && one.secondaryTextProperties != two.secondaryTextProperties, "QUIRK: but not whatever the alignment")
    check(one.buttonProperties != plain, "QUIRK: nor are a button's whatever its look, and ones taken before stay as they were")
    one.textProperties = centered
    check(one.alignment == .center && one.secondaryTextProperties != two.secondaryTextProperties, "QUIRK: the alignment comes back with the main text's properties only")
}

@MainActor private func testMadeSeparators() {
    let made = (NSClassFromString("UIListSeparatorConfiguration") as! NSObject.Type).init() as! __UIListSeparatorConfiguration
    check(made.topSeparatorInsets == NSDirectionalEdgeInsets() && made.bottomSeparatorInsets == NSDirectionalEdgeInsets(), "QUIRK: separators made with init have insets of 0")
    check(described(made) == "<UIListSeparatorConfiguration P visibility: {top: auto, bottom: auto}, bottom insets: {l: 0, t: 0}>", "QUIRK: and are described by the bottom ones")
    made.color = .red
    check(made.color == .red && (made.copy() as! NSObject).isEqual(made), "they keep a color")

    let plain = __UIListSeparatorConfiguration(listAppearance: .plain)
    plain.topSeparatorVisibility = .hidden
    plain.topSeparatorInsets = NSDirectionalEdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4)
    plain.color = .red
    plain.visualEffect = UIBlurEffect(style: .light)
    check(described(plain) == "<UIListSeparatorConfiguration P visibility: {top: hidden, bottom: auto}, bottom insets: {l: auto, t: auto}>", "automatic insets are named so")
    let read = readBack(plain)
    check(read?.topSeparatorVisibility == .hidden && read?.topSeparatorInsets == plain.topSeparatorInsets && read?.bottomSeparatorInsets == plain.bottomSeparatorInsets
        && read?.color == .red && read?.visualEffect is UIBlurEffect, "separators are archived with every value")
    let secure = readBackSecurely(plain)
    check(secure?.topSeparatorVisibility == .hidden && secure?.topSeparatorInsets == plain.topSeparatorInsets && secure?.color == .red
        && secure?.visualEffect is UIBlurEffect, "securely too")
}

/// The classes whose init raises, and with what; UIWindow is not among them, since the system's is only refused to a
/// program that has no application.
@MainActor func runMadeRaiseTests() {
    let inconsistent = "NSInternalInconsistencyException", invalid = "NSInvalidArgumentException"
    let raising = [
        ("NSUIViewToolbarItem", inconsistent), ("UICollectionLayoutListConfiguration", invalid), ("UICollectionView", invalid),
        ("UICollectionViewDropProposal", inconsistent), ("UITableViewDropProposal", inconsistent), ("UICollectionViewTransitionLayout", inconsistent),
        ("UIPresentationController", invalid), ("UISheetPresentationController", invalid),
        ("UIPopoverPresentationController", "NSGenericException"), ("UIPopoverController", "NSGenericException"),
        ("UIBarButtonItemStateAppearance", invalid), ("UITabBarItemStateAppearance", invalid),
        ("UICollectionViewFocusUpdateContext", inconsistent), ("UITableViewFocusUpdateContext", inconsistent),
    ]
    for (name, exception) in raising {
        guard let type = NSClassFromString(name) as? NSObject.Type else { check(name == "NSUIViewToolbarItem", "\(name) exists"); continue }
        check(raisesInChild { _ = type.init() }, "init of \(name) raises")
        let raised = exceptionNameInChild { _ = type.init() }
        check(raised == exception, "init of \(name) raises \(exception), not \(raised ?? "nothing")")
    }
    check(exceptionNameInChild { _ = (UICollectionView.self as UIView.Type).init(frame: .zero) } == invalid, "init(frame:) of a collection view raises too")
    // As an Objective-C program calls it, with nil for the layout.
    let selector = NSSelectorFromString("initWithFrame:collectionViewLayout:")
    typealias Initializer = @convention(c) (Unmanaged<AnyObject>, Selector, CGRect, AnyObject?) -> Unmanaged<AnyObject>?
    let initialize = unsafeBitCast(class_getMethodImplementation(UICollectionView.self, selector), to: Initializer.self)
    let blank = (UICollectionView.self as AnyObject).perform(NSSelectorFromString("alloc"))!
    check(exceptionNameInChild { _ = initialize(blank, selector, .zero, nil) } == invalid, "and so does a nil layout")
    let list = UIListContentView(configuration: .cell())
    let setter = NSSelectorFromString("setConfiguration:")
    check(exceptionNameInChild { list.perform(setter, with: nil) } == inconsistent, "a list content view does not take nil for a configuration")
    let unavailable = UIContentUnavailableView(configuration: .empty())
    check(exceptionNameInChild { unavailable.perform(setter, with: nil) } == inconsistent, "nor does a content-unavailable view")

    // What makes these objects for programs still does, and gives the class's own.
    let buttons = UIBarButtonItemAppearance(style: .plain), tabs = UITabBarItemAppearance(style: .stacked)
    check(type(of: buttons.normal) == UIBarButtonItemStateAppearance.self && NSStringFromClass(type(of: tabs.selected)) == "UITabBarItemStateAppearance",
          "an item appearance makes its states")
    buttons.normal.titlePositionAdjustment = UIOffset(horizontal: 1, vertical: 2)
    check(buttons.copy().normal.titlePositionAdjustment == UIOffset(horizontal: 1, vertical: 2), "which are copied with it")
    check(UITableViewDropProposal(operation: .copy, intent: .automatic).intent == .automatic, "a drop proposal is made with an operation")
}
