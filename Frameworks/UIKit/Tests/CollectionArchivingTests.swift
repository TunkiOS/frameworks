import Foundation
import UIKit

// Scroll views, tables, collection views and their cells written to and read
// from an archive. The keys, which values the system writes and which keys it
// reads were recorded from the system's UIKit on Mac Catalyst 27.0 with the
// coders below: one that keeps what it is given, and one that answers from a
// table and notes the keys it is asked for.

/// A keyed coder that keeps what is written to it.
private final class CollectionRecordingCoder: NSCoder {
    var values: [String: Any] = [:]
    override var allowsKeyedCoding: Bool { true }
    override func encode(_ object: Any?, forKey key: String) { values[key] = object }
    override func encodeConditionalObject(_ object: Any?, forKey key: String) { values[key] = object }
    override func encode(_ value: Bool, forKey key: String) { values[key] = value }
    override func encode(_ value: Int, forKey key: String) { values[key] = value }
    override func encode(_ value: Int32, forKey key: String) { values[key] = Int(value) }
    override func encode(_ value: Int64, forKey key: String) { values[key] = Int(value) }
    override func encode(_ value: Float, forKey key: String) { values[key] = Double(value) }
    override func encode(_ value: Double, forKey key: String) { values[key] = value }
}

/// A keyed coder that answers from a table, and notes the keys it is asked for.
private final class CollectionTableCoder: NSCoder {
    var values: [String: Any]
    var asked: [String] = []
    init(_ values: [String: Any]) { self.values = values }
    override var allowsKeyedCoding: Bool { true }
    override func containsValue(forKey key: String) -> Bool { asked.append(key); return values[key] != nil }
    override func decodeObject(forKey key: String) -> Any? { asked.append(key); return values[key] }
    override func __decodeObject(ofClasses classes: Set<AnyHashable>?, forKey key: String) -> Any? { asked.append(key); return values[key] }
    override func decodeBool(forKey key: String) -> Bool { asked.append(key); return (values[key] as? Bool) ?? false }
    override func decodeInteger(forKey key: String) -> Int { asked.append(key); return (values[key] as? Int) ?? 0 }
    override func decodeInt32(forKey key: String) -> Int32 { asked.append(key); return Int32((values[key] as? Int) ?? 0) }
    override func decodeInt64(forKey key: String) -> Int64 { asked.append(key); return Int64((values[key] as? Int) ?? 0) }
    override func decodeFloat(forKey key: String) -> Float { asked.append(key); return Float((values[key] as? Double) ?? 0) }
    override func decodeDouble(forKey key: String) -> Double { asked.append(key); return (values[key] as? Double) ?? 0 }
    override func decodeBytes(forKey key: String, returnedLength lengthp: UnsafeMutablePointer<Int>?) -> UnsafePointer<UInt8>? {
        asked.append(key)
        lengthp?.pointee = 0
        return nil
    }
    override var systemVersion: UInt32 { 2000 }
    override func version(forClassName className: String) -> Int { 0 }
}

/// What a view writes, through the recording coder.
private func archived(_ view: UIView) -> [String: Any] {
    let coder = CollectionRecordingCoder()
    view.encode(with: coder)
    return coder.values
}

/// What a view writes, without its subviews, ready to be read back.
private func archivedForReading(_ view: UIView) -> [String: Any] {
    var values = archived(view)
    values["UISubviews"] = nil
    return values
}

/// The keys an initializer asks for of an empty archive.
private func keysAsked(_ make: (NSCoder) -> AnyObject?) -> Set<String> {
    let coder = CollectionTableCoder([:])
    _ = make(coder)
    return Set(coder.asked)
}

private func same(_ value: Any?, _ object: AnyObject?) -> Bool {
    guard let object, let value = value as AnyObject? else { return false }
    return value === object
}

private func insets(_ a: UIEdgeInsets, _ b: UIEdgeInsets) -> Bool { UIEdgeInsetsEqualToEdgeInsets(a, b) }

func runCollectionArchivingTests() {
    runScrollViewArchivingTests()
    runTableViewArchivingTests()
    runTableCellArchivingTests()
    runHeaderFooterArchivingTests()
    runCollectionViewArchivingTests()
    runCollectionCellArchivingTests()
}

