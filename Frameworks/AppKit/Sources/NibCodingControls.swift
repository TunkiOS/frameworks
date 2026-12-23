#if os(macOS)
import AppKitPrivate
import Foundation

// What the archives of cells, text, constraints, drawers and toolbars hold,
// read and written as NibCodingViews.swift does for views; the keys were
// observed the same way, on macOS 27.0, and NibStateTests loads a nib that
// sets them.

// MARK: - Cells

extension NSSegmentedCell {
    /// The segments, each an NSSegmentItem with the keys below, then the style, tracking and selection.
    func applyArchivedSegments(_ coder: NSCoder) {
        let items = (coder.decodeObject(forKey: "NSSegmentImages") as? [Any] ?? []).compactMap { $0 as? NSObject }
        // Several segments may be selected in this mode, whichever is wanted in the end.
        segmentCount = items.count
        trackingMode = .selectAny
        for (index, item) in items.enumerated() {
            guard let record = segmentRecord(index) else { continue }
            record.width = CGFloat((item.value(forKey: "width") as? NSNumber)?.doubleValue ?? 0)
            record.label = item.value(forKey: "label") as? String
            record.image = item.value(forKey: "image") as? NSImage
            record.menu = item.value(forKey: "menu") as? NSMenu
            record.toolTip = item.value(forKey: "toolTip") as? String
            record.tag = (item.value(forKey: "tag") as? NSNumber)?.intValue ?? 0
            record.isEnabled = (item.value(forKey: "disabled") as? NSNumber)?.boolValue != true
            record.showsMenuIndicator = (item.value(forKey: "showsMenuIndicator") as? NSNumber)?.boolValue ?? false
            record.imageScaling = (item.value(forKey: "imageScaling") as? NSNumber).flatMap { NSImageScaling(rawValue: $0.uintValue) } ?? .scaleProportionallyDown
            record.alignment = (item.value(forKey: "textAlignment") as? NSNumber).flatMap { NSTextAlignment(rawValue: $0.intValue) } ?? .center
        }
        if let style = coder.archivedInteger("NSSegmentStyle").flatMap(NSSegmentedControl.Style.init(rawValue:)) { segmentStyle = style }
        if let mode = coder.archivedUnsigned("NSTrackingMode").flatMap(NSSegmentedControl.SwitchTracking.init(rawValue:)) { trackingMode = mode }
        else { trackingMode = .selectOne }
        for (index, item) in items.enumerated() where (item.value(forKey: "selected") as? NSNumber)?.boolValue == true { setSelected(true, forSegment: index) }
        if trackingMode == .selectOne, let selected = coder.archivedInteger("NSSelectedSegment") { selectedSegment = selected }
    }

    /// Writes what a segmented cell adds to a cell.
    @nonobjc final func writeSegmentedCellState(_ coder: NSCoder) {
        guard let kind = NSClassFromString("NSSegmentItem") as? NSObject.Type else { return }
        let items = (0..<segmentCount).map { index in
            let item = kind.init()
            guard let record = segmentRecord(index) else { return item }
            item.setValue(NSNumber(value: Double(record.width)), forKey: "width")
            item.setValue(record.label, forKey: "label")
            item.setValue(record.image, forKey: "image")
            item.setValue(record.menu, forKey: "menu")
            item.setValue(record.toolTip, forKey: "toolTip")
            item.setValue(NSNumber(value: record.tag), forKey: "tag")
            item.setValue(NSNumber(value: !record.isEnabled), forKey: "disabled")
            item.setValue(NSNumber(value: record.showsMenuIndicator), forKey: "showsMenuIndicator")
            item.setValue(NSNumber(value: record.imageScaling.rawValue), forKey: "imageScaling")
            item.setValue(NSNumber(value: record.alignment.rawValue), forKey: "textAlignment")
            item.setValue(NSNumber(value: isSelected(forSegment: index)), forKey: "selected")
            return item
        }
        coder.encode(items, forKey: "NSSegmentImages")
        coder.encode(segmentStyle.rawValue, forKey: "NSSegmentStyle")
        coder.encode(Int(trackingMode.rawValue), forKey: "NSTrackingMode")
        coder.encode(selectedSegment, forKey: "NSSelectedSegment")
    }
}

extension NSPopUpButtonCell {
    /// The menu and the choice from it, and how the button shows it.
    /// QUIRK: an archive with no arrow position has none; observed on macOS 27.0, pinned by NibStateTests.
    func applyArchivedPopUpState(_ coder: NSCoder) {
        pullsDown = coder.decodeBool(forKey: "NSPullDown")
        altersStateOfSelectedItem = coder.decodeBool(forKey: "NSAltersState")
        usesItemFromMenu = coder.decodeBool(forKey: "NSUsesItemFromMenu")
        if let edge = coder.archivedUnsigned("NSPreferredEdge").flatMap(NSRectEdge.init(rawValue:)) { preferredEdge = edge }
        arrowPosition = NSPopUpButton.ArrowPosition(rawValue: UInt(coder.archivedFlags("NSArrowPosition"))) ?? .noArrow
        guard let archived = coder.decodeObject(forKey: "NSMenu") as? NSMenu else { return }
        menu = archived
        if let index = coder.archivedInteger("NSSelectedIndex") { selectItem(at: index) }
        else if let item = coder.decodeObject(forKey: "NSMenuItem") as? NSMenuItem { select(item) }
        if !usesItemFromMenu { menuItem = coder.decodeObject(forKey: "NSMenuItem") as? NSMenuItem }
    }

