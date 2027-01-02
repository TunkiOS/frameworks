import Foundation
import CoreGraphics

// Scroll views, tables, collection views and their cells in an archive, on
// top of a view's own values. The keys, which values are written and when,
// and which keys are read were recorded from the system's UIKit on Mac
// Catalyst 27.0: archiving each class into a coder that keeps what it is
// given, and decoding each from a coder that notes the keys it is asked for.
// A flag is written only when it differs from the default unless noted;
// geometry is kept as its text form. Tests/CollectionArchivingTests.swift
// pins them.

// MARK: UIScrollView

extension UIScrollView {
    /// Reads the content geometry, the insets and their adjustment, and the scrolling and zooming behavior.
    @nonobjc func decodeScroll(from coder: NSCoder) {
        if coder.containsValue(forKey: "UIContentSize") { contentSize = coder.decodeCGSize(forKey: "UIContentSize") }
        if coder.containsValue(forKey: "UIContentInset") { contentInset = coder.decodeUIEdgeInsets(forKey: "UIContentInset") }
        // An older archive keeps one inset for both indicators.
        if coder.containsValue(forKey: "UIScrollIndicatorInsets") { scrollIndicatorInsets = coder.decodeUIEdgeInsets(forKey: "UIScrollIndicatorInsets") }
        if coder.containsValue(forKey: "UIVerticalScrollIndicatorInsets") {
            verticalScrollIndicatorInsets = coder.decodeUIEdgeInsets(forKey: "UIVerticalScrollIndicatorInsets")
        }
        if coder.containsValue(forKey: "UIHorizontalScrollIndicatorInsets") {
            horizontalScrollIndicatorInsets = coder.decodeUIEdgeInsets(forKey: "UIHorizontalScrollIndicatorInsets")
        }
        // 1 adjusts the indicator insets for the safe area, 2 does not.
        if coder.containsValue(forKey: "UIScrollViewIndicatorInsetAdjustmentBehavior") {
            automaticallyAdjustsScrollIndicatorInsets = coder.decodeInteger(forKey: "UIScrollViewIndicatorInsetAdjustmentBehavior") != 2
        }
        if let behavior = ContentInsetAdjustmentBehavior(rawValue: coder.decodeInteger(forKey: "UIScrollViewContentInsetAdjustmentBehavior")) {
            contentInsetAdjustmentBehavior = behavior
        }
        isScrollEnabled = !coder.decodeBool(forKey: "UIScrollDisabled")
        isPagingEnabled = coder.decodeBool(forKey: "UIPagingEnabled")
        bouncesZoom = coder.decodeBool(forKey: "UIBouncesZoom")
        alwaysBounceVertical = coder.decodeBool(forKey: "UIAlwaysBounceVertical")
        alwaysBounceHorizontal = coder.decodeBool(forKey: "UIAlwaysBounceHorizontal")
        if let style = IndicatorStyle(rawValue: coder.decodeInteger(forKey: "UIIndicatorStyle")) { indicatorStyle = style }
        bounces = coder.decodedBool("UIBounceEnabled", default: true)
        showsHorizontalScrollIndicator = coder.decodedBool("UIShowsHorizontalScrollIndicator", default: true)
        showsVerticalScrollIndicator = coder.decodedBool("UIShowsVerticalScrollIndicator", default: true)
        delaysContentTouches = coder.decodedBool("UIDelaysContentTouches", default: true)
        canCancelContentTouches = coder.decodedBool("UICanCancelContentTouches", default: true)
        minimumZoomScale = CGFloat(coder.decodedDouble("UIMinimumZoomScale", default: 1))
        maximumZoomScale = CGFloat(coder.decodedDouble("UIMaximumZoomScale", default: 1))
        if let mode = KeyboardDismissMode(rawValue: coder.decodeInteger(forKey: "UIKeyboardDismissMode")) { keyboardDismissMode = mode }
        if let control = coder.decoded("UIRefreshControl", as: UIRefreshControl.self) { refreshControl = control }
        isDirectionalLockEnabled = coder.decodeBool(forKey: "UIDirectionalLockEnabled")
    }