private func runScrollViewArchivingTests() {
    let plain = archived(UIScrollView(frame: CGRect(x: 0, y: 0, width: 100, height: 100)))
    check(plain["UIBouncesZoom"] as? Bool == true, "a scroll view writes that it bounces when zooming")
    check(plain["UIScrollViewContentInsetAdjustmentBehavior"] as? Int == 0, "a scroll view always writes its content inset adjustment")
    check(plain["UIScrollViewIndicatorInsetAdjustmentBehavior"] as? Int == 1, "a scroll view writes 1 for indicator insets that adjust")
    for key in ["UIContentSize", "UIContentInset", "UIScrollDisabled", "UIPagingEnabled", "UIBounceEnabled", "UIAlwaysBounceVertical",
                "UIAlwaysBounceHorizontal", "UIShowsHorizontalScrollIndicator", "UIShowsVerticalScrollIndicator", "UIIndicatorStyle",
                "UIMinimumZoomScale", "UIMaximumZoomScale", "UIDelaysContentTouches", "UICanCancelContentTouches",
                "UIDirectionalLockEnabled", "UIKeyboardDismissMode", "UIVerticalScrollIndicatorInsets", "UIHorizontalScrollIndicatorInsets"] {
        check(plain[key] == nil, "a plain scroll view leaves \(key) out")
    }

    let changed = UIScrollView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    changed.contentSize = CGSize(width: 300, height: 400)
    changed.contentInset = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    changed.isScrollEnabled = false
    changed.isPagingEnabled = true
    changed.bounces = false
    changed.alwaysBounceVertical = true
    changed.alwaysBounceHorizontal = true
    changed.showsHorizontalScrollIndicator = false
    changed.showsVerticalScrollIndicator = false
    changed.indicatorStyle = .white
    changed.minimumZoomScale = 0.5
    changed.maximumZoomScale = 3
    changed.delaysContentTouches = false
    changed.canCancelContentTouches = false
    changed.isDirectionalLockEnabled = true
    changed.keyboardDismissMode = .onDrag
    changed.contentInsetAdjustmentBehavior = .never
    changed.bouncesZoom = false
    changed.verticalScrollIndicatorInsets = UIEdgeInsets(top: 7, left: 0, bottom: 0, right: 0)
    changed.horizontalScrollIndicatorInsets = UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 0)
    changed.automaticallyAdjustsScrollIndicatorInsets = false
    let written = archived(changed)
    check(written["UIContentSize"] as? String == "{300, 400}", "the content size is written as text")
    check(written["UIContentInset"] as? String == "{1, 2, 3, 4}", "the content inset is written as text")
    check(written["UIVerticalScrollIndicatorInsets"] as? String == "{7, 0, 0, 0}", "the vertical indicator insets are written as text")
    check(written["UIHorizontalScrollIndicatorInsets"] as? String == "{0, 8, 0, 0}", "the horizontal indicator insets are written as text")
    check(written["UIScrollDisabled"] as? Bool == true, "a scroll view that does not scroll writes it")
    check(written["UIPagingEnabled"] as? Bool == true && written["UIBounceEnabled"] as? Bool == false, "paging and no bouncing are written")
    check(written["UIAlwaysBounceVertical"] as? Bool == true && written["UIAlwaysBounceHorizontal"] as? Bool == true, "bouncing on both axes is written")
    check(written["UIShowsHorizontalScrollIndicator"] as? Bool == false && written["UIShowsVerticalScrollIndicator"] as? Bool == false, "hidden indicators are written")
    check(written["UIIndicatorStyle"] as? Int == 2, "the indicator style is written")
    check(written["UIMinimumZoomScale"] as? Double == 0.5 && written["UIMaximumZoomScale"] as? Double == 3, "the zoom scales are written")
    check(written["UIDelaysContentTouches"] as? Bool == false && written["UICanCancelContentTouches"] as? Bool == false, "the touch handling flags are written")
    check(written["UIDirectionalLockEnabled"] as? Bool == true, "the directional lock is written")
    check(written["UIKeyboardDismissMode"] as? Int == 1, "the keyboard dismiss mode is written")
    check(written["UIScrollViewContentInsetAdjustmentBehavior"] as? Int == 2, "no content inset adjustment is written as 2")
    check(written["UIScrollViewIndicatorInsetAdjustmentBehavior"] as? Int == 2, "indicator insets that do not adjust are written as 2")
    check(written["UIBouncesZoom"] == nil, "a scroll view that does not bounce when zooming leaves the key out")
    let always = UIScrollView()
    always.contentInsetAdjustmentBehavior = .always
    check(archived(always)["UIScrollViewContentInsetAdjustmentBehavior"] as? Int == 3, "an adjustment that always applies is written as 3")

    // Reading back what was written.
    guard let read = UIScrollView(coder: CollectionTableCoder(archivedForReading(changed))) else {
        check(false, "a scroll view reads from its archive")
        return
    }
    check(read.contentSize == CGSize(width: 300, height: 400), "the content size is read")
    check(insets(read.contentInset, UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)), "the content inset is read")
    check(insets(read.verticalScrollIndicatorInsets, UIEdgeInsets(top: 7, left: 0, bottom: 0, right: 0)), "the vertical indicator insets are read")
    check(insets(read.horizontalScrollIndicatorInsets, UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 0)), "the horizontal indicator insets are read")
    check(!read.isScrollEnabled && read.isPagingEnabled && !read.bounces, "scrolling, paging and bouncing are read")
    check(read.alwaysBounceVertical && read.alwaysBounceHorizontal && !read.bouncesZoom, "the bouncing flags are read")
    check(!read.showsHorizontalScrollIndicator && !read.showsVerticalScrollIndicator && read.indicatorStyle == .white, "the indicators are read")
    check(read.minimumZoomScale == 0.5 && read.maximumZoomScale == 3, "the zoom scales are read")
    check(!read.delaysContentTouches && !read.canCancelContentTouches && read.isDirectionalLockEnabled, "the touch handling flags are read")
    check(read.keyboardDismissMode == .onDrag && read.contentInsetAdjustmentBehavior == .never, "the keyboard dismiss mode and the adjustment are read")
    check(!read.automaticallyAdjustsScrollIndicatorInsets, "indicator insets that do not adjust are read")

    // An empty archive gives a plain scroll view.
    guard let empty = UIScrollView(coder: CollectionTableCoder([:])) else {
        check(false, "a scroll view reads from an empty archive")
        return
    }
    check(empty.isScrollEnabled && empty.bounces && empty.showsVerticalScrollIndicator && empty.delaysContentTouches, "an empty archive gives a scroll view that scrolls and bounces")
    check(empty.minimumZoomScale == 1 && empty.maximumZoomScale == 1 && empty.automaticallyAdjustsScrollIndicatorInsets, "an empty archive gives the default zoom scales and adjustment")
    let asked = keysAsked { UIScrollView(coder: $0) }
    for key in ["UIContentInset", "UIScrollIndicatorInsets", "UIVerticalScrollIndicatorInsets", "UIHorizontalScrollIndicatorInsets",
                "UIScrollViewIndicatorInsetAdjustmentBehavior", "UIScrollDisabled", "UIPagingEnabled", "UIBouncesZoom",
                "UIAlwaysBounceVertical", "UIAlwaysBounceHorizontal", "UIScrollViewContentInsetAdjustmentBehavior", "UIContentSize",
                "UIIndicatorStyle", "UIBounceEnabled", "UIShowsHorizontalScrollIndicator", "UIShowsVerticalScrollIndicator",
                "UIDelaysContentTouches", "UICanCancelContentTouches", "UIMinimumZoomScale", "UIMaximumZoomScale",
                "UIKeyboardDismissMode", "UIRefreshControl", "UIDirectionalLockEnabled"] {
        check(asked.contains(key), "a scroll view reads \(key)")
    }
}