    /// Writes what a pop-up cell adds to a button cell.
    @nonobjc final func writePopUpButtonCellState(_ coder: NSCoder) {
        coder.encodePresent(menu, forKey: "NSMenu")
        coder.encodePresent(menuItem, forKey: "NSMenuItem")
        coder.encode(indexOfSelectedItem, forKey: "NSSelectedIndex")
        if pullsDown { coder.encode(true, forKey: "NSPullDown") }
        coder.encode(Int(preferredEdge.rawValue), forKey: "NSPreferredEdge")
        coder.encode(usesItemFromMenu, forKey: "NSUsesItemFromMenu")
        coder.encode(altersStateOfSelectedItem, forKey: "NSAltersState")
        if arrowPosition != .noArrow { coder.encode(Int(arrowPosition.rawValue), forKey: "NSArrowPosition") }
    }
}

extension NSSliderCell {
    /// The range before the value, which is kept inside it.
    func applyArchivedSliderState(_ coder: NSCoder) {
        if let low = coder.archivedNumber("NSMinValue") { minValue = low }
        if let high = coder.archivedNumber("NSMaxValue") { maxValue = high }
        numberOfTickMarks = coder.decodeInteger(forKey: "NSNumberOfTickMarks")
        if let position = coder.archivedUnsigned("NSTickMarkPosition").flatMap(NSSlider.TickMarkPosition.init(rawValue:)) { tickMarkPosition = position }
        allowsTickMarkValuesOnly = coder.decodeBool(forKey: "NSAllowsTickMarkValuesOnly")
        if let kind = coder.archivedUnsigned("NSSliderType").flatMap(NSSlider.SliderType.init(rawValue:)) { sliderType = kind }
        if let vertical = coder.archivedBool("NSVertical") { isVertical = vertical }
        if let value = coder.archivedNumber("NSValue") { doubleValue = value }
    }

    /// Writes what a slider cell adds to a cell.
    /// QUIRK: the alternate increment is not archived; observed on macOS 27.0, pinned by NibStateTests.
    @nonobjc final func writeSliderCellState(_ coder: NSCoder) {
        coder.encode(minValue, forKey: "NSMinValue")
        coder.encode(maxValue, forKey: "NSMaxValue")
        coder.encode(doubleValue, forKey: "NSValue")
        coder.encode(numberOfTickMarks, forKey: "NSNumberOfTickMarks")
        coder.encode(Int(tickMarkPosition.rawValue), forKey: "NSTickMarkPosition")
        coder.encode(allowsTickMarkValuesOnly, forKey: "NSAllowsTickMarkValuesOnly")
        if sliderType.rawValue != 0 { coder.encode(Int(sliderType.rawValue), forKey: "NSSliderType") }
        if isVertical { coder.encode(true, forKey: "NSVertical") }
    }
}

extension NSComboBoxCell {
    /// The list and how it is shown.
    func applyArchivedComboState(_ coder: NSCoder) {
        if let count = coder.archivedInteger("NSVisibleItemCount") { numberOfVisibleItems = count }
        hasVerticalScroller = coder.decodeBool(forKey: "NSHasVerticalScroller")
        completes = coder.decodeBool(forKey: "NSCompletes")
        if let height = coder.archivedNumber("NSComboBoxItemHeight") { itemHeight = CGFloat(height) }
        if let width = coder.archivedNumber("NSComboBoxIntercellSpacingWidth") {
            intercellSpacing = NSSize(width: width, height: coder.decodeDouble(forKey: "NSComboBoxIntercellSpacingHeight"))
        }
        if let bordered = coder.archivedBool("NSButtonBordered") { isButtonBordered = bordered }
        if coder.decodeBool(forKey: "NSUsesDataSource") {
            usesDataSource = true
        } else if let items = coder.decodeObject(forKey: "NSPopUpListData") as? [Any] {
            addItems(withObjectValues: items)
        }
    }

    /// Writes what a combo box cell adds to a text field cell.
    @nonobjc final func writeComboBoxCellState(_ coder: NSCoder) {
        coder.encode(numberOfVisibleItems, forKey: "NSVisibleItemCount")
        coder.encode(hasVerticalScroller, forKey: "NSHasVerticalScroller")
        if completes { coder.encode(true, forKey: "NSCompletes") }
        coder.encode(Double(itemHeight), forKey: "NSComboBoxItemHeight")
        coder.encode(Double(intercellSpacing.width), forKey: "NSComboBoxIntercellSpacingWidth")
        coder.encode(Double(intercellSpacing.height), forKey: "NSComboBoxIntercellSpacingHeight")
        if !isButtonBordered { coder.encode(false, forKey: "NSButtonBordered") }
        if usesDataSource { coder.encode(true, forKey: "NSUsesDataSource") } else { coder.encode(objectValues, forKey: "NSPopUpListData") }
    }
}

