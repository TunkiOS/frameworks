//
//  NSTextViewCommands.swift
//  AppKit
//
//  The text view's formatting commands, completion, pasteboard and drag support, smart insertion
//  and deletion, text checking, and its smaller services.
//

#if os(macOS)
import Foundation
import AppKitPrivate

/// Settings and state behind the text view's commands and services, kept apart from the main class.
final class TextViewCommandState {
    var rolloverButton = true
    var writingToolsBehavior = NSWritingToolsBehavior.default
    var writingToolsResultOptions: NSWritingToolsResultOptions = []
    var inlinePrediction = NSTextInputTraitType.default
    var mathCompletion = NSTextInputTraitType.default
    var automaticCompletion = true
    var characterPicker = true
    var highlightAttributes: [NSAttributedString.Key: Any] = [.foregroundColor: NSColor.controlAccentColor, TextViewKeys.highlightOutlineColor: NSColor.secondarySystemFill]
    var reusePolicies: [ObjectIdentifier: NSTextAttachmentViewProviderReusePolicy] = [:]
    /// The TextKit 2 layout manager and content storage of a view made to use them, which the view keeps.
    var modernText: (NSTextLayoutManager, NSTextContentStorage)?
}

/// Attribute names the commands use by their raw names.
enum TextViewKeys {
    static let characterShape = NSAttributedString.Key("NSCharacterShape")
    static let highlightOutlineColor = NSAttributedString.Key("NSTextHighlightOutlineColor")
    static let highlightStyle = NSAttributedString.Key("NSTextHighlightStyle")
    static let highlightColorScheme = NSAttributedString.Key("NSTextHighlightColorScheme")
    static let spellingState = NSAttributedString.Key("NSSpellingState")
    static let ligature = NSAttributedString.Key("NSLigature")
    static let strokeWidth = NSAttributedString.Key("NSStrokeWidth")
}

/// The pasteboard types a text view reads, writes and accepts, under the names the system lists them by.
enum TextViewPasteboardTypes {
    static let plainText = NSPasteboard.PasteboardType("NSStringPboardType")
    static let richText = NSPasteboard.PasteboardType("NeXT Rich Text Format v1.0 pasteboard type")
    static let richTextWithAttachments = NSPasteboard.PasteboardType("NeXT RTFD pasteboard type")
    static let readable: [NSPasteboard.PasteboardType] = [
        richText.rawValue, richTextWithAttachments.rawValue, "Apple HTML pasteboard type", "WebURLsWithTitlesPboardType", "public.url",
        "Apple URL pasteboard type", plainText.rawValue, "NSFilenamesPboardType", "NSColor pasteboard type",
        "NeXT font pasteboard type", "NeXT ruler pasteboard type",
    ].map(NSPasteboard.PasteboardType.init(rawValue:))
    static let droppable: [NSPasteboard.PasteboardType] = [
        richTextWithAttachments.rawValue, richText.rawValue, "Apple HTML pasteboard type", "NSFilenamesPboardType",
        "com.apple.NSFilePromiseItemMetaData", "dyn.ah62d4rv4gu8yc6durvwwa3xmrvw1gkdusm1044pxqyuha2pxsvw0e55bsmwca7d3sbwu",
        "com.apple.pasteboard.promised-file-content-type", "CorePasteboardFlavorType 0x6D6F6F76", "Apple PDF pasteboard type",
        "NeXT TIFF v4.0 pasteboard type", "Apple PICT pasteboard type", "Apple PNG pasteboard type", "WebURLsWithTitlesPboardType",
        "public.url", "Apple URL pasteboard type", plainText.rawValue, "NSColor pasteboard type", "NeXT font pasteboard type",
        "NeXT ruler pasteboard type",
    ].map(NSPasteboard.PasteboardType.init(rawValue:))

    /// Whether the type names plain text, under either name.
    static func isPlainText(_ type: NSPasteboard.PasteboardType) -> Bool { type == plainText || type == .string }
    /// Whether the type names rich text, under either name.
    static func isRichText(_ type: NSPasteboard.PasteboardType) -> Bool { type == richText || type == .rtf }
    /// Whether the type names rich text with attachments, under either name.
    static func isRichTextWithAttachments(_ type: NSPasteboard.PasteboardType) -> Bool { type == richTextWithAttachments || type == .rtfd }
}

/// Whether the character is a letter, a digit or an underscore, the characters smart insertion keeps apart.
private func isWordUnit(_ unit: UInt16) -> Bool {
    guard let scalar = Unicode.Scalar(unit) else { return true }
    return CharacterSet.alphanumerics.contains(scalar) || unit == 0x5F
}