private func runTableViewArchivingTests() {
    let frame = CGRect(x: 0, y: 0, width: 100, height: 100)
    let plain = archived(UITableView(frame: frame, style: .plain))
    check(plain["UITableViewStyle"] as? Int == 0 && plain["UIStyle"] as? Int == 0, "a plain table writes its style under both keys")
    check(plain["UIAlwaysBounceVertical"] as? Bool == true, "a table bounces vertically")
    for key in ["UIRowHeight", "UISectionHeaderHeight", "UISectionFooterHeight", "UIEstimatedRowHeight", "UIEstimatedSectionHeaderHeight",
                "UIEstimatedSectionFooterHeight", "UISectionHeaderTopPadding"] {
        check(plain[key] as? Double == -1, "a new table writes the automatic \(key)")
    }
    check(plain["UIFillerRowHeight"] as? Double == 0, "a new table writes no filler row height")
    check(plain["UIPrefetchingEnabled"] as? Bool == true && plain["UIInsetsContentViewsToSafeArea"] as? Bool == true, "prefetching and the safe area flag are always written")
    check(plain["UISeparatorColor"] != nil, "a table writes its separator color")
    check(plain["UISeparatorInsetReference"] as? Int == 0, "the separator inset reference is always written")
    for key in ["UIAllowsSelection", "UIAllowsMultipleSelection", "UISeparatorInset", "UITableHeaderView", "UITableFooterView",
                "UIBackgroundView", "UIUseCustomBackgroundView", "UISectionIndexMinimumDisplayRowCount", "UICellLayoutMarginsFollowReadableWidth"] {
        check(plain[key] == nil, "a plain table leaves \(key) out")
    }
    let insetGrouped = archived(UITableView(frame: frame, style: .insetGrouped))
    check(insetGrouped["UITableViewStyle"] as? Int == 2 && insetGrouped["UIStyle"] as? Int == 1, "an inset grouped table is written as grouped under the older key")

    // QUIRK pins: which of the three separator style keys each style is written under.
    for (style, keys) in [(UITableViewCell.SeparatorStyle.none, ["UISeparatorStyleIOS9AndLater"]),
                          (.singleLine, ["UISeparatorStyle", "UISeparatorStyleIOS5AndLater"]),
                          (.singleLineEtched, ["UISeparatorStyle", "UISeparatorStyleIOS5AndLater", "UISeparatorStyleIOS9AndLater"])] {
        let table = UITableView(frame: frame, style: .plain)
        table.separatorStyle = style
        let written = archived(table)
        let found = written.keys.filter { $0.hasPrefix("UISeparatorStyle") }.sorted()
        check(found == keys, "separator style \(style.rawValue) is written under \(keys)")
        check(keys.allSatisfy { written[$0] as? Int == style.rawValue }, "separator style \(style.rawValue) is written as its value")
    }

    let header = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    let footer = UILabel()
    let background = UIImageView()
    let table = UITableView(frame: frame, style: .grouped)
    table.rowHeight = 60
    table.sectionHeaderHeight = 30
    table.sectionFooterHeight = 31
    table.estimatedRowHeight = 0
    table.estimatedSectionHeaderHeight = 0
    table.estimatedSectionFooterHeight = 0
    table.separatorStyle = .none
    table.separatorColor = .red
    table.separatorInset = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 5)
    table.separatorInsetReference = .fromAutomaticInsets
    table.allowsSelection = false
    table.allowsSelectionDuringEditing = true
    table.allowsMultipleSelectionDuringEditing = true
    table.sectionIndexMinimumDisplayRowCount = 3
    table.cellLayoutMarginsFollowReadableWidth = true
    table.insetsContentViewsToSafeArea = false
    table.sectionHeaderTopPadding = 4
    table.tableHeaderView = header
    table.tableFooterView = footer
    table.backgroundView = background
    table.sectionIndexColor = .blue
    table.sectionIndexBackgroundColor = .green
    table.sectionIndexTrackingBackgroundColor = .yellow
    table.isPrefetchingEnabled = false
    let written = archived(table)
    check(written["UITableViewStyle"] as? Int == 1 && written["UIStyle"] as? Int == 1, "a grouped table writes its style")
    check(written["UIRowHeight"] as? Double == 60 && written["UISectionHeaderHeight"] as? Double == 30 && written["UISectionFooterHeight"] as? Double == 31, "the fixed heights are written")
    check(written["UIEstimatedRowHeight"] as? Double == 0 && written["UIEstimatedSectionHeaderHeight"] as? Double == 0, "the estimated heights are written")
    check(written["UISectionHeaderTopPadding"] as? Double == 4, "the header top padding is written")
    check(written["UIAllowsSelection"] as? Bool == false, "a table that does not select writes it")
    check(written["UIAllowsSelectionDuringEditing"] as? Bool == true && written["UIAllowsMultipleSelectionDuringEditing"] as? Bool == true, "the editing selection flags are written")
    check(written["UISectionIndexMinimumDisplayRowCount"] as? Int == 3, "the index row count is written")
    check(written["UICellLayoutMarginsFollowReadableWidth"] as? Bool == true, "readable width margins are written")
    check(written["UIInsetsContentViewsToSafeArea"] as? Bool == false && written["UIPrefetchingEnabled"] as? Bool == false, "the safe area and prefetching flags are written")
    check(written["UISeparatorInset"] as? String == "{0, 20, 0, 5}", "the separator inset is written as text")
    check(written["UISeparatorInsetReference"] as? Int == 1, "the separator inset reference is written")
    check(same(written["UITableHeaderView"], header) && same(written["UITableFooterView"], footer), "the header and footer views are written")
    check(same(written["UIBackgroundView"], background) && written["UIUseCustomBackgroundView"] as? Bool == true, "a background view is written with a flag")
    check(same(written["UISeparatorColor"], UIColor.red) || written["UISeparatorColor"] is UIColor, "the separator color is written")
    check(written["UISectionIndexColor"] is UIColor && written["UISectionIndexBackgroundColor"] is UIColor && written["UISectionIndexTrackingBackgroundColor"] is UIColor, "the index colors are written")

    guard let read = UITableView(coder: CollectionTableCoder(archivedForReading(table))) else {
        check(false, "a table reads from its archive")
        return
    }
    check(read.style == .grouped, "the style is read")
    check(read.rowHeight == 60 && read.sectionHeaderHeight == 30 && read.sectionFooterHeight == 31, "the fixed heights are read")
    check(read.estimatedRowHeight == 0 && read.estimatedSectionHeaderHeight == 0 && read.estimatedSectionFooterHeight == 0, "the estimated heights are read")
    check(read.sectionHeaderTopPadding == 4, "the header top padding is read")
    check(read.separatorStyle == .none, "the separator style is read from the newest key")
    check(insets(read.separatorInset, UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 5)) && read.separatorInsetReference == .fromAutomaticInsets, "the separator inset is read")
    check(!read.allowsSelection && read.allowsSelectionDuringEditing && read.allowsMultipleSelectionDuringEditing, "the selection flags are read")
    check(read.sectionIndexMinimumDisplayRowCount == 3 && read.cellLayoutMarginsFollowReadableWidth, "the index row count and readable width are read")
    check(!read.insetsContentViewsToSafeArea && !read.isPrefetchingEnabled, "the safe area and prefetching flags are read")
    check(read.tableHeaderView === header && read.tableFooterView === footer && read.backgroundView === background, "the header, footer and background views are read")
    check(read.sectionIndexColor != nil && read.sectionIndexBackgroundColor != nil && read.sectionIndexTrackingBackgroundColor != nil, "the index colors are read")

    guard let empty = UITableView(coder: CollectionTableCoder([:])) else {
        check(false, "a table reads from an empty archive")
        return
    }
    check(empty.style == .plain && empty.separatorStyle == .singleLine, "an empty archive gives a plain table with single line separators")
    check(empty.rowHeight == -1 && empty.estimatedRowHeight == -1, "an empty archive gives automatic heights")
    check(empty.allowsSelection && !empty.allowsMultipleSelection && empty.isPrefetchingEnabled, "an empty archive gives a table that selects one row")
    let asked = keysAsked { UITableView(coder: $0) }
    for key in ["UITableViewStyle", "UIUseCustomBackgroundView", "UISeparatorStyleIOS9AndLater", "UIPrefetchingEnabled", "UIRowHeight",
                "UISectionHeaderHeight", "UISectionFooterHeight", "UIEstimatedRowHeight", "UIEstimatedSectionHeaderHeight",
                "UIEstimatedSectionFooterHeight", "UIFillerRowHeight", "UISectionHeaderTopPadding", "UIAllowsSelection",
                "UIAllowsMultipleSelection", "UIAllowsSelectionDuringEditing", "UICellLayoutMarginsFollowReadableWidth",
                "UIInsetsContentViewsToSafeArea", "UITableHeaderView", "UITableFooterView", "UISeparatorColor", "UISectionIndexColor",
                "UISectionIndexBackgroundColor", "UISectionIndexTrackingBackgroundColor", "UISectionIndexMinimumDisplayRowCount",
                "UISeparatorInset", "UISeparatorInsetReference"] {
        check(asked.contains(key), "a table reads \(key)")
    }
    check(!asked.contains("UISeparatorStyle") && !asked.contains("UISeparatorStyleIOS5AndLater"), "a table does not read the older separator style keys")
}