extension NSDatePickerCell {
    /// The limits before the date, which is kept inside them.
    /// QUIRK: the background is drawn unless the archive says not; observed on macOS 27.0, pinned by NibStateTests.
    func applyArchivedDateState(_ coder: NSCoder) {
        if let elements = coder.archivedUnsigned("NSDatePickerElements") { datePickerElements = NSDatePicker.ElementFlags(rawValue: elements) }
        if let style = coder.archivedUnsigned("NSDatePickerType").flatMap(NSDatePicker.Style.init(rawValue:)) {
            // A text field without its stepper is archived as the style with one.
            datePickerStyle = style == .textFieldAndStepper && coder.decodeBool(forKey: "NSSuppressStepper") ? .textField : style
        }
        if let mode = coder.archivedUnsigned("NSDatePickerMode").flatMap(NSDatePicker.Mode.init(rawValue:)) { datePickerMode = mode }
        timeInterval = coder.decodeDouble(forKey: "NSTimeInterval")
        minDate = coder.decodeObject(forKey: "NSMinDate") as? Date
        maxDate = coder.decodeObject(forKey: "NSMaxDate") as? Date
        if let value = coder.decodeObject(forKey: "NSCalendar") as? Calendar { calendar = value }
        if let value = coder.decodeObject(forKey: "NSLocale") as? Locale { locale = value }
        if let value = coder.decodeObject(forKey: "NSTimeZone") as? TimeZone { timeZone = value }
        drawsBackground = coder.archivedBool("NSDrawsBackground") ?? true
        if let color = coder.decodeObject(forKey: "NSBackgroundColor") as? NSColor { backgroundColor = color }
        if let color = coder.decodeObject(forKey: "NSTextColor") as? NSColor { textColor = color }
        if let date = coder.decodeObject(forKey: "NSContents") as? Date { dateValue = date }
    }

    /// Writes what a date picker cell adds to a cell.
    @nonobjc final func writeDatePickerCellState(_ coder: NSCoder) {
        coder.encode(Int(datePickerElements.rawValue), forKey: "NSDatePickerElements")
        coder.encode(datePickerStyle == .textField ? 0 : Int(datePickerStyle.rawValue), forKey: "NSDatePickerType")
        coder.encode(datePickerStyle == .textField, forKey: "NSSuppressStepper")
        if datePickerMode.rawValue != 0 { coder.encode(Int(datePickerMode.rawValue), forKey: "NSDatePickerMode") }
        coder.encode(timeInterval, forKey: "NSTimeInterval")
        coder.encodePresent(minDate, forKey: "NSMinDate")
        coder.encodePresent(maxDate, forKey: "NSMaxDate")
        coder.encodePresent(calendar, forKey: "NSCalendar")
        coder.encodePresent(locale, forKey: "NSLocale")
        coder.encodePresent(timeZone, forKey: "NSTimeZone")
        if !drawsBackground { coder.encode(false, forKey: "NSDrawsBackground") }
        coder.encode(backgroundColor, forKey: "NSBackgroundColor")
        coder.encode(textColor, forKey: "NSTextColor")
    }
}

extension NSImageCell {
    /// The scaling, alignment and frame.
    func applyArchivedImageState(_ coder: NSCoder) {
        if let value = coder.archivedUnsigned("NSScale").flatMap(NSImageScaling.init(rawValue:)) { imageScaling = value }
        if let value = coder.archivedUnsigned("NSAlign").flatMap(NSImageAlignment.init(rawValue:)) { imageAlignment = value }
        if let value = coder.archivedUnsigned("NSStyle").flatMap(NSImageView.FrameStyle.init(rawValue:)) { imageFrameStyle = value }
    }

    /// Writes what an image cell adds to a cell.
    @nonobjc final func writeImageCellState(_ coder: NSCoder) {
        coder.encodePresent(image, forKey: "NSContents")
        coder.encode(Int(imageScaling.rawValue), forKey: "NSScale")
        coder.encode(Int(imageAlignment.rawValue), forKey: "NSAlign")
        coder.encode(Int(imageFrameStyle.rawValue), forKey: "NSStyle")
    }
}

extension NSTextFieldCell {
    /// Writes what a text field cell adds to a cell.
    @nonobjc final func writeTextFieldCellState(_ coder: NSCoder) {
        coder.encodePresent(textColor, forKey: "NSTextColor")
        coder.encodePresent(backgroundColor, forKey: "NSBackgroundColor")
        if drawsBackground { coder.encode(true, forKey: "NSDrawsBackground") }
        coder.encodePresent(placeholderAttributedString ?? placeholderString, forKey: "NSPlaceholderString")
        if bezelStyle.rawValue != 0 { coder.encode(Int(bezelStyle.rawValue), forKey: "NSTextBezelStyle") }
    }
}

// MARK: - Text

/// The bits of a text view's shared flags.
private enum TextFlag {
    static let selectable: UInt32 = 1, editable: UInt32 = 2, rich: UInt32 = 4, graphics: UInt32 = 8, fieldEditor: UInt32 = 0x10
    static let fontPanel: UInt32 = 0x20, ruler: UInt32 = 0x40, spelling: UInt32 = 0x80, background: UInt32 = 0x100, smartInsert: UInt32 = 0x200
    static let undo: UInt32 = 0x400, always: UInt32 = 0x800, findPanel: UInt32 = 0x2000, backgroundChange: UInt32 = 0x4000, grammar: UInt32 = 0x8000
    static let imageEditing: UInt32 = 0x1_0000, quotes: UInt32 = 0x2_0000, links: UInt32 = 0x4_0000, noLinkTips: UInt32 = 0x8_0000
    static let rulerVisible: UInt32 = 0x10_0000, data: UInt32 = 0xC0_0000, dashes: UInt32 = 0x100_0000, replacement: UInt32 = 0x200_0000
    static let correction: UInt32 = 0x400_0000, incremental: UInt32 = 0x4000_0000, inspectorBar: UInt32 = 0x8000_0000
}