/// Whether the character is white space or a line break.
private func isSpaceUnit(_ unit: UInt16) -> Bool {
    guard let scalar = Unicode.Scalar(unit) else { return false }
    return CharacterSet.whitespacesAndNewlines.contains(scalar)
}

extension NSTextView {
    /// Changes the attributes of each run of the selection (all of plain text) through the change checks; with
    /// nothing selected, the typing attributes.
    @nonobjc final func changeSelectionAttributes(_ change: (inout [NSAttributedString.Key: Any]) -> Void) {
        guard let storage = textStorage else { return }
        let ranges = (rangesForUserCharacterAttributeChange ?? []).map(\.rangeValue).filter { $0.length > 0 && NSMaxRange($0) <= storage.length }
        if ranges.isEmpty {
            guard rangesForUserCharacterAttributeChange != nil else { return }
            var typing = typingAttributes
            change(&typing)
            typingAttributes = typing
            return
        }
        guard shouldChangeText(inRanges: ranges.map { NSValue(range: $0) }, replacementStrings: nil) else { return }
        storage.beginEditing()
        for range in ranges {
            storage.enumerateAttributes(in: range, options: []) { attributes, run, _ in
                var changed = attributes
                change(&changed)
                storage.setAttributes(changed, range: run)
            }
        }
        storage.endEditing()
        didChangeText()
    }

    /// Changes the paragraph style of each paragraph of the selection (all of plain text) through the change checks.
    @nonobjc final func changeParagraphStyles(_ change: (NSMutableParagraphStyle) -> Void) {
        guard let storage = textStorage, storage.length > 0 else { return }
        let ranges = (rangesForUserParagraphAttributeChange ?? []).map(\.rangeValue).filter { NSMaxRange($0) <= storage.length }
        guard !ranges.isEmpty, shouldChangeText(inRanges: ranges.map { NSValue(range: $0) }, replacementStrings: nil) else { return }
        storage.beginEditing()
        for range in ranges {
            let text = storage.string as NSString
            let touched = text.paragraphRange(for: NSRange(location: min(range.location, storage.length - 1), length: range.length))
            storage.enumerateAttribute(.paragraphStyle, in: touched, options: []) { value, run, _ in
                let style = (value as? NSParagraphStyle)?.mutableCopy() as? NSMutableParagraphStyle ?? NSMutableParagraphStyle()
                change(style)
                storage.addAttribute(.paragraphStyle, value: style, range: run)
            }
        }
        storage.endEditing()
        didChangeText()
    }

    /// The attributes at the start of the selection, or the typing attributes.
    @nonobjc final var attributesAtSelection: [NSAttributedString.Key: Any] {
        let range = selectedRange()
        if let storage = textStorage, range.length > 0, range.location < storage.length {
            return storage.attributes(at: range.location, effectiveRange: nil)
        }
        return typingAttributes
    }

    /// Moves the kerning of the selection by the given number of steps of one seventy-fifth of the font size.
    @nonobjc final func shiftKerning(by steps: CGFloat) {
        changeSelectionAttributes { attributes in
            let size = (attributes[.font] as? NSFont)?.pointSize ?? 12
            let kern = (attributes[.kern] as? NSNumber).map { CGFloat($0.doubleValue) } ?? 0
            attributes[.kern] = NSNumber(value: Double(kern + steps * size / 75))
        }
    }

    /// Moves the baseline of the selection by the given number of points.
    @nonobjc final func shiftBaseline(by points: CGFloat) {
        changeSelectionAttributes { attributes in
            let offset = (attributes[.baselineOffset] as? NSNumber).map { CGFloat($0.doubleValue) } ?? 0
            attributes[.baselineOffset] = NSNumber(value: Double(offset + points))
        }
    }

    /// The UTF-16 units of the text.
    @nonobjc final var textUnits: [UInt16] { Array((textStorage?.string ?? "").utf16) }

    /// Puts attributed or plain text in place of the selection, as typing does.
    @nonobjc final func insertPasted(_ text: Any) {
        let range = rangeForUserTextChange
        guard range.location != NSNotFound else { return }
        insertText(text, replacementRange: range)
    }

    /// Writes the selection to the pasteboard as the type, if the type is plain text, rich text or rich text with
    /// attachments under the names the view lists; says whether it did.
    @nonobjc final func writeSelectionData(to board: NSPasteboard, as type: NSPasteboard.PasteboardType) -> Bool {
        guard let storage = textStorage else { return false }
        let range = selectedRange()
        guard NSMaxRange(range) <= storage.length else { return false }
        switch type {
        case TextViewPasteboardTypes.plainText:
            return board.setString((storage.string as NSString).substring(with: range), forType: type)
        case TextViewPasteboardTypes.richText:
            return storage.rtf(from: range, documentAttributes: [:]).map { board.setData($0, forType: type) } ?? false
        case TextViewPasteboardTypes.richTextWithAttachments:
            return storage.rtfd(from: range, documentAttributes: [:]).map { board.setData($0, forType: type) } ?? false
        default:
            return false
        }
    }
}