    /// Writes the content geometry, the insets and their adjustment, and the scrolling and zooming behavior.
    @nonobjc func encodeScroll(to coder: NSCoder) {
        if contentSize != .zero { coder.encode(__NSStringFromCGSize(contentSize), forKey: "UIContentSize") }
        if !insetsEqual(contentInset, .zero) { coder.encode(__NSStringFromUIEdgeInsets(contentInset), forKey: "UIContentInset") }
        if !insetsEqual(verticalScrollIndicatorInsets, .zero) {
            coder.encode(__NSStringFromUIEdgeInsets(verticalScrollIndicatorInsets), forKey: "UIVerticalScrollIndicatorInsets")
        }
        if !insetsEqual(horizontalScrollIndicatorInsets, .zero) {
            coder.encode(__NSStringFromUIEdgeInsets(horizontalScrollIndicatorInsets), forKey: "UIHorizontalScrollIndicatorInsets")
        }
        // Both adjustment behaviors are always written.
        coder.encode(automaticallyAdjustsScrollIndicatorInsets ? 1 : 2, forKey: "UIScrollViewIndicatorInsetAdjustmentBehavior")
        coder.encode(contentInsetAdjustmentBehavior.rawValue, forKey: "UIScrollViewContentInsetAdjustmentBehavior")
        coder.encodeFlag(!isScrollEnabled, forKey: "UIScrollDisabled")
        coder.encodeFlag(isPagingEnabled, forKey: "UIPagingEnabled")
        coder.encodeFlag(bouncesZoom, forKey: "UIBouncesZoom")
        coder.encodeFlag(alwaysBounceVertical, forKey: "UIAlwaysBounceVertical")
        coder.encodeFlag(alwaysBounceHorizontal, forKey: "UIAlwaysBounceHorizontal")
        if indicatorStyle != .default { coder.encode(indicatorStyle.rawValue, forKey: "UIIndicatorStyle") }
        if !bounces { coder.encode(false, forKey: "UIBounceEnabled") }
        if !showsHorizontalScrollIndicator { coder.encode(false, forKey: "UIShowsHorizontalScrollIndicator") }
        if !showsVerticalScrollIndicator { coder.encode(false, forKey: "UIShowsVerticalScrollIndicator") }
        if !delaysContentTouches { coder.encode(false, forKey: "UIDelaysContentTouches") }
        if !canCancelContentTouches { coder.encode(false, forKey: "UICanCancelContentTouches") }
        if minimumZoomScale != 1 { coder.encode(Double(minimumZoomScale), forKey: "UIMinimumZoomScale") }
        if maximumZoomScale != 1 { coder.encode(Double(maximumZoomScale), forKey: "UIMaximumZoomScale") }
        if keyboardDismissMode != .none { coder.encode(keyboardDismissMode.rawValue, forKey: "UIKeyboardDismissMode") }
        coder.encodeFlag(isDirectionalLockEnabled, forKey: "UIDirectionalLockEnabled")
    }
}

// MARK: UITableView

extension UITableView {
    /// The table's style as an archive gives it; plain when there is none.
    @nonobjc static func archivedStyle(in coder: NSCoder) -> Style {
        Style(rawValue: coder.decodeInteger(forKey: "UITableViewStyle")) ?? .plain
    }