extension NSTextView {
    /// The settings a text view shares with the others of its layout
    /// manager ("NSSharedData"), and its own sizes, inset and colors.
    func applyArchivedTextState(_ coder: NSCoder) {
        if let shared = coder.decodeObject(forKey: "NSSharedData") as? NSObject,
           let values = shared.value(forKey: "archivedValues") as? [String: Any] { applySharedState(values) }
        if let inset = coder.archivedSize("NSInset") { textContainerInset = inset }
        // QUIRK: the smallest size's key is misspelled, "NSMinize"; observed on macOS 27.0, pinned by NibStateTests.
        minSize = coder.archivedSize("NSMinize") ?? frame.size
        if let size = coder.archivedSize("NSMaxSize") { maxSize = size }
        let flags = coder.archivedFlags("NSTVFlags")
        isHorizontallyResizable = flags & 1 != 0
        isVerticallyResizable = flags & 2 != 0
        if let color = coder.decodeObject(forKey: "NSTextViewTextColor") as? NSColor, textStorage?.length == 0 { textColor = color }
    }

    private func applySharedState(_ values: [String: Any]) {
        let flags = (values["NSFlags"] as? NSNumber).map { UInt32(truncatingIfNeeded: $0.int64Value) } ?? 0
        func has(_ bit: UInt32) -> Bool { flags & bit != 0 }
        isSelectable = has(TextFlag.selectable)
        isEditable = has(TextFlag.editable)
        isRichText = has(TextFlag.rich)
        importsGraphics = has(TextFlag.graphics)
        isFieldEditor = has(TextFlag.fieldEditor)
        usesFontPanel = has(TextFlag.fontPanel)
        usesRuler = has(TextFlag.ruler)
        isContinuousSpellCheckingEnabled = has(TextFlag.spelling)
        drawsBackground = has(TextFlag.background)
        smartInsertDeleteEnabled = has(TextFlag.smartInsert)
        allowsUndo = has(TextFlag.undo)
        usesFindPanel = has(TextFlag.findPanel)
        allowsDocumentBackgroundColorChange = has(TextFlag.backgroundChange)
        isGrammarCheckingEnabled = has(TextFlag.grammar)
        allowsImageEditing = has(TextFlag.imageEditing)
        isAutomaticQuoteSubstitutionEnabled = has(TextFlag.quotes)
        isAutomaticLinkDetectionEnabled = has(TextFlag.links)
        displaysLinkToolTips = !has(TextFlag.noLinkTips)
        isRulerVisible = has(TextFlag.rulerVisible)
        isAutomaticDataDetectionEnabled = has(TextFlag.data)
        isAutomaticDashSubstitutionEnabled = has(TextFlag.dashes)
        isAutomaticTextReplacementEnabled = has(TextFlag.replacement)
        isAutomaticSpellingCorrectionEnabled = has(TextFlag.correction)
        isIncrementalSearchingEnabled = has(TextFlag.incremental)
        usesInspectorBar = has(TextFlag.inspectorBar)
        usesFindBar = (values["NSPreferredTextFinderStyle"] as? NSNumber)?.intValue == 1
        if let color = values["NSBackgroundColor"] as? NSColor { backgroundColor = color }
        if let color = values["NSInsertionColor"] as? NSColor { insertionPointColor = color }
        if let style = values["NSDefaultParagraphStyle"] as? NSParagraphStyle { defaultParagraphStyle = style }
        if let attributes = values["NSSelectedAttributes"] as? [NSAttributedString.Key: Any] { selectedTextAttributes = attributes }
        if let attributes = values["NSMarkedAttributes"] as? [NSAttributedString.Key: Any] { markedTextAttributes = attributes }
        if let attributes = values["NSLinkAttributes"] as? [NSAttributedString.Key: Any] { linkTextAttributes = attributes }
        if let types = values["NSTextCheckingTypes"] as? NSNumber { enabledTextCheckingTypes = types.uint64Value }
    }