@objc(NSTextViewEditingCommands) @implementation
extension NSTextView {
    /// Gives the view's container a TextKit 2 layout manager over a content storage of the view's text; behind
    /// initUsingTextLayoutManager: (TextFactories.m).
    @objc(_compatAdoptTextLayoutManager) private func adoptTextLayoutManager() {
        guard let container = textContainer, container.textLayoutManager == nil else { return }
        let manager = NSTextLayoutManager()
        let content = NSTextContentStorage()
        content.textStorage = textStorage
        content.addTextLayoutManager(manager)
        manager.textContainer = container
        commandState.modernText = (manager, content)
    }

    @objc(invalidateTextContainerOrigin) func invalidateTextContainerOrigin() {}

    @objc(setConstrainedFrameSize:) func setConstrainedFrameSize(_ desiredSize: NSSize) {
        var size = frame.size
        if isHorizontallyResizable { size.width = min(max(desiredSize.width, minSize.width), maxSize.width) }
        if isVerticallyResizable { size.height = min(max(desiredSize.height, minSize.height), maxSize.height) }
        setFrameSize(size)
    }

    @objc(setBaseWritingDirection:range:) func setBaseWritingDirection(_ writingDirection: NSWritingDirection, range: NSRange) {
        guard let storage = textStorage, storage.length > 0, range.location <= storage.length else { return }
        let text = storage.string as NSString
        let touched = text.paragraphRange(for: NSRange(location: min(range.location, storage.length - 1), length: min(range.length, storage.length - range.location)))
        storage.beginEditing()
        storage.enumerateAttribute(.paragraphStyle, in: touched, options: []) { value, run, _ in
            let style = (value as? NSParagraphStyle)?.mutableCopy() as? NSMutableParagraphStyle ?? NSMutableParagraphStyle()
            style.baseWritingDirection = writingDirection
            storage.addAttribute(.paragraphStyle, value: style, range: run)
        }
        storage.endEditing()
    }

    @objc(turnOffKerning:) func turnOffKerning(_ sender: Any?) { changeSelectionAttributes { $0[.kern] = NSNumber(value: 0) } }
    @objc(tightenKerning:) func tightenKerning(_ sender: Any?) { shiftKerning(by: -1) }
    @objc(loosenKerning:) func loosenKerning(_ sender: Any?) { shiftKerning(by: 1) }
    @objc(useStandardKerning:) func useStandardKerning(_ sender: Any?) { changeSelectionAttributes { $0[.kern] = nil } }
    @objc(turnOffLigatures:) func turnOffLigatures(_ sender: Any?) { changeSelectionAttributes { $0[TextViewKeys.ligature] = NSNumber(value: 0) } }
    @objc(useStandardLigatures:) func useStandardLigatures(_ sender: Any?) { changeSelectionAttributes { $0[TextViewKeys.ligature] = nil } }
    @objc(useAllLigatures:) func useAllLigatures(_ sender: Any?) { changeSelectionAttributes { $0[TextViewKeys.ligature] = NSNumber(value: 2) } }
    @objc(raiseBaseline:) func raiseBaseline(_ sender: Any?) { shiftBaseline(by: 1) }
    @objc(lowerBaseline:) func lowerBaseline(_ sender: Any?) { shiftBaseline(by: -1) }

    /// QUIRK: the traditional shape is the attribute NSCharacterShape set to 1, and removed again; observed on macOS 27.0.1,
    /// pinned by TextViewCommandTests.
    @objc(toggleTraditionalCharacterShape:) func toggleTraditionalCharacterShape(_ sender: Any?) {
        let traditional = ((attributesAtSelection[TextViewKeys.characterShape] as? NSNumber)?.intValue ?? 0) != 0
        changeSelectionAttributes { $0[TextViewKeys.characterShape] = traditional ? nil : NSNumber(value: 1) }
    }

    /// QUIRK: outlined text has a stroke width of 3; observed on macOS 27.0.1, pinned by TextViewCommandTests.
    @objc(outline:) func outline(_ sender: Any?) {
        let outlined = ((attributesAtSelection[TextViewKeys.strokeWidth] as? NSNumber)?.doubleValue ?? 0) != 0
        changeSelectionAttributes { $0[TextViewKeys.strokeWidth] = outlined ? nil : NSNumber(value: 3) }
    }

    @objc(performFindPanelAction:) func performFindPanelAction(_ sender: Any?) {}

    @objc(alignJustified:) func alignJustified(_ sender: Any?) { changeParagraphStyles { $0.alignment = .justified } }

