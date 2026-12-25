// TextEdit for the 32-bit HIToolbox off Apple platforms: monostyled and
// styled edit records. A record is a TERec behind a Memory Manager handle,
// its text in another handle, and programs read and write both, so each
// call takes the text and selection from the record and writes them back
// after. GraphiteText's TextEditLayout and TextEditBuffer break the lines,
// place and hit-test the characters, and decide what keys and clicks do;
// a styled record's runs are its TextEditStyleRuns, written out to the
// record's TEStyleRec after each change. Text is drawn with QuickDraw in
// the record's port, each run in its font, face, size and color.

#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteText
import HIToolboxPrivate
import HIToolboxHeaders

/// A record's state that the TERec doesn't keep.
private final class EditModel {
    let handle: TEHandle
    var buffer = TextEditBuffer()
    var layout = TextEditLayout(text: [], width: 0) { _ in 0 }
    var automaticScrolling = false
    var features: UInt16 = 0
    var hooks: [Int16: UnsafeMutableRawPointer] = [:]

    /// A styled record's runs; nil for a monostyled record.
    var styles: TextEditStyleRuns?
    /// The style the next text typed at the insertion point takes.
    var nullStyle: TextEditStyle?
    /// Runs the next text put in takes, from its start.
    var pendingStyles: [TextEditStyleRun]?
    /// The text and selection as last written, to see what changed.
    var storedText: [UInt8] = []
    var storedSelectionStart = 0
    /// A styled record's TEStyleRec.
    var styleRecord: Handle?
    /// Each line's ascent, and the height and ascent of an empty last line.
    var lineAscents: [Int] = []
    var defaultHeight = 12
    var defaultAscent = 9

    init(handle: TEHandle) { self.handle = handle }

    var record: UnsafeMutablePointer<TERec> { handle.pointee! }

    var destination: GraphiteCore.Rect { rect(record.pointee.destRect) }

    var view: GraphiteCore.Rect { rect(record.pointee.viewRect) }

    /// The height of lines with none of their own: the record's fixed one,
    /// or a styled record's height at the end of its text.
    var lineHeight: Int { record.pointee.lineHeight > 0 ? Int(record.pointee.lineHeight) : defaultHeight }

    /// How far below its top a line's baseline is.
    func ascent(ofLine line: Int) -> Int {
        if record.pointee.fontAscent > 0 { return Int(record.pointee.fontAscent) }
        return line >= 0 && line < lineAscents.count ? lineAscents[line] : defaultAscent
    }

    func height(ofLine line: Int) -> Int { layout.height(ofLine: line, lineHeight: lineHeight) }

    var alignment: TextEditAlignment { TextEditAlignment(rawValue: record.pointee.just) ?? .flushDefault }

    var isActive: Bool { record.pointee.active != 0 }

    /// The style a styled record's text has at an offset, or the
    /// monostyled record's own.
    func style(at offset: Int) -> TextEditStyle { styles?.style(at: offset) ?? plainStyle(record) }
}

nonisolated(unsafe) private var edits: [UInt: EditModel] = [:]

// The TERec's lineStarts array, which Swift leaves out of the imported
// record for its size, follows nLines.
private let lineStartsOffset = MemoryLayout<TERec>.offset(of: \TERec.nLines)! + MemoryLayout<Int16>.size
private let lineStartsCount = 16_001
private let recordSize = lineStartsOffset + lineStartsCount * MemoryLayout<Int16>.size

private let noError: Int16 = 0
private let parameterError: Int16 = -50

private func key(_ handle: TEHandle) -> UInt { UInt(bitPattern: UnsafeRawPointer(handle)) }

private func rect(_ r: HIToolboxHeaders.Rect) -> GraphiteCore.Rect {
    GraphiteCore.Rect(top: r.top, left: r.left, bottom: r.bottom, right: r.right)
}

private func rect(_ r: GraphiteCore.Rect) -> HIToolboxHeaders.Rect {
    HIToolboxHeaders.Rect(top: r.top, left: r.left, bottom: r.bottom, right: r.right)
}

private func point(_ p: HIToolboxHeaders.Point) -> GraphiteCore.Point { GraphiteCore.Point(v: p.v, h: p.h) }

private func point(_ p: GraphiteCore.Point) -> HIToolboxHeaders.Point { HIToolboxHeaders.Point(v: p.v, h: p.h) }

// MARK: The port and the font

/// A monostyled record's one style.
private func plainStyle(_ record: UnsafeMutablePointer<TERec>) -> TextEditStyle {
    TextEditStyle(font: record.pointee.txFont, face: record.pointee.txFace, size: record.pointee.txSize)
}

/// Runs work in the record's port, in a style's font, face and size (the
/// record's own for a monostyled record), putting the port's back after.
private func inFont<T>(_ record: UnsafeMutablePointer<TERec>, style: TextEditStyle? = nil, _ work: () -> T) -> T {
    var saved: GrafPtr?
    GetPort(&saved)
    if let port = record.pointee.inPort { SetPort(port) }
    var current: GrafPtr?
    GetPort(&current)
    let font = GetPortTextFont(current), face = GetPortTextFace(current), size = GetPortTextSize(current)
    let style = style ?? plainStyle(record)
    TextFont(style.font)
    TextFace(StyleParameter(style.face))
    TextSize(style.size)
    let result = work()
    TextFont(font)
    TextFace(face)
    TextSize(size)
    SetPort(saved)
    return result
}

/// Each character's width in the current port's font.
private func measuredAdvances() -> [Int] { (0 ..< 256).map { Int(CharWidth(Int16($0))) } }

/// A style's character widths, line height and ascent.
private struct StyleMetrics {
    var advances: [Int]
    var height: Int
    var ascent: Int
}

/// Metrics by font, face and size; color doesn't change them.
nonisolated(unsafe) private var metricsCache: [TextEditStyle: StyleMetrics] = [:]

private func metrics(_ style: TextEditStyle, _ record: UnsafeMutablePointer<TERec>) -> StyleMetrics {
    let shape = TextEditStyle(font: style.font, face: style.face, size: style.size)
    if let found = metricsCache[shape] { return found }
    let measured = inFont(record, style: shape) { () -> StyleMetrics in
        var info = FontInfo(ascent: 9, descent: 2, widMax: 0, leading: 0)
        GetFontInfo(&info)
        return StyleMetrics(advances: measuredAdvances(), height: Int(info.ascent) + Int(info.descent) + Int(info.leading),
                            ascent: Int(info.ascent))
    }
    metricsCache[shape] = measured
    return measured
}

// MARK: Reading and writing the record

/// The text the record's handle holds, as long as teLength says.
private func recordText(_ record: UnsafeMutablePointer<TERec>) -> [UInt8] {
    let length = max(Int(record.pointee.teLength), 0)
    guard length > 0, let text = record.pointee.hText, let bytes = text.pointee else { return [] }
    return Array(UnsafeRawBufferPointer(start: UnsafeRawPointer(bytes), count: min(length, GetHandleSize(text))))
}