    /// The settings `applySharedState(_:)` reads.
    private var sharedState: [String: Any] {
        var flags = TextFlag.always
        for (bit, on) in [(TextFlag.selectable, isSelectable), (TextFlag.editable, isEditable), (TextFlag.rich, isRichText), (TextFlag.graphics, importsGraphics),
                          (TextFlag.fieldEditor, isFieldEditor), (TextFlag.fontPanel, usesFontPanel), (TextFlag.ruler, usesRuler),
                          (TextFlag.spelling, isContinuousSpellCheckingEnabled), (TextFlag.background, drawsBackground),
                          (TextFlag.smartInsert, smartInsertDeleteEnabled), (TextFlag.undo, allowsUndo), (TextFlag.findPanel, usesFindPanel)] where on { flags |= bit }
        for (bit, on) in [(TextFlag.backgroundChange, allowsDocumentBackgroundColorChange), (TextFlag.grammar, isGrammarCheckingEnabled),
                          (TextFlag.imageEditing, allowsImageEditing), (TextFlag.quotes, isAutomaticQuoteSubstitutionEnabled),
                          (TextFlag.links, isAutomaticLinkDetectionEnabled), (TextFlag.noLinkTips, !displaysLinkToolTips), (TextFlag.rulerVisible, isRulerVisible),
                          (TextFlag.data, isAutomaticDataDetectionEnabled), (TextFlag.dashes, isAutomaticDashSubstitutionEnabled),
                          (TextFlag.replacement, isAutomaticTextReplacementEnabled), (TextFlag.correction, isAutomaticSpellingCorrectionEnabled),
                          (TextFlag.incremental, isIncrementalSearchingEnabled), (TextFlag.inspectorBar, usesInspectorBar)] where on { flags |= bit }
        var values: [String: Any] = ["NSFlags": NSNumber(value: Int32(bitPattern: flags)), "NSInsertionColor": insertionPointColor,
                                     "NSSelectedAttributes": selectedTextAttributes, "NSTextCheckingTypes": NSNumber(value: enabledTextCheckingTypes)]
        values["NSBackgroundColor"] = backgroundColor
        values["NSDefaultParagraphStyle"] = defaultParagraphStyle
        values["NSMarkedAttributes"] = markedTextAttributes
        values["NSLinkAttributes"] = linkTextAttributes
        if usesFindBar { values["NSPreferredTextFinderStyle"] = NSNumber(value: 1) }
        return values
    }

    /// Writes the container, which leads to the text, the shared settings and the sizes.
    @nonobjc final func writeTextViewState(_ coder: NSCoder) {
        coder.encodePresent(textContainer, forKey: "NSTextContainer")
        if let shared = (NSClassFromString("NSTextViewSharedData") as? NSObject.Type)?.init() {
            shared.setValue(sharedState, forKey: "archivedValues")
            coder.encode(shared, forKey: "NSSharedData")
        }
        coder.encodeFlags((isHorizontallyResizable ? 1 : 0) | (isVerticallyResizable ? 2 : 0), forKey: "NSTVFlags")
        coder.encode(minSize, forKey: "NSMinize")
        coder.encode(maxSize, forKey: "NSMaxSize")
        if textContainerInset != .zero { coder.encode(textContainerInset, forKey: "NSInset") }
    }
}

/// How archives number the alignments of a paragraph: 0 left, 1 right, 2 center, 3 justified, 4 natural.
private let archivedAlignments: [NSTextAlignment] = [.left, .right, .center, .justified, .natural]

extension ParagraphValues {
    /// Reads a style's values; what the archive leaves out has the value named here.
    init(archive coder: NSCoder) {
        self.init()
        let code = coder.decodeInteger(forKey: "NSAlignment")
        alignment = archivedAlignments.indices.contains(code) ? archivedAlignments[code] : .left
        lineSpacing = coder.decodeDouble(forKey: "NSLineSpacing")
        paragraphSpacing = coder.decodeDouble(forKey: "NSParagraphSpacing")
        paragraphSpacingBefore = coder.decodeDouble(forKey: "NSParagraphSpacingBefore")
        firstLineHeadIndent = coder.decodeDouble(forKey: "NSFirstLineHeadIndent")
        headIndent = coder.decodeDouble(forKey: "NSHeadIndent")
        tailIndent = coder.decodeDouble(forKey: "NSTailIndent")
        lineBreakMode = NSLineBreakMode(rawValue: UInt(coder.archivedFlags("NSLineBreakMode"))) ?? .byWordWrapping
        minimumLineHeight = coder.decodeDouble(forKey: "NSMinLineHeight")
        maximumLineHeight = coder.decodeDouble(forKey: "NSMaxLineHeight")
        lineHeightMultiple = coder.decodeDouble(forKey: "NSLineHeightMultiple")
        // Archived as one more than the direction's number; nothing is the natural direction.
        baseWritingDirection = NSWritingDirection(rawValue: coder.decodeInteger(forKey: "NSWritingDirection") - 1) ?? .natural
        hyphenationFactor = coder.decodeFloat(forKey: "NSHyphenationFactor")
        usesDefaultHyphenation = coder.decodeBool(forKey: "NSUsesDefaultHyphenation")
        if let stops = coder.decodeObject(of: [NSArray.self, NSTextTab.self], forKey: "NSTabStops") as? NSArray {
            tabStops = stops.compactMap { $0 as? NSTextTab }
        }
        defaultTabInterval = coder.decodeDouble(forKey: "NSDefaultTabInterval")
        textLists = coder.decodeObject(of: [NSArray.self, NSTextList.self], forKey: "NSTextLists") as? [NSTextList] ?? []
        textBlocks = coder.decodeObject(of: [NSArray.self, NSTextBlock.self], forKey: "NSTextBlocks") as? [NSTextBlock] ?? []
        allowsDefaultTighteningForTruncation = coder.decodeInteger(forKey: "NSAllowsTighteningForTruncation") != 0
        tighteningFactorForTruncation = coder.decodeFloat(forKey: "NSTighteningFactorForTruncation")
        lineBreakStrategy = NSParagraphStyle.LineBreakStrategy(rawValue: UInt(coder.archivedFlags("NSLineBreakStrategy")))
        headerLevel = coder.decodeInteger(forKey: "NSHeaderLevel")
    }

