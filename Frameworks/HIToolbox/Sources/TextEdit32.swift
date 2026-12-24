// TextEdit for the 32-bit HIToolbox off Apple platforms: monostyled edit
// records. A record is a TERec behind a Memory Manager handle, its text in
// another handle, and programs read and write both, so each call takes
// the text and selection from the record and writes them back after.
// GraphiteText's TextEditLayout and TextEditBuffer break the lines, place
// and hit-test the characters, and decide what keys and clicks do. Text is
// drawn with QuickDraw in the record's port, in its font, face and size.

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

    init(handle: TEHandle) { self.handle = handle }

    var record: UnsafeMutablePointer<TERec> { handle.pointee! }

    var destination: GraphiteCore.Rect { rect(record.pointee.destRect) }

    var view: GraphiteCore.Rect { rect(record.pointee.viewRect) }

    var lineHeight: Int { record.pointee.lineHeight > 0 ? Int(record.pointee.lineHeight) : 12 }

    var alignment: TextEditAlignment { TextEditAlignment(rawValue: record.pointee.just) ?? .flushDefault }

    var isActive: Bool { record.pointee.active != 0 }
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

/// Runs work in the record's port with the record's font, face and size,
/// putting the port's own back after.
private func inFont<T>(_ record: UnsafeMutablePointer<TERec>, _ work: () -> T) -> T {
    var saved: GrafPtr?
    GetPort(&saved)
    if let port = record.pointee.inPort { SetPort(port) }
    var current: GrafPtr?
    GetPort(&current)
    let font = GetPortTextFont(current), face = GetPortTextFace(current), size = GetPortTextSize(current)
    TextFont(record.pointee.txFont)
    TextFace(StyleParameter(record.pointee.txFace))
    TextSize(record.pointee.txSize)
    let result = work()
    TextFont(font)
    TextFace(face)
    TextSize(size)
    SetPort(saved)
    return result
}

/// Each character's width in the current port's font.
private func measuredAdvances() -> [Int] { (0 ..< 256).map { Int(CharWidth(Int16($0))) } }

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
    found.buffer.setText(recordText(record))
    found.buffer.select(Int(record.pointee.selStart), Int(record.pointee.selEnd))
    found.layout = makeLayout(found)
    return found
}

private func makeLayout(_ found: EditModel) -> TextEditLayout {
    let record = found.record
    let advances = inFont(record, measuredAdvances)
    let width = Int(record.pointee.destRect.right) - Int(record.pointee.destRect.left)
    return TextEditLayout(text: found.buffer.text, width: width, wraps: record.pointee.crOnly >= 0) { advances[Int($0)] }
}