private func runTableCellArchivingTests() {
    let plain = archived(UITableViewCell(style: .default, reuseIdentifier: nil))
    for key in ["UITableViewCellStyle", "UIReuseIdentifier", "UISelectionStyle", "UIAccessoryType", "UIEditingAccessoryType",
                "UIIndentationLevel", "UIIndentationWidth", "UISeparatorInset", "UIFocusStyle", "UIShowsReorderControl",
                "UIBackgroundView", "UISelectedBackgroundView", "UICustomAccessoryView"] {
        check(plain[key] == nil, "a plain cell leaves \(key) out")
    }
    check(archived(UITableViewCell(style: .value1, reuseIdentifier: nil))["UITableViewCellStyle"] as? Int == 1, "a cell writes a style other than the default")
    let blue = UITableViewCell(style: .default, reuseIdentifier: nil)
    blue.selectionStyle = .blue
    check(archived(blue)["UISelectionStyle"] as? Int == 1, "a selection style other than the default is written")

    let toggle = UISwitch()
    let background = UIView()
    let selectedBackground = UIView()
    let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "R")
    cell.selectionStyle = .none
    cell.accessoryType = .checkmark
    cell.editingAccessoryType = .detailButton
    cell.indentationLevel = 2
    cell.indentationWidth = 15
    cell.separatorInset = UIEdgeInsets(top: 0, left: 30, bottom: 0, right: 0)
    cell.showsReorderControl = true
    cell.focusStyle = .custom
    cell.textLabel?.text = "T"
    cell.detailTextLabel?.text = "D"
    cell.accessoryView = toggle
    cell.backgroundView = background
    cell.selectedBackgroundView = selectedBackground
    let written = archived(cell)
    check(written["UITableViewCellStyle"] as? Int == 3 && written["UIReuseIdentifier"] as? String == "R", "the style and identifier are written")
    check(written["UISelectionStyle"] as? Int == 0, "no selection style is written as 0")
    check(written["UIAccessoryType"] as? Int == 3 && written["UIEditingAccessoryType"] as? Int == 4, "the accessory types are written")
    check(written["UIIndentationLevel"] as? Int == 2 && written["UIIndentationWidth"] as? Double == 15, "the indentation is written")
    check(written["UISeparatorInset"] as? String == "{0, 30, 0, 0}", "the separator inset is written as text")
    check(written["UIShowsReorderControl"] as? Bool == true && written["UIFocusStyle"] as? Int == 1, "the reorder control and focus style are written")
    check(same(written["UIContentView"], cell.contentView), "the content view is written")
    check(same(written["UITextLabel"], cell.textLabel) && same(written["UIDetailTextLabel"], cell.detailTextLabel), "the labels are written")
    check(same(written["UICustomAccessoryView"], toggle), "the accessory view is written")
    check(same(written["UIBackgroundView"], background) && same(written["UISelectedBackgroundView"], selectedBackground), "the background views are written")

    let separatorInset = cell.separatorInset
    guard let read = UITableViewCell(coder: CollectionTableCoder(archived(cell))) else {
        check(false, "a cell reads from its archive")
        return
    }
    check(read.reuseIdentifier == "R", "the identifier is read")
    check(read.contentView === cell.contentView && read.contentView.superview === read, "the archived content view is taken in, put in place by the subviews")
    check(read.textLabel?.text == "T" && read.detailTextLabel?.text == "D", "the archived labels are taken in")
    check(read.selectionStyle == .none && read.accessoryType == .checkmark && read.editingAccessoryType == .detailButton, "the selection style and accessory types are read")
    check(read.indentationLevel == 2 && read.indentationWidth == 15, "the indentation is read")
    check(insets(read.separatorInset, separatorInset), "the separator inset is read")
    check(read.showsReorderControl && read.focusStyle == .custom, "the reorder control and focus style are read")
    check(read.accessoryView === toggle && read.backgroundView === background && read.selectedBackgroundView === selectedBackground, "the accessory and background views are read")

    guard let empty = UITableViewCell(coder: CollectionTableCoder([:])) else {
        check(false, "a cell reads from an empty archive")
        return
    }
    check(empty.reuseIdentifier == nil && empty.selectionStyle == .default && empty.accessoryType == .none, "an empty archive gives a plain cell")
    check(empty.indentationWidth == 10 && empty.textLabel?.text == nil, "an empty archive gives the default indentation and an empty label")
    let asked = keysAsked { UITableViewCell(coder: $0) }
    for key in ["UIReuseIdentifier", "UIShowsReorderControl", "UITableViewCellStyle", "UIIndentationLevel", "UISelectionStyle",
                "UIAccessoryType", "UIEditingAccessoryType", "UIIndentationWidth", "UIContentView", "UITextLabel", "UIDetailTextLabel",
                "UIImageView", "UIBackgroundView", "UISelectedBackgroundView", "UIMultipleSelectionBackgroundView",
                "UICustomAccessoryView", "UISeparatorInset", "UIFocusStyle"] {
        check(asked.contains(key), "a cell reads \(key)")
    }
}