    /// Writes the values that are not what a reader takes for missing ones.
    func write(_ coder: NSCoder, defaultTabStops: Bool) {
        coder.encode(archivedAlignments.firstIndex(of: alignment) ?? 0, forKey: "NSAlignment")
        for (value, key) in [(lineSpacing, "NSLineSpacing"), (paragraphSpacing, "NSParagraphSpacing"), (paragraphSpacingBefore, "NSParagraphSpacingBefore"),
                             (firstLineHeadIndent, "NSFirstLineHeadIndent"), (headIndent, "NSHeadIndent"), (tailIndent, "NSTailIndent"),
                             (minimumLineHeight, "NSMinLineHeight"), (maximumLineHeight, "NSMaxLineHeight"), (lineHeightMultiple, "NSLineHeightMultiple"),
                             (defaultTabInterval, "NSDefaultTabInterval")] where value != 0 { coder.encode(Double(value), forKey: key) }
        for (value, key) in [(Int(lineBreakMode.rawValue), "NSLineBreakMode"), (baseWritingDirection.rawValue + 1, "NSWritingDirection"),
                             (Int(lineBreakStrategy.rawValue), "NSLineBreakStrategy"), (headerLevel, "NSHeaderLevel"),
                             (allowsDefaultTighteningForTruncation ? 1 : 0, "NSAllowsTighteningForTruncation")] where value != 0 { coder.encode(value, forKey: key) }
        if hyphenationFactor != 0 { coder.encode(hyphenationFactor, forKey: "NSHyphenationFactor") }
        if tighteningFactorForTruncation != 0 { coder.encode(tighteningFactorForTruncation, forKey: "NSTighteningFactorForTruncation") }
        if usesDefaultHyphenation { coder.encode(true, forKey: "NSUsesDefaultHyphenation") }
        coder.encode(defaultTabStops ? nil : tabStops as NSArray, forKey: "NSTabStops")
        if !textLists.isEmpty { coder.encode(textLists, forKey: "NSTextLists") }
        if !textBlocks.isEmpty { coder.encode(textBlocks, forKey: "NSTextBlocks") }
    }
}

/// The text of an archived text storage: "NSString" with "NSAttributes",
/// either one dictionary for all of it or a list of them, whose runs
/// "NSAttributeInfo" gives as pairs of a length and an index, seven bits to
/// a byte with the low ones first.
enum ArchivedText {
    static func text(_ coder: NSCoder) -> NSAttributedString? {
        guard let string = coder.decodeObject(of: NSString.self, forKey: "NSString") as String? else { return nil }
        let found = coder.decodeObject(of: attributeClasses, forKey: "NSAttributes")
        if let one = found as? [NSAttributedString.Key: Any] { return NSAttributedString(string: string, attributes: one) }
        guard let several = found as? [[NSAttributedString.Key: Any]],
              let info = coder.decodeObject(of: NSData.self, forKey: "NSAttributeInfo") as Data? else { return NSAttributedString(string: string) }
        let text = NSMutableAttributedString(string: string)
        var bytes = [UInt8](info)[...]
        func number() -> Int? {
            var value = 0, shift = 0
            while let byte = bytes.popFirst() {
                value |= Int(byte & 0x7f) << shift
                if byte & 0x80 == 0 { return value }
                shift += 7
                guard shift < 63 else { return nil }
            }
            return nil
        }
        var start = 0
        while let length = number(), let index = number() {
            guard length > 0, length <= text.length - start, several.indices.contains(index) else { break }
            text.setAttributes(several[index], range: NSRange(location: start, length: length))
            start += length
        }
        return text
    }

    /// Writes what `text(_:)` reads.
    static func write(_ text: NSAttributedString, _ coder: NSCoder) {
        coder.encode(text.string, forKey: "NSString")
        var several: [NSDictionary] = [], info: [UInt8] = []
        func put(_ number: Int) {
            var rest = number
            while rest > 0x7f { info.append(UInt8(rest & 0x7f) | 0x80); rest >>= 7 }
            info.append(UInt8(rest))
        }
        text.enumerateAttributes(in: NSRange(location: 0, length: text.length)) { attributes, range, _ in
            let found = attributes as NSDictionary
            put(range.length)
            if let index = several.firstIndex(of: found) { put(index) } else { put(several.count); several.append(found) }
        }
        guard several.count > 1 else { return coder.encodePresent(several.first, forKey: "NSAttributes") }
        coder.encode(several, forKey: "NSAttributes")
        coder.encode(Data(info), forKey: "NSAttributeInfo")
    }

    /// The classes attributes hold.
    private static let attributeClasses: [AnyClass] = [NSArray.self, NSDictionary.self, NSString.self, NSNumber.self, NSFont.self, NSColor.self,
                                                       NSParagraphStyle.self, NSShadow.self, NSURL.self, NSTextAttachment.self, NSCursor.self]
}

// MARK: - Constraints