/// Writes the text and selection into the record, breaks the lines again,
/// and sets the selection's rectangle and point.
private func store(_ found: EditModel) {
    let record = found.record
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
    found.layout = makeLayout(found)
    let starts = found.layout.starts
    record.pointee.nLines = Int16(found.layout.lineCount)
    let slots = (UnsafeMutableRawPointer(record) + lineStartsOffset).assumingMemoryBound(to: Int16.self)
    for (index, start) in starts.prefix(lineStartsCount).enumerated() { slots[index] = Int16(start) }
    let first = found.layout.place(of: found.buffer.selectionStart, in: found.destination, lineHeight: found.lineHeight,
                                   alignment: found.alignment)
    record.pointee.selPoint = point(first.point)
    var box = GraphiteCore.Rect(top: first.point.v, left: first.point.h,
                                bottom: first.point.v &+ Int16(clamping: found.lineHeight), right: first.point.h)
    if found.buffer.selectionEnd > found.buffer.selectionStart {
        let last = found.layout.place(of: found.buffer.selectionEnd, in: found.destination, lineHeight: found.lineHeight,
                                      alignment: found.alignment)
        box.right = last.line == first.line ? last.point.h : record.pointee.viewRect.right
        box.bottom = last.point.v &+ Int16(clamping: found.lineHeight)
    }
    record.pointee.selRect = rect(box)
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
/// character, a line high.
private func caretRect(_ found: EditModel) -> HIToolboxHeaders.Rect {
    let place = found.layout.place(of: found.buffer.selectionStart, in: found.destination, lineHeight: found.lineHeight,
                                   alignment: found.alignment).point
    return HIToolboxHeaders.Rect(top: place.v, left: place.h &- 1, bottom: place.v &+ Int16(clamping: found.lineHeight),
                                 right: place.h)
}

/// Draws the text in the view, or the part of it in a rectangle; an active
/// record's selection is inverted, and its insertion point shows a caret.
private func draw(_ found: EditModel, in update: HIToolboxHeaders.Rect? = nil) {
    let record = found.record
    guard record.pointee.inPort != nil else { return }
    inFont(record) {
        var area = update.map { intersection($0, record.pointee.viewRect) } ?? record.pointee.viewRect
        let clip = NewRgn()
        GetClip(clip)
        ClipRect(&area)
        EraseRect(&area)
        let ascent = record.pointee.fontAscent > 0 ? record.pointee.fontAscent : 9
        let text = found.buffer.text
        for line in 0 ..< found.layout.lineCount {
            let top = Int(record.pointee.destRect.top) + line * found.lineHeight
            guard top < Int(area.bottom), top + found.lineHeight > Int(area.top) else { continue }
            let start = found.layout.start(ofLine: line), end = found.layout.end(ofLine: line, trimming: false)
            let left = found.layout.left(ofLine: line, in: found.destination, alignment: found.alignment)
            MoveTo(Int16(clamping: left), Int16(clamping: top) &+ ascent)
            if end > start { text.withUnsafeBytes { DrawText($0.baseAddress, Int16(start), Int16(end - start)) } }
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
    edits[key(handle)] = found
    store(found)
    return handle
}

/// TEDispose: the record and its text.
@c(TEDispose)
public func teDispose(_ handle: TEHandle?) {
    guard let handle, let found = edits.removeValue(forKey: key(handle)) else { return }
    if let text = found.record.pointee.hText { DisposeHandle(text) }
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

/// 'TEXT', the flavor monostyled text goes to the clipboard as.
private let textFlavor: UInt32 = 0x5445_5854
/// teScrapSizeErr: more text than a record holds.
private let scrapTooBig: Int16 = -501

private func scrapHandle() -> Handle? {
    if scrap == nil { scrap = NewHandle(0) }
    return scrap
}

private func setScrap(_ bytes: [UInt8]) {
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

/// TECopy: the selection into the private scrap; an insertion point
/// empties it.
@c(TECopy)
public func teCopy(_ handle: TEHandle?) {
    guard let found = edit(handle) else { return }
    setScrap(found.buffer.selectedText)
}

@c(TECut)
public func teCut(_ handle: TEHandle?) {
    guard let found = edit(handle) else { return }
    setScrap(found.buffer.selectedText)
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
    inFont(record) {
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
    let place = found.layout.place(of: found.buffer.selectionStart, in: found.destination, lineHeight: found.lineHeight,
                                   alignment: found.alignment).point
    let view = record.pointee.viewRect
    let bottom = Int(place.v) + found.lineHeight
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
    var place = found.layout.place(of: Int(offset), in: found.destination, lineHeight: found.lineHeight,
                                   alignment: found.alignment).point
    place.v = place.v &+ Int16(clamping: found.lineHeight)
    return point(place)
}

/// TEGetHeight: the height of the lines from one to another, counted from
/// 1; numbers out of range are brought into it.
@c(TEGetHeight)
public func teGetHeight(_ endLine: Int, _ startLine: Int, _ handle: TEHandle?) -> Int {
    guard let found = edit(handle) else { return 0 }
    let end = min(max(endLine, 1), found.layout.lineCount), start = max(startLine, 1)
    return start > end ? 0 : (end - start + 1) * found.lineHeight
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
#endif