/// The record a handle names, its text and selection read from the record.
private func edit(_ handle: TEHandle?) -> EditModel? {
    guard let handle, let found = edits[key(handle)] else { return nil }
    let record = found.record
    let text = recordText(record)
    found.buffer.setText(text)
    syncStyles(found, to: found.buffer.text)
    found.buffer.select(Int(record.pointee.selStart), Int(record.pointee.selEnd))
    found.storedSelectionStart = found.buffer.selectionStart
    found.layout = makeLayout(found)
    return found
}

/// Moves a styled record's runs with the change from the text last
/// written to this one: what was taken out and put in, found from either
/// end, put in no earlier than where the selection was. New text takes
/// the pending runs, or the null style, or the style before it.
private func syncStyles(_ found: EditModel, to text: [UInt8]) {
    defer { found.storedText = text }
    guard var runs = found.styles else { return }
    let old = found.storedText
    guard old != text else { return }
    var prefix = 0
    let limit = min(old.count, text.count, max(found.storedSelectionStart, 0))
    while prefix < limit && old[prefix] == text[prefix] { prefix += 1 }
    var suffix = 0
    while suffix < old.count - prefix && suffix < text.count - prefix
        && old[old.count - 1 - suffix] == text[text.count - 1 - suffix] { suffix += 1 }
    let removedEnd = old.count - suffix
    let inserted = text.count - suffix - prefix
    runs.deleted(from: prefix, to: removedEnd, length: old.count - (removedEnd - prefix))
    if let pending = found.pendingStyles, inserted > 0 {
        runs.inserted(at: prefix, count: inserted, styles: pending, length: text.count)
    } else {
        runs.inserted(at: prefix, count: inserted)
        if let null = found.nullStyle, inserted > 0 {
            runs.set(null, mode: .all, from: prefix, to: prefix + inserted, length: text.count)
        }
    }
    if inserted > 0 { found.nullStyle = nil }
    found.pendingStyles = nil
    found.styles = runs
}

private func makeLayout(_ found: EditModel) -> TextEditLayout {
    let record = found.record
    let text = found.buffer.text
    let width = Int(record.pointee.destRect.right) - Int(record.pointee.destRect.left)
    let wraps = record.pointee.crOnly >= 0
    guard let runs = found.styles else {
        let advances = inFont(record, measuredAdvances)
        return TextEditLayout(text: text, width: width, wraps: wraps) { advances[Int($0)] }
    }
    let advances = runs.advances(of: text) { style in
        let widths = metrics(style, record).advances
        return { widths[Int($0)] }
    }
    var layout = TextEditLayout(text: text, width: width, wraps: wraps, advances: advances)
    // Each line is as high as its highest run, its baseline as low as
    // their lowest; an empty last line takes the style at the end.
    var heights: [Int] = [], ascents: [Int] = []
    for line in 0 ..< layout.lineCount {
        let start = layout.start(ofLine: line), end = max(layout.start(ofLine: line + 1), start + 1)
        let found = runs.indices(from: start, to: end).map { metrics(runs.runs[$0].style, record) }
        heights.append(found.map(\.height).max() ?? 12)
        ascents.append(found.map(\.ascent).max() ?? 9)
    }
    let last = metrics(runs.style(before: text.count), record)
    found.defaultHeight = last.height
    found.defaultAscent = last.ascent
    if record.pointee.lineHeight <= 0 { layout.lineHeights = heights }
    found.lineAscents = ascents
    return layout
}

/// Writes the text and selection into the record, breaks the lines again,
/// and sets the selection's rectangle and point.
private func store(_ found: EditModel) {
    let record = found.record
    syncStyles(found, to: found.buffer.text)
    let text = found.buffer.text
    if record.pointee.hText == nil { record.pointee.hText = NewHandle(text.count) }
    if let handle = record.pointee.hText {
        SetHandleSize(handle, text.count)
        if let start = handle.pointee, !text.isEmpty {
            text.withUnsafeBytes { UnsafeMutableRawPointer(start).copyMemory(from: $0.baseAddress!, byteCount: text.count) }
        }
    }
    record.pointee.teLength = Int16(text.count)
    record.pointee.selStart = Int16(found.buffer.selectionStart)
    record.pointee.selEnd = Int16(found.buffer.selectionEnd)
    found.storedSelectionStart = found.buffer.selectionStart
    found.layout = makeLayout(found)
    let starts = found.layout.starts
    record.pointee.nLines = Int16(found.layout.lineCount)
    let slots = (UnsafeMutableRawPointer(record) + lineStartsOffset).assumingMemoryBound(to: Int16.self)
    for (index, start) in starts.prefix(lineStartsCount).enumerated() { slots[index] = Int16(start) }
    let first = found.layout.place(of: found.buffer.selectionStart, in: found.destination, lineHeight: found.lineHeight,
                                   alignment: found.alignment)
    record.pointee.selPoint = point(first.point)
    var box = GraphiteCore.Rect(top: first.point.v, left: first.point.h,
                                bottom: first.point.v &+ Int16(clamping: found.height(ofLine: first.line)), right: first.point.h)
    if found.buffer.selectionEnd > found.buffer.selectionStart {
        let last = found.layout.place(of: found.buffer.selectionEnd, in: found.destination, lineHeight: found.lineHeight,
                                      alignment: found.alignment)
        box.right = last.line == first.line ? last.point.h : record.pointee.viewRect.right
        box.bottom = last.point.v &+ Int16(clamping: found.height(ofLine: last.line))
    }
    record.pointee.selRect = rect(box)
    if found.styles != nil { writeStyleRecord(found) }
}

// MARK: Drawing

private func intersection(_ a: HIToolboxHeaders.Rect, _ b: HIToolboxHeaders.Rect) -> HIToolboxHeaders.Rect {
    var out = HIToolboxHeaders.Rect(top: max(a.top, b.top), left: max(a.left, b.left),
                                    bottom: min(a.bottom, b.bottom), right: min(a.right, b.right))
    out.bottom = max(out.bottom, out.top)
    out.right = max(out.right, out.left)
    return out
}

/// The caret's rectangle: a point wide, left of the insertion point's
/// character, its line high.
private func caretRect(_ found: EditModel) -> HIToolboxHeaders.Rect {
    let place = found.layout.place(of: found.buffer.selectionStart, in: found.destination, lineHeight: found.lineHeight,
                                   alignment: found.alignment)
    return HIToolboxHeaders.Rect(top: place.point.v, left: place.point.h &- 1,
                                 bottom: place.point.v &+ Int16(clamping: found.height(ofLine: place.line)), right: place.point.h)
}

/// Draws a line's characters from one offset to another, each run in its
/// style, from the pen.
private func drawLine(_ found: EditModel, from start: Int, to end: Int) {
    let text = found.buffer.text
    guard end > start else { return }
    guard let runs = found.styles else {
        text.withUnsafeBytes { DrawText($0.baseAddress, Int16(start), Int16(end - start)) }
        return
    }
    var saved = HIToolboxHeaders.RGBColor()
    GetForeColor(&saved)
    for index in runs.indices(from: start, to: end) {
        let from = max(runs.runs[index].start, start), to = min(runs.end(ofRun: index, length: text.count), end)
        guard to > from else { continue }
        let style = runs.runs[index].style
        var shade = HIToolboxHeaders.RGBColor(red: style.red, green: style.green, blue: style.blue)
        RGBForeColor(&shade)
        TextFont(style.font)
        TextFace(StyleParameter(style.face))
        TextSize(style.size)
        text.withUnsafeBytes { DrawText($0.baseAddress, Int16(from), Int16(to - from)) }
    }
    RGBForeColor(&saved)
}