    /// Reads the separators, sizes, selection, index colors and the header, footer and background views.
    @nonobjc func decodeTable(from coder: NSCoder) {
        // QUIRK: only the newest of the three separator style keys is read; a single line is the default.
        // Observed by decoding tables on Mac Catalyst 27.0, pinned by runCollectionArchivingTests.
        if coder.containsValue(forKey: "UISeparatorStyleIOS9AndLater"),
           let style = UITableViewCell.SeparatorStyle(rawValue: coder.decodeInteger(forKey: "UISeparatorStyleIOS9AndLater")) {
            separatorStyle = style
        }
        isPrefetchingEnabled = coder.decodedBool("UIPrefetchingEnabled", default: true)
        rowHeight = CGFloat(coder.decodedDouble("UIRowHeight", default: -1))
        sectionHeaderHeight = CGFloat(coder.decodedDouble("UISectionHeaderHeight", default: -1))
        sectionFooterHeight = CGFloat(coder.decodedDouble("UISectionFooterHeight", default: -1))
        estimatedRowHeight = CGFloat(coder.decodedDouble("UIEstimatedRowHeight", default: -1))
        estimatedSectionHeaderHeight = CGFloat(coder.decodedDouble("UIEstimatedSectionHeaderHeight", default: -1))
        estimatedSectionFooterHeight = CGFloat(coder.decodedDouble("UIEstimatedSectionFooterHeight", default: -1))
        fillerRowHeight = CGFloat(coder.decodedDouble("UIFillerRowHeight", default: 0))
        sectionHeaderTopPadding = CGFloat(coder.decodedDouble("UISectionHeaderTopPadding", default: -1))
        allowsSelection = coder.decodedBool("UIAllowsSelection", default: true)
        allowsMultipleSelection = coder.decodeBool(forKey: "UIAllowsMultipleSelection")
        allowsSelectionDuringEditing = coder.decodeBool(forKey: "UIAllowsSelectionDuringEditing")
        allowsMultipleSelectionDuringEditing = coder.decodeBool(forKey: "UIAllowsMultipleSelectionDuringEditing")
        cellLayoutMarginsFollowReadableWidth = coder.decodeBool(forKey: "UICellLayoutMarginsFollowReadableWidth")
        insetsContentViewsToSafeArea = coder.decodedBool("UIInsetsContentViewsToSafeArea", default: true)
        if let view = coder.decoded("UITableHeaderView", as: UIView.self) { tableHeaderView = view }
        if let view = coder.decoded("UITableFooterView", as: UIView.self) { tableFooterView = view }
        if coder.decodeBool(forKey: "UIUseCustomBackgroundView"), let view = coder.decoded("UIBackgroundView", as: UIView.self) {
            backgroundView = view
        }
        if let color = coder.decoded("UISeparatorColor", as: UIColor.self) { separatorColor = color }
        if let color = coder.decoded("UISectionIndexColor", as: UIColor.self) { sectionIndexColor = color }
        if let color = coder.decoded("UISectionIndexBackgroundColor", as: UIColor.self) { sectionIndexBackgroundColor = color }
        if let color = coder.decoded("UISectionIndexTrackingBackgroundColor", as: UIColor.self) {
            sectionIndexTrackingBackgroundColor = color
        }
        sectionIndexMinimumDisplayRowCount = coder.decodeInteger(forKey: "UISectionIndexMinimumDisplayRowCount")
        if coder.containsValue(forKey: "UISeparatorInset") { separatorInset = coder.decodeUIEdgeInsets(forKey: "UISeparatorInset") }
        isSpringLoaded = coder.decodeBool(forKey: "UISpringLoaded")
        table.cellPrototypes = PrototypeNibs(coder, "UITableViewCellPrototypeNibs", external: "UITableViewCellPrototypeNibExternalObjects")
        table.headerFooterPrototypes = PrototypeNibs(coder, "UITableViewHeaderFooterPrototypeNibs",
                                                     external: "UITableViewHeaderFooterPrototypeNibExternalObjects")
        for (identifier, nib) in table.cellPrototypes.nibs { register(nib, forCellReuseIdentifier: identifier) }
        for (identifier, nib) in table.headerFooterPrototypes.nibs { register(nib, forHeaderFooterViewReuseIdentifier: identifier) }
        if let reference = SeparatorInsetReference(rawValue: coder.decodeInteger(forKey: "UISeparatorInsetReference")) {
            separatorInsetReference = reference
        }
    }