private func runHeaderFooterArchivingTests() {
    let plainView = UITableViewHeaderFooterView(reuseIdentifier: nil)
    let plain = archived(plainView)
    check(same(plain["UIContentView"], plainView.contentView), "a header or footer view writes its content view")
    // QUIRK pins: the values a view outside a table writes.
    check(plain["UITableViewStyle"] as? Int == -1 && plain["UITextAlignment"] as? Int == -1, "a view outside a table writes no style and no alignment")
    check(plain["UIFloating"] as? Bool == false && plain["UIIsHeader"] as? Bool == false, "a view outside a table writes that it neither floats nor is a header")
    check(plain["UIMaxTitleWidth"] as? Double == .greatestFiniteMagnitude, "a view outside a table writes an unlimited title width")
    check(plain["UIReuseIdentifier"] == nil && plain["UIBackgroundView"] == nil, "a plain view leaves the identifier and background out")

    let background = UIView()
    let view = UITableViewHeaderFooterView(reuseIdentifier: "H")
    view.textLabel?.text = "x"
    view.backgroundView = background
    let written = archived(view)
    check(written["UIReuseIdentifier"] as? String == "H", "the identifier is written")
    check(same(written["UILabel"], view.textLabel), "the label is written")
    check(same(written["UIBackgroundView"], background), "the background view is written")

    guard let read = UITableViewHeaderFooterView(coder: CollectionTableCoder(archived(view))) else {
        check(false, "a header or footer view reads from its archive")
        return
    }
    check(read.reuseIdentifier == "H" && read.textLabel?.text == "x", "the identifier and label are read")
    check(read.contentView === view.contentView && read.backgroundView === background, "the content and background views are read")
    let asked = keysAsked { UITableViewHeaderFooterView(coder: $0) }
    for key in ["UIReuseIdentifier", "UIBackgroundView", "UIContentView", "UILabel", "UIDetailLabel"] {
        check(asked.contains(key), "a header or footer view reads \(key)")
    }
}