/// Draws the text in the view, or the part of it in a rectangle; an active
/// record's selection is inverted, and its insertion point shows a caret.
private func draw(_ found: EditModel, in update: HIToolboxHeaders.Rect? = nil) {
    let record = found.record
    guard record.pointee.inPort != nil else { return }
    inFont(record, style: found.styles?.style(at: 0)) {
        var area = update.map { intersection($0, record.pointee.viewRect) } ?? record.pointee.viewRect
        let clip = NewRgn()
        GetClip(clip)
        ClipRect(&area)
        EraseRect(&area)
        for line in 0 ..< found.layout.lineCount {
            let top = Int(record.pointee.destRect.top) + found.layout.top(ofLine: line, lineHeight: found.lineHeight)
            guard top < Int(area.bottom), top + found.height(ofLine: line) > Int(area.top) else { continue }
            let start = found.layout.start(ofLine: line), end = found.layout.end(ofLine: line, trimming: false)
            let left = found.layout.left(ofLine: line, in: found.destination, alignment: found.alignment)
            MoveTo(Int16(clamping: left), Int16(clamping: top + found.ascent(ofLine: line)))
            drawLine(found, from: start, to: end)
        }
        if found.isActive {
            if found.buffer.selection.isEmpty {
                var caret = caretRect(found)
                InvertRect(&caret)
                record.pointee.caretState = 0xFF
            } else {
                for box in found.layout.highlight(from: found.buffer.selectionStart, to: found.buffer.selectionEnd,
                                                  in: found.destination, lineHeight: found.lineHeight,
                                                  alignment: found.alignment) {
                    var shown = rect(box)
                    InvertRect(&shown)
                }
            }
        }
        SetClip(clip)
        DisposeRgn(clip)
    }
}

/// After an edit: the record written, the selection scrolled into view if
/// the record scrolls itself, and the text drawn again.
private func changed(_ found: EditModel) {
    store(found)
    selectionIntoView(found)
    draw(found)
}

// MARK: Making records

/// TENew: a monostyled record in the current port, in the port's font,
/// face and size; its lines are the font's height.
@c(TENew)
public func teNew(_ destination: UnsafePointer<HIToolboxHeaders.Rect>?, _ view: UnsafePointer<HIToolboxHeaders.Rect>?) -> TEHandle? {
    guard let destination, let view, let memory = NewHandle(recordSize), let master = memory.pointee
    else { return nil }
    UnsafeMutableRawPointer(master).initializeMemory(as: UInt8.self, repeating: 0, count: recordSize)
    let handle = TEHandle(OpaquePointer(memory))
    let record = handle.pointee!
    var port: GrafPtr?
    GetPort(&port)
    record.pointee.destRect = destination.pointee
    record.pointee.viewRect = view.pointee
    record.pointee.inPort = port
    record.pointee.txFont = GetPortTextFont(port)
    record.pointee.txFace = StyleField(truncatingIfNeeded: GetPortTextFace(port))
    record.pointee.txSize = GetPortTextSize(port)
    record.pointee.txMode = GetPortTextMode(port)
    var info = FontInfo(ascent: 9, descent: 2, widMax: 0, leading: 0)
    inFont(record) { GetFontInfo(&info) }
    record.pointee.lineHeight = info.ascent &+ info.descent &+ info.leading
    record.pointee.fontAscent = info.ascent
    record.pointee.hText = NewHandle(0)
    record.pointee.clickLoc = -1
    let found = EditModel(handle: handle)
    found.defaultHeight = Int(record.pointee.lineHeight)
    found.defaultAscent = Int(info.ascent)
    edits[key(handle)] = found
    store(found)
    return handle
}

/// TEDispose: the record, its text, and a styled record's style record.
@c(TEDispose)
public func teDispose(_ handle: TEHandle?) {
    guard let handle, let found = edits.removeValue(forKey: key(handle)) else { return }
    if let text = found.record.pointee.hText { DisposeHandle(text) }
    if let styles = found.styleRecord { disposeStyleRecord(styles) }
    DisposeHandle(Handle(OpaquePointer(handle)))
}

// MARK: Text

/// TESetText: a copy of the text, the insertion point at its end; nothing
/// is drawn.
@c(TESetText)
public func teSetText(_ text: UnsafeRawPointer?, _ length: Int, _ handle: TEHandle?) {
    guard let found = edit(handle) else { return }
    let bytes = text.map { Array(UnsafeRawBufferPointer(start: $0, count: max(length, 0))) } ?? []
    found.buffer.setText(bytes)
    store(found)
}

/// TEGetText: the handle that holds the record's text.
@c(TEGetText)
public func teGetText(_ handle: TEHandle?) -> CharsHandle? {
    guard let found = edit(handle), let text = found.record.pointee.hText else { return nil }
    return CharsHandle(OpaquePointer(text))
}

/// TECalText: the lines broken again, after the program changed the
/// record.
@c(TECalText)
public func teCalText(_ handle: TEHandle?) {
    guard let found = edit(handle) else { return }
    store(found)
}

/// TEInsert: text before the selection, which keeps to its own text.
@c(TEInsert)
public func teInsert(_ text: UnsafeRawPointer?, _ length: Int, _ handle: TEHandle?) {
    guard let found = edit(handle), let text, length > 0 else { return }
    guard found.buffer.insertBeforeSelection(Array(UnsafeRawBufferPointer(start: text, count: length))) else { return }
    changed(found)
}

/// TEDelete: the selection removed, without touching the scrap.
@c(TEDelete)
public func teDelete(_ handle: TEHandle?) {
    guard let found = edit(handle), !found.buffer.selection.isEmpty else { return }
    found.buffer.deleteSelection()
    changed(found)
}

/// TESetSelect: a new selection; an offset past the end is the end.
@c(TESetSelect)
public func teSetSelect(_ start: Int, _ end: Int, _ handle: TEHandle?) {
    guard let found = edit(handle) else { return }
    found.buffer.select(start, end)
    store(found)
    draw(found)
}

/// TEKey: a typed character, Backspace or an arrow, as TextEditBuffer
/// says.
@c(TEKey)
public func teKey(_ character: Int16, _ handle: TEHandle?) {
    guard let found = edit(handle) else { return }
    found.buffer.key(UInt8(truncatingIfNeeded: character), layout: found.layout, destination: found.destination,
                     lineHeight: found.lineHeight, alignment: found.alignment)
    changed(found)
}

// MARK: The private scrap

nonisolated(unsafe) private var scrap: Handle?
/// The styles of the text last cut or copied from a styled record, from
/// its start.
nonisolated(unsafe) private var scrapStyles: [TextEditStyleRun]?

