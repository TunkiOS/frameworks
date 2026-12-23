import AppKit
import Foundation

// What a nib keeps of each kind of view, control, cell and object: the
// interface file below, written for this test, sets a value of nearly every
// key, is compiled with the installed ibtool, and every value read back is
// compared with what the system's AppKit gives for the same file.
// QUIRK: the expected lines were read from the system's AppKit on macOS 27.0
// loading the compiled file through its public API.

@objc(NibStateOwner) final class NibStateOwner: NSObject {
    @objc var window: NSWindow?
    @objc var stack: NSStackView?
    @objc var split: NSSplitView?
    @objc var scroll: NSScrollView?
    @objc var table: NSTableView?
    @objc var text: NSTextView?
    @objc var tabs: NSTabView?
    @objc var box: NSBox?
    @objc var slider: NSSlider?
    @objc var progress: NSProgressIndicator?
    @objc var popUp: NSPopUpButton?
    @objc var combo: NSComboBox?
    @objc var segments: NSSegmentedControl?
    @objc var date: NSDatePicker?
    @objc var well: NSColorWell?
    @objc var image: NSImageView?
    @objc var effect: NSVisualEffectView?
    @objc var pinned: NSLayoutConstraint?
    @objc var spaced: NSLayoutConstraint?
    @objc var styled: NSTextField?
    @objc var outline: NSOutlineView?
    @objc var check: NSButton?
    @objc func go(_ sender: Any?) {}
}

