#if os(macOS)
import AppKitPrivate
import CoreText
import Foundation
import QuartzCore

// Methods that no header declares and that programs call on AppKit's classes.
// QUIRK: their names, types and results were observed on macOS 27.0.1 through
// the runtime and by calling them, and are pinned by PrivateMemberTests. Those
// without a visible result there do nothing here either.

/// What the methods below keep for one object.
private final class PrivateMemberState {
    var maximumNumberOfLines = 0
    var buttonImageSource: NSObject?
    var cornerRadius: CGFloat = 0
    var drawsOwnDescendants = false
    var hiddenSeparatorEdges: Set<UInt> = [0, 2]
    var bottomCornerRounded = true
    var allowedPocketEdges = 3
    var alwaysShownPocketEdges = 0
    var pocketStyles: [Int: Int] = [:]
    var revealsOnEdgeHover: Bool?
    var firstMoveableItemIndex = 0
    var principalItemWidthRatio: CGFloat = -1
    var allowsButtonRepresentation = true
    var defaultItems: NSSet = []
    var suppressesLessFocusedBars = false
    var suppressesMoreFocusedBars = false
}

nonisolated(unsafe) private var privateMemberKey: UInt8 = 0

/// The state kept for an object, made the first time it is asked for.
private func memberState(_ object: AnyObject) -> PrivateMemberState {
    if let state = objc_getAssociatedObject(object, &privateMemberKey) as? PrivateMemberState { return state }
    let state = PrivateMemberState()
    objc_setAssociatedObject(object, &privateMemberKey, state, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    return state
}

// MARK: - Cells

extension NSCell {
    /// The field editor's text needs no correction before editing ends.
    @objc(_validateEditing:) func privateValidateEditing(_ editor: NSText?) {}
    /// The attributes the cell's text is drawn with; the font is also there as the one asked for.
    @objc(_textAttributes) func privateTextAttributes() -> [NSAttributedString.Key: Any] {
        var attributes = textAttributes(color: displayColor(nil))
        attributes[NSAttributedString.Key("NSOriginalFont")] = attributes[.font]
        return attributes
    }
    /// Sets the control the cell is in.
    @objc(_setControlView:) func privateSetControlView(_ view: NSView?) { controlView = view }
}

extension NSSearchFieldCell {
    /// The plain placeholder.
    @objc(_placeholderString) func privatePlaceholderString() -> String? { placeholderString }
    /// The styled placeholder.
    @objc(_placeholderAttributedString) func privatePlaceholderAttributedString() -> NSAttributedString? { placeholderAttributedString }
    /// The menu the search menu is made from.
    @objc(_searchMenuTemplate) func privateSearchMenuTemplate() -> NSMenu? { searchMenuTemplate }
    /// The search menu is read from its template each time it opens, so there is nothing to bring up to date.
    @objc(_updateSearchMenu) func privateUpdateSearchMenu() {}
}

extension NSButtonCell {
    /// Default buttons do not pulse.
    @objc(_isAnimatingDefaultCell) func privateIsAnimatingDefaultCell() -> Bool { false }
    /// Where the pulse of default buttons is; at its start.
    @objc(_defaultButtonCycleValue) class func privateDefaultButtonCycleValue() -> Double { 0 }
    /// No cell asks to be drawn regularly.
    @objc(_wantsHeartBeat) func privateWantsHeartBeat() -> Bool { false }
    /// How many lines the title may take; 0 is the standard number.
    @objc(_maximumNumberOfLines) func privateMaximumNumberOfLines() -> Int { memberState(self).maximumNumberOfLines }
    /// Sets how many lines the title may take.
    @objc(_setMaximumNumberOfLines:) func privateSetMaximumNumberOfLines(_ lines: Int) {
        guard memberState(self).maximumNumberOfLines != lines else { return }
        memberState(self).maximumNumberOfLines = lines
        controlView?.needsDisplay = true
    }
    /// Whether the image position leaves room for a title and there is one.
    @objc(_hasTitle) func privateHasTitle() -> Bool { imagePosition != .imageOnly && !title.isEmpty }
    /// Whether the image position leaves room for an image, even with none set.
    @objc(_hasImage) func privateHasImage() -> Bool { imagePosition != .noImage }
    /// Whether the border is drawn now: a transparent button still answers yes.
    @objc(_shouldDrawBezel) func privateShouldDrawBezel() -> Bool { isBordered && !showsBorderOnlyWhileMouseInside }
    /// The object that was given to supply images.
    @objc(_buttonImageSource) func privateButtonImageSource() -> NSObject? { memberState(self).buttonImageSource }
    /// Keeps an object that supplies images.
    @objc(_setButtonImageSource:) func privateSetButtonImageSource(_ source: NSObject?) { memberState(self).buttonImageSource = source }
}

extension NSTableHeaderCell {
    /// The image a table sets to show its sort.
    @objc(_indicatorImage) func privateIndicatorImage() -> NSImage? { indicatorImage }
    /// Draws the header's background, then its content.
    @objc(_drawThemeContents:highlighted:inView:) func privateDrawThemeContents(_ frame: NSRect, highlighted: Bool, in view: NSView?) {
        drawHeaderBackground(frame, highlighted: highlighted)
        if let view { drawInterior(withFrame: frame, in: view) }
    }
}

extension NSSegmentedCell {
    /// A segment's rectangle in the cell's frame; empty for a segment there is not.
    @objc(_rectForSegment:inFrame:) func privateRect(forSegment segment: Int, inFrame frame: NSRect) -> NSRect {
        let frames = segmentFrames(in: frame)
        return frames.indices.contains(segment) ? frames[segment] : .zero
    }
}

// MARK: - Buttons, bars and items

extension NSButton {
    /// A button's border shape and its older number: the two swap 1 and 2, keep 3, and take anything else for 0.
    @nonobjc private static func otherBorderShape(_ value: Int) -> Int { [0, 2, 1, 3].indices.contains(value) ? [0, 2, 1, 3][value] : 0 }
    /// The automatic shape.
    @objc(defaultBorderShape) class func privateDefaultBorderShape() -> Int { 0 }
    /// The border shape by its older number.
    @available(macOS 26.0, *) @objc(_borderShape) func privateBorderShape() -> Int { Self.otherBorderShape(borderShape.rawValue) }
    /// Sets the border shape by its older number.
    @available(macOS 26.0, *) @objc(_setBorderShape:) func privateSetBorderShape(_ value: Int) {
        borderShape = NSControl.BorderShape(rawValue: Self.otherBorderShape(value)) ?? .automatic
    }
}

extension NSStatusBar {
    /// A new item; the priority that orders items is not used, as they are in the order they are made.
    @objc(_statusItemWithLength:withPriority:) func privateStatusItem(withLength length: CGFloat, priority: Int) -> NSStatusItem { statusItem(withLength: length) }
    /// The background style of an item, the same when it is highlighted.
    @objc(backgroundStyleForHighlight:) func privateBackgroundStyle(forHighlight highlight: Bool) -> Int { 0 }
}

extension NSStatusItem {
    /// Hides or shows the item.
    @objc(_setHidden:) func privateSetHidden(_ hidden: Bool) { isVisible = !hidden }
}

extension NSToolbar {
    /// Whether an identifier in a toolbar's list is passed over: only the old separator is.
    @objc(_shouldIgnoreItemIdentifier:) class func privateShouldIgnoreItemIdentifier(_ identifier: String?) -> Bool { identifier == "NSToolbarSeparatorItem" }
    /// Keeps the first item that may be moved.
    @objc(_setFirstMoveableItemIndex:) func privateSetFirstMoveableItemIndex(_ index: Int) { memberState(self).firstMoveableItemIndex = index }
    /// The part of the window's width the principal item prefers; -1 when it has no preference.
    @objc var preferredPrincipalItemWidthRatio: CGFloat {
        get { memberState(self).principalItemWidthRatio }
        set { memberState(self).principalItemWidthRatio = newValue }
    }
}

extension NSSearchToolbarItem {
    /// Whether the search field may shrink to a button.
    @objc var allowsButtonRepresentation: Bool {
        get { memberState(self).allowsButtonRepresentation }
        set { memberState(self).allowsButtonRepresentation = newValue }
    }
}

extension NSTouchBar {
    /// The items the bar was given directly.
    @objc var defaultItems: NSSet? {
        get { memberState(self).defaultItems }
        set { memberState(self).defaultItems = newValue?.copy() as? NSSet ?? [] }
    }
    /// Whether bars further from the focus are left out.
    @objc var suppressesLessFocusedBars: Bool {
        get { memberState(self).suppressesLessFocusedBars }
        set { memberState(self).suppressesLessFocusedBars = newValue }
    }
    /// Whether bars nearer to the focus are left out.
    @objc var suppressesMoreFocusedBars: Bool {
        get { memberState(self).suppressesMoreFocusedBars }
        set { memberState(self).suppressesMoreFocusedBars = newValue }
    }
}

extension NSDockTile {
    /// The tile's picture never comes from the icon services.
    @objc(setUsesIconServices:) func privateSetUsesIconServices(_ uses: Bool) {}
}

// MARK: - Fonts and images

extension NSFont {
    /// Smoothing has no size limit to bring up to date.
    @objc(_updateAntialiasingThreshold) class func privateUpdateAntialiasingThreshold() {}
    /// The width of a line of text in the font.
    @objc(widthOfString:) func privateWidth(of string: String?) -> CGFloat {
        ((string ?? "") as NSString).size(withAttributes: [.font: self]).width
    }
    /// The font of a text style, with traits added.
    @objc(preferredFontForTextStyle:addingSymbolicTraits:) class func privatePreferredFont(forTextStyle style: String, addingSymbolicTraits traits: UInt32) -> NSFont {
        let font = preferredFont(forTextStyle: NSFont.TextStyle(rawValue: style), options: [:])
        guard traits != 0 else { return font }
        let all = font.fontDescriptor.symbolicTraits.union(NSFontDescriptor.SymbolicTraits(rawValue: traits))
        return self.font(descriptor: font.fontDescriptor.withSymbolicTraits(all), size: font.pointSize) ?? font
    }
    /// The number Core Text has for the font.
    @objc(_atsFontID) func privateATSFontID() -> UInt32 { UInt32(CTFontGetPlatformFont(CoreTextBridge.font(_coreTextFont), nil)) }
    /// A font never pretends to have a fixed pitch.
    @objc(_isFakeFixedPitch) func privateIsFakeFixedPitch() -> Bool { false }
    /// Whether the font has a glyph of this number.
    @objc(glyphIsEncoded:) func privateGlyphIsEncoded(_ glyph: UInt16) -> Bool { Int(glyph) < numberOfGlyphs }
}

extension NSImage {
    /// Whether the image is a symbol.
    @objc(_isSymbolImage) func privateIsSymbolImage() -> Bool { extras.isSymbol }
    /// A symbol by name, those that are not public included when the provider has them.
    @objc(imageWithPrivateSystemSymbolName:accessibilityDescription:) class func privateSystemSymbol(named name: String?, accessibilityDescription: String?) -> NSImage? {
        name.flatMap { NSImage(systemSymbolName: $0, accessibilityDescription: accessibilityDescription) }
    }
    /// A symbol by name, without a description.
    @objc(_imageWithSystemSymbolName:) class func privateSystemSymbol(named name: String?) -> NSImage? { privateSystemSymbol(named: name, accessibilityDescription: nil) }
}

// MARK: - Application and menus

extension NSApplication {
    /// Whether a test tool started the application; it never does here.
    @objc(isLaunchedForTesting) func privateIsLaunchedForTesting() -> Bool { false }
    /// Panels keep their own activation.
    @objc(_setAllPanelsNonactivating:) func privateSetAllPanelsNonactivating(_ nonactivating: Bool) {}
    /// The key window.
    @objc(_keyWindow) func privateKeyWindow() -> NSWindow? { keyWindow }
    /// Whether a modal window runs.
    @objc(_isRunningModal) func privateIsRunningModal() -> Bool { modalWindow != nil }
    /// Whether a window that is modal for the whole application runs.
    @objc(_isRunningAppModal) func privateIsRunningAppModal() -> Bool { modalWindow != nil }
    /// The first item of the main menu is the application's menu, whatever is said here.
    @objc(setAppleMenu:) func privateSetAppleMenu(_ menu: NSMenu?) {}
}

extension NSMenu {
    /// A menu made by a program has no name.
    @objc(_menuName) func privateMenuName() -> String? { nil }
    /// Fills part of the current context with the label color, clipped.
    private class func fillHelp(_ rect: NSRect, clip: NSRect, alpha: CGFloat) {
        guard NSGraphicsContext.current != nil else { return }
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        NSBezierPath(rect: clip).addClip()
        NSColor.labelColor.withAlphaComponent(alpha).setFill()
        rect.fill()
    }
    /// Shades the results of a search in the Help menu.
    @objc(_drawOverlayForMenuHelpResultsInRect:withClipRect:flags:) class func privateDrawHelpOverlay(_ rect: NSRect, clip: NSRect, flags: UInt) {
        fillHelp(rect, clip: clip, alpha: 0.06)
    }
    /// Draws the line between groups of results in the Help menu.
    @objc(_drawHelpResultsSeparatorInRect:withClipRect:flags:) class func privateDrawHelpSeparator(_ rect: NSRect, clip: NSRect, flags: UInt) {
        fillHelp(NSRect(x: rect.minX, y: rect.midY, width: rect.width, height: 1), clip: clip, alpha: 0.12)
    }
}

// MARK: - Views

extension NSView {
    /// Whether another view is below this one; a view is not its own ancestor.
    @objc(_isAncestorOfViewIdenticalTo:) func privateIsAncestor(of view: NSView?) -> Bool {
        view.map { $0 !== self && $0.isDescendant(of: self) } ?? false
    }
    /// Follows the key view loop from a view inside this one until it leaves it or comes round. A start outside raises.
    @objc(_findLastViewInKeyViewLoopStartingAtView:) func privateLastKeyView(startingAt start: NSView?) -> NSView? {
        guard var last = start, last.isDescendant(of: self) else {
            NSException(name: .internalInconsistencyException, reason: "The first view is not inside the view that is searched.").raise()
            return nil
        }
        var seen = [ObjectIdentifier(last)] as Set
        while let next = last.nextKeyView, next.isDescendant(of: self), seen.insert(ObjectIdentifier(next)).inserted { last = next }
        return last
    }
    /// Begins a live resize of this view and all below it.
    @objc(_startLiveResizeAsTopLevel) func privateStartLiveResizeAsTopLevel() {
        guard !extras.inLiveResize else { return }
        extras.inLiveResize = true
        viewWillStartLiveResize()
        for view in subviews { view.privateStartLiveResizeAsTopLevel() }
    }
    /// Ends a live resize of this view and all below it.
    @objc(_endLiveResizeAsTopLevel) func privateEndLiveResizeAsTopLevel() {
        guard extras.inLiveResize else { return }
        extras.inLiveResize = false
        viewDidEndLiveResize()
        for view in subviews { view.privateEndLiveResizeAsTopLevel() }
    }
    /// The same, for a view whose window is not being resized.
    @objc(_startLiveResize) func privateStartLiveResize() { privateStartLiveResizeAsTopLevel() }
    /// The end of that.
    @objc(_endLiveResize) func privateEndLiveResize() { privateEndLiveResizeAsTopLevel() }
    /// A clip or scroll view shows a rectangle of a view inside it; others do nothing.
    @objc(_scrollRectToVisible:fromView:) func privateScroll(_ rect: UnsafePointer<NSRect>?, from view: NSView?) -> Bool {
        guard let rect, let view, let content = (self as? NSClipView)?.documentView ?? (self as? NSScrollView)?.documentView else { return false }
        return content.scrollToVisible(content.convert(rect.pointee, from: view))
    }
    /// Sorts the subviews with a comparison.
    @objc(sortSubviewsUsingBlock:) func privateSortSubviews(_ compare: ((NSView, NSView) -> Int)?) {
        guard let compare else { return }
        withoutActuallyEscaping(compare) { compare in
            var compare = compare
            withUnsafeMutablePointer(to: &compare) { pointer in
                sortSubviews({ first, second, context in
                    let compare = context!.assumingMemoryBound(to: ((NSView, NSView) -> Int).self).pointee
                    return ComparisonResult(rawValue: compare(first, second)) ?? .orderedSame
                }, context: UnsafeMutableRawPointer(pointer))
            }
        }
    }
    /// The radius of the view's corners, given to its layer.
    @objc(_cornerRadius) var privateCornerRadius: CGFloat {
        get { memberState(self).cornerRadius }
        @objc(_setCornerRadius:) set {
            guard memberState(self).cornerRadius != newValue else { return }
            memberState(self).cornerRadius = newValue
            layer?.cornerRadius = newValue
            needsDisplay = true
        }
    }
    /// A view keeps no background color of its own to give its layer.
    @objc(_updateLayerBackgroundColorFromView) func privateUpdateLayerBackgroundColor() {}
    /// Empty: layout sets the frame directly.
    @objc(_layoutFrame) func privateLayoutFrame() -> NSRect { .zero }
    /// Every view with a layer draws into it.
    @objc(_drawnByAncestor) func privateDrawnByAncestor() -> Bool { false }
    /// Keeps whether the view draws those below it too.
    @objc(_setDrawsOwnDescendants:) func privateSetDrawsOwnDescendants(_ draws: Bool) {
        guard memberState(self).drawsOwnDescendants != draws else { return }
        memberState(self).drawsOwnDescendants = draws
        needsDisplay = true
    }
}

extension NSSplitView {
    /// Only the name of a saved layout is kept, not the layout.
    @objc(_autosaveSubviewLayoutIfNecessary) func privateAutosaveLayout() {}
}

extension NSRulerView {
    /// Rulers show no tool tips.
    @objc(setDisplaysTooltips:) func privateSetDisplaysTooltips(_ displays: Bool) {}
}

extension NSClipView {
    /// Scrolling is animated by those who ask for it.
    @objc(_setCanAnimateScrolls:) func privateSetCanAnimateScrolls(_ animates: Bool) {}
}

extension NSScrollView {
    /// The edges where content may fade under bars.
    @objc var allowedPocketEdges: Int {
        get { memberState(self).allowedPocketEdges }
        set { memberState(self).allowedPocketEdges = newValue; needsLayout = true }
    }
    /// The edges where the fade shows even when nothing is under it.
    @objc var alwaysShownPocketEdges: Int {
        get { memberState(self).alwaysShownPocketEdges }
        set { memberState(self).alwaysShownPocketEdges = newValue; needsLayout = true }
    }
    /// The style of an edge's fade.
    @objc(scrollPocketStyleOnEdge:) func privatePocketStyle(on edge: Int) -> Int { memberState(self).pocketStyles[edge] ?? 0 }
    /// Sets the style of an edge's fade.
    @objc(setScrollPocketStyle:onEdge:) func privateSetPocketStyle(_ style: Int, on edge: Int) {
        memberState(self).pocketStyles[edge] = style
        needsLayout = true
    }
    /// Lays out the header and corner views.
    @objc(_fixHeaderAndCornerViews) func privateFixHeaderAndCornerViews() { tile() }
}

extension NSScroller {
    /// Where a part is drawn, the same as where it is.
    @objc(_drawingRectForPart:) func privateDrawingRect(forPart part: UInt) -> NSRect { NSScroller.Part(rawValue: part).map { rect(for: $0) } ?? .zero }
    /// Draws again, as the window became key or no longer is.
    @objc(_windowChangedKeyState) func privateWindowChangedKeyState() { needsDisplay = true }
}

extension NSScrollEdgeEffectStyle {
    /// The style for an accessory bar's older number: 500 is soft and anything else automatic.
    @objc(fromAccessoryBarBackgroundValue:) class func privateStyle(fromAccessoryBarBackground value: UInt) -> NSScrollEdgeEffectStyle { value == 500 ? .soft : .automatic }
    /// The older number: 500 for soft, 1000 for the others.
    @objc(_equivalentAccessoryBarBackgroundValue) func privateAccessoryBarBackground() -> UInt { isSoft ? 500 : 1000 }
}

extension NSSplitViewItemAccessoryViewController {
    /// The older number of the edge effect the accessory prefers.
    @objc(_barBackgroundRequirement) func privateBarBackgroundRequirement() -> UInt { preferredScrollEdgeEffectStyle.privateAccessoryBarBackground() }
    /// Sets the edge effect by its older number.
    @objc(_setBarBackgroundRequirement:) func privateSetBarBackgroundRequirement(_ value: UInt) {
        preferredScrollEdgeEffectStyle = .privateStyle(fromAccessoryBarBackground: value)
    }
}

extension NSSplitViewItem {
    /// Whether a collapsed item shows when the pointer is at the screen's edge in full screen; sidebars do.
    @objc var revealsOnEdgeHoverInFullscreen: Bool {
        get { memberState(self).revealsOnEdgeHover ?? (behavior == .sidebar) }
        set { memberState(self).revealsOnEdgeHover = newValue }
    }
    /// The same under an older name.
    @objc var autoHidesWhenFullscreen: Bool {
        get { revealsOnEdgeHoverInFullscreen }
        set { revealsOnEdgeHoverInFullscreen = newValue }
    }
}

extension NSTabViewItem {
    /// Sets the tab view the item is in.
    @objc(_setTabView:) func privateSetTabView(_ tabView: NSTabView?) { itemState.tabView = tabView }
}

extension NSTabView {
    /// Lays out the tabs and the selected item's view.
    @objc(_layoutTabs) func privateLayoutTabs() {
        selectedTabViewItem?.view?.frame = contentRect
        needsDisplay = true
    }
}

extension NSTableView {
    /// Only the name of saved columns is kept, not the columns.
    @objc(_writePersistentTableColumns) func privateWritePersistentTableColumns() {}
    /// There are no saved columns to read.
    @objc(_readPersistentTableColumns) func privateReadPersistentTableColumns() {}
    /// Stops telling of the selection until it is asked for as many times.
    @objc(_disableSelectionPosting) func privateDisableSelectionPosting() { tableModel.selectionPostingOff += 1 }
    /// Tells of the selection again, once if it changed meanwhile; whether it did.
    @objc(_enableSelectionPostingAndPost) func privateEnableSelectionPosting() -> Bool {
        tableModel.selectionPostingOff = max(tableModel.selectionPostingOff - 1, 0)
        guard tableModel.selectionPostingOff == 0, tableModel.selectionPostPending else { return false }
        tableModel.selectionPostPending = false
        postSelectionChange()
        return true
    }
    /// Whether selected rows are highlighted.
    @objc(_shouldHighlightRows) func privateShouldHighlightRows() -> Bool { selectionHighlightStyle != .none }
    /// Where a column starts.
    @objc(_locationOfColumn:) func privateLocation(ofColumn column: Int) -> CGFloat { rect(ofColumn: column).minX }
    /// The color a selected cell is highlighted with.
    @objc(_highlightColorForCell:) func privateHighlightColor(for cell: NSCell?) -> NSColor {
        drawsEmphasized ? .alternateSelectedControlColor : .secondarySelectedControlColor
    }
}

// MARK: - Windows

extension NSWindow {
    /// The default button does not pulse, so it is never paused.
    @objc(_defaultButtonPaused) func privateDefaultButtonPaused() -> Bool { false }
    /// Keeps whether the bottom corners are round.
    @objc(setBottomCornerRounded:) func privateSetBottomCornerRounded(_ rounded: Bool) { memberState(self).bottomCornerRounded = rounded }
    /// Whether the window looks active, as the main or the key window does.
    @objc(_hasActiveAppearanceIgnoringKeyFocus) func privateHasActiveAppearance() -> Bool { isMainWindow || isKeyWindow }
    /// Whether the window's controls look active.
    @objc(_hasActiveControls) func privateHasActiveControls() -> Bool { isMainWindow || isKeyWindow }
    /// Whether the window looks like the main window.
    @objc(_hasMainAppearance) func privateHasMainAppearance() -> Bool { isMainWindow }
    /// Whether the window looks like the key window.
    @objc(_hasKeyAppearance) func privateHasKeyAppearance() -> Bool { isKeyWindow }
    /// Whether the window is being resized.
    @objc(_inLiveResize) func privateInLiveResize() -> Bool { inLiveResize }
    /// Begins a live resize of the window and its views.
    @objc(_startLiveResize) func privateStartLiveResize() {
        guard !settings.inLiveResize else { return }
        settings.inLiveResize = true
        contentView?.privateStartLiveResizeAsTopLevel()
    }
    /// Ends a live resize of the window and its views.
    @objc(_endLiveResize) func privateEndLiveResize() {
        guard settings.inLiveResize else { return }
        settings.inLiveResize = false
        contentView?.privateEndLiveResizeAsTopLevel()
    }
    /// The view around the content.
    @objc(_borderView) func privateBorderView() -> NSView? { contentView?.superview }
    /// The content is part of the window's shadow, which is made again.
    @objc(_setContentHasShadow:) func privateSetContentHasShadow(_ hasShadow: Bool) { invalidateShadow() }
    /// Shows or hides the line between the content and the bar at an edge.
    @objc(setShowsContentSeparator:forEdge:) func privateSetShowsContentSeparator(_ shows: Bool, forEdge edge: UInt) {
        if shows { memberState(self).hiddenSeparatorEdges.remove(edge) } else { memberState(self).hiddenSeparatorEdges.insert(edge) }
    }
    /// Whether that line shows; at the top and bottom unless it was changed.
    @objc(showsContentSeparatorForEdge:) func privateShowsContentSeparator(forEdge edge: UInt) -> Bool { !memberState(self).hiddenSeparatorEdges.contains(edge) }
    /// The standard thickness of a bottom bar, 24 points for a small one (0) and 34 for a large one (1); other edges and sizes have none.
    @objc(standardContentBorderThicknessForEdge:borderSize:styleMask:) class func privateBorderThickness(forEdge edge: UInt, borderSize: UInt, styleMask: UInt) -> CGFloat {
        guard edge == NSRectEdge.minY.rawValue else { return 0 }
        return borderSize == 0 ? 24 : borderSize == 1 ? 34 : 0
    }
    /// Windows have no grow box.
    @objc(_growBoxRect) func privateGrowBoxRect() -> NSRect { .zero }
    /// Whether a sheet is attached.
    @objc(_runningDocModal) func privateRunningDocModal() -> Bool { attachedSheet != nil }
    /// The context that draws in the window.
    @objc(_threadContext) func privateThreadContext() -> NSGraphicsContext? { graphicsContext }
}

// MARK: - Text

extension NSTextStorage {
    /// Whether an editing was begun and not ended.
    @objc(_isEditing) func privateIsEditing() -> Bool { isInEditing }
}

extension NSTextView {
    /// What views of the same text share is kept by each view, so a view answers for itself.
    @objc(_sharedData) func privateSharedData() -> NSTextView { self }
    /// A Highlight item with the colors to choose from in its submenu.
    @objc(_textHighlightMenuItems) class func privateTextHighlightMenuItems() -> [NSMenuItem] {
        let action = NSSelectorFromString("highlight:")
        let colors = NSMenu()
        colors.addItem(withTitle: "Accent", action: action, keyEquivalent: "")
        colors.addItem(.separator())
        for name in ["Purple", "Pink", "Orange", "Mint", "Blue"] { colors.addItem(withTitle: name, action: action, keyEquivalent: "") }
        let item = NSMenuItem(title: "Highlight", action: action, keyEquivalent: "")
        item.submenu = colors
        return [item]
    }
}
#endif