    @objc(changeColor:) func changeColor(_ sender: Any?) {
        guard let color = (sender as? NSColorPanel)?.color else { return }
        changeSelectionAttributes { $0[.foregroundColor] = color }
    }

    @objc(changeAttributes:) func changeAttributes(_ sender: Any?) {
        guard let manager = sender as? NSFontManager else { return }
        changeSelectionAttributes { attributes in
            let converted = manager.convertAttributes(Dictionary(uniqueKeysWithValues: attributes.map { ($0.key.rawValue, $0.value) }))
            attributes = Dictionary(uniqueKeysWithValues: converted.map { (NSAttributedString.Key($0.key), $0.value) })
        }
    }

    @objc(changeDocumentBackgroundColor:) func changeDocumentBackgroundColor(_ sender: Any?) {
        guard allowsDocumentBackgroundColorChange, let color = (sender as? NSColorPanel)?.color else { return }
        backgroundColor = color
    }

    @objc(orderFrontSpacingPanel:) func orderFrontSpacingPanel(_ sender: Any?) {}
    @objc(orderFrontLinkPanel:) func orderFrontLinkPanel(_ sender: Any?) {}
    @objc(orderFrontListPanel:) func orderFrontListPanel(_ sender: Any?) {}
    @objc(orderFrontTablePanel:) func orderFrontTablePanel(_ sender: Any?) {}

    @objc(rulerView:didMoveMarker:) public override func rulerView(_ ruler: NSRulerView, didMove marker: NSRulerMarker) {}
    @objc(rulerView:didRemoveMarker:) public override func rulerView(_ ruler: NSRulerView, didRemove marker: NSRulerMarker) {}
    @objc(rulerView:didAddMarker:) public override func rulerView(_ ruler: NSRulerView, didAdd marker: NSRulerMarker) {}
    @objc(rulerView:shouldMoveMarker:) public override func rulerView(_ ruler: NSRulerView, shouldMove marker: NSRulerMarker) -> Bool { isEditable }
    @objc(rulerView:shouldAddMarker:) public override func rulerView(_ ruler: NSRulerView, shouldAdd marker: NSRulerMarker) -> Bool { isEditable }

    /// QUIRK: a ruler that does not belong to the view moves its markers to 0; observed on macOS 27.0.1, pinned by TextViewCommandTests.
    @objc(rulerView:willMoveMarker:toLocation:) public override func rulerView(_ ruler: NSRulerView, willMove marker: NSRulerMarker, toLocation location: CGFloat) -> CGFloat {
        ruler.clientView === self ? location : 0
    }

    /// QUIRK: markers may be removed even when the text cannot be edited; observed on macOS 27.0.1, pinned by TextViewCommandTests.
    @objc(rulerView:shouldRemoveMarker:) public override func rulerView(_ ruler: NSRulerView, shouldRemove marker: NSRulerMarker) -> Bool { true }

    @objc(rulerView:willAddMarker:atLocation:) public override func rulerView(_ ruler: NSRulerView, willAdd marker: NSRulerMarker, atLocation location: CGFloat) -> CGFloat {
        ruler.clientView === self ? location : 0
    }

    @objc(rulerView:handleMouseDown:) public override func rulerView(_ ruler: NSRulerView, handleMouseDownWith event: NSEvent) {}

    @objc(setNeedsDisplayInRect:avoidAdditionalLayout:) func setNeedsDisplay(_ rect: NSRect, avoidAdditionalLayout flag: Bool) {
        setNeedsDisplay(rect)
    }

    @objc func updateDragTypeRegistration() {
        if isEditable && window != nil { registerForDraggedTypes(acceptableDragTypes) } else { unregisterDraggedTypes() }
    }

    @objc(startSpeaking:) func startSpeaking(_ sender: Any?) {}
    @objc(stopSpeaking:) func stopSpeaking(_ sender: Any?) {}

    @objc(changeLayoutOrientation:) func changeLayoutOrientation(_ sender: Any?) {
        guard let tag = (sender as? NSValidatedUserInterfaceItem)?.tag ?? (sender as? NSControl)?.tag,
              let orientation = NSLayoutManager.TextLayoutOrientation(rawValue: tag) else { return }
        setLayoutOrientation(orientation)
    }

    @objc class var stronglyReferencesTextStorage: Bool { true }

    @objc(performValidatedReplacementInRange:withAttributedString:)
    func performValidatedReplacement(in range: NSRange, with attributedString: NSAttributedString) -> Bool {
        guard let storage = textStorage, NSMaxRange(range) <= storage.length,
              shouldChangeText(in: range, replacementString: attributedString.string) else { return false }
        let typing = typingAttributes
        let filled = NSMutableAttributedString(attributedString: attributedString)
        filled.enumerateAttributes(in: NSRange(location: 0, length: filled.length), options: []) { attributes, run, _ in
            var merged = typing
            merged.merge(attributes) { _, own in own }
            filled.setAttributes(merged, range: run)
        }
        storage.replaceCharacters(in: range, with: filled)
        setSelectedRange(NSRange(location: range.location + filled.length, length: 0))
        didChangeText()
        return true
    }
}