/// 'TEXT', the flavor monostyled text goes to the clipboard as.
private let textFlavor: UInt32 = 0x5445_5854
/// teScrapSizeErr: more text than a record holds.
private let scrapTooBig: Int16 = -501

private func scrapHandle() -> Handle? {
    if scrap == nil { scrap = NewHandle(0) }
    return scrap
}

private func setScrap(_ bytes: [UInt8]) {
    scrapStyles = nil
    guard let handle = scrapHandle() else { return }
    SetHandleSize(handle, bytes.count)
    if let start = handle.pointee, !bytes.isEmpty {
        bytes.withUnsafeBytes { UnsafeMutableRawPointer(start).copyMemory(from: $0.baseAddress!, byteCount: bytes.count) }
    }
}

private func scrapBytes() -> [UInt8] {
    guard let handle = scrap, let start = handle.pointee else { return [] }
    return Array(UnsafeRawBufferPointer(start: UnsafeRawPointer(start), count: GetHandleSize(handle)))
}

/// The private scrap's text, for the Dialog Manager's editing calls.
func textEditScrapText() -> [UInt8] { scrapBytes() }

/// Replaces the private scrap with monostyled text, for the same calls.
func setTextEditScrapText(_ bytes: [UInt8]) { setScrap(bytes) }

/// TECopy: the selection into the private scrap; an insertion point
/// empties it.
@c(TECopy)
public func teCopy(_ handle: TEHandle?) {
    guard let found = edit(handle) else { return }
    setScrap(found.buffer.selectedText)
    scrapStyles = selectionRuns(found)
}

@c(TECut)
public func teCut(_ handle: TEHandle?) {
    guard let found = edit(handle) else { return }
    setScrap(found.buffer.selectedText)
    scrapStyles = selectionRuns(found)
    guard !found.buffer.selection.isEmpty else { return }
    found.buffer.deleteSelection()
    changed(found)
}

/// TEPaste: the private scrap in place of the selection; an empty scrap
/// deletes the selection.
@c(TEPaste)
public func tePaste(_ handle: TEHandle?) {
    guard let found = edit(handle), found.buffer.replaceSelection(with: scrapBytes()) else { return }
    changed(found)
}

/// TEToScrap: the private scrap put on the clipboard's scrap as 'TEXT';
/// the program clears the clipboard first.
@c(TEToScrap)
public func teToScrap() -> Int16 {
    var clipboard: ScrapRef?
    _ = getCurrentScrap(&clipboard)
    let bytes = scrapBytes()
    return Int16(truncatingIfNeeded: bytes.withUnsafeBytes {
        putScrapFlavor(clipboard, textFlavor, 0, bytes.count, $0.baseAddress)
    })
}

/// TEFromScrap: the clipboard's 'TEXT' copied into the private scrap.
@c(TEFromScrap)
public func teFromScrap() -> Int16 {
    var clipboard: ScrapRef?
    _ = getCurrentScrap(&clipboard)
    var size = 0
    let sized = getScrapFlavorSize(clipboard, textFlavor, &size)
    guard sized == 0 else { return Int16(truncatingIfNeeded: sized) }
    guard size <= TextEditBuffer.maximumLength else { return scrapTooBig }
    var bytes = [UInt8](repeating: 0, count: size)
    let got = getScrapFlavorData(clipboard, textFlavor, &size, &bytes)
    guard got == 0 else { return Int16(truncatingIfNeeded: got) }
    setScrap(Array(bytes.prefix(size)))
    return noError
}

@c(TEScrapHandle)
public func teScrapHandle() -> Handle? { scrapHandle() }

@c(TEGetScrapHandle)
public func teGetScrapHandle() -> Handle? { scrapHandle() }

@c(TESetScrapHandle)
public func teSetScrapHandle(_ handle: Handle?) { scrap = handle }

@c(TEGetScrapLength)
public func teGetScrapLength() -> Int { scrap.map { GetHandleSize($0) } ?? 0 }

@c(TESetScrapLength)
public func teSetScrapLength(_ length: Int) {
    guard let handle = scrapHandle() else { return }
    SetHandleSize(handle, max(length, 0))
}

// MARK: Clicks, activity and time

/// TEClick: a click followed until the button comes up, selecting as
/// TextEditClick says; the click-loop procedure runs while it lasts.
@c(TEClick)
public func teClick(_ location: HIToolboxHeaders.Point, _ extend: UInt8, _ handle: TEHandle?) {
    guard let found = edit(handle) else { return }
    let record = found.record
    let at = found.layout.offset(at: point(location), in: found.destination, lineHeight: found.lineHeight,
                                 alignment: found.alignment)
    let now = ClassicEventSource.ticks
    let double = extend == 0 && TextEditClick.isDoubleClick(
        at: at, time: now, lastOffset: Int(record.pointee.clickLoc),
        lastTime: UInt32(truncatingIfNeeded: record.pointee.clickTime), interval: getDoubleClickTime())
    let click = TextEditClick(at: at, extend: extend != 0, double: double, buffer: &found.buffer)
    store(found)
    draw(found)
    var last = at
    while stillDown() != 0 {
        if let loop = record.pointee.clickLoop, !loop(record) { break }
        var mouse = HIToolboxHeaders.Point()
        getMouse(&mouse)
        let over = found.layout.offset(at: point(mouse), in: found.destination, lineHeight: found.lineHeight,
                                       alignment: found.alignment)
        guard over != last else { continue }
        last = over
        click.move(to: over, buffer: &found.buffer)
        store(found)
        draw(found)
    }
    record.pointee.clickTime = Int(bitPattern: UInt(now))
    record.pointee.clickLoc = Int16(at)
    record.pointee.caretTime = Int(bitPattern: UInt(ClassicEventSource.ticks))
}

/// TEActivate: the selection shown, or a caret at the insertion point.
@c(TEActivate)
public func teActivate(_ handle: TEHandle?) {
    guard let found = edit(handle), !found.isActive else { return }
    found.record.pointee.active = 1
    draw(found)
}

@c(TEDeactivate)
public func teDeactivate(_ handle: TEHandle?) {
    guard let found = edit(handle), found.isActive else { return }
    found.record.pointee.active = 0
    found.record.pointee.caretState = 0
    draw(found)
}

/// TEIdle: an active record's caret blinks, no faster than the caret time.
@c(TEIdle)
public func teIdle(_ handle: TEHandle?) {
    guard let found = edit(handle), found.isActive, found.buffer.selection.isEmpty,
          found.record.pointee.inPort != nil else { return }
    let record = found.record
    let now = ClassicEventSource.ticks
    guard now &- UInt32(truncatingIfNeeded: record.pointee.caretTime) >= getCaretTime() else { return }
    inFont(record, style: found.styles?.style(at: 0)) {
        var view = record.pointee.viewRect
        let clip = NewRgn()
        GetClip(clip)
        ClipRect(&view)
        var caret = caretRect(found)
        InvertRect(&caret)
        SetClip(clip)
        DisposeRgn(clip)
    }
    record.pointee.caretState = record.pointee.caretState == 0 ? 0xFF : 0
    record.pointee.caretTime = Int(bitPattern: UInt(now))
}