extension NSLayoutConstraint {
    /// Makes a constraint from an archive; a constant given as "NSSpace" is
    /// the standard distance: 20 points to a superview, 8 to another view.
    @objc(initWithCoder:) convenience init?(coder: NSCoder) {
        guard let first = coder.decodeObject(forKey: "NSFirstItem") else { return nil }
        let second = coder.decodeObject(forKey: "NSSecondItem")
        func attribute(_ key: String) -> Int { coder.archivedInteger(key + "V2") ?? coder.decodeInteger(forKey: key) }
        var constant = coder.archivedNumber("NSConstantV2") ?? coder.decodeDouble(forKey: "NSConstant")
        if coder.decodeObject(forKey: "NSSymbolicConstant") as? String == "NSSpace" {
            constant = Self.superview(second, holds: first) || Self.superview(first, holds: second) ? 20 : 8
        }
        self.init(firstItem: first, attribute: attribute("NSFirstAttribute"), relation: coder.decodeInteger(forKey: "NSRelation"), secondItem: second,
                  attribute: attribute("NSSecondAttribute"), multiplier: CGFloat(coder.archivedNumber("NSMultiplier") ?? 1), constant: CGFloat(constant))
        if let value = coder.archivedNumber("NSPriority") { priority = NSLayoutConstraint.Priority(Float(value)) }
        identifier = coder.decodeObject(forKey: "NSLayoutIdentifier") as? String
        shouldBeArchived = coder.decodeBool(forKey: "NSShouldBeArchived")
    }

    /// Whether one item is the view the other is in, or a guide of it.
    private static func superview(_ outer: Any?, holds inner: Any?) -> Bool {
        guard let inner = inner as? NSView else { return false }
        if let guide = outer as? NSLayoutGuide { return guide.owningView === inner.superview && inner.superview != nil }
        guard let outer = outer as? NSView else { return false }
        return inner.superview === outer
    }

    /// Writes the constraint under the keys its initializer reads.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encodeReference(firstItem, forKey: "NSFirstItem")
        coder.encodeReference(secondItem, forKey: "NSSecondItem")
        for (key, value) in [("NSFirstAttribute", firstNumberValue), ("NSSecondAttribute", secondNumberValue)] where value != 0 {
            coder.encode(value, forKey: key)
            coder.encode(value, forKey: key + "V2")
        }
        if relation != .equal { coder.encode(relation.rawValue, forKey: "NSRelation") }
        if multiplier != 1 { coder.encode(Double(multiplier), forKey: "NSMultiplier") }
        if constant != 0 {
            coder.encode(Double(constant), forKey: "NSConstant")
            coder.encode(Double(constant), forKey: "NSConstantV2")
        }
        if priority != .required { coder.encode(Int(priority.rawValue), forKey: "NSPriority") }
        coder.encodePresent(identifier, forKey: "NSLayoutIdentifier")
        if shouldBeArchived { coder.encode(true, forKey: "NSShouldBeArchived") }
    }
}

// MARK: - Drawers

extension NSDrawer {
    /// The sizes, edge, offsets and parent window.
    func applyArchivedDrawerState(_ coder: NSCoder) {
        if let size = coder.archivedSize("NSMinContentSize") { minContentSize = size }
        if let size = coder.archivedSize("NSMaxContentSize") { maxContentSize = size }
        if let size = coder.archivedSize("NSContentSize") { contentSize = size }
        if let edge = coder.archivedUnsigned("NSPreferredEdge").flatMap(NSRectEdge.init(rawValue:)) { preferredEdge = edge }
        leadingOffset = CGFloat(coder.decodeDouble(forKey: "NSLeadingOffset"))
        trailingOffset = CGFloat(coder.decodeDouble(forKey: "NSTrailingOffset"))
        if let window = coder.decodeObject(forKey: "NSParentWindow") as? NSWindow { parentWindow = window }
        if let object = coder.decodeObject(forKey: "NSDelegate") as? any NSDrawerDelegate { delegate = object }
    }

    /// Writes the drawer under the keys its initializer reads.
    @nonobjc final func writeDrawerState(_ coder: NSCoder) {
        coder.encode(contentSize, forKey: "NSContentSize")
        coder.encode(minContentSize, forKey: "NSMinContentSize")
        coder.encode(maxContentSize, forKey: "NSMaxContentSize")
        coder.encode(Int(preferredEdge.rawValue), forKey: "NSPreferredEdge")
        coder.encode(Double(leadingOffset), forKey: "NSLeadingOffset")
        coder.encode(Double(trailingOffset), forKey: "NSTrailingOffset")
        coder.encodeReference(parentWindow, forKey: "NSParentWindow")
        coder.encodeReference(delegate, forKey: "NSDelegate")
    }
}

// MARK: - Toolbars