@objc(NSCompletion) @implementation
extension NSTextView {
    @objc(complete:) public override func complete(_ sender: Any?) {}

    @objc var rangeForUserCompletion: NSRange {
        let units = textUnits
        let range = selectedRange()
        guard range.location != NSNotFound, NSMaxRange(range) <= units.count else { return NSRange(location: NSNotFound, length: 0) }
        var start = range.location
        while start > 0, isWordUnit(units[start - 1]) { start -= 1 }
        let end = NSMaxRange(range)
        return end > start ? NSRange(location: start, length: end - start) : NSRange(location: NSNotFound, length: 0)
    }

    @objc(completionsForPartialWordRange:indexOfSelectedItem:)
    func completions(forPartialWordRange charRange: NSRange, indexOfSelectedItem index: UnsafeMutablePointer<Int>) -> [String]? {
        index.pointee = 0
        let found = NSSpellChecker.shared.completions(forPartialWordRange: charRange, in: string, language: nil, inSpellDocumentWithTag: spellCheckerDocumentTag) ?? []
        if let delegate = delegate as? NSTextViewDelegate,
           let changed = delegate.textView?(self, completions: found, forPartialWordRange: charRange, indexOfSelectedItem: index) {
            return changed
        }
        return found
    }

    /// QUIRK: the completion replaces the partial word and any text up to the end of the selection, and the part it adds is
    /// selected, final or not; observed on macOS 27.0.1, pinned by TextViewCommandTests.
    @objc(insertCompletion:forPartialWordRange:movement:isFinal:)
    func insertCompletion(_ word: String, forPartialWordRange charRange: NSRange, movement: Int, isFinal flag: Bool) {
        guard let storage = textStorage, charRange.location != NSNotFound, NSMaxRange(charRange) <= storage.length else { return }
        let end = max(NSMaxRange(charRange), min(NSMaxRange(selectedRange()), storage.length))
        let replaced = NSRange(location: charRange.location, length: end - charRange.location)
        guard shouldChangeText(in: replaced, replacementString: word) else { return }
        let attributes = typingAttributes
        storage.replaceCharacters(in: replaced, with: NSAttributedString(string: word, attributes: attributes))
        let added = max((word as NSString).length - charRange.length, 0)
        setSelectedRange(NSRange(location: charRange.location + charRange.length, length: added))
        didChangeText()
    }
}

@objc(NSPasteboard) @implementation
extension NSTextView {
    /// QUIRK: the types are listed under their older names; observed on macOS 27.0.1, pinned by TextViewCommandTests.
    @objc var writablePasteboardTypes: [NSPasteboard.PasteboardType] {
        isRichText ? [TextViewPasteboardTypes.richText, TextViewPasteboardTypes.plainText] : [TextViewPasteboardTypes.plainText]
    }

    /// QUIRK: only the older names are written; a newer name such as public.utf8-plain-text is refused; observed on
    /// macOS 27.0.1, pinned by TextViewCommandTests.
    @objc(writeSelectionToPasteboard:type:) func writeSelection(to pboard: NSPasteboard, type: NSPasteboard.PasteboardType) -> Bool {
        writeSelectionData(to: pboard, as: type)
    }

    /// QUIRK: every type is declared, those the view writes are written, rich text even from a plain view, and the
    /// answer is whether any was; observed on macOS 27.0.1, pinned by TextViewCommandTests.
    @objc(writeSelectionToPasteboard:types:) func writeSelection(to pboard: NSPasteboard, types: [NSPasteboard.PasteboardType]) -> Bool {
        pboard.declareTypes(types, owner: nil)
        var written = false
        for type in types where writeSelectionData(to: pboard, as: type) { written = true }
        return written
    }

    @objc(preferredPasteboardTypeFromArray:restrictedToTypesFromArray:)
    func preferredPasteboardType(from availableTypes: [NSPasteboard.PasteboardType], restrictedToTypesFrom allowedTypes: [NSPasteboard.PasteboardType]?) -> NSPasteboard.PasteboardType? {
        let readable = readablePasteboardTypes
        return availableTypes.first { readable.contains($0) && (allowedTypes?.contains($0) ?? true) }
    }