/// TEUpdate: the text in the part of the view a rectangle covers.
@c(TEUpdate)
public func teUpdate(_ update: UnsafePointer<HIToolboxHeaders.Rect>?, _ handle: TEHandle?) {
    guard let found = edit(handle) else { return }
    draw(found, in: update?.pointee)
}

/// TETextBox: text drawn once in a rectangle of the current port, broken
/// into lines and aligned, the rectangle erased first.
@c(TETextBox)
public func teTextBox(_ text: UnsafeRawPointer?, _ length: Int, _ box: UnsafePointer<HIToolboxHeaders.Rect>?, _ just: Int16) {
    guard let box, let made = teNew(box, box) else { return }
    teSetText(text, length, made)
    if let found = edit(made) {
        found.record.pointee.just = just
        store(found)
        draw(found)
    }
    teDispose(made)
}

// MARK: Scrolling

/// TEScroll: the destination moved by a distance, and the text drawn again.
@c(TEScroll)
public func teScroll(_ dh: Int16, _ dv: Int16, _ handle: TEHandle?) {
    guard let found = edit(handle), dh != 0 || dv != 0 else { return }
    OffsetRect(&found.record.pointee.destRect, dh, dv)
    store(found)
    draw(found)
}

/// TEPinScroll: as TEScroll, but not past the last line or before the first.
@c(TEPinScroll)
public func tePinScroll(_ dh: Int16, _ dv: Int16, _ handle: TEHandle?) {
    guard let found = edit(handle) else { return }
    let view = found.record.pointee.viewRect, destination = found.record.pointee.destRect
    let least = min(Int(view.bottom) - found.layout.height(lineHeight: found.lineHeight), Int(view.top))
    let top = min(max(Int(destination.top) + Int(dv), least), Int(view.top))
    let leastLeft = min(Int(view.right) - (Int(destination.right) - Int(destination.left)), Int(view.left))
    let left = min(max(Int(destination.left) + Int(dh), leastLeft), Int(view.left))
    teScroll(Int16(clamping: left - Int(destination.left)), Int16(clamping: top - Int(destination.top)), handle)
}

/// Scrolls the selection's start into the view, for a record that scrolls
/// itself.
private func selectionIntoView(_ found: EditModel) {
    guard found.automaticScrolling else { return }
    let record = found.record
    let placed = found.layout.place(of: found.buffer.selectionStart, in: found.destination, lineHeight: found.lineHeight,
                                    alignment: found.alignment)
    let place = placed.point
    let view = record.pointee.viewRect
    let bottom = Int(place.v) + found.height(ofLine: placed.line)
    var dv = 0, dh = 0
    if place.v < view.top { dv = Int(view.top) - Int(place.v) } else if bottom > Int(view.bottom) { dv = Int(view.bottom) - bottom }
    if place.h < view.left { dh = Int(view.left) - Int(place.h) } else if place.h > view.right { dh = Int(view.right) - Int(place.h) }
    guard dv != 0 || dh != 0 else { return }
    OffsetRect(&record.pointee.destRect, Int16(clamping: dh), Int16(clamping: dv))
    store(found)
}

@c(TESelView)
public func teSelView(_ handle: TEHandle?) {
    guard let found = edit(handle) else { return }
    let before = found.record.pointee.destRect
    selectionIntoView(found)
    if found.record.pointee.destRect.top != before.top || found.record.pointee.destRect.left != before.left { draw(found) }
}

@c(TEAutoView)
public func teAutoView(_ automatic: UInt8, _ handle: TEHandle?) { edit(handle)?.automaticScrolling = automatic != 0 }

/// TEFeatureFlag: a feature turned on (teBitSet), off (teBitClear) or
/// only asked about (teBitTest); the answer is what it was before.
/// teFAutoScroll is the record's own scrolling.
@c(TEFeatureFlag)
public func teFeatureFlag(_ feature: Int16, _ action: Int16, _ handle: TEHandle?) -> Int16 {
    guard let found = edit(handle), (0 ... 15).contains(feature) else { return 0 }
    let bit = UInt16(1) << UInt16(feature)
    let was = feature == 0 ? found.automaticScrolling : found.features & bit != 0
    if action == 0 || action == 1 {
        if feature == 0 { found.automaticScrolling = action == 1 }
        found.features = action == 1 ? found.features | bit : found.features & ~bit
    }
    return was ? 1 : 0
}

@c(TESetAlignment)
public func teSetAlignment(_ just: Int16, _ handle: TEHandle?) {
    guard let found = edit(handle) else { return }
    found.record.pointee.just = just
    store(found)
}

// MARK: Places

/// TEGetOffset: the offset nearest a point.
@c(TEGetOffset)
public func teGetOffset(_ location: HIToolboxHeaders.Point, _ handle: TEHandle?) -> Int16 {
    guard let found = edit(handle) else { return 0 }
    return Int16(found.layout.offset(at: point(location), in: found.destination, lineHeight: found.lineHeight,
                                     alignment: found.alignment))
}

/// TEGetPoint: the left of an offset's character, at the bottom of its line.
@c(TEGetPoint)
public func teGetPoint(_ offset: Int16, _ handle: TEHandle?) -> HIToolboxHeaders.Point {
    guard let found = edit(handle) else { return HIToolboxHeaders.Point() }
    let placed = found.layout.place(of: Int(offset), in: found.destination, lineHeight: found.lineHeight,
                                    alignment: found.alignment)
    var place = placed.point
    place.v = place.v &+ Int16(clamping: found.height(ofLine: placed.line))
    return point(place)
}

/// TEGetHeight: the height of the lines from one to another, counted from
/// 1; numbers out of range are brought into it.
@c(TEGetHeight)
public func teGetHeight(_ endLine: Int, _ startLine: Int, _ handle: TEHandle?) -> Int {
    guard let found = edit(handle) else { return 0 }
    let end = min(max(endLine, 1), found.layout.lineCount), start = max(startLine, 1)
    guard start <= end else { return 0 }
    return (start - 1 ..< end).reduce(0) { $0 + found.height(ofLine: $1) }
}

/// TEGetHiliteRgn: the region the selection's highlighting covers; empty
/// for an insertion point.
@c(TEGetHiliteRgn)
public func teGetHiliteRgn(_ region: RgnHandle?, _ handle: TEHandle?) -> Int16 {
    guard let region, let found = edit(handle) else { return parameterError }
    SetEmptyRgn(region)
    let piece = NewRgn()
    for box in found.layout.highlight(from: found.buffer.selectionStart, to: found.buffer.selectionEnd,
                                      in: found.destination, lineHeight: found.lineHeight, alignment: found.alignment) {
        var shown = rect(box)
        RectRgn(piece, &shown)
        UnionRgn(region, piece, region)
    }
    DisposeRgn(piece)
    return noError
}

// MARK: Hooks

/// TESetClickLoop: the procedure TEClick calls while the button is down.
@c(TESetClickLoop)
public func teSetClickLoop(_ loop: TEClickLoopUPP?, _ handle: TEHandle?) { edit(handle)?.record.pointee.clickLoop = loop }