extension NSToolbarItem {
    /// Makes a toolbar's item from an archive.
    @objc(initWithCoder:) convenience init?(coder: NSCoder) {
        guard let name = coder.decodeObject(forKey: "NSToolbarItemIdentifier") as? String else { return nil }
        self.init(itemIdentifier: NSToolbarItem.Identifier(name))
        if let text = coder.decodeObject(forKey: "NSToolbarItemLabel") as? String { label = text }
        if let text = coder.decodeObject(forKey: "NSToolbarItemPaletteLabel") as? String { paletteLabel = text }
        toolTip = coder.decodeObject(forKey: "NSToolbarItemToolTip") as? String
        if let text = coder.decodeObject(forKey: "NSToolbarItemTitle") as? String { title = text }
        image = coder.decodeObject(forKey: "NSToolbarItemImage") as? NSImage
        view = coder.decodeObject(forKey: "NSToolbarItemView") as? NSView
        if !coder.decodeBool(forKey: "NSToolbarItemIgnoreMinMaxSizes") {
            if let size = coder.archivedSize("NSToolbarItemMinSize") { minSize = size }
            if let size = coder.archivedSize("NSToolbarItemMaxSize") { maxSize = size }
        }
        target = coder.decodeObject(forKey: "NSToolbarItemTarget") as AnyObject?
        action = (coder.decodeObject(forKey: "NSToolbarItemAction") as? String).map { NSSelectorFromString($0) }
        if let value = coder.archivedBool("NSToolbarItemEnabled") { isEnabled = value }
        if let value = coder.archivedBool("NSToolbarItemAutovalidates") { autovalidates = value }
        if let value = coder.archivedInteger("NSToolbarItemTag") { tag = value }
        isBordered = coder.decodeBool(forKey: "NSToolbarItemBordered")
        isNavigational = coder.decodeBool(forKey: "NSToolbarItemNavigational")
        if let value = coder.archivedInteger("NSToolbarItemVisibilityPriority") { visibilityPriority = NSToolbarItem.VisibilityPriority(rawValue: value) }
        menuFormRepresentation = coder.decodeObject(forKey: "NSToolbarItemMenuFormRepresentation") as? NSMenuItem
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(itemIdentifier.rawValue, forKey: "NSToolbarItemIdentifier")
        coder.encode(label, forKey: "NSToolbarItemLabel")
        coder.encode(paletteLabel, forKey: "NSToolbarItemPaletteLabel")
        coder.encode(title, forKey: "NSToolbarItemTitle")
        coder.encode(toolTip, forKey: "NSToolbarItemToolTip")
        coder.encode(image, forKey: "NSToolbarItemImage")
        coder.encode(view, forKey: "NSToolbarItemView")
        coder.encode(minSize, forKey: "NSToolbarItemMinSize")
        coder.encode(maxSize, forKey: "NSToolbarItemMaxSize")
        coder.encode(false, forKey: "NSToolbarItemIgnoreMinMaxSizes")
        coder.encodeReference(target, forKey: "NSToolbarItemTarget")
        coder.encode(action.map(NSStringFromSelector), forKey: "NSToolbarItemAction")
        coder.encode(isEnabled, forKey: "NSToolbarItemEnabled")
        coder.encode(autovalidates, forKey: "NSToolbarItemAutovalidates")
        coder.encode(tag, forKey: "NSToolbarItemTag")
        coder.encode(isBordered, forKey: "NSToolbarItemBordered")
        coder.encode(isNavigational, forKey: "NSToolbarItemNavigational")
        coder.encode(visibilityPriority.rawValue, forKey: "NSToolbarItemVisibilityPriority")
        coder.encodePresent(menuFormRepresentation, forKey: "NSToolbarItemMenuFormRepresentation")
    }
}

extension NSToolbar {
    /// Makes a window's toolbar from a nib's archive: its settings, the
    /// items the nib made for it, and which of them are shown at first and
    /// may be added.
    @objc(initWithCoder:) convenience init?(coder: NSCoder) {
        self.init(identifier: coder.decodeObject(forKey: "NSToolbarIdentifier") as? String ?? "")
        if let mode = coder.archivedUnsigned("NSToolbarDisplayMode").flatMap(NSToolbar.DisplayMode.init(rawValue:)) { displayMode = mode }
        if let mode = coder.archivedUnsigned("NSToolbarSizeMode").flatMap(NSToolbar.SizeMode.init(rawValue:)) { sizeMode = mode }
        allowsUserCustomization = coder.decodeBool(forKey: "NSToolbarAllowsUserCustomization")
        autosavesConfiguration = coder.decodeBool(forKey: "NSToolbarAutosavesConfiguration")
        if let name = coder.decodeObject(forKey: "NSToolbarCenteredItemIdentifier") as? String {
            centeredItemIdentifiers = [NSToolbarItem.Identifier(name)]
        }
        func items(_ key: String) -> [NSToolbarItem] { (coder.decodeObject(forKey: key) as? [Any] ?? []).compactMap { $0 as? NSToolbarItem } }
        keepArchivedItems((coder.decodeObject(forKey: "NSToolbarIBIdentifiedItems") as? [String: Any] ?? [:]).compactMapValues { $0 as? NSToolbarItem },
                          shown: items("NSToolbarIBDefaultItems"))
        delegate = coder.decodeObject(forKey: "NSToolbarDelegate") as? any NSToolbarDelegate
    }

    /// Writes the settings and the items a nib made; the delegate's own items are made again by it.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(identifier, forKey: "NSToolbarIdentifier")
        coder.encode(Int(displayMode.rawValue), forKey: "NSToolbarDisplayMode")
        coder.encode(Int(sizeMode.rawValue), forKey: "NSToolbarSizeMode")
        coder.encode(isVisible, forKey: "NSToolbarPrefersToBeShown")
        coder.encode(allowsUserCustomization, forKey: "NSToolbarAllowsUserCustomization")
        coder.encode(autosavesConfiguration, forKey: "NSToolbarAutosavesConfiguration")
        coder.encodePresent(centeredItemIdentifiers.first?.rawValue, forKey: "NSToolbarCenteredItemIdentifier")
        let (made, shown) = archivedItems
        if !made.isEmpty {
            coder.encode(made, forKey: "NSToolbarIBIdentifiedItems")
            coder.encode(shown, forKey: "NSToolbarIBDefaultItems")
        }
        coder.encodeReference(delegate, forKey: "NSToolbarDelegate")
    }
}
#endif