    @objc(readSelectionFromPasteboard:type:) func readSelection(from pboard: NSPasteboard, type: NSPasteboard.PasteboardType) -> Bool {
        if TextViewPasteboardTypes.isPlainText(type) {
            guard let text = pboard.string(forType: type) ?? pboard.string(forType: .string) else { return false }
            insertPasted(text)
            return true
        }
        if isRichText, TextViewPasteboardTypes.isRichText(type) || TextViewPasteboardTypes.isRichTextWithAttachments(type),
           let data = pboard.data(forType: type), let text = try? TextDocuments.read(data, options: [:]).0 {
            insertPasted(text)
            return true
        }
        return false
    }

    @objc(readSelectionFromPasteboard:) func readSelection(from pboard: NSPasteboard) -> Bool {
        if let type = preferredPasteboardType(from: pboard.types ?? [], restrictedToTypesFrom: nil), readSelection(from: pboard, type: type) { return true }
        return readSelection(from: pboard, type: .string)
    }

    @objc class func registerForServices() {}

    @objc(validRequestorForSendType:returnType:) public override func validRequestor(forSendType sendType: NSPasteboard.PasteboardType?, returnType: NSPasteboard.PasteboardType?) -> Any? {
        let sends = sendType.map { selectedRange().length > 0 && writablePasteboardTypes.contains($0) } ?? true
        let returns = returnType.map { isEditable && readablePasteboardTypes.contains($0) } ?? true
        if (sendType != nil || returnType != nil) && sends && returns { return self }
        return super.validRequestor(forSendType: sendType, returnType: returnType)
    }

    @objc(pasteAsPlainText:) func pasteAsPlainText(_ sender: Any?) {
        guard let text = NSPasteboard.general.string(forType: .string) else { return }
        insertPasted(text)
    }

    @objc(pasteAsRichText:) func pasteAsRichText(_ sender: Any?) {
        let board = NSPasteboard.general
        if isRichText, let data = board.data(forType: .rtf), let text = try? TextDocuments.read(data, options: [:]).0 {
            insertPasted(text)
        } else {
            pasteAsPlainText(sender)
        }
    }
}

@objc(NSDragging) @implementation
extension NSTextView {
    @objc(dragSelectionWithEvent:offset:slideBack:) func dragSelection(with event: NSEvent, offset mouseOffset: NSSize, slideBack: Bool) -> Bool { false }

    @objc(dragImageForSelectionWithEvent:origin:) func dragImageForSelection(with event: NSEvent, origin: NSPointPointer?) -> NSImage? {
        guard let storage = textStorage else { return nil }
        let range = selectedRange()
        guard range.length > 0, NSMaxRange(range) <= storage.length else { return nil }
        let text = storage.attributedSubstring(from: range)
        let size = text.size()
        origin?.pointee = textContainerOrigin
        return NSImage(size: NSSize(width: max(ceil(size.width), 1), height: max(ceil(size.height), 1)), flipped: false) { _ in
            text.draw(at: .zero)
            return true
        }
    }

    /// QUIRK: the types are listed under their older names, the same for rich and plain text; observed on macOS 27.0.1,
    /// pinned by TextViewCommandTests.
    @objc var acceptableDragTypes: [NSPasteboard.PasteboardType] { TextViewPasteboardTypes.droppable }

    @objc(dragOperationForDraggingInfo:type:) func dragOperation(for dragInfo: any NSDraggingInfo, type: NSPasteboard.PasteboardType) -> NSDragOperation {
        isEditable && acceptableDragTypes.contains(type) ? .copy : []
    }

    @objc func cleanUpAfterDragOperation() {}
}

@objc(NSSharing) @implementation
extension NSTextView {
    @objc(updateInsertionPointStateAndRestartTimer:) func updateInsertionPointStateAndRestartTimer(_ restartFlag: Bool) { needsDisplay = true }

    @objc(setSpellingState:range:) func setSpellingState(_ value: Int, range charRange: NSRange) {
        guard let manager = layoutManager, let storage = textStorage, NSMaxRange(charRange) <= storage.length, charRange.length > 0 else { return }
        if value == 0 {
            manager.removeTemporaryAttribute(TextViewKeys.spellingState, forCharacterRange: charRange)
        } else {
            manager.addTemporaryAttribute(TextViewKeys.spellingState, value: NSNumber(value: value), forCharacterRange: charRange)
        }
    }

    @objc(showFindIndicatorForRange:) func showFindIndicator(for charRange: NSRange) { scrollRangeToVisible(charRange) }

    @objc var usesRolloverButtonForSelection: Bool {
        get { commandState.rolloverButton }
        set { commandState.rolloverButton = newValue }
    }

    @objc var allowedInputSourceLocales: [String]? {
        get { inputContext?.allowedInputSourceLocales }
        set { inputContext?.allowedInputSourceLocales = newValue }
    }

    @objc(writingToolsActive) var isWritingToolsActive: Bool { @objc(isWritingToolsActive) get { false } }