/// TECustomHook: swaps a record's hook for the one the address holds,
/// leaving the old one there. The hooks are kept, not called.
@c(TECustomHook)
public func teCustomHook(_ which: Int16, _ address: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ handle: TEHandle?) {
    guard let found = edit(handle), let address else { return }
    let old = found.hooks[which]
    found.hooks[which] = address.pointee
    address.pointee = old
}

nonisolated(unsafe) private var doTextHook: TEDoTextUPP?
nonisolated(unsafe) private var findWordHook: TEFindWordUPP?
nonisolated(unsafe) private var recalcHook: TERecalcUPP?

@c(TEGetDoTextHook)
public func teGetDoTextHook() -> TEDoTextUPP? { doTextHook }

@c(TESetDoTextHook)
public func teSetDoTextHook(_ hook: TEDoTextUPP?) { doTextHook = hook }

@c(TEGetFindWordHook)
public func teGetFindWordHook() -> TEFindWordUPP? { findWordHook }

@c(TESetFindWordHook)
public func teSetFindWordHook(_ hook: TEFindWordUPP?) { findWordHook = hook }

@c(TEGetRecalcHook)
public func teGetRecalcHook() -> TERecalcUPP? { recalcHook }

@c(TESetRecalcHook)
public func teSetRecalcHook(_ hook: TERecalcUPP?) { recalcHook = hook }

// MARK: Procedure pointers

@c(NewTEClickLoopUPP)
public func newTEClickLoopUPP(_ routine: TEClickLoopProcPtr?) -> TEClickLoopUPP? { routine }

@c(DisposeTEClickLoopUPP)
public func disposeTEClickLoopUPP(_ procedure: TEClickLoopUPP?) {}

@c(InvokeTEClickLoopUPP)
public func invokeTEClickLoopUPP(_ record: TEPtr?, _ procedure: TEClickLoopUPP?) -> UInt8 {
    procedure?(record) == false ? 0 : 1
}
// MARK: Styled records

/// The style record's runs, which Swift leaves out of the imported
/// TEStyleRec for their size, follow nullStyle.
private let styleRunsOffset = MemoryLayout<TEStyleRec>.offset(of: \TEStyleRec.nullStyle)! + MemoryLayout<NullStHandle?>.size
/// A style scrap's elements follow its count.
private let scrapElementsOffset = MemoryLayout<Int16>.size
/// doAll.
private let allStyle: Int16 = 15

private func textStyle(_ style: TextEditStyle) -> HIToolboxHeaders.TextStyle {
    HIToolboxHeaders.TextStyle(tsFont: style.font, tsFace: style.face, tsSize: style.size,
              tsColor: HIToolboxHeaders.RGBColor(red: style.red, green: style.green, blue: style.blue))
}

private func editStyle(_ style: HIToolboxHeaders.TextStyle) -> TextEditStyle {
    TextEditStyle(font: style.tsFont, face: style.tsFace, size: style.tsSize,
                  red: style.tsColor.red, green: style.tsColor.green, blue: style.tsColor.blue)
}

private func newHandle(_ size: Int) -> Handle? {
    guard let made = NewHandle(max(size, 1)) else { return nil }
    if let start = made.pointee { UnsafeMutableRawPointer(start).initializeMemory(as: UInt8.self, repeating: 0, count: max(size, 1)) }
    return made
}

private func resized(_ handle: inout Handle?, to size: Int) -> UnsafeMutableRawPointer? {
    if handle == nil { handle = newHandle(size) } else if let handle { SetHandleSize(handle, max(size, 1)) }
    return handle?.pointee.map { UnsafeMutableRawPointer($0) }
}

/// A style scrap: the runs' count, then each run's start, line height,
/// ascent and style.
private func makeStyleScrap(_ runs: [TextEditStyleRun], _ record: UnsafeMutablePointer<TERec>) -> Handle? {
    let stride = MemoryLayout<ScrpSTElement>.stride
    guard let made = newHandle(scrapElementsOffset + runs.count * stride), let start = made.pointee else { return nil }
    let base = UnsafeMutableRawPointer(start)
    base.storeBytes(of: Int16(runs.count), as: Int16.self)
    for (index, run) in runs.enumerated() {
        let measured = metrics(run.style, record)
        let element = ScrpSTElement(scrpStartChar: Int32(run.start), scrpHeight: Int16(measured.height),
                                    scrpAscent: Int16(measured.ascent), scrpFont: run.style.font, scrpFace: run.style.face,
                                    scrpSize: run.style.size,
                                    scrpColor: HIToolboxHeaders.RGBColor(red: run.style.red, green: run.style.green,
                                                                         blue: run.style.blue))
        (base + scrapElementsOffset + index * stride).storeBytes(of: element, as: ScrpSTElement.self)
    }
    return made
}

/// The runs a style scrap holds, as many as its size has room for.
private func styleScrapRuns(_ scrap: OpaquePointer?) -> [TextEditStyleRun]? {
    guard let scrap else { return nil }
    let handle = Handle(scrap)
    guard let start = handle.pointee else { return nil }
    let base = UnsafeRawPointer(start)
    let stride = MemoryLayout<ScrpSTElement>.stride
    let room = (GetHandleSize(handle) - scrapElementsOffset) / stride
    let count = min(Int(base.load(as: Int16.self)), max(room, 0))
    guard count > 0 else { return nil }
    return (0 ..< count).map { index in
        let element = (base + scrapElementsOffset + index * stride).loadUnaligned(as: ScrpSTElement.self)
        return TextEditStyleRun(start: Int(element.scrpStartChar),
                                style: TextEditStyle(font: element.scrpFont, face: element.scrpFace, size: element.scrpSize,
                                                     red: element.scrpColor.red, green: element.scrpColor.green,
                                                     blue: element.scrpColor.blue))
    }
}

/// The runs the selection covers, from its start; the insertion point's
/// style for an empty selection; nil for a monostyled record.
private func selectionRuns(_ found: EditModel) -> [TextEditStyleRun]? {
    guard let runs = found.styles else { return nil }
    let start = found.buffer.selectionStart, end = found.buffer.selectionEnd
    guard end > start else {
        return [TextEditStyleRun(start: 0, style: found.nullStyle ?? runs.style(before: start))]
    }
    return runs.indices(from: start, to: end).map { TextEditStyleRun(start: max(runs.runs[$0].start - start, 0), style: runs.runs[$0].style) }
}