    /// Writes the style, separators, sizes, selection, index colors and the header, footer and background views.
    @nonobjc func encodeTable(to coder: NSCoder) {
        coder.encode(style.rawValue, forKey: "UITableViewStyle")
        // Grouped and inset grouped tables are both written as grouped under the older key.
        coder.encode(style == .plain ? 0 : 1, forKey: "UIStyle")
        // QUIRK: a single line is written under the two older separator style keys, no separator under the
        // newest only, and the etched line under all three. Observed by archiving tables on Mac Catalyst 27.0,
        // pinned by runCollectionArchivingTests.
        let separator = separatorStyle.rawValue
        if separatorStyle != .none {
            coder.encode(separator, forKey: "UISeparatorStyle")
            coder.encode(separator, forKey: "UISeparatorStyleIOS5AndLater")
        }
        if separatorStyle != .singleLine { coder.encode(separator, forKey: "UISeparatorStyleIOS9AndLater") }
        // The sizes, prefetching and the safe area flag are always written.
        coder.encode(isPrefetchingEnabled, forKey: "UIPrefetchingEnabled")
        coder.encode(Double(rowHeight), forKey: "UIRowHeight")
        coder.encode(Double(sectionHeaderHeight), forKey: "UISectionHeaderHeight")
        coder.encode(Double(sectionFooterHeight), forKey: "UISectionFooterHeight")
        coder.encode(Double(estimatedRowHeight), forKey: "UIEstimatedRowHeight")
        coder.encode(Double(estimatedSectionHeaderHeight), forKey: "UIEstimatedSectionHeaderHeight")
        coder.encode(Double(estimatedSectionFooterHeight), forKey: "UIEstimatedSectionFooterHeight")
        coder.encode(Double(fillerRowHeight), forKey: "UIFillerRowHeight")
        coder.encode(Double(sectionHeaderTopPadding), forKey: "UISectionHeaderTopPadding")
        coder.encode(insetsContentViewsToSafeArea, forKey: "UIInsetsContentViewsToSafeArea")
        if !allowsSelection { coder.encode(false, forKey: "UIAllowsSelection") }
        coder.encodeFlag(allowsMultipleSelection, forKey: "UIAllowsMultipleSelection")
        coder.encodeFlag(allowsSelectionDuringEditing, forKey: "UIAllowsSelectionDuringEditing")
        coder.encodeFlag(allowsMultipleSelectionDuringEditing, forKey: "UIAllowsMultipleSelectionDuringEditing")
        coder.encodeFlag(cellLayoutMarginsFollowReadableWidth, forKey: "UICellLayoutMarginsFollowReadableWidth")
        coder.encodeFlag(isSpringLoaded, forKey: "UISpringLoaded")
        coder.encodeIfPresent(tableHeaderView, forKey: "UITableHeaderView")
        coder.encodeIfPresent(tableFooterView, forKey: "UITableFooterView")
        if let backgroundView {
            coder.encode(backgroundView, forKey: "UIBackgroundView")
            coder.encode(true, forKey: "UIUseCustomBackgroundView")
        }
        coder.encodeIfPresent(separatorColor, forKey: "UISeparatorColor")
        coder.encodeIfPresent(sectionIndexColor, forKey: "UISectionIndexColor")
        coder.encodeIfPresent(sectionIndexBackgroundColor, forKey: "UISectionIndexBackgroundColor")
        coder.encodeIfPresent(sectionIndexTrackingBackgroundColor, forKey: "UISectionIndexTrackingBackgroundColor")
        if sectionIndexMinimumDisplayRowCount != 0 {
            coder.encode(sectionIndexMinimumDisplayRowCount, forKey: "UISectionIndexMinimumDisplayRowCount")
        }
        if table.separatorInsetIsSet { coder.encode(__NSStringFromUIEdgeInsets(separatorInset), forKey: "UISeparatorInset") }
        coder.encode(separatorInsetReference.rawValue, forKey: "UISeparatorInsetReference")
    }
}

// MARK: UITableViewCell

extension UITableViewCell {
    /// Reads the cell's views, taking the archived content view and labels in place of new ones, and its
    /// accessories, indentation, selection style, separator inset and focus style.
    @nonobjc func decodeCell(from coder: NSCoder) {
        if let view = coder.decoded("UIBackgroundView", as: UIView.self) { backgroundView = view }
        if let view = coder.decoded("UISelectedBackgroundView", as: UIView.self) { selectedBackgroundView = view }
        if let view = coder.decoded("UIMultipleSelectionBackgroundView", as: UIView.self) { multipleSelectionBackgroundView = view }
        if let view = coder.decoded("UICustomAccessoryView", as: UIView.self) { accessoryView = view }
        showsReorderControl = coder.decodeBool(forKey: "UIShowsReorderControl")
        indentationLevel = coder.decodeInteger(forKey: "UIIndentationLevel")
        indentationWidth = CGFloat(coder.decodedDouble("UIIndentationWidth", default: 10))
        if let style = SelectionStyle(rawValue: coder.decodedInteger("UISelectionStyle", default: SelectionStyle.default.rawValue)) {
            selectionStyle = style
        }
        if let type = AccessoryType(rawValue: coder.decodeInteger(forKey: "UIAccessoryType")) { accessoryType = type }
        if let type = AccessoryType(rawValue: coder.decodeInteger(forKey: "UIEditingAccessoryType")) { editingAccessoryType = type }
        if coder.containsValue(forKey: "UISeparatorInset") { separatorInset = coder.decodeUIEdgeInsets(forKey: "UISeparatorInset") }
        if let style = FocusStyle(rawValue: coder.decodeInteger(forKey: "UIFocusStyle")) { focusStyle = style }
        if let style = EditingStyle(rawValue: coder.decodeInteger(forKey: "UIEditingStyle")) { cell.editingStyle = style }
        decodeContent(from: coder)
    }