private func runCollectionViewArchivingTests() {
    let layout = UICollectionViewFlowLayout()
    let plain = archived(UICollectionView(frame: CGRect(x: 0, y: 0, width: 100, height: 100), collectionViewLayout: layout))
    check(same(plain["UICollectionLayout"], layout), "a collection view writes its layout")
    check(plain["UICollectionViewPrefetchingEnabled"] as? Bool == true, "prefetching is always written")
    // QUIRK pin: user-initiated multiple selection is always written as allowed.
    check(plain["UIAllowsUserInitiatedMultipleSelection"] as? Bool == true, "user-initiated multiple selection is written as allowed")
    for key in ["UIAllowsSelection", "UIAllowsMultipleSelection", "UIAllowsSelectionDuringEditing", "UIAllowsMultipleSelectionDuringEditing", "UIBackgroundView"] {
        check(plain[key] == nil, "a plain collection view leaves \(key) out")
    }

    let background = UIView()
    let collection = UICollectionView(frame: CGRect(x: 0, y: 0, width: 100, height: 100), collectionViewLayout: layout)
    collection.allowsMultipleSelection = true
    collection.allowsSelectionDuringEditing = true
    collection.allowsMultipleSelectionDuringEditing = true
    collection.backgroundView = background
    collection.isPrefetchingEnabled = false
    let written = archived(collection)
    check(written["UIAllowsMultipleSelection"] as? Bool == true, "multiple selection is written")
    check(written["UIAllowsSelectionDuringEditing"] as? Bool == true && written["UIAllowsMultipleSelectionDuringEditing"] as? Bool == true, "the editing selection flags are written")
    check(same(written["UIBackgroundView"], background), "the background view is written")
    check(written["UICollectionViewPrefetchingEnabled"] as? Bool == false, "no prefetching is written")
    let unselectable = UICollectionView(frame: .zero, collectionViewLayout: layout)
    unselectable.allowsSelection = false
    check(archived(unselectable)["UIAllowsSelection"] as? Bool == false, "a collection view that does not select writes it")

    guard let read = UICollectionView(coder: CollectionTableCoder(archivedForReading(collection))) else {
        check(false, "a collection view reads from its archive")
        return
    }
    check(read.collectionViewLayout === layout, "the layout is read")
    check(read.allowsSelection && read.allowsMultipleSelection, "the selection flags are read")
    check(read.allowsSelectionDuringEditing && read.allowsMultipleSelectionDuringEditing, "the editing selection flags are read")
    check(read.backgroundView === background && !read.isPrefetchingEnabled, "the background view and prefetching are read")
    let asked = keysAsked { UICollectionView(coder: $0) }
    for key in ["UICollectionLayout", "UIBackgroundView", "UIAllowsSelection", "UIAllowsMultipleSelection", "UIAllowsSelectionDuringEditing",
                "UIAllowsMultipleSelectionDuringEditing", "UICollectionViewPrefetchingEnabled"] {
        check(asked.contains(key), "a collection view reads \(key)")
    }
}