/// What the interface file sets, read back from the objects made of it: a name and a value for each.
private func nibState(_ o: NibStateOwner) -> [(String, String)] {
    var lines: [(String, String)] = []
    func say(_ name: String, _ values: Any?...) {
        lines.append((name, values.map { value in
            guard let value else { return "nil" }
            if let number = value as? CGFloat { return "\(Double(number))" }
            if let number = value as? Float { return "\(Double(number))" }
            return "\(value)"
        }.joined(separator: " ")))
    }
    func rgb(_ color: NSColor?) -> String {
        guard let color = color?.usingColorSpace(.sRGB) else { return "nil" }
        return [color.redComponent, color.greenComponent, color.blueComponent].map { "\(Int($0 * 255))" }.joined(separator: ",")
    }
    if let v = o.stack {
        say("stack", v.orientation.rawValue, v.alignment.rawValue, v.distribution.rawValue, v.spacing, v.detachesHiddenViews)
        say("stack insets", v.edgeInsets.top, v.edgeInsets.left, v.edgeInsets.bottom, v.edgeInsets.right)
        say("stack views", v.arrangedSubviews.compactMap { ($0 as? NSTextField)?.stringValue }, v.views(in: .leading).count, v.views(in: .center).count, v.views(in: .trailing).count, v.subviews.count)
        say("stack field", v.arrangedSubviews.first?.contentHuggingPriority(for: .horizontal).rawValue, v.arrangedSubviews.first?.contentHuggingPriority(for: .vertical).rawValue, v.translatesAutoresizingMaskIntoConstraints)
    }
    if let v = o.split {
        say("split", v.isVertical, v.dividerStyle.rawValue, v.autosaveName, v.arrangesAllSubviews, v.arrangedSubviews.count, v.holdingPriorityForSubview(at: 0).rawValue, v.holdingPriorityForSubview(at: 1).rawValue)
    }
    if let v = o.scroll {
        say("scroll", v.borderType.rawValue, v.hasVerticalScroller, v.hasHorizontalScroller, v.autohidesScrollers, v.usesPredominantAxisScrolling)
        say("scroll lines", v.verticalLineScroll, v.verticalPageScroll, v.horizontalLineScroll, v.horizontalPageScroll)
        say("scroll views", v.documentView === o.table, v.contentView.documentView === o.table, v.subviews.filter { $0 is NSClipView }.count, v.subviews.filter { $0 is NSScroller }.count, v.contentView.drawsBackground)
        say("scroller", v.verticalScroller?.superview === v)
    }
    if let v = o.table {
        say("table", v.rowHeight, v.intercellSpacing.width, v.intercellSpacing.height, v.usesAlternatingRowBackgroundColors, v.gridStyleMask.rawValue, v.columnAutoresizingStyle.rawValue)
        say("table choice", v.allowsMultipleSelection, v.allowsEmptySelection, v.allowsColumnReordering, v.allowsColumnResizing, v.allowsColumnSelection, v.autosaveName, v.autosaveTableColumns)
        say("table look", v.style.rawValue, v.selectionHighlightStyle.rawValue, v.floatsGroupRows, v.usesAutomaticRowHeights, v.headerView != nil, v.headerView?.tableView === v, v.enclosingScrollView === o.scroll)
        say("table columns", v.tableColumns.map { "\($0.identifier.rawValue) \($0.title) \(Double($0.width)) \(Double($0.minWidth)) \($0.resizingMask.rawValue) \($0.isEditable) \($0.tableView === v)" })
        let cell = v.makeView(withIdentifier: NSUserInterfaceItemIdentifier("name"), owner: nil) as? NSTableCellView
        say("table cell", cell?.textField?.stringValue, cell?.textField?.superview === cell, cell?.imageView, v.registeredNibsByIdentifier?.keys.map(\.rawValue).sorted())
    }
    if let v = o.outline {
        say("outline", v.indentationPerLevel, v.autosaveExpandedItems, v.outlineTableColumn === v.tableColumns.first, v.outlineTableColumn != nil, v.allowsMultipleSelection, v.rowHeight, v.headerView == nil)
    }
    if let v = o.text {
        say("text", v.string, v.isEditable, v.isSelectable, v.isRichText, v.importsGraphics, v.drawsBackground, v.isVerticallyResizable, v.isHorizontallyResizable)
        say("text sizes", v.minSize.width, v.maxSize.width, v.maxSize.height, v.textContainer?.widthTracksTextView, v.textContainer?.heightTracksTextView, v.textContainer?.containerSize.width)
        let style = v.textStorage.flatMap { $0.length > 0 ? $0.attribute(.paragraphStyle, at: 0, effectiveRange: nil) : nil } as? NSParagraphStyle
        let font = v.textStorage.flatMap { $0.length > 0 ? $0.attribute(.font, at: 0, effectiveRange: nil) : nil } as? NSFont
        say("text style", style?.alignment.rawValue, style?.lineSpacing, style?.lineBreakMode.rawValue, font?.pointSize, v.layoutManager?.firstTextView === v)
    }
    if let v = o.tabs {
        say("tabs", v.tabViewType.rawValue, v.tabViewItems.map(\.label), v.tabViewItems.map { $0.identifier as? String ?? "nil" }, v.selectedTabViewItem?.label, v.selectedTabViewItem?.toolTip, v.allowsTruncatedLabels, v.drawsBackground)
        say("tab views", v.tabViewItems[0].view?.superview === v, v.tabViewItems[1].view?.superview === v, v.tabViewItems[0].tabView === v)
    }
    if let v = o.box {
        say("box", v.boxType.rawValue, v.borderWidth, v.cornerRadius, v.title, v.titlePosition.rawValue, rgb(v.borderColor), rgb(v.fillColor), v.isTransparent, v.contentViewMargins.width, v.contentView?.superview === v)
    }
    if let v = o.slider {
        say("slider", v.minValue, v.maxValue, v.doubleValue, v.altIncrementValue, v.numberOfTickMarks, v.tickMarkPosition.rawValue, v.allowsTickMarkValuesOnly, v.sliderType.rawValue, v.isVertical)
    }
    if let v = o.progress { say("progress", v.minValue, v.maxValue, v.doubleValue, v.isIndeterminate, v.style.rawValue, v.isDisplayedWhenStopped) }
    if let v = o.popUp {
        say("pop-up", v.itemTitles, v.indexOfSelectedItem, v.titleOfSelectedItem, v.pullsDown, v.selectedItem?.tag, v.selectedItem?.state.rawValue, (v.cell as? NSPopUpButtonCell)?.arrowPosition.rawValue, v.preferredEdge.rawValue)
    }
    if let v = o.combo { say("combo", v.stringValue, v.numberOfItems, v.objectValues, v.numberOfVisibleItems, v.completes, v.usesDataSource, v.isEditable, v.hasVerticalScroller) }
    if let v = o.segments {
        say("segments", v.segmentCount, (0..<v.segmentCount).map { v.label(forSegment: $0) ?? "nil" }, (0..<v.segmentCount).map { v.isSelected(forSegment: $0) }, (0..<v.segmentCount).map { v.isEnabled(forSegment: $0) })
        say("segment parts", v.trackingMode.rawValue, v.segmentStyle.rawValue, (0..<v.segmentCount).map { Double(v.width(forSegment: $0)) }, (0..<v.segmentCount).map { v.tag(forSegment: $0) }, v.segmentCount > 1 ? v.toolTip(forSegment: 1) : nil, v.selectedSegment)
    }
    if let v = o.date { say("date", v.datePickerStyle.rawValue, v.datePickerElements.rawValue, v.dateValue.timeIntervalSinceReferenceDate, v.datePickerMode.rawValue, v.drawsBackground, v.isBezeled) }
    if let v = o.well { say("well", rgb(v.color), v.isBordered) }
    if let v = o.image { say("image", v.image != nil, v.imageScaling.rawValue, v.imageAlignment.rawValue, v.imageFrameStyle.rawValue) }
    if let v = o.effect { say("effect", v.material.rawValue, v.blendingMode.rawValue, v.state.rawValue) }
    if let v = o.styled {
        let style = (v.attributedStringValue.length > 0 ? v.attributedStringValue.attribute(.paragraphStyle, at: 0, effectiveRange: nil) : nil) as? NSParagraphStyle
        say("styled", v.stringValue, style?.alignment.rawValue, v.preferredMaxLayoutWidth, v.maximumNumberOfLines, v.controlSize.rawValue)
        say("styled priorities", v.contentCompressionResistancePriority(for: .horizontal).rawValue, v.contentCompressionResistancePriority(for: .vertical).rawValue, v.contentHuggingPriority(for: .vertical).rawValue)
    }
    if let v = o.check { say("check", v.state.rawValue, v.title, v.imagePosition.rawValue, v.image != nil, (v.cell as? NSButtonCell)?.showsStateBy.rawValue, (v.cell as? NSButtonCell)?.highlightsBy.rawValue) }
    for (name, c) in [("pinned", o.pinned), ("spaced", o.spaced)] {
        if let c { say(name, c.firstAttribute.rawValue, c.secondAttribute.rawValue, c.relation.rawValue, c.multiplier, c.constant, c.priority.rawValue, c.isActive, c.secondItem === o.window?.contentView, c.shouldBeArchived) }
    }
    if let v = o.window?.contentView {
        let wide = v.constraints.first { $0.identifier == "wide" }
        say("wide", wide?.multiplier, wide?.relation.rawValue, wide?.priority.rawValue, wide?.firstItem === o.styled)
    }
    if let bar = o.window?.toolbar {
        say("toolbar", bar.identifier, bar.displayMode.rawValue, bar.sizeMode.rawValue, bar.allowsUserCustomization, bar.autosavesConfiguration, bar.isVisible, bar.items.map(\.itemIdentifier.rawValue))
        if let item = bar.items.first { say("toolbar item", item.label, item.paletteLabel, item.toolTip, item.tag, item.image != nil, item.isBordered, item.title, item.action.map(NSStringFromSelector), item.target === o, item.toolbar === bar, item.autovalidates, item.visibilityPriority.rawValue) }
        if bar.items.count > 1 { say("toolbar space", String(describing: type(of: bar.items[1])), bar.items[1].itemIdentifier.rawValue) }
    }
    if let v = o.window { say("window", v.title, v.subtitle, v.styleMask.rawValue, v.isVisible) }
    return lines
}