    /// Writes the cell's style, identifier, views, accessories, indentation, selection style, separator inset
    /// and focus style.
    @nonobjc func encodeCell(to coder: NSCoder) {
        if cell.style != .default { coder.encode(cell.style.rawValue, forKey: "UITableViewCellStyle") }
        coder.encodeIfPresent(reuseIdentifier, forKey: "UIReuseIdentifier")
        coder.encode(contentView, forKey: "UIContentView")
        coder.encodeIfPresent(cell.textLabel, forKey: "UITextLabel")
        coder.encodeIfPresent(cell.detailTextLabel, forKey: "UIDetailTextLabel")
        coder.encodeIfPresent(cell.imageView, forKey: "UIImageView")
        coder.encodeIfPresent(backgroundView, forKey: "UIBackgroundView")
        coder.encodeIfPresent(selectedBackgroundView, forKey: "UISelectedBackgroundView")
        coder.encodeIfPresent(multipleSelectionBackgroundView, forKey: "UIMultipleSelectionBackgroundView")
        coder.encodeIfPresent(accessoryView, forKey: "UICustomAccessoryView")
        coder.encodeFlag(showsReorderControl, forKey: "UIShowsReorderControl")
        if indentationLevel != 0 { coder.encode(indentationLevel, forKey: "UIIndentationLevel") }
        if indentationWidth != 10 { coder.encode(Double(indentationWidth), forKey: "UIIndentationWidth") }
        if selectionStyle != .default { coder.encode(selectionStyle.rawValue, forKey: "UISelectionStyle") }
        if accessoryType != .none { coder.encode(accessoryType.rawValue, forKey: "UIAccessoryType") }
        if editingAccessoryType != .none { coder.encode(editingAccessoryType.rawValue, forKey: "UIEditingAccessoryType") }
        if !insetsEqual(cell.separatorInset, .zero) { coder.encode(__NSStringFromUIEdgeInsets(cell.separatorInset), forKey: "UISeparatorInset") }
        if focusStyle != .default { coder.encode(focusStyle.rawValue, forKey: "UIFocusStyle") }
        if cell.editingStyle != .none { coder.encode(cell.editingStyle.rawValue, forKey: "UIEditingStyle") }
        encodeContent(to: coder)
    }
}

// MARK: UITableViewHeaderFooterView

extension UITableViewHeaderFooterView {
    /// Writes the identifier, the content view, the label and the background view, and what the table showing the
    /// view told it.
    @nonobjc func encodeHeaderFooter(to coder: NSCoder) {
        coder.encodeIfPresent(reuseIdentifier, forKey: "UIReuseIdentifier")
        coder.encode(contentView, forKey: "UIContentView")
        coder.encodeIfPresent(headerFooter.textLabel, forKey: "UILabel")
        coder.encodeIfPresent(headerFooter.detailTextLabel, forKey: "UIDetailLabel")
        coder.encodeIfPresent(backgroundView, forKey: "UIBackgroundView")
        encodeContent(to: coder)
        // QUIRK: a view in a table writes the table's style, whether it is a header, whether it floats over the
        // rows and the natural alignment; one outside a table writes no style and no alignment. The title width
        // is unlimited in both. Observed by archiving header and footer views on Mac Catalyst 27.0, pinned by
        // runCollectionArchivingTests and runTableTitleTests.
        coder.encode(headerFooter.tableStyle, forKey: "UITableViewStyle")
        coder.encode(headerFooter.floating, forKey: "UIFloating")
        coder.encode(headerFooter.isHeader, forKey: "UIIsHeader")
        coder.encode(headerFooter.textAlignment, forKey: "UITextAlignment")
        coder.encode(Double.greatestFiniteMagnitude, forKey: "UIMaxTitleWidth")
    }
}