    @objc var writingToolsBehavior: NSWritingToolsBehavior {
        get { commandState.writingToolsBehavior }
        set { commandState.writingToolsBehavior = newValue }
    }

    @objc var allowedWritingToolsResultOptions: NSWritingToolsResultOptions {
        get { commandState.writingToolsResultOptions }
        set { commandState.writingToolsResultOptions = newValue }
    }
}

@objc(NSTextChecking) @implementation
extension NSTextView {
    /// QUIRK: a whole word takes the space before it, or the one after it at the start of a line; observed on macOS 27.0.1,
    /// pinned by TextViewCommandTests.
    @objc(smartDeleteRangeForProposedRange:) func smartDeleteRange(forProposedRange proposedCharRange: NSRange) -> NSRange {
        let units = textUnits
        let range = proposedCharRange
        guard smartInsertDeleteEnabled, range.length > 0, range.location != NSNotFound, NSMaxRange(range) <= units.count,
              !isSpaceUnit(units[range.location]), !isSpaceUnit(units[NSMaxRange(range) - 1]) else { return range }
        let before = range.location > 0 ? units[range.location - 1] : nil
        let after = NSMaxRange(range) < units.count ? units[NSMaxRange(range)] : nil
        guard before.map(isSpaceUnit) ?? true, after.map(isSpaceUnit) ?? true else { return range }
        if let before, before == 0x20 { return NSRange(location: range.location - 1, length: range.length + 1) }
        if let after, after == 0x20 { return NSRange(location: range.location, length: range.length + 1) }
        return range
    }

    @objc(smartInsertForString:replacingRange:beforeString:afterString:)
    func smartInsert(for pasteString: String, replacing charRangeToReplace: NSRange, before beforeString: AutoreleasingUnsafeMutablePointer<NSString?>?, after afterString: AutoreleasingUnsafeMutablePointer<NSString?>?) {
        beforeString?.pointee = smartInsert(beforeStringFor: pasteString, replacing: charRangeToReplace) as NSString?
        afterString?.pointee = smartInsert(afterStringFor: pasteString, replacing: charRangeToReplace) as NSString?
    }

    @objc(smartInsertBeforeStringForString:replacingRange:)
    func smartInsert(beforeStringFor pasteString: String, replacing charRangeToReplace: NSRange) -> String? {
        let units = textUnits
        let paste = Array(pasteString.utf16)
        guard smartInsertDeleteEnabled, let first = paste.first, isWordUnit(first), charRangeToReplace.location != NSNotFound,
              charRangeToReplace.location > 0, charRangeToReplace.location <= units.count, isWordUnit(units[charRangeToReplace.location - 1]) else { return nil }
        return " "
    }

    @objc(smartInsertAfterStringForString:replacingRange:)
    func smartInsert(afterStringFor pasteString: String, replacing charRangeToReplace: NSRange) -> String? {
        let units = textUnits
        let paste = Array(pasteString.utf16)
        let end = NSMaxRange(charRangeToReplace)
        guard smartInsertDeleteEnabled, let last = paste.last, isWordUnit(last), charRangeToReplace.location != NSNotFound,
              end < units.count, isWordUnit(units[end]) else { return nil }
        return " "
    }

    @objc(checkTextInRange:types:options:) func checkText(in range: NSRange, types checkingTypes: NSTextCheckingTypes, options: [NSSpellChecker.OptionKey: Any] = [:]) {
        guard let storage = textStorage, range.location != NSNotFound, NSMaxRange(range) <= storage.length else { return }
        var results: [NSTextCheckingResult] = []
        if checkingTypes & NSTextCheckingResult.CheckingType.spelling.rawValue != 0 {
            let text = (storage.string as NSString).substring(to: NSMaxRange(range))
            var start = range.location
            while start < NSMaxRange(range) {
                let found = NSSpellChecker.shared.checkSpelling(of: text, startingAt: start, language: nil, wrap: false, inSpellDocumentWithTag: spellCheckerDocumentTag, wordCount: nil)
                guard found.location != NSNotFound, found.length > 0, found.location >= start else { break }
                results.append(NSTextCheckingResult.spellCheckingResult(range: found))
                start = NSMaxRange(found)
            }
        }
        handleTextCheckingResults(results, forRange: range, types: checkingTypes, options: options, orthography: NSOrthography.defaultOrthography(forLanguage: "en"), wordCount: 0)
    }

    @objc(handleTextCheckingResults:forRange:types:options:orthography:wordCount:)
    func handleTextCheckingResults(_ results: [NSTextCheckingResult], forRange range: NSRange, types checkingTypes: NSTextCheckingTypes, options: [NSSpellChecker.OptionKey: Any] = [:], orthography: NSOrthography, wordCount: Int) {
        if checkingTypes & NSTextCheckingResult.CheckingType.spelling.rawValue != 0, range.length > 0 { setSpellingState(0, range: range) }
        for result in results where result.resultType == .spelling {
            setSpellingState(1, range: result.range) // the spelling flag
        }
    }