private let expectedState = #"""
stack|1 5 1 12.0 true
stack insets|3.0 1.0 4.0 2.0
stack views|["One", "Two"] 2 0 0 2
stack field|251.0 750.0 false
split|true 2 splitSave true 2 260.0 250.0
scroll|2 true true true false
scroll lines|27.0 10.0 27.0 10.0
scroll views|true true 2 2 true
scroller|true
table|24.0 17.0 3.0 true 1 0
table choice|false false true true false tableSave true
table look|0 0 true false true true true
table columns|["name Name 80.0 40.0 3 true true", "size Size 60.0 40.0 0 true true"]
table cell|Proto true nil ["name"]
outline|19.0 true true true true 22.0 true
text|Styled words false true true false true true false
text sizes|198.0 500.0 10000000.0 true false 198.0
text style|1 2.0 0 15.0 true
tabs|2 ["First", "Second"] ["a", "b"] Second nil true true
tab views|false true true
box|4 3.0 7.0 Boxed 0 255,0,0 0,255,0 false 0.0 true
slider|10.0 50.0 30.0 0.0 5 1 true 0 false
progress|5.0 80.0 40.0 false 0 false
pop-up|["Item 1", "Item 2", "Item 3"] 1 Item 2 false 9 1 2 1
combo|typed 2 [red, blue] 4 false false true true
segments|3 ["A", "B", "C"] [true, false, true] [true, false, true]
segment parts|1 2 [40.0, 0.0, 0.0] [0, 5, 6] bee 2
date|2 224 1000000.0 0 true true
well|0,0,255 false
image|true 1 2 2
effect|7 1 1
styled| nil 77.0 0 1
styled priorities|250.0 750.0 750.0
check|1 Check 2 true 1 1
pinned|5 5 0 1.0 33.0 1000.0 true true true
spaced|5 5 0 1.0 20.0 1000.0 true true true
wide|0.5 1 600.0 true
toolbar|MainBar 2 1 false false true ["Go", "NSToolbarFlexibleSpaceItem"]
toolbar item|Go Go There goes 3 true true G go: true true true 0
toolbar space|NSToolbarFlexibleSpaceItem NSToolbarFlexibleSpaceItem
window|State Sub 3 false
drawer contentSize|NSSize: {110, 90}
drawer minContentSize|NSSize: {20, 21}
drawer maxContentSize|NSSize: {300, 301}
drawer preferredEdge|2
drawer leadingOffset|4
drawer trailingOffset|6
parent|true
"""#

private let stateXIB = #"""
<?xml version="1.0" encoding="UTF-8"?>
<document type="com.apple.InterfaceBuilder3.Cocoa.XIB" version="3.0" toolsVersion="22505" targetRuntime="MacOSX.Cocoa" propertyAccessControl="none" useAutolayout="YES">
    <dependencies><plugIn identifier="com.apple.InterfaceBuilder.CocoaPlugin" version="22505"/></dependencies>
    <objects>
        <customObject id="-2" userLabel="File's Owner" customClass="NibStateOwner">
            <connections>
                <outlet property="window" destination="w1" id="o1"/>
                <outlet property="stack" destination="sv1" id="o2"/>
                <outlet property="split" destination="sp1" id="o3"/>
                <outlet property="scroll" destination="sc1" id="o4"/>
                <outlet property="table" destination="tb1" id="o5"/>
                <outlet property="text" destination="tx1" id="o6"/>
                <outlet property="tabs" destination="ta1" id="o7"/>
                <outlet property="box" destination="bx1" id="o8"/>
                <outlet property="slider" destination="sl1" id="o9"/>
                <outlet property="progress" destination="pr1" id="o10"/>
                <outlet property="popUp" destination="pu1" id="o11"/>
                <outlet property="combo" destination="cb1" id="o12"/>
                <outlet property="segments" destination="sg1" id="o13"/>
                <outlet property="date" destination="dp1" id="o14"/>
                <outlet property="well" destination="cw1" id="o15"/>
                <outlet property="image" destination="im1" id="o16"/>
                <outlet property="effect" destination="ve1" id="o17"/>
                <outlet property="pinned" destination="lc1" id="o18"/>
                <outlet property="styled" destination="tf3" id="o19"/>
                <outlet property="outline" destination="ol1" id="o20"/>
                <outlet property="check" destination="ck1" id="o21"/>
                <outlet property="spaced" destination="lc4" id="o22"/>
            </connections>
        </customObject>
        <customObject id="-1" userLabel="First Responder" customClass="FirstResponder"/>
        <customObject id="-3" userLabel="Application" customClass="NSObject"/>
        <window title="State" allowsToolTipsWhenApplicationIsInactive="NO" autorecalculatesKeyViewLoop="NO" releasedWhenClosed="NO" visibleAtLaunch="NO" animationBehavior="default" subtitle="Sub" id="w1">
            <windowStyleMask key="styleMask" titled="YES" closable="YES"/>
            <rect key="contentRect" x="196" y="240" width="800" height="600"/>
            <rect key="screenRect" x="0.0" y="0.0" width="1920" height="1055"/>
            <view key="contentView" id="cv1">
                <rect key="frame" x="0.0" y="0.0" width="800" height="600"/>
                <autoresizingMask key="autoresizingMask"/>
                <subviews>
                    <stackView distribution="fillEqually" orientation="vertical" alignment="leading" spacing="12" horizontalStackHuggingPriority="249.99998474121094" verticalStackHuggingPriority="249.99998474121094" detachesHiddenViews="YES" translatesAutoresizingMaskIntoConstraints="NO" id="sv1">
                        <rect key="frame" x="20" y="400" width="200" height="180"/>
                        <subviews>
                            <textField horizontalHuggingPriority="251" verticalHuggingPriority="750" translatesAutoresizingMaskIntoConstraints="NO" id="tf1"><rect key="frame" x="0.0" y="96" width="50" height="16"/><textFieldCell key="cell" lineBreakMode="clipping" title="One" id="tc1"><font key="font" metaFont="system"/></textFieldCell></textField>
                            <textField horizontalHuggingPriority="251" verticalHuggingPriority="750" translatesAutoresizingMaskIntoConstraints="NO" id="tf2"><rect key="frame" x="0.0" y="0.0" width="50" height="16"/><textFieldCell key="cell" lineBreakMode="clipping" title="Two" id="tc2"><font key="font" metaFont="system"/></textFieldCell></textField>
                        </subviews>
                        <edgeInsets key="edgeInsets" left="1" right="2" top="3" bottom="4"/>
                        <visibilityPriorities><integer value="1000"/><integer value="1000"/></visibilityPriorities>
                        <customSpacing><real value="3.4028234663852886e+38"/><real value="3.4028234663852886e+38"/></customSpacing>
                    </stackView>
                    <splitView dividerStyle="thin" vertical="YES" autosaveName="splitSave" fixedFrame="YES" translatesAutoresizingMaskIntoConstraints="NO" id="sp1">
                        <rect key="frame" x="240" y="400" width="201" height="100"/>
                        <autoresizingMask key="autoresizingMask"/>
                        <subviews>
                            <customView fixedFrame="YES" id="sa1"><rect key="frame" x="0.0" y="0.0" width="100" height="100"/><autoresizingMask key="autoresizingMask"/></customView>
                            <customView fixedFrame="YES" id="sa2"><rect key="frame" x="101" y="0.0" width="100" height="100"/><autoresizingMask key="autoresizingMask"/></customView>
                        </subviews>
                        <holdingPriorities><real value="260"/><real value="250"/></holdingPriorities>
                    </splitView>
                    <scrollView fixedFrame="YES" autohidesScrollers="YES" horizontalLineScroll="26" horizontalPageScroll="10" verticalLineScroll="26" verticalPageScroll="10" usesPredominantAxisScrolling="NO" translatesAutoresizingMaskIntoConstraints="NO" id="sc1">
                        <rect key="frame" x="460" y="400" width="200" height="120"/>
                        <autoresizingMask key="autoresizingMask"/>
                        <clipView key="contentView" ambiguous="YES" id="cl1">
                            <rect key="frame" x="1" y="1" width="198" height="118"/>
                            <autoresizingMask key="autoresizingMask" widthSizable="YES" heightSizable="YES"/>
                            <subviews>
                                <tableView verticalHuggingPriority="750" allowsExpansionToolTips="YES" columnAutoresizingStyle="none" alternatingRowBackgroundColors="YES" multipleSelection="NO" emptySelection="NO" autosaveName="tableSave" rowHeight="24" headerView="th1" viewBased="YES" id="tb1">
                                    <rect key="frame" x="0.0" y="0.0" width="198" height="90"/>
                                    <autoresizingMask key="autoresizingMask" widthSizable="YES" heightSizable="YES"/>
                                    <size key="intercellSpacing" width="17" height="3"/>
                                    <color key="backgroundColor" name="controlBackgroundColor" catalog="System" colorSpace="catalog"/>
                                    <tableViewGridLines key="gridStyleMask" vertical="YES"/>
                                    <color key="gridColor" name="gridColor" catalog="System" colorSpace="catalog"/>
                                    <tableColumns>
                                        <tableColumn identifier="name" width="80" minWidth="40" maxWidth="1000" id="c1">
                                            <tableHeaderCell key="headerCell" lineBreakMode="truncatingTail" borderStyle="border" title="Name"><color key="textColor" name="headerTextColor" catalog="System" colorSpace="catalog"/></tableHeaderCell>
                                            <textFieldCell key="dataCell" lineBreakMode="truncatingTail" selectable="YES" editable="YES" title="Text Cell" id="dc1"><font key="font" metaFont="system"/></textFieldCell>
                                            <tableColumnResizingMask key="resizingMask" resizeWithTable="YES" userResizable="YES"/>
                                            <prototypeCellViews>
                                                <tableCellView id="tcv1"><rect key="frame" x="8" y="1" width="80" height="24"/><autoresizingMask key="autoresizingMask" widthSizable="YES" heightSizable="YES"/>
                                                    <subviews><textField fixedFrame="YES" translatesAutoresizingMaskIntoConstraints="NO" id="tct1"><rect key="frame" x="0.0" y="4" width="80" height="16"/><autoresizingMask key="autoresizingMask"/><textFieldCell key="cell" lineBreakMode="truncatingTail" title="Proto" id="tctc1"><font key="font" metaFont="system"/></textFieldCell></textField></subviews>
                                                    <connections><outlet property="textField" destination="tct1" id="oct"/></connections>
                                                </tableCellView>
                                            </prototypeCellViews>
                                        </tableColumn>
                                        <tableColumn identifier="size" width="60" minWidth="40" maxWidth="1000" id="c2">
                                            <tableHeaderCell key="headerCell" lineBreakMode="truncatingTail" borderStyle="border" title="Size"/>
                                            <textFieldCell key="dataCell" lineBreakMode="truncatingTail" title="Text Cell" id="dc2"><font key="font" metaFont="system"/></textFieldCell>
                                        </tableColumn>
                                    </tableColumns>
                                </tableView>
                            </subviews>
                        </clipView>
                        <scroller key="horizontalScroller" hidden="YES" wantsLayer="YES" verticalHuggingPriority="750" horizontal="YES" id="hs1"><rect key="frame" x="1" y="103" width="198" height="16"/><autoresizingMask key="autoresizingMask"/></scroller>
                        <scroller key="verticalScroller" hidden="YES" wantsLayer="YES" verticalHuggingPriority="750" horizontal="NO" id="vs1"><rect key="frame" x="183" y="29" width="16" height="90"/><autoresizingMask key="autoresizingMask"/></scroller>
                        <tableHeaderView key="headerView" wantsLayer="YES" id="th1"><rect key="frame" x="0.0" y="0.0" width="198" height="28"/><autoresizingMask key="autoresizingMask"/></tableHeaderView>
                    </scrollView>
                    <scrollView fixedFrame="YES" borderType="line" hasHorizontalScroller="NO" horizontalLineScroll="10" horizontalPageScroll="10" verticalLineScroll="10" verticalPageScroll="10" translatesAutoresizingMaskIntoConstraints="NO" id="sc2">
                        <rect key="frame" x="20" y="260" width="200" height="120"/>
                        <autoresizingMask key="autoresizingMask"/>
                        <clipView key="contentView" drawsBackground="NO" id="cl2">
                            <rect key="frame" x="1" y="1" width="198" height="118"/>
                            <autoresizingMask key="autoresizingMask" widthSizable="YES" heightSizable="YES"/>
                            <subviews>
                                <textView editable="NO" importsGraphics="NO" richText="YES" verticallyResizable="YES" id="tx1">
                                    <rect key="frame" x="0.0" y="0.0" width="198" height="118"/>
                                    <autoresizingMask key="autoresizingMask" widthSizable="YES" heightSizable="YES"/>
                                    <color key="textColor" name="textColor" catalog="System" colorSpace="catalog"/>
                                    <color key="backgroundColor" name="textBackgroundColor" catalog="System" colorSpace="catalog"/>
                                    <size key="minSize" width="198" height="118"/>
                                    <size key="maxSize" width="500" height="10000000"/>
                                    <attributedString key="textStorage"><fragment content="Styled words"><attributes><font key="NSFont" size="15" name="Helvetica"/><paragraphStyle key="NSParagraphStyle" alignment="center" lineBreakMode="wordWrapping" baseWritingDirection="natural" lineSpacing="2"/></attributes></fragment></attributedString>
                                    <color key="insertionPointColor" name="textColor" catalog="System" colorSpace="catalog"/>
                                </textView>
                            </subviews>
                        </clipView>
                        <scroller key="verticalScroller" wantsLayer="YES" verticalHuggingPriority="750" horizontal="NO" id="vs2"><rect key="frame" x="183" y="1" width="16" height="118"/><autoresizingMask key="autoresizingMask"/></scroller>
                    </scrollView>
                    <tabView fixedFrame="YES" type="bottomTabsBezelBorder" initialItem="ti2" translatesAutoresizingMaskIntoConstraints="NO" id="ta1">
                        <rect key="frame" x="240" y="260" width="200" height="120"/>
                        <autoresizingMask key="autoresizingMask"/>
                        <font key="font" metaFont="system"/>
                        <tabViewItems>
                            <tabViewItem label="First" identifier="a" id="ti1"><view key="view" id="tv1"><rect key="frame" x="10" y="33" width="180" height="74"/><autoresizingMask key="autoresizingMask"/></view></tabViewItem>
                            <tabViewItem label="Second" identifier="b" toolTip="tip" id="ti2"><view key="view" id="tv2"><rect key="frame" x="10" y="33" width="180" height="74"/><autoresizingMask key="autoresizingMask"/></view></tabViewItem>
                        </tabViewItems>
                    </tabView>
                    <box fixedFrame="YES" boxType="custom" borderWidth="3" cornerRadius="7" title="Boxed" titlePosition="noTitle" translatesAutoresizingMaskIntoConstraints="NO" id="bx1">
                        <rect key="frame" x="460" y="260" width="100" height="80"/>
                        <autoresizingMask key="autoresizingMask"/>
                        <view key="contentView" id="bxc"><rect key="frame" x="3" y="3" width="94" height="74"/><autoresizingMask key="autoresizingMask" widthSizable="YES" heightSizable="YES"/></view>
                        <color key="borderColor" red="1" green="0.0" blue="0.0" alpha="1" colorSpace="custom" customColorSpace="sRGB"/>
                        <color key="fillColor" red="0.0" green="1" blue="0.0" alpha="1" colorSpace="custom" customColorSpace="sRGB"/>
                    </box>
                    <slider fixedFrame="YES" translatesAutoresizingMaskIntoConstraints="NO" id="sl1">
                        <rect key="frame" x="18" y="200" width="120" height="28"/>
                        <autoresizingMask key="autoresizingMask"/>
                        <sliderCell key="cell" state="on" alignment="left" minValue="10" maxValue="50" doubleValue="30" altIncrementValue="5" tickMarkPosition="above" numberOfTickMarks="5" allowsTickMarkValuesOnly="YES" sliderType="linear" id="slc"/>
                    </slider>
                    <progressIndicator fixedFrame="YES" maxValue="80" minValue="5" doubleValue="40" displayedWhenStopped="NO" style="bar" translatesAutoresizingMaskIntoConstraints="NO" id="pr1"><rect key="frame" x="160" y="200" width="100" height="20"/><autoresizingMask key="autoresizingMask"/></progressIndicator>
                    <popUpButton fixedFrame="YES" translatesAutoresizingMaskIntoConstraints="NO" id="pu1">
                        <rect key="frame" x="280" y="200" width="100" height="25"/>
                        <autoresizingMask key="autoresizingMask"/>
                        <popUpButtonCell key="cell" type="push" title="Item 2" bezelStyle="rounded" alignment="left" lineBreakMode="truncatingTail" state="on" borderStyle="borderAndBezel" imageScaling="proportionallyDown" inset="2" selectedItem="mi2" id="puc">
                            <behavior key="behavior" lightByBackground="YES" lightByGray="YES"/><font key="font" metaFont="menu"/>
                            <menu key="menu" id="pum"><items><menuItem title="Item 1" id="mi1"/><menuItem title="Item 2" state="on" tag="9" id="mi2"/><menuItem title="Item 3" id="mi3"/></items></menu>
                        </popUpButtonCell>
                    </popUpButton>
                    <comboBox fixedFrame="YES" translatesAutoresizingMaskIntoConstraints="NO" id="cb1">
                        <rect key="frame" x="400" y="200" width="100" height="25"/>
                        <autoresizingMask key="autoresizingMask"/>
                        <comboBoxCell key="cell" scrollable="YES" lineBreakMode="clipping" selectable="YES" editable="YES" sendsActionOnEndEditing="YES" borderStyle="bezel" drawsBackground="YES" completes="NO" numberOfVisibleItems="4" title="typed" id="cbc">
                            <font key="font" metaFont="system"/><color key="textColor" name="controlTextColor" catalog="System" colorSpace="catalog"/><color key="backgroundColor" name="textBackgroundColor" catalog="System" colorSpace="catalog"/>
                            <objectValues><string>red</string><string>blue</string></objectValues>
                        </comboBoxCell>
                    </comboBox>
                    <segmentedControl fixedFrame="YES" translatesAutoresizingMaskIntoConstraints="NO" id="sg1">
                        <rect key="frame" x="520" y="200" width="150" height="25"/>
                        <autoresizingMask key="autoresizingMask"/>
                        <segmentedCell key="cell" borderStyle="border" alignment="left" style="texturedRounded" trackingMode="selectAny" id="sgc">
                            <font key="font" metaFont="system"/>
                            <segments><segment label="A" width="40" selected="YES"/><segment label="B" enabled="NO" tag="5" toolTip="bee"/><segment label="C" selected="YES" tag="6"/></segments>
                        </segmentedCell>
                    </segmentedControl>
                    <datePicker fixedFrame="YES" translatesAutoresizingMaskIntoConstraints="NO" id="dp1">
                        <rect key="frame" x="20" y="150" width="140" height="28"/>
                        <autoresizingMask key="autoresizingMask"/>
                        <datePickerCell key="cell" borderStyle="bezel" alignment="left" datePickerStyle="textField" id="dpc">
                            <font key="font" metaFont="system"/>
                            <date key="date" timeIntervalSinceReferenceDate="1000000"/>
                            <color key="textColor" name="controlTextColor" catalog="System" colorSpace="catalog"/><color key="backgroundColor" name="textBackgroundColor" catalog="System" colorSpace="catalog"/>
                            <datePickerElements key="datePickerElements" year="YES" month="YES" day="YES"/>
                        </datePickerCell>
                    </datePicker>
                    <colorWell fixedFrame="YES" bordered="NO" translatesAutoresizingMaskIntoConstraints="NO" id="cw1"><rect key="frame" x="180" y="150" width="44" height="23"/><autoresizingMask key="autoresizingMask"/><color key="color" red="0.0" green="0.0" blue="1" alpha="1" colorSpace="custom" customColorSpace="sRGB"/></colorWell>
                    <imageView fixedFrame="YES" translatesAutoresizingMaskIntoConstraints="NO" id="im1"><rect key="frame" x="240" y="140" width="48" height="48"/><autoresizingMask key="autoresizingMask"/><imageCell key="cell" refusesFirstResponder="YES" alignment="left" imageAlignment="topLeft" imageScaling="axesIndependently" imageFrameStyle="grayBezel" image="NSCaution" id="imc"/></imageView>
                    <visualEffectView fixedFrame="YES" blendingMode="withinWindow" material="sidebar" state="active" translatesAutoresizingMaskIntoConstraints="NO" id="ve1"><rect key="frame" x="300" y="140" width="50" height="50"/><autoresizingMask key="autoresizingMask"/></visualEffectView>
                    <textField verticalHuggingPriority="750" horizontalCompressionResistancePriority="250" preferredMaxLayoutWidth="77" translatesAutoresizingMaskIntoConstraints="NO" id="tf3"><rect key="frame" x="20" y="100" width="100" height="16"/><textFieldCell key="cell" controlSize="small" lineBreakMode="clipping" id="tc3"><font key="font" metaFont="smallSystem"/><attributedString key="attributedStringValue"><fragment content="Fancy"><attributes><font key="NSFont" metaFont="system"/><paragraphStyle key="NSParagraphStyle" alignment="right" lineBreakMode="wordWrapping" baseWritingDirection="natural"/></attributes></fragment></attributedString></textFieldCell></textField>
                    <button fixedFrame="YES" translatesAutoresizingMaskIntoConstraints="NO" id="ck1"><rect key="frame" x="400" y="140" width="80" height="18"/><autoresizingMask key="autoresizingMask"/><buttonCell key="cell" type="check" title="Check" bezelStyle="regularSquare" imagePosition="left" state="on" inset="2" id="ckc"><behavior key="behavior" changeContents="YES" doesNotDimImage="YES" lightByContents="YES"/><font key="font" metaFont="system"/></buttonCell></button>
                    <scrollView fixedFrame="YES" autohidesScrollers="YES" horizontalLineScroll="24" horizontalPageScroll="10" verticalLineScroll="24" verticalPageScroll="10" translatesAutoresizingMaskIntoConstraints="NO" id="sc3">
                        <rect key="frame" x="520" y="20" width="200" height="120"/><autoresizingMask key="autoresizingMask"/>
                        <clipView key="contentView" id="cl3"><rect key="frame" x="1" y="1" width="198" height="118"/><autoresizingMask key="autoresizingMask" widthSizable="YES" heightSizable="YES"/>
                            <subviews><outlineView verticalHuggingPriority="750" columnAutoresizingStyle="lastColumnOnly" selectionHighlightStyle="sourceList" multipleSelection="YES" autosaveColumns="NO" rowHeight="22" indentationPerLevel="19" autosaveExpandedItems="YES" outlineTableColumn="oc1" id="ol1"><rect key="frame" x="0.0" y="0.0" width="198" height="118"/><autoresizingMask key="autoresizingMask" widthSizable="YES" heightSizable="YES"/><size key="intercellSpacing" width="3" height="2"/><color key="backgroundColor" name="_sourceListBackgroundColor" catalog="System" colorSpace="catalog"/><color key="gridColor" name="gridColor" catalog="System" colorSpace="catalog"/>
                                <tableColumns><tableColumn width="150" minWidth="40" maxWidth="1000" id="oc1"><tableHeaderCell key="headerCell" lineBreakMode="truncatingTail" borderStyle="border"/><textFieldCell key="dataCell" lineBreakMode="truncatingTail" title="Text Cell" id="odc"><font key="font" metaFont="system"/></textFieldCell></tableColumn></tableColumns></outlineView></subviews></clipView>
                    </scrollView>
                </subviews>
                <constraints>
                    <constraint firstItem="tf3" firstAttribute="leading" secondItem="cv1" secondAttribute="leading" constant="33" id="lc1"/>
                    <constraint firstItem="tf3" firstAttribute="width" relation="greaterThanOrEqual" secondItem="cv1" secondAttribute="width" multiplier="0.5" priority="600" identifier="wide" id="lc2"/>
                    <constraint firstItem="tf3" firstAttribute="top" secondItem="cv1" secondAttribute="top" constant="480" id="lc3"/>
                    <constraint firstItem="sv1" firstAttribute="leading" secondItem="cv1" secondAttribute="leading" constant="20" symbolic="YES" id="lc4"/>
                    <constraint firstItem="sv1" firstAttribute="top" secondItem="cv1" secondAttribute="top" constant="20" symbolic="YES" id="lc5"/>
                </constraints>
            </view>
            <toolbar key="toolbar" implicitIdentifier="TB1" explicitIdentifier="MainBar" autosavesConfiguration="NO" allowsUserCustomization="NO" displayMode="iconOnly" sizeMode="small" id="tlb">
                <allowedToolbarItems>
                    <toolbarItem implicitItemIdentifier="NSToolbarFlexibleSpaceItem" id="tif"/>
                    <toolbarItem implicitItemIdentifier="NSToolbarSpaceItem" id="tis"/>
                    <toolbarItem implicitItemIdentifier="II-1" explicitItemIdentifier="Go" label="Go" paletteLabel="Go There" toolTip="goes" tag="3" image="NSCaution" bordered="YES" title="G" sizingBehavior="auto" id="tig"><connections><action selector="go:" target="-2" id="act1"/></connections></toolbarItem>
                </allowedToolbarItems>
                <defaultToolbarItems><toolbarItem reference="tig"/><toolbarItem reference="tif"/></defaultToolbarItems>
            </toolbar>
        </window>
        <drawer preferredEdge="maxX" leadingOffset="4" trailingOffset="6" id="dr1"><size key="contentSize" width="110" height="90"/><size key="minContentSize" width="20" height="21"/><size key="maxContentSize" width="300" height="301"/><connections><outlet property="parentWindow" destination="w1" id="dro"/></connections></drawer>
    </objects>
    <resources><image name="NSCaution" width="32" height="32"/></resources>