private func runCollectionCellArchivingTests() {
    let plain = archived(UICollectionReusableView(frame: .zero))
    check(plain["UIReuseIdentifier"] == nil, "a reusable view with no identifier leaves it out")
    let plainCell = archived(UICollectionViewCell(frame: CGRect(x: 0, y: 0, width: 10, height: 10)))
    check(plainCell["UIBackgroundView"] == nil && plainCell["UISelectedBackgroundView"] == nil, "a plain cell leaves its background views out")

    let background = UIView()
    let selectedBackground = UIView()
    let cell = UICollectionViewCell(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    cell.backgroundView = background
    cell.selectedBackgroundView = selectedBackground
    let written = archived(cell)
    check(same(written["UIBackgroundView"], background) && same(written["UISelectedBackgroundView"], selectedBackground), "a cell writes its background views")

    guard let read = UICollectionViewCell(coder: CollectionTableCoder(archived(cell))) else {
        check(false, "a collection cell reads from its archive")
        return
    }
    check(read.backgroundView === background && read.selectedBackgroundView === selectedBackground, "the background views are read")
    check(read.contentView.superview === read, "a cell read from an archive has its content view")
    guard let reusable = UICollectionReusableView(coder: CollectionTableCoder(["UIReuseIdentifier": "K"])) else {
        check(false, "a reusable view reads from an archive")
        return
    }
    check(reusable.reuseIdentifier == "K", "a reusable view reads its identifier")
    let asked = keysAsked { UICollectionViewCell(coder: $0) }
    for key in ["UIReuseIdentifier", "UIContentView", "UIBackgroundView", "UISelectedBackgroundView"] {
        check(asked.contains(key), "a collection cell reads \(key)")
    }
}