    @objc(orderFrontSubstitutionsPanel:) func orderFrontSubstitutionsPanel(_ sender: Any?) { NSSpellChecker.shared.substitutionsPanel.orderFront(sender) }

    @objc(checkTextInSelection:) func checkTextInSelection(_ sender: Any?) {
        checkText(in: selectedRange(), types: enabledTextCheckingTypes, options: [:])
    }

    @objc(checkTextInDocument:) func checkTextInDocument(_ sender: Any?) {
        checkText(in: NSRange(location: 0, length: textStorage?.length ?? 0), types: enabledTextCheckingTypes, options: [:])
    }

    @objc var inlinePredictionType: NSTextInputTraitType {
        get { commandState.inlinePrediction }
        set { commandState.inlinePrediction = newValue }
    }

    @objc var mathExpressionCompletionType: NSTextInputTraitType {
        get { commandState.mathCompletion }
        set { commandState.mathCompletion = newValue }
    }

    @objc(registerTextAttachmentViewProviderReusePolicy:forTextAttachmentViewProviderType:)
    func register(_ policy: NSTextAttachmentViewProviderReusePolicy, forTextAttachmentViewProviderType viewProviderType: AnyClass) {
        commandState.reusePolicies[ObjectIdentifier(viewProviderType)] = policy
    }

    @objc(textViewportLayoutController:configureRenderingSurfaceForTextLayoutFragment:)
    func textViewportLayoutController(_ textViewportLayoutController: NSTextViewportLayoutController, configureRenderingSurfaceFor textLayoutFragment: NSTextLayoutFragment) {}

    @objc(viewportBoundsForTextViewportLayoutController:)
    func viewportBounds(for textViewportLayoutController: NSTextViewportLayoutController) -> CGRect { visibleRect }

    @objc(textViewportLayoutControllerWillLayout:)
    func textViewportLayoutControllerWillLayout(_ textViewportLayoutController: NSTextViewportLayoutController) {}

    @objc(textViewportLayoutControllerDidLayout:)
    func textViewportLayoutControllerDidLayout(_ textViewportLayoutController: NSTextViewportLayoutController) { needsDisplay = true }

    @objc(textViewportLayoutControllerReceivedSetNeedsLayout:)
    func textViewportLayoutControllerReceivedSetNeedsLayout(_ textViewportLayoutController: NSTextViewportLayoutController) { needsDisplay = true }
}

@objc(NSTextView_SharingService) @implementation
extension NSTextView {
    @objc(orderFrontSharingServicePicker:) func orderFrontSharingServicePicker(_ sender: Any?) {}
}

@objc(NSTextView_TouchBar) @implementation
extension NSTextView {
    @objc(automaticTextCompletionEnabled) var isAutomaticTextCompletionEnabled: Bool {
        @objc(isAutomaticTextCompletionEnabled) get { commandState.automaticCompletion }
        set { commandState.automaticCompletion = newValue }
    }

    @objc(toggleAutomaticTextCompletion:) func toggleAutomaticTextCompletion(_ sender: Any?) { commandState.automaticCompletion.toggle() }

    @objc var allowsCharacterPickerTouchBarItem: Bool {
        get { commandState.characterPicker }
        set { commandState.characterPicker = newValue }
    }

    @objc func updateTouchBarItemIdentifiers() {}
    @objc func updateTextTouchBarItems() {}
    @objc func updateCandidates() {}

    @objc public override var candidateListTouchBarItem: NSCandidateListTouchBarItem<AnyObject>? { nil }
}

@objc(NSTextView_TextHighlight) @implementation
extension NSTextView {
    @objc var textHighlightAttributes: [NSAttributedString.Key: Any] {
        get { commandState.highlightAttributes }
        set { commandState.highlightAttributes = newValue }
    }

    @objc(drawTextHighlightBackgroundForTextRange:origin:) func drawTextHighlightBackground(for textRange: NSTextRange, origin: NSPoint) {}

    /// QUIRK: the selection gets the highlight style and color scheme named "NSTextHighlightStyleDefault" and
    /// "NSTextHighlightColorSchemeDefault"; observed on macOS 27.0.1, pinned by TextViewCommandTests.
    @objc(highlight:) func highlight(_ sender: Any?) {
        changeSelectionAttributes { attributes in
            attributes[TextViewKeys.highlightStyle] = "NSTextHighlightStyleDefault"
            attributes[TextViewKeys.highlightColorScheme] = "NSTextHighlightColorSchemeDefault"
        }
    }
}
#endif