// MARK: UICollectionView

extension UICollectionView {
    /// Reads the background view and the selection flags; the layout is read before the view is set up.
    @nonobjc func decodeCollection(from coder: NSCoder) {
        if let view = coder.decoded("UIBackgroundView", as: UIView.self) { backgroundView = view }
        allowsSelection = coder.decodedBool("UIAllowsSelection", default: true)
        allowsMultipleSelection = coder.decodeBool(forKey: "UIAllowsMultipleSelection")
        // QUIRK: a collection view from an archive allows selecting while editing unless the archive says otherwise, and no archive
        // the system writes does; observed on Mac Catalyst 27.0, pinned by runCellReadBackTests.
        allowsSelectionDuringEditing = coder.decodedBool("UIAllowsSelectionDuringEditing", default: true)
        allowsMultipleSelectionDuringEditing = coder.decodeBool(forKey: "UIAllowsMultipleSelectionDuringEditing")
        isPrefetchingEnabled = coder.decodedBool("UICollectionViewPrefetchingEnabled", default: true)
        isSpringLoaded = coder.decodeBool(forKey: "UISpringLoaded")
        collection.cellPrototypes = PrototypeNibs(coder, "UICollectionViewCellNibDict", external: "UICollectionViewCellPrototypeNibExternalObjects")
        collection.supplementaryPrototypes = PrototypeNibs(coder, "UICollectionViewSupplementaryViewNibDict",
                                                           external: "UICollectionViewSupplementaryViewPrototypeNibExternalObjects")
        for (identifier, nib) in collection.cellPrototypes.nibs { register(nib, forCellWithReuseIdentifier: identifier) }
        for (name, nib) in collection.supplementaryPrototypes.nibs {
            // A supplementary view's name is its kind and its identifier.
            guard let key = PrototypeNibs.supplementaryKey(name) else { continue }
            register(nib, forSupplementaryViewOfKind: key.kind ?? "", withReuseIdentifier: key.identifier)
        }
    }

    /// Writes the layout, the background view, the selection flags, prefetching and spring loading.
    @nonobjc func encodeCollection(to coder: NSCoder) {
        coder.encode(collectionViewLayout, forKey: "UICollectionLayout")
        coder.encodeIfPresent(backgroundView, forKey: "UIBackgroundView")
        if !allowsSelection { coder.encode(false, forKey: "UIAllowsSelection") }
        coder.encodeFlag(allowsMultipleSelection, forKey: "UIAllowsMultipleSelection")
        coder.encodeFlag(allowsSelectionDuringEditing, forKey: "UIAllowsSelectionDuringEditing")
        coder.encodeFlag(allowsMultipleSelectionDuringEditing, forKey: "UIAllowsMultipleSelectionDuringEditing")
        // QUIRK: user-initiated multiple selection is always written as allowed. Observed by archiving
        // collection views on Mac Catalyst 27.0, pinned by runCollectionArchivingTests.
        coder.encode(true, forKey: "UIAllowsUserInitiatedMultipleSelection")
        coder.encode(isPrefetchingEnabled, forKey: "UICollectionViewPrefetchingEnabled")
        coder.encodeFlag(isSpringLoaded, forKey: "UISpringLoaded")
    }
}

// MARK: UICollectionViewCell

extension UICollectionViewCell {
    /// Reads the background views.
    @nonobjc func decodeCollectionCell(from coder: NSCoder) {
        if let view = coder.decoded("UIBackgroundView", as: UIView.self) { backgroundView = view }
        if let view = coder.decoded("UISelectedBackgroundView", as: UIView.self) { selectedBackgroundView = view }
        decodeContent(from: coder)
    }

    /// Writes the content view and the background views.
    @nonobjc func encodeCollectionCell(to coder: NSCoder) {
        coder.encode(contentView, forKey: "UIContentView")
        coder.encodeIfPresent(backgroundView, forKey: "UIBackgroundView")
        coder.encodeIfPresent(selectedBackgroundView, forKey: "UISelectedBackgroundView")
        encodeContent(to: coder)
    }
}