/// Writes a styled record's runs out to its TEStyleRec: the run table
/// with its closing entry, the style table with each style's count, line
/// height and ascent, the line height table, and the null style's scrap.
private func writeStyleRecord(_ found: EditModel) {
    guard let runs = found.styles else { return }
    let record = found.record
    var table: [TextEditStyle] = [], counts: [Int] = []
    var indices: [Int] = []
    for run in runs.runs {
        if let at = table.firstIndex(of: run.style) { counts[at] += 1; indices.append(at) }
        else { table.append(run.style); counts.append(1); indices.append(table.count - 1) }
    }
    var styleRecord = found.styleRecord
    let runStride = MemoryLayout<StyleRun>.stride
    guard let base = resized(&styleRecord, to: styleRunsOffset + (runs.runs.count + 1) * runStride) else { return }
    found.styleRecord = styleRecord
    let style = base.assumingMemoryBound(to: TEStyleRec.self)
    style.pointee.nRuns = Int16(runs.runs.count)
    style.pointee.nStyles = Int16(table.count)
    for (index, run) in runs.runs.enumerated() {
        (base + styleRunsOffset + index * runStride).storeBytes(of: StyleRun(startChar: Int16(run.start), styleIndex: Int16(indices[index])),
                                                               as: StyleRun.self)
    }
    (base + styleRunsOffset + runs.runs.count * runStride)
        .storeBytes(of: StyleRun(startChar: Int16(clamping: found.buffer.text.count + 1), styleIndex: 0), as: StyleRun.self)

    var tableHandle = style.pointee.styleTab.map { Handle(OpaquePointer($0)) }
    let elementStride = MemoryLayout<STElement>.stride
    if let elements = resized(&tableHandle, to: table.count * elementStride) {
        for (index, entry) in table.enumerated() {
            let measured = metrics(entry, record)
            let element = STElement(stCount: Int16(counts[index]), stHeight: Int16(measured.height), stAscent: Int16(measured.ascent),
                                    stFont: entry.font, stFace: entry.face, stSize: entry.size,
                                    stColor: HIToolboxHeaders.RGBColor(red: entry.red, green: entry.green, blue: entry.blue))
            (elements + index * elementStride).storeBytes(of: element, as: STElement.self)
        }
    }
    style.pointee.styleTab = tableHandle.map { STHandle(OpaquePointer($0)) }

    var heightsHandle = style.pointee.lhTab.map { Handle(OpaquePointer($0)) }
    let lines = found.layout.lineCount + 1
    let heightStride = MemoryLayout<LHElement>.stride
    if let heights = resized(&heightsHandle, to: lines * heightStride) {
        for line in 0 ..< lines {
            let element = LHElement(lhHeight: Int16(clamping: found.height(ofLine: line)), lhAscent: Int16(clamping: found.ascent(ofLine: line)))
            (heights + line * heightStride).storeBytes(of: element, as: LHElement.self)
        }
    }
    style.pointee.lhTab = heightsHandle.map { LHHandle(OpaquePointer($0)) }

    if style.pointee.nullStyle == nil, let null = newHandle(MemoryLayout<NullStRec>.size) {
        style.pointee.nullStyle = NullStHandle(OpaquePointer(null))
    }
    if let null = style.pointee.nullStyle?.pointee {
        let nullStyle = found.nullStyle ?? runs.style(before: found.buffer.selectionStart)
        if let old = null.pointee.nullScrap { DisposeHandle(Handle(OpaquePointer(old))) }
        null.pointee.nullScrap = makeStyleScrap([TextEditStyleRun(start: 0, style: nullStyle)], record)
            .map { StScrpHandle(OpaquePointer($0)) }
    }
    // The record's txFont and txFace hold the style record's handle.
    if let styleRecord {
        let address = UInt(bitPattern: UnsafeRawPointer(styleRecord))
        let field = UnsafeMutableRawPointer(record) + MemoryLayout<TERec>.offset(of: \TERec.txFont)!
        withUnsafeBytes(of: address) { field.copyMemory(from: $0.baseAddress!, byteCount: MemoryLayout<UInt>.size) }
    }
    record.pointee.txSize = -1
}

private func disposeStyleRecord(_ handle: Handle) {
    if let style = handle.pointee.map({ UnsafeMutableRawPointer($0).assumingMemoryBound(to: TEStyleRec.self) }) {
        if let table = style.pointee.styleTab { DisposeHandle(Handle(OpaquePointer(table))) }
        if let heights = style.pointee.lhTab { DisposeHandle(Handle(OpaquePointer(heights))) }
        if let null = style.pointee.nullStyle {
            if let scrap = null.pointee?.pointee.nullScrap { DisposeHandle(Handle(OpaquePointer(scrap))) }
            DisposeHandle(Handle(OpaquePointer(null)))
        }
    }
    DisposeHandle(handle)
}

/// Reads a style record's runs: its run table and style table.
private func readStyleRecord(_ handle: Handle, length: Int) -> TextEditStyleRuns? {
    guard let start = handle.pointee else { return nil }
    let base = UnsafeMutableRawPointer(start)
    let style = base.assumingMemoryBound(to: TEStyleRec.self)
    let runStride = MemoryLayout<StyleRun>.stride, elementStride = MemoryLayout<STElement>.stride
    let runCount = min(Int(style.pointee.nRuns), max((GetHandleSize(handle) - styleRunsOffset) / runStride, 0))
    guard runCount > 0, let table = style.pointee.styleTab, let elements = table.pointee else { return nil }
    let styleCount = GetHandleSize(Handle(OpaquePointer(table))) / elementStride
    let runs: [TextEditStyleRun] = (0 ..< runCount).compactMap { index in
        let run = (base + styleRunsOffset + index * runStride).loadUnaligned(as: StyleRun.self)
        guard run.styleIndex >= 0, Int(run.styleIndex) < styleCount else { return nil }
        let element = (UnsafeRawPointer(elements) + Int(run.styleIndex) * elementStride).loadUnaligned(as: STElement.self)
        return TextEditStyleRun(start: Int(run.startChar),
                                style: TextEditStyle(font: element.stFont, face: element.stFace, size: element.stSize,
                                                     red: element.stColor.red, green: element.stColor.green, blue: element.stColor.blue))
    }
    return runs.isEmpty ? nil : TextEditStyleRuns(runs: runs, length: length)
}

/// TEStyleNew: a styled record in the current port, its text in the
/// port's font, face, size and color; each line is as high as its
/// highest run.
@c(TEStyleNew)
public func teStyleNew(_ destination: UnsafePointer<HIToolboxHeaders.Rect>?, _ view: UnsafePointer<HIToolboxHeaders.Rect>?) -> TEHandle? {
    guard let handle = teNew(destination, view), let found = edits[key(handle)] else { return nil }
    let record = found.record
    var color = HIToolboxHeaders.RGBColor()
    GetForeColor(&color)
    found.styles = TextEditStyleRuns(style: TextEditStyle(font: record.pointee.txFont, face: record.pointee.txFace,
                                                          size: record.pointee.txSize, red: color.red, green: color.green,
                                                          blue: color.blue))
    record.pointee.lineHeight = -1
    record.pointee.fontAscent = -1
    store(found)
    return handle
}

/// TEGetStyleHandle: a styled record's TEStyleRec.
@c(TEGetStyleHandle)
public func teGetStyleHandle(_ handle: TEHandle?) -> TEStyleHandle? {
    guard let found = edit(handle), found.styles != nil else { return nil }
    return found.styleRecord.map { TEStyleHandle(OpaquePointer($0)) }
}