</document>
"""#

func runNibStateTests() {
    _ = NSApplication.shared
    let root = NSTemporaryDirectory() + "NibStateTests-\(getpid())"
    try? FileManager.default.createDirectory(atPath: root, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(atPath: root) }
    let tool = Process()
    tool.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
    tool.arguments = ["ibtool", "--compile", root + "/State.nib", root + "/State.xib", "--minimum-deployment-target", "15.0"]
    tool.standardOutput = FileHandle.nullDevice
    tool.standardError = FileHandle.nullDevice
    guard (try? stateXIB.write(toFile: root + "/State.xib", atomically: true, encoding: .utf8)) != nil, (try? tool.run()) != nil else { return check(false, "the interface file is written") }
    tool.waitUntilExit()
    guard tool.terminationStatus == 0, let data = FileManager.default.contents(atPath: root + "/State.nib") else {
        print("skip: nib state tests need ibtool")
        return
    }
    let owner = NibStateOwner()
    var top: NSArray?
    check(NSNib(nibData: data, bundle: nil).instantiate(withOwner: owner, topLevelObjects: &top), "the nib is instantiated")
    var lines = nibState(owner).map { "\($0)|\($1)" }
    for case let drawer as NSObject in top ?? [] where drawer is NSDrawer {
        for key in ["contentSize", "minContentSize", "maxContentSize", "preferredEdge", "leadingOffset", "trailingOffset"] {
            lines.append("drawer \(key)|\(drawer.value(forKey: key)!)")
        }
        lines.append("parent|\((drawer.value(forKey: "parentWindow") as AnyObject) === owner.window)")
    }
    let expected = expectedState.split(separator: "\n").map(String.init)
    check(lines.count == expected.count, "\(lines.count) lines of nib state")
    for (line, wanted) in zip(lines, expected) { check(line == wanted, "QUIRK: nib state \(wanted), not \(line)") }
}