/// TESetStyleHandle: a styled record takes another TEStyleRec, and the
/// runs it holds.
@c(TESetStyleHandle)
public func teSetStyleHandle(_ style: TEStyleHandle?, _ handle: TEHandle?) {
    guard let style, let found = edit(handle), found.styles != nil else { return }
    let given = Handle(OpaquePointer(style))
    if let runs = readStyleRecord(given, length: found.buffer.text.count) { found.styles = runs }
    found.styleRecord = given
    store(found)
}

/// TEGetStyle: the style at an offset, with its line height and ascent.
@c(TEGetStyle)
public func teGetStyle(_ offset: Int16, _ output: UnsafeMutablePointer<HIToolboxHeaders.TextStyle>?, _ lineHeight: UnsafeMutablePointer<Int16>?,
                       _ fontAscent: UnsafeMutablePointer<Int16>?, _ handle: TEHandle?) {
    guard let found = edit(handle) else { return }
    let style = found.style(at: Int(offset))
    var shown = textStyle(style)
    if found.styles == nil {
        var color = HIToolboxHeaders.RGBColor()
        GetForeColor(&color)
        shown.tsColor = color
    }
    output?.pointee = shown
    let measured = metrics(style, found.record)
    lineHeight?.pointee = found.styles == nil ? Int16(found.lineHeight) : Int16(measured.height)
    fontAscent?.pointee = found.styles == nil ? Int16(found.ascent(ofLine: 0)) : Int16(measured.ascent)
}

/// TESetStyle: the selection given what a mode takes from a style; for an
/// insertion point, the style the next text typed takes. Drawn again if
/// asked.
@c(TESetStyle)
public func teSetStyle(_ mode: Int16, _ style: UnsafePointer<HIToolboxHeaders.TextStyle>?, _ redraw: UInt8, _ handle: TEHandle?) {
    guard let style, let found = edit(handle), var runs = found.styles else { return }
    let given = editStyle(style.pointee), which = TextEditStyleMode(rawValue: mode)
    let start = found.buffer.selectionStart, end = found.buffer.selectionEnd
    guard end > start else {
        let null = found.nullStyle ?? runs.style(before: start)
        let removing = which.contains(.toggle) && null.face & given.face == given.face
        found.nullStyle = null.applying(given, mode: which, removingFace: removing)
        store(found)
        return
    }
    runs.set(given, mode: which, from: start, to: end, length: found.buffer.text.count)
    found.styles = runs
    store(found)
    if redraw != 0 { draw(found) }
}

/// TEReplaceStyle: in the selection, the runs with all of an old style
/// the mode asks about take a new one.
@c(TEReplaceStyle)
public func teReplaceStyle(_ mode: Int16, _ old: UnsafePointer<HIToolboxHeaders.TextStyle>?, _ new: UnsafePointer<HIToolboxHeaders.TextStyle>?, _ redraw: UInt8,
                           _ handle: TEHandle?) {
    guard let old, let new, let found = edit(handle), var runs = found.styles else { return }
    let start = found.buffer.selectionStart, end = found.buffer.selectionEnd
    guard end > start else { return }
    runs.replace(editStyle(old.pointee), with: editStyle(new.pointee), mode: TextEditStyleMode(rawValue: mode),
                 from: start, to: end, length: found.buffer.text.count)
    found.styles = runs
    store(found)
    if redraw != 0 { draw(found) }
}

/// TEContinuousStyle: which of the attributes asked about are the same all
/// through the selection, and their values; true if all of them are.
@c(TEContinuousStyle)
public func teContinuousStyle(_ mode: UnsafeMutablePointer<Int16>?, _ style: UnsafeMutablePointer<HIToolboxHeaders.TextStyle>?,
                              _ handle: TEHandle?) -> UInt8 {
    guard let mode, let style, let found = edit(handle) else { return 0 }
    let asked = TextEditStyleMode(rawValue: mode.pointee).intersection(.all)
    let start = found.buffer.selectionStart, end = found.buffer.selectionEnd
    let runs = found.styles ?? TextEditStyleRuns(style: plainStyle(found.record))
    let first = end > start ? runs.style(at: start) : (found.nullStyle ?? runs.style(before: start))
    let result = runs.continuous(asked, from: start, to: end, first: first)
    mode.pointee = result.mode.rawValue
    var shown = style.pointee
    if result.mode.contains(.font) { shown.tsFont = result.style.font }
    if result.mode.contains(.face) { shown.tsFace = result.style.face }
    if result.mode.contains(.size) { shown.tsSize = result.style.size }
    if result.mode.contains(.color) { shown.tsColor = textStyle(result.style).tsColor }
    style.pointee = shown
    return result.mode == asked ? 1 : 0
}

/// TENumStyles: how many runs a range covers.
@c(TENumStyles)
public func teNumStyles(_ start: Int, _ end: Int, _ handle: TEHandle?) -> Int {
    guard let found = edit(handle) else { return 0 }
    guard let runs = found.styles else { return 1 }
    return runs.count(from: max(start, 0), to: min(end, found.buffer.text.count))
}

/// TEGetStyleScrapHandle: a new style scrap of the selection's styles.
@c(TEGetStyleScrapHandle)
public func teGetStyleScrapHandle(_ handle: TEHandle?) -> StScrpHandle? {
    guard let found = edit(handle), let runs = selectionRuns(found) else { return nil }
    return makeStyleScrap(runs, found.record).map { StScrpHandle(OpaquePointer($0)) }
}

/// TEUseStyleScrap: a style scrap's runs given to a range, from its start.
@c(TEUseStyleScrap)
public func teUseStyleScrap(_ start: Int, _ end: Int, _ scrap: StScrpHandle?, _ redraw: UInt8, _ handle: TEHandle?) {
    guard let found = edit(handle), var runs = found.styles, let given = styleScrapRuns(OpaquePointer(scrap)) else { return }
    let length = found.buffer.text.count
    let from = max(start, 0), to = min(end, length)
    guard to > from else { return }
    for (index, run) in given.enumerated() {
        let runStart = from + max(run.start, 0)
        let runEnd = index + 1 < given.count ? from + given[index + 1].start : to
        runs.set(run.style, mode: .all, from: runStart, to: min(runEnd, to), length: length)
    }
    found.styles = runs
    store(found)
    if redraw != 0 { draw(found) }
}

/// TEStyleInsert: text before the selection, in a style scrap's runs.
@c(TEStyleInsert)
public func teStyleInsert(_ text: UnsafeRawPointer?, _ length: Int, _ scrap: StScrpHandle?, _ handle: TEHandle?) {
    guard let found = edit(handle), let text, length > 0 else { return }
    found.pendingStyles = styleScrapRuns(OpaquePointer(scrap))
    guard found.buffer.insertBeforeSelection(Array(UnsafeRawBufferPointer(start: text, count: length))) else {
        found.pendingStyles = nil
        return
    }
    changed(found)
}

/// TEStylePaste: the private scrap in place of the selection, in the
/// styles it was cut or copied with.
@c(TEStylePaste)
public func teStylePaste(_ handle: TEHandle?) {
    guard let found = edit(handle) else { return }
    found.pendingStyles = scrapStyles
    guard found.buffer.replaceSelection(with: scrapBytes()) else {
        found.pendingStyles = nil
        return
    }
    changed(found)
}
#endif
