// The Multilingual Text Engine for the 32-bit HIToolbox off Apple
// platforms. A text object is GraphiteText's TXNObject document (its UTF-16
// text, style runs, selection and undo history) shown in a window or port:
// its lines are broken by TextEditLayout over one Mac OS Roman byte per
// UTF-16 unit, so the layout's offsets are the document's, and each run is
// measured and drawn with QuickDraw in its font, face, size and color.
// Characters Mac OS Roman can't hold are drawn as question marks.

#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CoreFoundation
import GraphiteCore
import GraphiteText
import GraphiteViews
import HIToolboxPrivate
import HIToolboxHeaders

private typealias Document = GraphiteText.TXNObject

/// A file a text object's whole text is in.
private enum TextSource {
    case url(CFURL)
    case file(FSSpec, type: UInt32, encoding: UInt32)
}

/// A text object's state beside its document.
private final class TextFrame {
    let document: Document
    var window: WindowRef?
    var port: GrafPtr?
    var focused = false
    var layout = TextEditLayout(text: [], width: 0) { _ in 0 }
    var ascents: [Int] = []
    var defaultHeight = 12
    var defaultAscent = 9
    /// The kTXNJustificationTag value.
    var justification: UInt = 0
    var refCon: UInt = 0
    var selectionShown = true
    var visible = true
    var drawsSelectionInactive = false
    var autoScroll: UInt = 0
    var singleLevelUndo: UInt = 0
    var autoIndent: UInt = 0
    var noUserIO: UInt = 0
    var dragDisabled: UInt = 0
    var background: HIToolboxHeaders.RGBColor?
    var erases = true
    var caretOn = false
    var caretTime: UInt32 = 0
    var lastClick: (offset: Int, time: UInt32)?
    var scrollProc: TXNScrollInfoUPP?
    var scrollRefCon: SRefCon?
    var commandSupport: UInt32 = 0
    var spellChecks = false
    var eventTarget: OpaquePointer?
    /// The object that stands for the text to accessibility, made when first asked for; 0 until then.
    var accessibleObject: UInt = 0
    var fontDefaults: [TXNMacOSPreferredFontDescription] = []
    let frameID: UInt32
    /// The file the whole text last came from or was saved in, which reverting reads again.
    var source: TextSource?
    var actionNames: (procedure: UnsafeRawPointer?, data: UnsafeRawPointer?)
    var menuSetup: (procedure: UnsafeRawPointer?, data: UnsafeRawPointer?)
    /// The view the object is in, if one made it.
    var host: TextHost?
    var isHostDrawing = false

    init(document: Document, frameID: UInt32) {
        self.document = document
        self.frameID = frameID
    }
}

/// What a text object asks of the view it is in.
struct TextHost {
    /// Draws the view, with what is over and behind it.
    var redraw: () -> Void
    /// The part of the view that is seen now; nil for none.
    var seen: () -> GraphiteCore.Rect?
    /// The text has another size, or scrolled.
    var moved: () -> Void
}

nonisolated(unsafe) private var frames: [UInt: TextFrame] = [:]
nonisolated(unsafe) private var nextFrameID: UInt32 = 1
/// The style new objects take, from TXNInitTextension's first font.
nonisolated(unsafe) private var startingStyle = TextEditStyle(font: 0, size: 12)

private let noError: Int32 = 0
private let parameterError: Int32 = -50
private let noMatch: Int32 = -22008
private let runIndexOutOfBounds: Int32 = -22007
private let copyNotAllowedInEcho: Int32 = -22014
private let dataTypeNotAllowed: Int32 = -22015
private let operationNotAllowed: Int32 = -22020
private let disabledFunctionality: Int32 = -22019
private let fileNotFound: Int32 = -43
private let dragNotAccepted: Int16 = -1857
private let useCurrentSelection: UInt32 = 0xFFFF_FFFF
private let textData: UInt32 = 0x5445_5854
private let unicodeData: UInt32 = 0x7574_7874
private let shiftKey: UInt16 = 0x0200
private let commandKey: UInt16 = 0x0100

private func key(_ object: OpaquePointer) -> UInt { UInt(bitPattern: UnsafeRawPointer(object)) }

private func frame(_ object: HIToolboxHeaders.TXNObject?) -> TextFrame? { object.flatMap { frames[key($0)] } }

private func rect(_ r: HIToolboxHeaders.Rect) -> GraphiteCore.Rect {
    GraphiteCore.Rect(top: r.top, left: r.left, bottom: r.bottom, right: r.right)
}

private func rect(_ r: GraphiteCore.Rect) -> HIToolboxHeaders.Rect {
    HIToolboxHeaders.Rect(top: r.top, left: r.left, bottom: r.bottom, right: r.right)
}

private func point(_ p: HIToolboxHeaders.Point) -> GraphiteCore.Point { GraphiteCore.Point(v: p.v, h: p.h) }

private func point(_ p: GraphiteCore.Point) -> HIToolboxHeaders.Point { HIToolboxHeaders.Point(v: p.v, h: p.h) }

private func longRect(_ r: GraphiteText.TXNLongRect) -> HIToolboxHeaders.TXNLongRect {
    HIToolboxHeaders.TXNLongRect(top: r.top, left: r.left, bottom: r.bottom, right: r.right)
}

private func longRect(_ r: HIToolboxHeaders.TXNLongRect) -> GraphiteText.TXNLongRect {
    GraphiteText.TXNLongRect(top: r.top, left: r.left, bottom: r.bottom, right: r.right)
}

private func longRect(_ r: HIRect) -> GraphiteText.TXNLongRect {
    let left = Int32(clamping: Int(r.origin.x.rounded())), top = Int32(clamping: Int(r.origin.y.rounded()))
    return GraphiteText.TXNLongRect(top: top, left: left, bottom: top &+ Int32(clamping: Int(r.size.height.rounded())),
                                    right: left &+ Int32(clamping: Int(r.size.width.rounded())))
}

private func shortRect(_ r: GraphiteText.TXNLongRect) -> GraphiteCore.Rect {
    GraphiteCore.Rect(top: Int16(clamping: r.top), left: Int16(clamping: r.left), bottom: Int16(clamping: r.bottom),
                      right: Int16(clamping: r.right))
}

private func hiRect(top: Int, left: Int, bottom: Int, right: Int) -> HIRect {
    var out = HIRect()
    out.origin.x = .init(left)
    out.origin.y = .init(top)
    out.size.width = .init(right - left)
    out.size.height = .init(bottom - top)
    return out
}

// MARK: The port and the font

/// Runs work in the object's port, putting the current port back after.
private func inPort<T>(_ found: TextFrame, _ work: () -> T) -> T {
    var saved: GrafPtr?
    GetPort(&saved)
    if let port = found.port { SetPort(port) }
    defer { SetPort(saved) }
    return work()
}

private struct StyleMetrics {
    var advances: [Int]
    var height: Int
    var ascent: Int
}

nonisolated(unsafe) private var metricsCache: [TextEditStyle: StyleMetrics] = [:]

/// A style's character widths, line height and ascent, measured in the
/// current port with its font put back after.
private func metrics(_ style: TextEditStyle) -> StyleMetrics {
    let shape = TextEditStyle(font: style.font, face: style.face, size: style.size)
    if let found = metricsCache[shape] { return found }
    var current: GrafPtr?
    GetPort(&current)
    let font = GetPortTextFont(current), face = GetPortTextFace(current), size = GetPortTextSize(current)
    TextFont(shape.font)
    TextFace(StyleParameter(shape.face))
    TextSize(shape.size)
    var info = FontInfo(ascent: 9, descent: 2, widMax: 0, leading: 0)
    GetFontInfo(&info)
    let measured = StyleMetrics(advances: (0 ..< 256).map { Int(CharWidth(Int16($0))) },
                                height: Int(info.ascent) + Int(info.descent) + Int(info.leading), ascent: Int(info.ascent))
    TextFont(font)
    TextFace(face)
    TextSize(size)
    metricsCache[shape] = measured
    return measured
}

// MARK: Layout

private func alignment(_ found: TextFrame) -> TextEditAlignment {
    switch found.justification {
    case 1: .flushLeft
    case 2: .flushRight
    case 4: .center
    default: .flushDefault
    }
}

private func destination(_ found: TextFrame) -> GraphiteCore.Rect { shortRect(found.document.destination) }

private func lineHeight(_ found: TextFrame, _ line: Int) -> Int { found.layout.height(ofLine: line, lineHeight: found.defaultHeight) }

private func ascent(_ found: TextFrame, _ line: Int) -> Int {
    line >= 0 && line < found.ascents.count ? found.ascents[line] : found.defaultAscent
}

/// Breaks the lines again: each byte measured in its run's font, each
/// line as high as its highest run.
private func relayout(_ found: TextFrame) {
    let document = found.document
    let text = Document.romanBytes(document.displayUnits)
    let box = document.destination
    let width = document.wraps ? max(Int(box.right) - Int(box.left), 1) : 1 << 24
    inPort(found) {
        let runs = document.styles
        let advances = runs.advances(of: text) { style in
            let widths = metrics(style).advances
            return { widths[Int($0)] }
        }
        var layout = TextEditLayout(text: text, width: width, wraps: document.wraps, advances: advances)
        var heights: [Int] = [], ascents: [Int] = []
        for line in 0 ..< layout.lineCount {
            let start = layout.start(ofLine: line), end = max(layout.start(ofLine: line + 1), start + 1)
            let measured = runs.indices(from: start, to: end).map { metrics(runs.runs[$0].style) }
            heights.append(measured.map(\.height).max() ?? 12)
            ascents.append(measured.map(\.ascent).max() ?? 9)
        }
        let last = metrics(document.insertionStyle ?? runs.style(before: text.count))
        found.defaultHeight = last.height
        found.defaultAscent = last.ascent
        layout.lineHeights = heights
        found.layout = layout
        found.ascents = ascents
    }
    let height = found.layout.height(lineHeight: found.defaultHeight)
    let widest = (0 ..< found.layout.lineCount).map {
        found.layout.width(from: found.layout.start(ofLine: $0), to: found.layout.end(ofLine: $0, trimming: true))
    }.max() ?? 0
    document.setTextBounds(GraphiteText.TXNLongRect(top: box.top, left: box.left, bottom: box.top &+ Int32(clamping: height),
                                                    right: box.left &+ Int32(clamping: widest)))
    found.host?.moved()
}

/// Where an offset is drawn: its line, and the point at the line's top.
private func place(_ found: TextFrame, _ offset: Int) -> (line: Int, point: GraphiteCore.Point) {
    let placed = found.layout.place(of: offset, in: destination(found), lineHeight: found.defaultHeight,
                                    alignment: alignment(found))
    return (placed.line, placed.point)
}

private func offset(_ found: TextFrame, at location: GraphiteCore.Point) -> Int {
    found.layout.offset(at: location, in: destination(found), lineHeight: found.defaultHeight, alignment: alignment(found))
}

// MARK: Drawing

private func intersection(_ a: HIToolboxHeaders.Rect, _ b: HIToolboxHeaders.Rect) -> HIToolboxHeaders.Rect {
    var out = HIToolboxHeaders.Rect(top: max(a.top, b.top), left: max(a.left, b.left),
                                    bottom: min(a.bottom, b.bottom), right: min(a.right, b.right))
    out.bottom = max(out.bottom, out.top)
    out.right = max(out.right, out.left)
    return out
}

private func caretRect(_ found: TextFrame) -> HIToolboxHeaders.Rect {
    let placed = place(found, found.document.selection.lowerBound)
    return HIToolboxHeaders.Rect(top: placed.point.v, left: placed.point.h &- 1,
                                 bottom: placed.point.v &+ Int16(clamping: lineHeight(found, placed.line)), right: placed.point.h)
}

/// Inverts the selection, or the caret at an insertion point, if the
/// object shows them.
private func highlight(_ found: TextFrame) {
    let selection = found.document.selection
    guard found.selectionShown, !found.document.options.contains(.noSelection) else { return }
    if selection.isEmpty {
        guard found.focused else { return }
        var caret = caretRect(found)
        InvertRect(&caret)
        found.caretOn = true
    } else {
        guard found.focused || found.drawsSelectionInactive else { return }
        for box in found.layout.highlight(from: selection.lowerBound, to: selection.upperBound, in: destination(found),
                                          lineHeight: found.defaultHeight, alignment: alignment(found)) {
            var shown = rect(box)
            InvertRect(&shown)
        }
    }
}

/// Keeps the current port's clip region within another too.
private func clipFurther(to region: RgnHandle?) {
    let both = NewRgn()
    GetClip(both)
    SectRgn(both, region, both)
    SetClip(both)
    DisposeRgn(both)
}

/// Draws the text in the view, or the part of it in a rectangle, each run
/// in its style, and the selection if asked.
private func draw(_ found: TextFrame, in clip: HIToolboxHeaders.Rect? = nil, selection: Bool = true) {
    if let host = found.host, !found.isHostDrawing { return host.redraw() }
    guard found.visible, found.port != nil else { return }
    inPort(found) {
        var view = rect(found.document.view)
        if let host = found.host { view = host.seen().map { intersection(rect($0), view) } ?? HIToolboxHeaders.Rect() }
        var area = clip.map { intersection($0, view) } ?? view
        let saved = NewRgn()
        GetClip(saved)
        ClipRect(&area)
        if found.host != nil { clipFurther(to: saved) }
        var back = HIToolboxHeaders.RGBColor(), fore = HIToolboxHeaders.RGBColor()
        GetBackColor(&back)
        GetForeColor(&fore)
        if var color = found.background { RGBBackColor(&color) }
        if found.erases { EraseRect(&area) }
        var current: GrafPtr?
        GetPort(&current)
        let font = GetPortTextFont(current), face = GetPortTextFace(current), size = GetPortTextSize(current)
        let text = found.layout.text, runs = found.document.styles
        let top = Int(found.document.destination.top)
        found.caretOn = false
        for line in 0 ..< found.layout.lineCount {
            let lineTop = top + found.layout.top(ofLine: line, lineHeight: found.defaultHeight)
            guard lineTop < Int(area.bottom), lineTop + lineHeight(found, line) > Int(area.top) else { continue }
            let start = found.layout.start(ofLine: line), end = found.layout.end(ofLine: line, trimming: true)
            let left = found.layout.left(ofLine: line, in: destination(found), alignment: alignment(found))
            MoveTo(Int16(clamping: left), Int16(clamping: lineTop + ascent(found, line)))
            guard end > start else { continue }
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
        }
        TextFont(font)
        TextFace(face)
        TextSize(size)
        RGBForeColor(&fore)
        RGBBackColor(&back)
        if selection { highlight(found) }
        SetClip(saved)
        DisposeRgn(saved)
    }
}

/// Tells the scroll procedure where the text is.
private func reportScroll(_ found: TextFrame) {
    guard let procedure = found.scrollProc else { return }
    let view = found.document.view, box = found.document.destination
    let height = found.layout.height(lineHeight: found.defaultHeight)
    let maximum = max(height - (Int(view.bottom) - Int(view.top)), 0)
    procedure(Int32(clamping: Int(view.top) - Int(box.top)), Int32(clamping: maximum), 1, found.scrollRefCon)
}

/// Moves the text by a distance, no further than its ends; the distance
/// moved.
@discardableResult
private func scroll(_ found: TextFrame, vertically down: Int, horizontally right: Int) -> (Int, Int) {
    let document = found.document
    let view = document.view
    var box = document.destination
    let height = found.layout.height(lineHeight: found.defaultHeight)
    let lowest = Int(view.top) - max(height - (Int(view.bottom) - Int(view.top)), 0)
    let top = min(max(Int(box.top) + down, lowest), Int(view.top))
    let widest = Int(document.textBounds.right) - Int(document.textBounds.left)
    let leftmost = Int(view.left) - max(widest - (Int(view.right) - Int(view.left)), 0)
    let left = document.wraps ? Int(box.left) : min(max(Int(box.left) + right, leftmost), Int(view.left))
    let moved = (top - Int(box.top), left - Int(box.left))
    guard moved != (0, 0) else { return moved }
    let width = box.right - box.left, tall = box.bottom - box.top
    box.top = Int32(top)
    box.left = Int32(left)
    box.bottom = box.top &+ tall
    box.right = box.left &+ width
    document.setRectBounds(view: nil, destination: box)
    relayout(found)
    draw(found)
    reportScroll(found)
    return moved
}

/// Scrolls an offset's line into the view.
private func show(_ found: TextFrame, _ offset: Int) {
    let placed = place(found, offset)
    let view = found.document.view
    let top = Int(placed.point.v), bottom = top + lineHeight(found, placed.line)
    var down = 0, right = 0
    if top < Int(view.top) { down = Int(view.top) - top } else if bottom > Int(view.bottom) { down = Int(view.bottom) - bottom }
    let h = Int(placed.point.h)
    if h < Int(view.left) { right = Int(view.left) - h } else if h > Int(view.right) { right = Int(view.right) - h }
    scroll(found, vertically: down, horizontally: right)
}

/// After the text or selection changed: the lines broken again, the
/// insertion point scrolled into view if the object does, and the text
/// drawn.
private func changed(_ found: TextFrame) {
    relayout(found)
    if found.autoScroll != 1 { show(found, found.document.selection.upperBound) }
    draw(found)
}

// MARK: The version

/// TXNVersionInformation: the engine's version as a NumVersion's four bytes, with the features it has by default
/// put where the pointer says, if there is one: Unicode text and Carbon events.
@c(TXNVersionInformation)
public func txnVersionInformation(_ features: UnsafeMutablePointer<UInt32>?) -> UInt32 {
    features?.pointee = TextEngineVersion.features
    return TextEngineVersion.current.value
}

// MARK: Making objects

private func makeFrame(_ box: GraphiteText.TXNLongRect?, options: UInt32, window: WindowRef?) -> TextFrame {
    let document = Document(frame: box.map(shortRect) ?? GraphiteCore.Rect(top: 0, left: 0, bottom: 0, right: 0),
                            options: Document.Options(rawValue: options), style: startingStyle)
    if let box { document.setRectBounds(view: nil, destination: box) }
    let made = TextFrame(document: document, frameID: nextFrameID)
    nextFrameID &+= 1
    if let window { attach(made, window: window, port: getWindowPort(window), sizeToPort: box == nil) }
    relayout(made)
    return made
}

private func register(_ made: TextFrame) -> HIToolboxHeaders.TXNObject {
    let object = OpaquePointer(Unmanaged.passUnretained(made).toOpaque())
    frames[key(object)] = made
    return object
}

private func attach(_ found: TextFrame, window: WindowRef?, port: GrafPtr?, sizeToPort: Bool) {
    found.window = window
    found.port = port
    guard sizeToPort else { return }
    var bounds = HIToolboxHeaders.Rect()
    if let window { getWindowPortBounds(window, &bounds) }
    found.document.setRectBounds(view: rect(bounds), destination: GraphiteText.TXNLongRect(rect(bounds)))
}

/// TXNInitTextension: the first default font, if any, is the one new
/// objects' text starts in.
@c(TXNInitTextension)
public func txnInitTextension(_ fonts: UnsafePointer<TXNMacOSPreferredFontDescription>?, _ count: UInt,
                              _ options: UInt32) -> Int32 {
    if let fonts, count > 0 {
        let first = fonts.pointee
        startingStyle = TextEditStyle(font: Int16(truncatingIfNeeded: first.fontID), face: UInt8(truncatingIfNeeded: first.fontStyle),
                                      size: Int16(clamping: first.pointSize >> 16))
    }
    return noError
}

/// TXNTerminateTextension: nothing to put away.
@c(TXNTerminateTextension)
public func txnTerminateTextension() {}

/// TXNCreateObject: an empty document with a frame, or one sized to the
/// window it's attached to later.
@c(TXNCreateObject)
public func txnCreateObject(_ box: UnsafePointer<HIRect>?, _ options: UInt32,
                            _ output: UnsafeMutablePointer<HIToolboxHeaders.TXNObject?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = register(makeFrame(box.map { longRect($0.pointee) }, options: options, window: nil))
    return noError
}

/// TXNNewObject: a document in a window, in a frame or the window's port,
/// with a text file's text and styles if one is given.
@c(TXNNewObject)
public func txnNewObject(_ file: UnsafePointer<FSSpec>?, _ window: WindowRef?, _ box: UnsafePointer<HIToolboxHeaders.Rect>?,
                         _ options: UInt32, _ frameType: UInt32, _ fileType: UInt32, _ encoding: UInt32,
                         _ output: UnsafeMutablePointer<HIToolboxHeaders.TXNObject?>?, _ frameID: UnsafeMutablePointer<UInt32>?,
                         _ refCon: UnsafeMutableRawPointer?) -> Int32 {
    guard let output else { return parameterError }
    let made = makeFrame(box.map { GraphiteText.TXNLongRect(rect($0.pointee)) }, options: options, window: window)
    if let box { made.document.setRectBounds(view: rect(box.pointee), destination: nil) }
    made.refCon = UInt(bitPattern: refCon)
    let object = register(made)
    if let file {
        let status = read(object, file.pointee, type: fileType, encoding: encoding)
        guard status == noError else {
            txnDeleteObject(object)
            return status
        }
        made.document.clearUndo()
        made.document.clearChangeCount()
    }
    output.pointee = object
    frameID?.pointee = made.frameID
    return noError
}

/// TXNDeleteObject: the object, which mustn't be used again.
@c(TXNDeleteObject)
public func txnDeleteObject(_ object: HIToolboxHeaders.TXNObject?) {
    guard let object else { return }
    if let found = frames[key(object)], found.accessibleObject != 0 { release(found.accessibleObject) }
    frames[key(object)] = nil
}

/// TXNAttachObjectToWindowRef: the object shows in a window; one made
/// without a frame takes the window's port.
@c(TXNAttachObjectToWindowRef)
public func txnAttachObjectToWindowRef(_ object: HIToolboxHeaders.TXNObject?, _ window: WindowRef?) -> Int32 {
    guard let found = frame(object), let window else { return parameterError }
    let empty = found.document.view.bottom == found.document.view.top && found.document.view.right == found.document.view.left
    attach(found, window: window, port: getWindowPort(window), sizeToPort: empty)
    relayout(found)
    return noError
}

/// TXNAttachObjectToWindow: a window, or any port, the object draws in.
@c(TXNAttachObjectToWindow)
public func txnAttachObjectToWindow(_ object: HIToolboxHeaders.TXNObject?, _ port: GWorldPtr?, _ isWindow: UInt8) -> Int32 {
    guard let found = frame(object), let port else { return parameterError }
    if isWindow != 0 {
        let window = unsafeBitCast(port, to: WindowRef.self)
        attach(found, window: window, port: getWindowPort(window), sizeToPort: false)
    } else {
        attach(found, window: nil, port: port, sizeToPort: false)
    }
    relayout(found)
    return noError
}

@c(TXNGetWindowRef)
public func txnGetWindowRef(_ object: HIToolboxHeaders.TXNObject?) -> WindowRef? { frame(object)?.window }

@c(TXNIsObjectAttachedToWindow)
public func txnIsObjectAttachedToWindow(_ object: HIToolboxHeaders.TXNObject?) -> UInt8 {
    frame(object)?.window != nil ? 1 : 0
}

@c(TXNIsObjectAttachedToSpecificWindow)
public func txnIsObjectAttachedToSpecificWindow(_ object: HIToolboxHeaders.TXNObject?, _ window: WindowRef?,
                                                _ attached: UnsafeMutablePointer<UInt8>?) -> Int32 {
    guard let found = frame(object), let attached else { return parameterError }
    attached.pointee = found.window != nil && found.window == window ? 1 : 0
    return noError
}

// MARK: Events

/// TXNKeyDown: the key typed, unless Command is down.
@c(TXNKeyDown)
public func txnKeyDown(_ object: HIToolboxHeaders.TXNObject?, _ event: UnsafePointer<EventRecord>?) {
    guard let found = frame(object), let event, event.pointee.modifiers & commandKey == 0, found.noUserIO == 0 else { return }
    let byte = UInt8(truncatingIfNeeded: event.pointee.message)
    guard let unit = MacRoman.decode([byte]).utf16.first else { return }
    found.document.key(unit, layout: found.layout, destination: destination(found), lineHeight: found.defaultHeight,
                       alignment: alignment(found))
    changed(found)
}

/// TXNClick: selects as the mouse moves while the button is down, by
/// words after a double click; Shift extends the selection.
@c(TXNClick)
public func txnClick(_ object: HIToolboxHeaders.TXNObject?, _ event: UnsafePointer<EventRecord>?) {
    guard let found = frame(object), let event, found.noUserIO == 0,
          !found.document.options.contains(.noSelection) else { return }
    var location = event.pointee.where
    inPort(found) { GlobalToLocal(&location) }
    let document = found.document
    let at = offset(found, at: point(location))
    let now = ClassicEventSource.ticks
    let double = found.lastClick.map { $0.offset == at && now &- $0.time <= getDoubleClickTime() } ?? false
    let anchor: Range<Int>
    if event.pointee.modifiers & shiftKey != 0 {
        anchor = document.selection
    } else {
        anchor = double ? document.word(around: at) : at ..< at
    }
    func select(through offset: Int) {
        let over = double ? document.word(around: offset) : offset ..< offset
        let range = min(anchor.lowerBound, over.lowerBound) ..< max(anchor.upperBound, over.upperBound)
        guard range != document.selection else { return }
        document.choose(range)
        draw(found)
    }
    document.choose(anchor)
    select(through: at)
    draw(found)
    while stillDown() != 0 {
        var mouse = HIToolboxHeaders.Point()
        getMouse(&mouse)
        select(through: offset(found, at: point(mouse)))
    }
    found.lastClick = (at, now)
}

/// TXNAdjustCursor: the cursor is the program's to set.
@c(TXNAdjustCursor)
public func txnAdjustCursor(_ object: HIToolboxHeaders.TXNObject?, _ region: RgnHandle?) {}

/// TXNSelectAll: the whole text.
@c(TXNSelectAll)
public func txnSelectAll(_ object: HIToolboxHeaders.TXNObject?) {
    guard let found = frame(object) else { return }
    found.document.choose(0 ..< found.document.units.count)
    draw(found)
}

/// TXNFocus: the selection or caret is shown only while focused.
@c(TXNFocus)
public func txnFocus(_ object: HIToolboxHeaders.TXNObject?, _ focused: UInt8) {
    guard let found = frame(object), found.focused != (focused != 0) else { return }
    found.focused = focused != 0
    draw(found)
}

/// Whether a text object has the focus; nil for no object.
func isTextObjectFocused(_ object: HIToolboxHeaders.TXNObject?) -> Bool? { frame(object)?.focused }

/// TXNActivate: there are no scroll bars to show active.
@c(TXNActivate)
public func txnActivate(_ object: HIToolboxHeaders.TXNObject?, _ frameID: UInt32, _ state: UInt8) -> Int32 {
    frame(object) == nil ? parameterError : noError
}

/// TXNSetScrollbarState: there are no scroll bars to show active.
@c(TXNSetScrollbarState)
public func txnSetScrollbarState(_ object: HIToolboxHeaders.TXNObject?, _ state: UInt8) -> Int32 {
    frame(object) == nil ? parameterError : noError
}

/// TXNUpdate: the window's update, with the object drawn in it.
@c(TXNUpdate)
public func txnUpdate(_ object: HIToolboxHeaders.TXNObject?) {
    guard let found = frame(object) else { return }
    if let window = found.window { beginUpdate(window) }
    draw(found)
    if let window = found.window { endUpdate(window) }
}

/// TXNDraw: the object drawn in a port, or its own.
@c(TXNDraw)
public func txnDraw(_ object: HIToolboxHeaders.TXNObject?, _ port: GWorldPtr?) {
    guard let found = frame(object) else { return }
    guard let port else { return draw(found) }
    let own = found.port
    found.port = port
    draw(found)
    found.port = own
}

/// TXNDrawObject: the text, with the selection if asked, in the part of
/// the view a rectangle covers.
@c(TXNDrawObject)
public func txnDrawObject(_ object: HIToolboxHeaders.TXNObject?, _ clip: UnsafePointer<HIRect>?, _ items: UInt32) -> Int32 {
    guard let found = frame(object) else { return parameterError }
    guard items & 0b110 != 0 else { return noError }
    draw(found, in: clip.map { rect(shortRect(longRect($0.pointee))) }, selection: items & 0b100 != 0)
    return noError
}

/// TXNForceUpdate: the object drawn now.
@c(TXNForceUpdate)
public func txnForceUpdate(_ object: HIToolboxHeaders.TXNObject?) {
    guard let found = frame(object) else { return }
    draw(found)
}

/// TXNGetSleepTicks: the caret time while a caret blinks, else forever.
@c(TXNGetSleepTicks)
public func txnGetSleepTicks(_ object: HIToolboxHeaders.TXNObject?) -> UInt32 {
    guard let found = frame(object), found.focused, found.document.selection.isEmpty else { return 0xFFFF_FFFF }
    return getCaretTime()
}

/// TXNIdle: a focused insertion point blinks, no faster than the caret
/// time.
@c(TXNIdle)
public func txnIdle(_ object: HIToolboxHeaders.TXNObject?) {
    guard let found = frame(object), found.focused, found.visible, found.selectionShown, found.port != nil,
          found.document.selection.isEmpty else { return }
    let now = ClassicEventSource.ticks
    guard now &- found.caretTime >= getCaretTime() else { return }
    inPort(found) {
        var view = rect(found.document.view)
        if let host = found.host { view = host.seen().map { intersection(rect($0), view) } ?? HIToolboxHeaders.Rect() }
        let saved = NewRgn()
        GetClip(saved)
        ClipRect(&view)
        var caret = caretRect(found)
        InvertRect(&caret)
        SetClip(saved)
        DisposeRgn(saved)
    }
    found.caretOn.toggle()
    found.caretTime = now
}

// MARK: Undo

/// TXNCanUndo: whether the last step can be undone, and what it was.
@c(TXNCanUndo)
public func txnCanUndo(_ object: HIToolboxHeaders.TXNObject?, _ action: UnsafeMutablePointer<UInt32>?) -> UInt8 {
    guard let step = frame(object)?.document.undoableStep else { return 0 }
    action?.pointee = step.action.rawValue
    return 1
}

/// TXNCanRedo: whether the last undone step can be done again.
@c(TXNCanRedo)
public func txnCanRedo(_ object: HIToolboxHeaders.TXNObject?, _ action: UnsafeMutablePointer<UInt32>?) -> UInt8 {
    guard let step = frame(object)?.document.redoableStep else { return 0 }
    action?.pointee = step.action.rawValue
    return 1
}

@c(TXNUndo)
public func txnUndo(_ object: HIToolboxHeaders.TXNObject?) {
    guard let found = frame(object), found.document.undo() else { return }
    changed(found)
}

@c(TXNRedo)
public func txnRedo(_ object: HIToolboxHeaders.TXNObject?) {
    guard let found = frame(object), found.document.redo() else { return }
    changed(found)
}

@c(TXNClearUndo)
public func txnClearUndo(_ object: HIToolboxHeaders.TXNObject?) -> Int32 {
    guard let found = frame(object) else { return parameterError }
    found.document.clearUndo()
    return noError
}

/// TXNBeginActionGroup: the steps until TXNEndActionGroup undo as one;
/// groups don't nest.
@c(TXNBeginActionGroup)
public func txnBeginActionGroup(_ object: HIToolboxHeaders.TXNObject?, _ name: UnsafeRawPointer?) -> Int32 {
    guard let found = frame(object), let title = string(name) else { return parameterError }
    return found.document.beginGroup(named: title) ? noError : operationNotAllowed
}

@c(TXNEndActionGroup)
public func txnEndActionGroup(_ object: HIToolboxHeaders.TXNObject?) -> Int32 {
    guard let found = frame(object) else { return parameterError }
    return found.document.endGroup() ? noError : operationNotAllowed
}

/// TXNGetChangeCount: edits since the document was made.
@c(TXNGetChangeCount)
public func txnGetChangeCount(_ object: HIToolboxHeaders.TXNObject?) -> UInt { UInt(frame(object)?.document.changeCount ?? 0) }

/// TXNGetActionChangeCount: text changes, style changes, or both.
@c(TXNGetActionChangeCount)
public func txnGetActionChangeCount(_ object: HIToolboxHeaders.TXNObject?, _ options: UInt32,
                                    _ count: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let found = frame(object), let count else { return parameterError }
    count.pointee = UInt(found.document.count(text: options & 1 != 0, style: options & 2 != 0))
    return noError
}

@c(TXNClearActionChangeCount)
public func txnClearActionChangeCount(_ object: HIToolboxHeaders.TXNObject?, _ options: UInt32) -> Int32 {
    guard let found = frame(object) else { return parameterError }
    found.document.clearCounts(text: options & 1 != 0, style: options & 2 != 0)
    return noError
}

/// The name of the step undoing or redoing would act on. Only a group's
/// name is known: the engine's own are constants without a value yet.
private func name(_ step: TXNUndoStep?, _ output: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> UInt8 {
    output?.pointee = step?.name.flatMap(createString)
    return step == nil ? 0 : 1
}

/// TXNCanUndoAction: whether the last step can be undone, and its group's
/// name, which the caller releases.
@c(TXNCanUndoAction)
public func txnCanUndoAction(_ object: HIToolboxHeaders.TXNObject?, _ action: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> UInt8 {
    name(frame(object)?.document.undoableStep, action)
}

/// TXNCanRedoAction: whether the last undone step can be done again, and
/// its group's name, which the caller releases.
@c(TXNCanRedoAction)
public func txnCanRedoAction(_ object: HIToolboxHeaders.TXNObject?, _ action: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> UInt8 {
    name(frame(object)?.document.redoableStep, action)
}

/// TXNGetCountForActionType: how often a named group was done.
@c(TXNGetCountForActionType)
public func txnGetCountForActionType(_ object: HIToolboxHeaders.TXNObject?, _ type: UnsafeRawPointer?,
                                     _ count: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let found = frame(object), let group = string(type), let count else { return parameterError }
    count.pointee = UInt(found.document.count(ofGroup: group))
    return noError
}

/// TXNClearCountForActionType: a named group's count back to none.
@c(TXNClearCountForActionType)
public func txnClearCountForActionType(_ object: HIToolboxHeaders.TXNObject?, _ type: UnsafeRawPointer?) -> Int32 {
    guard let found = frame(object), let group = string(type) else { return parameterError }
    found.document.clearCount(ofGroup: group)
    return noError
}

/// TXNSetActionNameMapper: kept, but not called: the Undo and Redo items
/// aren't updated by the object.
@c(TXNSetActionNameMapper)
public func txnSetActionNameMapper(_ object: HIToolboxHeaders.TXNObject?, _ procedure: UnsafeRawPointer?,
                                   _ data: UnsafeRawPointer?) -> Int32 {
    guard let found = frame(object) else { return parameterError }
    found.actionNames = (procedure, data)
    return noError
}

/// TXNSetContextualMenuSetup: kept, but not called: the object shows no
/// contextual menu.
@c(TXNSetContextualMenuSetup)
public func txnSetContextualMenuSetup(_ object: HIToolboxHeaders.TXNObject?, _ procedure: UnsafeRawPointer?,
                                      _ data: UnsafeRawPointer?) -> Int32 {
    guard let found = frame(object) else { return parameterError }
    found.menuSetup = (procedure, data)
    return noError
}

// MARK: The clipboard

private func clipboard() -> ScrapRef? {
    var current: ScrapRef?
    _ = getCurrentScrap(&current)
    return current
}

private func flavorBytes(_ scrap: ScrapRef?, _ type: UInt32) -> [UInt8]? {
    var size = 0
    guard getScrapFlavorSize(scrap, type, &size) == 0 else { return nil }
    var bytes = [UInt8](repeating: 0, count: size)
    var read = size
    guard bytes.withUnsafeMutableBytes({ getScrapFlavorData(scrap, type, &read, $0.baseAddress) }) == 0 else { return nil }
    return Array(bytes.prefix(read))
}

/// The selection on the clipboard as 'utxt' and 'TEXT'.
private func copySelection(_ found: TextFrame) -> Int32 {
    guard found.document.echoCharacter == nil else { return copyNotAllowedInEcho }
    let selection = found.document.selection
    guard !selection.isEmpty, let unicode = found.document.data(in: selection, type: unicodeData),
          let roman = found.document.data(in: selection, type: textData) else { return noError }
    _ = clearCurrentScrap()
    let scrap = clipboard()
    _ = unicode.withUnsafeBytes { putScrapFlavor(scrap, unicodeData, 0, unicode.count, $0.baseAddress) }
    _ = roman.withUnsafeBytes { putScrapFlavor(scrap, textData, 0, roman.count, $0.baseAddress) }
    return noError
}

@c(TXNCopy)
public func txnCopy(_ object: HIToolboxHeaders.TXNObject?) -> Int32 {
    guard let found = frame(object) else { return parameterError }
    return copySelection(found)
}

@c(TXNCut)
public func txnCut(_ object: HIToolboxHeaders.TXNObject?) -> Int32 {
    guard let found = frame(object) else { return parameterError }
    let copied = copySelection(found)
    guard copied == noError else { return copied }
    if found.document.type([], action: .cut) { changed(found) }
    return noError
}

/// TXNPaste: the clipboard's 'utxt', or else its 'TEXT', in place of the
/// selection.
@c(TXNPaste)
public func txnPaste(_ object: HIToolboxHeaders.TXNObject?) -> Int32 {
    guard let found = frame(object) else { return parameterError }
    let scrap = clipboard()
    let text: String
    if let bytes = flavorBytes(scrap, unicodeData), let decoded = bytes.withUnsafeBytes({ Document.decode($0, type: unicodeData) }) {
        text = decoded
    } else if let bytes = flavorBytes(scrap, textData) {
        text = MacRoman.decode(bytes)
    } else {
        return noError
    }
    if found.document.type(Array(text.utf16), action: .paste) { changed(found) }
    return noError
}

@c(TXNClear)
public func txnClear(_ object: HIToolboxHeaders.TXNObject?) -> Int32 {
    guard let found = frame(object) else { return parameterError }
    if found.document.type([], action: .clear) { changed(found) }
    return noError
}

/// TXNIsScrapPastable: whether the clipboard has text.
@c(TXNIsScrapPastable)
public func txnIsScrapPastable() -> UInt8 {
    let scrap = clipboard()
    var flags: UInt32 = 0
    return getScrapFlavorFlags(scrap, unicodeData, &flags) == 0 || getScrapFlavorFlags(scrap, textData, &flags) == 0 ? 1 : 0
}

/// TXNConvertToPublicScrap: cutting and copying use the clipboard itself.
@c(TXNConvertToPublicScrap)
public func txnConvertToPublicScrap() -> Int32 { noError }

/// TXNConvertFromPublicScrap: pasting uses the clipboard itself.
@c(TXNConvertFromPublicScrap)
public func txnConvertFromPublicScrap() -> Int32 { noError }

// MARK: The selection

/// A range by two offsets, kTXNUseCurrentSelection meaning the selection.
private func range(_ found: TextFrame, _ start: UInt32, _ end: UInt32) -> Range<Int>? {
    if start == useCurrentSelection || end == useCurrentSelection { return found.document.selection }
    return found.document.range(from: start, to: end)
}

@c(TXNGetSelection)
public func txnGetSelection(_ object: HIToolboxHeaders.TXNObject?, _ start: UnsafeMutablePointer<UInt32>?,
                            _ end: UnsafeMutablePointer<UInt32>?) {
    guard let found = frame(object) else { return }
    start?.pointee = UInt32(found.document.selection.lowerBound)
    end?.pointee = UInt32(found.document.selection.upperBound)
}

/// TXNSetSelection: a new selection, drawn.
@c(TXNSetSelection)
public func txnSetSelection(_ object: HIToolboxHeaders.TXNObject?, _ start: UInt32, _ end: UInt32) -> Int32 {
    guard let found = frame(object), let chosen = found.document.range(from: min(start, end), to: max(start, end))
    else { return parameterError }
    found.document.choose(chosen)
    draw(found)
    return noError
}

@c(TXNIsSelectionEmpty)
public func txnIsSelectionEmpty(_ object: HIToolboxHeaders.TXNObject?) -> UInt8 {
    frame(object)?.document.selection.isEmpty ?? true ? 1 : 0
}

/// TXNShowSelection: the selection's start, or end, scrolled into view.
@c(TXNShowSelection)
public func txnShowSelection(_ object: HIToolboxHeaders.TXNObject?, _ showEnd: UInt8) {
    guard let found = frame(object) else { return }
    show(found, showEnd != 0 ? found.document.selection.upperBound : found.document.selection.lowerBound)
}

/// TXNShowOffset: an offset scrolled into view.
@c(TXNShowOffset)
public func txnShowOffset(_ object: HIToolboxHeaders.TXNObject?, _ offset: UInt32) {
    guard let found = frame(object), let at = found.document.range(from: offset, to: offset) else { return }
    show(found, at.lowerBound)
}

// MARK: Data

/// TXNDataSize: the text's size in UTF-16.
@c(TXNDataSize)
public func txnDataSize(_ object: HIToolboxHeaders.TXNObject?) -> UInt {
    UInt((frame(object)?.document.units.count ?? 0) * MemoryLayout<UInt16>.size)
}

private func newHandle(_ bytes: [UInt8]) -> Handle? {
    guard let made = NewHandle(bytes.count) else { return nil }
    if let start = made.pointee, !bytes.isEmpty {
        bytes.withUnsafeBytes { UnsafeMutableRawPointer(start).copyMemory(from: $0.baseAddress!, byteCount: bytes.count) }
    }
    return made
}

private func copyData(_ object: HIToolboxHeaders.TXNObject?, _ start: UInt32, _ end: UInt32, _ type: UInt32,
                      _ output: UnsafeMutablePointer<Handle?>?) -> Int32 {
    guard let found = frame(object), let output, let chosen = range(found, start, end) else { return parameterError }
    guard let bytes = found.document.data(in: chosen, type: type) else { return dataTypeNotAllowed }
    guard let made = newHandle(bytes) else { return -108 }
    output.pointee = made
    return noError
}

/// TXNGetData: a range of the text in a new handle, in UTF-16.
@c(TXNGetData)
public func txnGetData(_ object: HIToolboxHeaders.TXNObject?, _ start: UInt32, _ end: UInt32,
                       _ output: UnsafeMutablePointer<Handle?>?) -> Int32 {
    copyData(object, start, end, unicodeData, output)
}

/// TXNGetDataEncoded: a range of the text in a new handle, as 'utxt' or
/// 'TEXT'.
@c(TXNGetDataEncoded)
public func txnGetDataEncoded(_ object: HIToolboxHeaders.TXNObject?, _ start: UInt32, _ end: UInt32,
                              _ output: UnsafeMutablePointer<Handle?>?, _ type: UInt32) -> Int32 {
    copyData(object, start, end, type, output)
}

/// TXNSetData: 'TEXT' or 'utxt' in place of a range; not a step to undo.
@c(TXNSetData)
public func txnSetData(_ object: HIToolboxHeaders.TXNObject?, _ type: UInt32, _ data: UnsafeRawPointer?, _ size: UInt,
                       _ start: UInt32, _ end: UInt32) -> Int32 {
    guard let found = frame(object), let chosen = range(found, start, end) else { return parameterError }
    let bytes = UnsafeRawBufferPointer(start: size > 0 ? data : nil, count: data == nil ? 0 : Int(size))
    guard let text = Document.decode(bytes, type: type) else { return dataTypeNotAllowed }
    guard found.document.replace(from: UInt32(chosen.lowerBound), to: UInt32(chosen.upperBound), with: text) != nil
    else { return parameterError }
    found.document.endTyping()
    relayout(found)
    draw(found)
    return noError
}

/// TXNFlattenObjectToCFDataRef: the whole text as 'utxt' or 'TEXT', in data
/// the caller releases.
@c(TXNFlattenObjectToCFDataRef)
public func txnFlattenObjectToCFDataRef(_ object: HIToolboxHeaders.TXNObject?, _ type: UInt32,
                                        _ output: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = nil
    guard let found = frame(object) else { return parameterError }
    guard let bytes = found.document.data(in: 0 ..< found.document.units.count, type: type) else { return dataTypeNotAllowed }
    guard let data = CFDataCreate(nil, bytes, bytes.count) else { return -108 }
    output.pointee = Unmanaged.passRetained(data).toOpaque()
    return noError
}

/// A file's bytes, or nil if it can't be read.
private func contents(of url: CFURL) -> [UInt8]? {
    guard let stream = CFReadStreamCreateWithFile(nil, url), CFReadStreamOpen(stream) else { return nil }
    defer { CFReadStreamClose(stream) }
    var bytes: [UInt8] = [], part = [UInt8](repeating: 0, count: 4096)
    while true {
        let count = CFReadStreamRead(stream, &part, part.count)
        guard count > 0 else { return count == 0 ? bytes : nil }
        bytes += part.prefix(count)
    }
}

/// A plain text file in place of a range. Rich text isn't understood, so a
/// file of it is refused rather than shown as its source.
private func read(_ object: HIToolboxHeaders.TXNObject?, _ url: CFURL, _ start: UInt32, _ end: UInt32) -> Int32 {
    guard let found = frame(object), let chosen = range(found, start, end) else { return parameterError }
    guard let bytes = contents(of: url) else { return fileNotFound }
    guard !bytes.starts(with: Array("{\\rtf".utf8)) else { return dataTypeNotAllowed }
    let isWhole = chosen == 0 ..< found.document.units.count
    let status = bytes.withUnsafeBytes { txnSetData(object, textData, $0.baseAddress, UInt($0.count), start, end) }
    if status == noError, isWhole { found.source = .url(url) }
    return status
}

private func fileURL(_ address: UnsafeRawPointer?) -> CFURL? {
    guard let address else { return nil }
    let value = Unmanaged<CFTypeRef>.fromOpaque(address).takeUnretainedValue()
    return CFGetTypeID(value) == CFURLGetTypeID() ? unsafeBitCast(value, to: CFURL.self) : nil
}

/// TXNSetDataFromCFURLRef: a text file in place of a range.
@c(TXNSetDataFromCFURLRef)
public func txnSetDataFromCFURLRef(_ object: HIToolboxHeaders.TXNObject?, _ url: UnsafeRawPointer?, _ start: UInt32,
                                   _ end: UInt32) -> Int32 {
    guard let url = fileURL(url) else { return parameterError }
    return read(object, url, start, end)
}

/// TXNReadFromCFURL: a text file in place of a range; it has no document
/// attributes. The options' keys have no value yet, so none are followed.
@c(TXNReadFromCFURL)
public func txnReadFromCFURL(_ object: HIToolboxHeaders.TXNObject?, _ start: UInt32, _ end: UInt32, _ options: UnsafeRawPointer?,
                             _ url: UnsafeRawPointer?, _ attributes: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    attributes?.pointee = nil
    guard let url = fileURL(url) else { return parameterError }
    if let options {
        let given = Unmanaged<CFTypeRef>.fromOpaque(options).takeUnretainedValue()
        guard CFGetTypeID(given) == CFDictionaryGetTypeID() else { return parameterError }
        guard CFDictionaryGetCount(unsafeBitCast(given, to: CFDictionary.self)) == 0 else { return disabledFunctionality }
    }
    return read(object, url, start, end)
}

/// TXNRevert: the file the whole text came from read again, or no text if
/// it came from none.
@c(TXNRevert)
public func txnRevert(_ object: HIToolboxHeaders.TXNObject?) -> Int32 {
    guard let found = frame(object) else { return parameterError }
    let end = UInt32(found.document.units.count)
    guard let source = found.source else { return txnSetData(object, textData, nil, 0, 0, end) }
    switch source {
    case .url(let url): return read(object, url, 0, end)
    case .file(let spec, let type, let encoding): return read(object, spec, type: type, encoding: encoding)
    }
}

/// An open fork's bytes from its mark on, no more than some count; or the File Manager's error.
private func contents(of reference: Int16, atMost limit: Int = .max) -> Result<[UInt8], FileFailure> {
    var end = 0, mark = 0
    var status = GetEOF(reference, &end)
    if status == 0 { status = GetFPos(reference, &mark) }
    guard status == 0 else { return .failure(FileFailure(status: status)) }
    var count = min(max(end - mark, 0), limit)
    var bytes = [UInt8](repeating: 0, count: count)
    if count > 0 { status = FSRead(reference, &count, &bytes) }
    guard status == 0 || status == endOfFile else { return .failure(FileFailure(status: status)) }
    return .success(Array(bytes.prefix(count)))
}

private let endOfFile: Int16 = -39

/// The File Manager's error.
private struct FileFailure: Error { var status: Int16 }

/// Work done with an open resource file as the current one.
private func withResourceFile<T>(_ reference: Int16, _ work: () -> T) -> T {
    let current = CurResFile()
    UseResFile(reference)
    defer { UseResFile(current) }
    return work()
}

/// The styles a file of plain text keeps in its first 'styl' resource, given to the text. A file without them, or with a
/// resource that can't be read, is in the object's own style.
private func readStyles(_ found: TextFrame, _ spec: FSSpec) {
    var spec = spec
    let current = CurResFile()
    // The program may have the file's resources open, just saved: then they stay open.
    let wasOpen = FSpResourceFileAlreadyOpen(&spec, nil, nil)
    let reference = FSpOpenResFile(&spec, 1)
    guard reference != -1 else { return }
    let bytes: [UInt8]? = withResourceFile(reference) {
        guard let handle = Get1IndResource(StyleResource.type, 1), let start = handle.pointee else { return nil }
        return Array(UnsafeRawBufferPointer(start: start, count: GetHandleSize(handle)))
    }
    if !wasOpen { CloseResFile(reference) }
    UseResFile(current)
    guard let runs = bytes.flatMap(StyleResource.runs(in:)) else { return }
    let length = found.document.units.count
    for (index, run) in runs.enumerated() where run.start < length {
        let end = index + 1 < runs.count ? min(runs[index + 1].start, length) : length
        _ = found.document.setStyle(run.style, mode: .all, range: run.start ..< end, action: .changeStyle)
    }
    found.document.clearUndo()
    changed(found)
}

/// A whole file in place of the whole text, with the styles a plain one keeps.
private func read(_ object: HIToolboxHeaders.TXNObject?, _ spec: FSSpec, type: UInt32, encoding: UInt32) -> Int32 {
    guard let found = frame(object) else { return parameterError }
    var spec = spec
    var reference: Int16 = 0
    let opened = FSpOpenDF(&spec, 1, &reference)
    guard opened == 0 else { return Int32(opened) }
    defer { FSClose(reference) }
    let status = txnSetDataFromFile(object, reference, (TextFileForm(fileType: type, encoding: encoding)?.rawValue) ?? type,
                                    wholeFile, 0, UInt32(found.document.units.count))
    guard status == noError else { return status }
    if type == textData { readStyles(found, spec) }
    found.source = .file(spec, type: type, encoding: encoding)
    return noError
}

/// kTXNEndOffset as a length: all that is left of the file.
private let wholeFile = UInt(Document.endOffset)

/// TXNSetDataFromFile: plain text from an open file's mark on, in place of a range.
@c(TXNSetDataFromFile)
public func txnSetDataFromFile(_ object: HIToolboxHeaders.TXNObject?, _ reference: Int16, _ type: UInt32, _ length: UInt,
                               _ start: UInt32, _ end: UInt32) -> Int32 {
    guard let found = frame(object), range(found, start, end) != nil else { return parameterError }
    guard let form = TextFileForm(fileType: type, encoding: 0) else { return dataTypeNotAllowed }
    switch contents(of: reference, atMost: length >= wholeFile ? .max : Int(length)) {
    case .failure(let failure): return Int32(failure.status)
    case .success(let bytes):
        guard let text = form.text(of: bytes) else { return dataTypeNotAllowed }
        return text.withUnsafeBytes { txnSetData(object, form.rawValue, $0.baseAddress, UInt($0.count), start, end) }
    }
}

/// The styles of the whole text as an open resource file's 'styl' resource, in place of one it has.
private func writeStyles(_ found: TextFrame, _ reference: Int16) -> Int32 {
    let runs = found.document.runs(in: 0 ..< found.document.units.count)
    let bytes = inPort(found) {
        StyleResource.bytes(runs) { style in
            let measured = metrics(style)
            return (measured.height, measured.ascent)
        }
    }
    guard let made = newHandle(bytes) else { return -108 }
    return withResourceFile(reference) {
        while let old = Get1IndResource(StyleResource.type, 1) {
            RemoveResource(old)
            guard ResError() == 0 else { break }
            DisposeHandle(old)
        }
        AddResource(made, StyleResource.type, StyleResource.id, nil)
        guard ResError() == 0 else {
            let status = Int32(ResError())
            DisposeHandle(made)
            return status
        }
        UpdateResFile(reference)
        let status = Int32(ResError())
        ReleaseResource(made)
        return status
    }
}

/// TXNSave: the whole text at an open file's mark, with its styles in the file's resources if they are asked for as
/// 'styl'. MLTE's own form isn't known, so it is refused before anything is written.
@c(TXNSave)
public func txnSave(_ object: HIToolboxHeaders.TXNObject?, _ type: UInt32, _ resourceType: UInt32, _ encoding: UInt32,
                    _ file: UnsafePointer<FSSpec>?, _ dataReference: Int16, _ resourceReference: Int16) -> Int32 {
    guard let found = frame(object) else { return parameterError }
    guard let form = TextFileForm(fileType: type, encoding: encoding),
          let bytes = found.document.data(in: 0 ..< found.document.units.count, type: form.rawValue)
    else { return dataTypeNotAllowed }
    var count = bytes.count
    if count > 0 {
        let status = FSWrite(dataReference, &count, bytes)
        guard status == 0 else { return Int32(status) }
    }
    if type == textData, resourceType == StyleResource.type, resourceReference != -1 {
        let status = writeStyles(found, resourceReference)
        guard status == noError else { return status }
    }
    if let file { found.source = .file(file.pointee, type: type, encoding: encoding) }
    found.document.clearChangeCount()
    return noError
}

/// TXNEchoMode: a character drawn in place of each of the text's.
@c(TXNEchoMode)
public func txnEchoMode(_ object: HIToolboxHeaders.TXNObject?, _ character: UInt16, _ encoding: UInt32, _ on: UInt8) -> Int32 {
    guard let found = frame(object) else { return parameterError }
    found.document.echoCharacter = on != 0 ? character : nil
    relayout(found)
    draw(found)
    return noError
}

/// TXNFind: the first match in a range, by the object's own matching; a
/// find procedure isn't called.
@c(TXNFind)
public func txnFind(_ object: HIToolboxHeaders.TXNObject?, _ match: UnsafePointer<TXNMatchTextRecord>?, _ type: UInt32,
                    _ options: UInt32, _ start: UInt32, _ end: UInt32, _ procedure: TXNFindUPP?, _ refCon: SRefCon?,
                    _ matchStart: UnsafeMutablePointer<UInt32>?, _ matchEnd: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let found = frame(object), let match, let text = match.pointee.iTextPtr, match.pointee.iTextToMatchLength > 0,
          let searched = found.document.range(from: start, to: end) else { return parameterError }
    let bytes = UnsafeRawBufferPointer(start: text, count: match.pointee.iTextToMatchLength)
    guard let pattern = Document.decode(bytes, type: type == unicodeData ? unicodeData : textData) else { return parameterError }
    guard let hit = found.document.find(Array(pattern.utf16), in: searched, ignoringCase: options & 1 != 0,
                                        entireWord: options & 2 != 0) else { return noMatch }
    matchStart?.pointee = UInt32(hit.lowerBound)
    matchEnd?.pointee = UInt32(hit.upperBound)
    return noError
}

// MARK: Styles

/// What a run's attributes say to set, and the action that names it.
private func requested(_ attributes: UnsafeBufferPointer<TXNTypeAttributes>, base: TextEditStyle)
    -> (style: TextEditStyle, mode: TextEditStyleMode, action: TXNAction)? {
    var style = base, mode: TextEditStyleMode = [], action = TXNAction.changeStyle
    for attribute in attributes {
        let value = attribute.data.dataValue
        switch attribute.tag {
        case 0x666F_6E74: // font
            style.font = Int16(truncatingIfNeeded: value)
            mode.insert(.font)
            action = .changeFont
        case 0x7369_7A65: // size: points in two bytes, or Fixed
            if attribute.size == 2 {
                style.size = Int16(truncatingIfNeeded: value)
                mode.insert(.size)
            } else if value == 0x0000_0001 || value == 0x8000_0000 {
                style.size = value == 1 ? 1 : -1
                mode.insert(.addSize)
            } else {
                style.size = Int16(clamping: Int32(bitPattern: value) >> 16)
                mode.insert(.size)
            }
            action = .changeSize
        case 0x6661_6365: // face
            style.face = UInt8(truncatingIfNeeded: value)
            mode.insert(.face)
            action = .changeStyle
        case 0x6B6C_6F72: // klor
            guard let color = attribute.data.dataPtr?.loadUnaligned(as: HIToolboxHeaders.RGBColor.self) else { return nil }
            (style.red, style.green, style.blue) = (color.red, color.green, color.blue)
            mode.insert(.color)
            action = .changeColor
        default:
            continue
        }
    }
    return mode.isEmpty ? nil : (style, mode, action)
}

/// Writes a style's values into the attributes asked about.
private func fill(_ attributes: UnsafeMutableBufferPointer<TXNTypeAttributes>, from style: TextEditStyle) {
    for index in attributes.indices {
        switch attributes[index].tag {
        case 0x666F_6E74: attributes[index].data.dataValue = UInt32(UInt16(bitPattern: style.font))
        case 0x7369_7A65:
            attributes[index].data.dataValue = attributes[index].size == 2
                ? UInt32(UInt16(bitPattern: style.size)) : UInt32(bitPattern: Int32(style.size) << 16)
        case 0x6661_6365: attributes[index].data.dataValue = UInt32(style.face)
        case 0x6B6C_6F72:
            attributes[index].data.dataPtr?.storeBytes(of: HIToolboxHeaders.RGBColor(red: style.red, green: style.green,
                                                                                     blue: style.blue),
                                                       as: HIToolboxHeaders.RGBColor.self)
        default: break
        }
    }
}

/// TXNSetTypeAttributes: font, size, face and color for a range or the
/// selection; for an insertion point, what's typed next.
@c(TXNSetTypeAttributes)
public func txnSetTypeAttributes(_ object: HIToolboxHeaders.TXNObject?, _ count: UInt,
                                 _ attributes: UnsafePointer<TXNTypeAttributes>?, _ start: UInt32, _ end: UInt32) -> Int32 {
    guard let found = frame(object), let attributes, let chosen = range(found, start, end) else { return parameterError }
    let base = found.document.styles.style(at: chosen.lowerBound)
    guard let asked = requested(UnsafeBufferPointer(start: attributes, count: Int(count)), base: base) else { return noError }
    guard found.document.setStyle(asked.style, mode: asked.mode, range: chosen, action: asked.action) else { return parameterError }
    changed(found)
    return noError
}

/// TXNGetContinuousTypeAttributes: which of the attributes asked about
/// are the same all through the selection, with their values.
@c(TXNGetContinuousTypeAttributes)
public func txnGetContinuousTypeAttributes(_ object: HIToolboxHeaders.TXNObject?, _ flags: UnsafeMutablePointer<UInt32>?,
                                           _ count: UInt, _ attributes: UnsafeMutablePointer<TXNTypeAttributes>?) -> Int32 {
    guard let found = frame(object), let flags, let attributes else { return parameterError }
    let document = found.document, selection = document.selection
    let first = selection.isEmpty ? (document.insertionStyle ?? document.styles.style(before: selection.lowerBound))
        : document.styles.style(at: selection.lowerBound)
    let result = document.styles.continuous(.all, from: selection.lowerBound, to: selection.upperBound, first: first)
    let asked = UnsafeMutableBufferPointer(start: attributes, count: Int(count))
    var bits: UInt32 = 0
    for attribute in asked {
        switch attribute.tag {
        case 0x666F_6E74 where result.mode.contains(.font): bits |= 1
        case 0x7369_7A65 where result.mode.contains(.size): bits |= 2
        case 0x6661_6365 where result.mode.contains(.face): bits |= 4
        case 0x6B6C_6F72 where result.mode.contains(.color): bits |= 8
        default: break
        }
    }
    fill(asked, from: result.style)
    flags.pointee = bits
    return noError
}

/// TXNCountRunsInRange: how many style runs a range covers.
@c(TXNCountRunsInRange)
public func txnCountRunsInRange(_ object: HIToolboxHeaders.TXNObject?, _ start: UInt32, _ end: UInt32,
                                _ count: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let found = frame(object), let count, let chosen = range(found, start, end) else { return parameterError }
    count.pointee = UInt(found.document.runRanges(in: chosen).count)
    return noError
}

/// TXNGetIndexedRunInfoFromRange: one of a range's runs: where it starts
/// and ends in the text, that it's text, and its attributes.
@c(TXNGetIndexedRunInfoFromRange)
public func txnGetIndexedRunInfoFromRange(_ object: HIToolboxHeaders.TXNObject?, _ index: UInt, _ start: UInt32, _ end: UInt32,
                                          _ runStart: UnsafeMutablePointer<UInt32>?, _ runEnd: UnsafeMutablePointer<UInt32>?,
                                          _ type: UnsafeMutablePointer<UInt32>?, _ count: UInt,
                                          _ attributes: UnsafeMutablePointer<TXNTypeAttributes>?) -> Int32 {
    guard let found = frame(object), let chosen = range(found, start, end) else { return parameterError }
    let runs = found.document.runRanges(in: chosen)
    guard index < UInt(runs.count) else { return runIndexOutOfBounds }
    let run = runs[Int(index)]
    runStart?.pointee = UInt32(run.range.lowerBound)
    runEnd?.pointee = UInt32(run.range.upperBound)
    type?.pointee = textData
    if let attributes { fill(UnsafeMutableBufferPointer(start: attributes, count: Int(count)), from: run.style) }
    return noError
}

/// TXNSetBackground: the color the view is erased with.
@c(TXNSetBackground)
public func txnSetBackground(_ object: HIToolboxHeaders.TXNObject?, _ background: UnsafePointer<TXNBackground>?) -> Int32 {
    guard let found = frame(object), let background, background.pointee.bgType == 1 else { return parameterError }
    found.background = background.pointee.bg.color
    draw(found)
    return noError
}

// MARK: Controls

private enum ControlTag: UInt32 {
    case lineDirection = 0x6C6E_6472, justification = 0x6A75_7374, privileges = 0x696F_7076, selectionState = 0x736C_7374
    case inlineState = 0x696E_7374, wordWrap = 0x7777_7273, autoIndent = 0x6175_696E, refCon = 0x7266_636E
    case fontSubstitution = 0x6653_7562, noUserIO = 0x6E75_696F, carbonEvents = 0x6362_6362
    case selectionWhenInactive = 0x6473_6C6E, dragAndDrop = 0x6472_6167, singleLevelUndo = 0x756E_646F
    case visibility = 0x7669_7362, autoScroll = 0x7362_6576
}

private func setControl(_ found: TextFrame, _ tag: ControlTag, _ value: UInt) {
    let document = found.document
    switch tag {
    case .lineDirection, .privileges, .fontSubstitution: document.setControl(tag.rawValue, value: value)
    case .wordWrap:
        document.setControl(tag.rawValue, value: value)
    case .justification: found.justification = value
    case .selectionState: found.selectionShown = value != 0
    case .inlineState, .carbonEvents: break
    case .autoIndent: found.autoIndent = value
    case .refCon: found.refCon = value
    case .noUserIO: found.noUserIO = value
    case .selectionWhenInactive: found.drawsSelectionInactive = value != 0
    case .dragAndDrop: found.dragDisabled = value
    case .singleLevelUndo: found.singleLevelUndo = value
    case .visibility: found.visible = value == 0
    case .autoScroll: found.autoScroll = value
    }
}

private func control(_ found: TextFrame, _ tag: ControlTag) -> UInt {
    let document = found.document
    switch tag {
    case .lineDirection: return document.lineDirection
    case .justification: return found.justification
    case .privileges: return document.readOnly ? 1 : 0
    case .selectionState: return found.selectionShown ? 1 : 0
    case .inlineState: return 0
    case .wordWrap: return document.wraps ? 0 : 1
    case .autoIndent: return found.autoIndent
    case .refCon: return found.refCon
    case .fontSubstitution: return document.substitutesFonts ? 1 : 0
    case .noUserIO: return found.noUserIO
    case .carbonEvents: return 0
    case .selectionWhenInactive: return found.drawsSelectionInactive ? 1 : 0
    case .dragAndDrop: return found.dragDisabled
    case .singleLevelUndo: return found.singleLevelUndo
    case .visibility: return found.visible ? 0 : 1
    case .autoScroll: return found.autoScroll
    }
}

private func resetControls(_ found: TextFrame) {
    found.document.resetControls()
    found.justification = 0
    found.selectionShown = true
    found.autoIndent = 0
    found.noUserIO = 0
    found.drawsSelectionInactive = false
    found.dragDisabled = 0
    found.singleLevelUndo = 0
    found.visible = true
    found.autoScroll = 0
}

/// TXNSetTXNObjectControls: settings by tag, after putting all back to
/// their defaults if asked; tabs and margins aren't kept yet.
@c(TXNSetTXNObjectControls)
public func txnSetTXNObjectControls(_ object: HIToolboxHeaders.TXNObject?, _ clearAll: UInt8, _ count: UInt,
                                    _ tags: UnsafePointer<UInt32>?, _ values: UnsafePointer<TXNControlData>?) -> Int32 {
    guard let found = frame(object) else { return parameterError }
    if clearAll != 0 { resetControls(found) }
    guard count > 0 else { return noError }
    guard let tags, let values else { return parameterError }
    var status = noError
    for index in 0 ..< Int(count) {
        guard let tag = ControlTag(rawValue: tags[index]) else {
            status = parameterError
            continue
        }
        setControl(found, tag, values[index].uValue)
    }
    changed(found)
    return status
}

/// TXNGetTXNObjectControls: settings by tag.
@c(TXNGetTXNObjectControls)
public func txnGetTXNObjectControls(_ object: HIToolboxHeaders.TXNObject?, _ count: UInt, _ tags: UnsafePointer<UInt32>?,
                                    _ values: UnsafeMutablePointer<TXNControlData>?) -> Int32 {
    guard let found = frame(object), let tags, let values else { return parameterError }
    var status = noError
    for index in 0 ..< Int(count) {
        guard let tag = ControlTag(rawValue: tags[index]) else {
            status = parameterError
            continue
        }
        values[index].uValue = control(found, tag)
    }
    return status
}

// MARK: Lines

@c(TXNGetLineCount)
public func txnGetLineCount(_ object: HIToolboxHeaders.TXNObject?, _ count: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let found = frame(object), let count else { return parameterError }
    count.pointee = UInt(max(found.layout.lineCount, 1))
    return noError
}

/// TXNGetLineMetrics: a line's width and height, as Fixed.
@c(TXNGetLineMetrics)
public func txnGetLineMetrics(_ object: HIToolboxHeaders.TXNObject?, _ line: UInt, _ width: UnsafeMutablePointer<Int32>?,
                              _ height: UnsafeMutablePointer<Int32>?) -> Int32 {
    guard let found = frame(object), Int(line) < max(found.layout.lineCount, 1) else { return parameterError }
    let index = Int(line)
    let wide = found.layout.width(from: found.layout.start(ofLine: index), to: found.layout.end(ofLine: index, trimming: true))
    width?.pointee = Int32(clamping: wide << 16)
    height?.pointee = Int32(clamping: lineHeight(found, index) << 16)
    return noError
}

// MARK: Frames

@c(TXNGetViewRect)
public func txnGetViewRect(_ object: HIToolboxHeaders.TXNObject?, _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) {
    guard let found = frame(object), let output else { return }
    output.pointee = rect(found.document.view)
}

@c(TXNSetViewRect)
public func txnSetViewRect(_ object: HIToolboxHeaders.TXNObject?, _ view: UnsafePointer<HIToolboxHeaders.Rect>?) {
    guard let found = frame(object), let view else { return }
    found.document.setRectBounds(view: rect(view.pointee), destination: nil)
}

private func setBounds(_ found: TextFrame, view: GraphiteCore.Rect?, destination: GraphiteText.TXNLongRect?, update: Bool) {
    found.document.setRectBounds(view: view, destination: destination)
    relayout(found)
    if update { draw(found) }
}

/// TXNSetRectBounds: a new view, destination, or both.
@c(TXNSetRectBounds)
public func txnSetRectBounds(_ object: HIToolboxHeaders.TXNObject?, _ view: UnsafePointer<HIToolboxHeaders.Rect>?,
                             _ destination: UnsafePointer<HIToolboxHeaders.TXNLongRect>?, _ update: UInt8) {
    guard let found = frame(object) else { return }
    setBounds(found, view: view.map { rect($0.pointee) }, destination: destination.map { longRect($0.pointee) }, update: update != 0)
}

@c(TXNSetHIRectBounds)
public func txnSetHIRectBounds(_ object: HIToolboxHeaders.TXNObject?, _ view: UnsafePointer<HIRect>?,
                               _ destination: UnsafePointer<HIRect>?, _ update: UInt8) {
    guard let found = frame(object) else { return }
    setBounds(found, view: view.map { shortRect(longRect($0.pointee)) }, destination: destination.map { longRect($0.pointee) },
              update: update != 0)
}

/// TXNGetRectBounds: the view, the destination, and the rectangle the
/// text fills.
@c(TXNGetRectBounds)
public func txnGetRectBounds(_ object: HIToolboxHeaders.TXNObject?, _ view: UnsafeMutablePointer<HIToolboxHeaders.Rect>?,
                             _ destination: UnsafeMutablePointer<HIToolboxHeaders.TXNLongRect>?,
                             _ text: UnsafeMutablePointer<HIToolboxHeaders.TXNLongRect>?) -> Int32 {
    guard let found = frame(object) else { return parameterError }
    view?.pointee = rect(found.document.view)
    destination?.pointee = longRect(found.document.destination)
    text?.pointee = longRect(found.document.textBounds)
    return noError
}

/// TXNGetHIRect: the view, destination or text rectangle; there are no
/// scroll bars.
@c(TXNGetHIRect)
public func txnGetHIRect(_ object: HIToolboxHeaders.TXNObject?, _ which: UInt32, _ output: UnsafeMutablePointer<HIRect>?) -> Int32 {
    guard let found = frame(object), let output else { return parameterError }
    let box: GraphiteText.TXNLongRect
    switch which {
    case 0: box = GraphiteText.TXNLongRect(found.document.view)
    case 1: box = found.document.destination
    case 2: box = found.document.textBounds
    default: return parameterError
    }
    output.pointee = hiRect(top: Int(box.top), left: Int(box.left), bottom: Int(box.bottom), right: Int(box.right))
    return noError
}

/// TXNResizeFrame: the view a new size from its top left; a wrapping
/// destination takes the new width.
@c(TXNResizeFrame)
public func txnResizeFrame(_ object: HIToolboxHeaders.TXNObject?, _ width: UInt32, _ height: UInt32, _ frameID: UInt32) {
    guard let found = frame(object) else { return }
    var view = found.document.view
    view.right = view.left &+ Int16(clamping: width)
    view.bottom = view.top &+ Int16(clamping: height)
    var box = found.document.destination
    box.right = box.left &+ Int32(clamping: width)
    setBounds(found, view: view, destination: box, update: true)
}

/// Changes the size of the object's window, and of the object with it if it
/// fills the window.
private func resizeWindow(_ object: HIToolboxHeaders.TXNObject?, _ change: (WindowRef) -> Void) {
    guard let found = frame(object), let window = found.window else { return }
    var bounds = HIToolboxHeaders.Rect()
    getWindowPortBounds(window, &bounds)
    guard found.document.view == rect(bounds) else { return }
    change(window)
    getWindowPortBounds(window, &bounds)
    guard found.document.view != rect(bounds) else { return }
    txnResizeFrame(object, UInt32(bounds.right - bounds.left), UInt32(bounds.bottom - bounds.top), found.frameID)
}

/// TXNGrowWindow: follows the mouse from the grow box, then gives the window
/// that size. An object in part of its window leaves it alone.
@c(TXNGrowWindow)
public func txnGrowWindow(_ object: HIToolboxHeaders.TXNObject?, _ event: UnsafePointer<EventRecord>?) {
    guard let event else { return }
    resizeWindow(object) { window in
        let size = growWindow(window, event.pointee.where, nil)
        guard size != 0 else { return }
        sizeWindow(window, Int16(truncatingIfNeeded: size), Int16(truncatingIfNeeded: size >> 16), 1)
    }
}

/// TXNZoomWindow: the window to its other state, by FindWindow's part. An
/// object in part of its window leaves it alone.
@c(TXNZoomWindow)
public func txnZoomWindow(_ object: HIToolboxHeaders.TXNObject?, _ part: Int16) {
    resizeWindow(object) { zoomWindow($0, part, 0) }
}

/// TXNSetFrameBounds: the view and destination both a new rectangle.
@c(TXNSetFrameBounds)
public func txnSetFrameBounds(_ object: HIToolboxHeaders.TXNObject?, _ top: Int32, _ left: Int32, _ bottom: Int32, _ right: Int32,
                              _ frameID: UInt32) {
    guard let found = frame(object) else { return }
    let box = GraphiteText.TXNLongRect(top: top, left: left, bottom: bottom, right: right)
    setBounds(found, view: shortRect(box), destination: box, update: true)
}

/// TXNRecalcTextLayout: the lines broken again.
@c(TXNRecalcTextLayout)
public func txnRecalcTextLayout(_ object: HIToolboxHeaders.TXNObject?) {
    guard let found = frame(object) else { return }
    relayout(found)
}

/// TXNScroll: the text moved by pixels, lines or views (down and right
/// for positive values), no further than its ends; the distance moved,
/// in the same units.
@c(TXNScroll)
public func txnScroll(_ object: HIToolboxHeaders.TXNObject?, _ verticalUnit: UInt32, _ horizontalUnit: UInt32,
                      _ vertical: UnsafeMutablePointer<Int>?, _ horizontal: UnsafeMutablePointer<Int>?) -> Int32 {
    guard let found = frame(object), verticalUnit <= 2, horizontalUnit <= 2 else { return parameterError }
    let view = found.document.view
    func pixels(_ value: Int, _ unit: UInt32, height: Bool) -> Int {
        switch unit {
        case 1: value * found.defaultHeight
        case 2: value * (height ? Int(view.bottom) - Int(view.top) : Int(view.right) - Int(view.left))
        default: value
        }
    }
    func units(_ value: Int, _ unit: UInt32, height: Bool) -> Int {
        let size = pixels(1, unit, height: height)
        return size == 0 ? 0 : value / size
    }
    let moved = scroll(found, vertically: pixels(vertical?.pointee ?? 0, verticalUnit, height: true),
                       horizontally: pixels(horizontal?.pointee ?? 0, horizontalUnit, height: false))
    vertical?.pointee = units(moved.0, verticalUnit, height: true)
    horizontal?.pointee = units(moved.1, horizontalUnit, height: false)
    return noError
}

/// TXNRegisterScrollInfoProc: a procedure told where the text is after it
/// scrolls.
@c(TXNRegisterScrollInfoProc)
public func txnRegisterScrollInfoProc(_ object: HIToolboxHeaders.TXNObject?, _ procedure: TXNScrollInfoUPP?, _ refCon: SRefCon?) {
    guard let found = frame(object) else { return }
    found.scrollProc = procedure
    found.scrollRefCon = refCon
}

// MARK: Points

/// TXNPointToOffset: the offset nearest a point in the port.
@c(TXNPointToOffset)
public func txnPointToOffset(_ object: HIToolboxHeaders.TXNObject?, _ location: HIToolboxHeaders.Point,
                             _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let found = frame(object), let output else { return parameterError }
    output.pointee = UInt32(offset(found, at: point(location)))
    return noError
}

/// TXNOffsetToPoint: where an offset is drawn, at the top of its line.
@c(TXNOffsetToPoint)
public func txnOffsetToPoint(_ object: HIToolboxHeaders.TXNObject?, _ at: UInt32,
                             _ output: UnsafeMutablePointer<HIToolboxHeaders.Point>?) -> Int32 {
    guard let found = frame(object), let output, let chosen = found.document.range(from: at, to: at) else { return parameterError }
    output.pointee = point(place(found, chosen.lowerBound).point)
    return noError
}

@c(TXNHIPointToOffset)
public func txnHIPointToOffset(_ object: HIToolboxHeaders.TXNObject?, _ location: UnsafePointer<HIPoint>?,
                               _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let found = frame(object), let location, let output else { return parameterError }
    let local = GraphiteCore.Point(v: Int16(clamping: Int(location.pointee.y.rounded(.down))),
                                   h: Int16(clamping: Int(location.pointee.x.rounded(.down))))
    output.pointee = UInt32(offset(found, at: local))
    return noError
}

@c(TXNOffsetToHIPoint)
public func txnOffsetToHIPoint(_ object: HIToolboxHeaders.TXNObject?, _ at: UInt32, _ output: UnsafeMutablePointer<HIPoint>?) -> Int32 {
    guard let found = frame(object), let output, let chosen = found.document.range(from: at, to: at) else { return parameterError }
    let placed = place(found, chosen.lowerBound).point
    output.pointee.x = .init(Int(placed.h))
    output.pointee.y = .init(Int(placed.v))
    return noError
}

// MARK: Settings kept for the program

@c(TXNSetCommandEventSupport)
public func txnSetCommandEventSupport(_ object: HIToolboxHeaders.TXNObject?, _ options: UInt32) -> Int32 {
    guard let found = frame(object) else { return parameterError }
    found.commandSupport = options
    return noError
}

@c(TXNGetCommandEventSupport)
public func txnGetCommandEventSupport(_ object: HIToolboxHeaders.TXNObject?, _ options: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let found = frame(object), let options else { return parameterError }
    options.pointee = found.commandSupport
    return noError
}

/// TXNSetSpellCheckAsYouType: kept; there's no spelling checker.
@c(TXNSetSpellCheckAsYouType)
public func txnSetSpellCheckAsYouType(_ object: HIToolboxHeaders.TXNObject?, _ on: UInt8) -> Int32 {
    guard let found = frame(object) else { return parameterError }
    found.spellChecks = on != 0
    return noError
}

@c(TXNGetSpellCheckAsYouType)
public func txnGetSpellCheckAsYouType(_ object: HIToolboxHeaders.TXNObject?) -> UInt8 { frame(object)?.spellChecks ?? false ? 1 : 0 }

@c(TXNSetEventTarget)
public func txnSetEventTarget(_ object: HIToolboxHeaders.TXNObject?, _ target: OpaquePointer?) -> Int32 {
    guard let found = frame(object) else { return parameterError }
    found.eventTarget = target
    return noError
}

@c(TXNGetEventTarget)
public func txnGetEventTarget(_ object: HIToolboxHeaders.TXNObject?, _ target: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let found = frame(object), let target else { return parameterError }
    target.pointee = found.eventTarget
    return noError
}

/// TXNGetAccessibilityHIObject: the object that stands for the text to accessibility, for a view to make its
/// child and install handlers on. It is made when first asked for, is the same one each time after, and goes
/// with the text object. Nothing here asks it about the text, as there is no accessibility engine.
@c(TXNGetAccessibilityHIObject)
public func txnGetAccessibilityHIObject(_ object: HIToolboxHeaders.TXNObject?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = nil
    guard let found = frame(object) else { return parameterError }
    if found.accessibleObject == 0 {
        // Which class the object is of isn't documented, so it is of none.
        guard let made = makeToolboxObject(classIdentifier: nil) else { return -108 }
        found.accessibleObject = made.address
    }
    output.pointee = OpaquePointer(bitPattern: found.accessibleObject)
    return noError
}

/// TXNSetFontDefaults: the object's default fonts by encoding, kept.
@c(TXNSetFontDefaults)
public func txnSetFontDefaults(_ object: HIToolboxHeaders.TXNObject?, _ count: UInt,
                               _ fonts: UnsafePointer<TXNMacOSPreferredFontDescription>?) -> Int32 {
    guard let found = frame(object) else { return parameterError }
    found.fontDefaults = fonts.map { Array(UnsafeBufferPointer(start: $0, count: Int(count))) } ?? []
    return noError
}

/// TXNGetFontDefaults: how many default fonts there are, or as many of
/// them as there's room for.
@c(TXNGetFontDefaults)
public func txnGetFontDefaults(_ object: HIToolboxHeaders.TXNObject?, _ count: UnsafeMutablePointer<UInt>?,
                               _ fonts: UnsafeMutablePointer<TXNMacOSPreferredFontDescription>?) -> Int32 {
    guard let found = frame(object), let count else { return parameterError }
    guard let fonts else {
        count.pointee = UInt(found.fontDefaults.count)
        return noError
    }
    let copied = min(Int(count.pointee), found.fontDefaults.count)
    for index in 0 ..< copied { fonts[index] = found.fontDefaults[index] }
    count.pointee = UInt(copied)
    return noError
}

// MARK: In a view

/// Puts a text object in a view.
func hostText(_ object: UInt, _ host: TextHost) { frames[object]?.host = host }

/// Brings a view's text object up to date with the view: its window, its
/// place there, and whether it has the focus. The text keeps how far it has
/// scrolled.
func placeText(_ object: UInt, window: OpaquePointer?, view: GraphiteCore.Rect, isFocused: Bool) {
    guard let found = frames[object] else { return }
    found.focused = isFocused
    if found.window != window || found.port == nil {
        attach(found, window: window, port: window.flatMap { getWindowPort($0) }, sizeToPort: false)
    }
    let document = found.document, box = document.destination
    guard document.view != view else { return }
    let place = TextViewPlace(view: document.view, top: Int(box.top), left: Int(box.left)).moved(to: view)
    let width = document.wraps ? Int32(view.right) - Int32(view.left) : box.right - box.left
    document.setRectBounds(view: view, destination: GraphiteText.TXNLongRect(top: Int32(clamping: place.top), left: Int32(clamping: place.left),
        bottom: Int32(clamping: place.top) &+ (Int32(view.bottom) - Int32(view.top)), right: Int32(clamping: place.left) &+ width))
    relayout(found)
    // A taller view may leave room after the text's end.
    found.isHostDrawing = true
    let port = found.port
    found.port = nil
    scroll(found, vertically: 0, horizontally: 0)
    found.port = port
    found.isHostDrawing = false
}

/// Draws a text object as part of its view.
func drawHostedText(_ object: UInt) {
    guard let found = frames[object], !found.isHostDrawing else { return }
    found.isHostDrawing = true
    draw(found)
    found.isHostDrawing = false
}

/// What a scroll view is told of a text object.
func textExtent(_ object: UInt) -> ScrollExtent? {
    guard let found = frames[object] else { return nil }
    let document = found.document
    return TextViewPlace(view: document.view, top: Int(document.destination.top), left: Int(document.destination.left))
        .extent(width: document.wraps ? 0 : Int(document.textBounds.right) - Int(document.textBounds.left),
                height: found.layout.height(lineHeight: found.defaultHeight), lineHeight: found.defaultHeight)
}

/// Scrolls a text object to show from a place, no further than its ends.
func scrollText(_ object: UInt, to origin: ViewPoint) {
    guard let found = frames[object] else { return }
    let box = found.document.destination
    let distance = TextViewPlace(view: found.document.view, top: Int(box.top), left: Int(box.left)).distance(to: origin)
    scroll(found, vertically: distance.down, horizontally: distance.right)
}

/// Whether a view's text object erases behind its text.
func setTextErases(_ object: UInt, _ erases: Bool) { frames[object]?.erases = erases }

/// A text object's selection, and its text.
func textSelection(_ object: UInt) -> Range<Int> { frames[object]?.document.selection ?? 0 ..< 0 }

func textUnits(_ object: UInt) -> [UInt16] { frames[object]?.document.units ?? [] }
// MARK: Drags

/// The text of a drag's items, one after another, or nil if one has none.
private func text(of drag: DragRef?) -> [UInt16]? {
    var count: UInt16 = 0
    guard countDragItems(drag, &count) == 0, count > 0 else { return nil }
    var units: [UInt16] = []
    for index in 1 ... count {
        var item: DragItemRef?
        guard getDragItemReferenceNumber(drag, index, &item) == 0 else { return nil }
        let decoded = [unicodeData, textData].lazy.compactMap { type -> String? in
            var size = 0
            guard getFlavorDataSize(drag, item, type, &size) == 0 else { return nil }
            var bytes = [UInt8](repeating: 0, count: max(size, 1))
            guard bytes.withUnsafeMutableBytes({ getFlavorData(drag, item, type, $0.baseAddress, &size, 0) }) == 0 else { return nil }
            return bytes.prefix(size).withUnsafeBytes { Document.decode($0, type: type) }
        }.first
        guard let decoded else { return nil }
        units += Array(decoded.utf16)
    }
    return units
}

/// Whether every item of a drag has text, without asking for the text.
private func hasText(_ drag: DragRef?) -> Bool {
    var count: UInt16 = 0
    guard countDragItems(drag, &count) == 0, count > 0 else { return false }
    return (1 ... count).allSatisfy { index in
        var item: DragItemRef?, flags: UInt32 = 0
        guard getDragItemReferenceNumber(drag, index, &item) == 0 else { return false }
        return getFlavorFlags(drag, item, unicodeData, &flags) == 0 || getFlavorFlags(drag, item, textData, &flags) == 0
    }
}

/// The offset under a drag's mouse, or nil outside the view.
private func dropOffset(_ found: TextFrame, _ drag: DragRef?) -> Int? {
    var mouse = HIToolboxHeaders.Point()
    guard getDragMouse(drag, &mouse, nil) == 0 else { return nil }
    inPort(found) { GlobalToLocal(&mouse) }
    let view = found.document.view
    guard mouse.h >= view.left, mouse.h < view.right, mouse.v >= view.top, mouse.v < view.bottom else { return nil }
    return offset(found, at: point(mouse))
}

/// TXNDragTracker: highlights the view while text that can be dropped is
/// over it, and refuses a drag without text.
@c(TXNDragTracker)
public func txnDragTracker(_ object: HIToolboxHeaders.TXNObject?, _ frameID: UInt32, _ message: Int16, _ window: WindowRef?,
                           _ drag: DragRef?, _ isOtherObject: UInt8) -> Int16 {
    guard let found = frame(object) else { return Int16(parameterError) }
    guard found.dragDisabled == 0, hasText(drag) else { return dragNotAccepted }
    // Leaving the window or the handler, or over another part of the window.
    guard message != 4, message != 5, dropOffset(found, drag) != nil else { return hideDragHilite(drag) }
    guard message == 3 else { return 0 }
    let region = NewRgn()
    defer { DisposeRgn(region) }
    var view = rect(found.document.view)
    RectRgn(region, &view)
    return showDragHilite(drag, region, 1)
}

/// TXNDragReceiver: the drag's text put where the mouse is, as one step to
/// undo.
@c(TXNDragReceiver)
public func txnDragReceiver(_ object: HIToolboxHeaders.TXNObject?, _ frameID: UInt32, _ window: WindowRef?, _ drag: DragRef?,
                            _ isOtherObject: UInt8) -> Int16 {
    guard let found = frame(object) else { return Int16(parameterError) }
    guard found.dragDisabled == 0, let place = dropOffset(found, drag), let units = text(of: drag) else { return dragNotAccepted }
    let before = found.document.selection
    found.document.choose(place ..< place)
    guard found.document.type(units, action: .drop) else {
        found.document.choose(before)
        return dragNotAccepted
    }
    changed(found)
    return 0
}

// MARK: Text boxes

/// Text in the current port's font: broken to the box unless told not to,
/// flush left unless told how. A given style can't be read here, so the
/// port's font is used for it too. Turned text and text in a CGContext are
/// refused.
private func drawTextBox(_ text: String, _ box: UnsafeMutablePointer<HIToolboxHeaders.Rect>?,
                         _ options: UnsafePointer<TXNTextBoxOptionsData>?) -> Int32 {
    guard let box else { return parameterError }
    let tags = options?.pointee.optionTags ?? 0
    guard tags & 0b1001_1000 == 0 else { return disabledFunctionality }
    var area = box.pointee
    var info = FontInfo(ascent: 9, descent: 2, widMax: 0, leading: 0)
    GetFontInfo(&info)
    func bytes(_ text: String) -> [UInt8] { Document.romanBytes(Array(text.utf16)) }
    let flushness = tags & 1 != 0 ? Double(options?.pointee.flushness ?? 0) / Double(1 << 30) : 0
    let laid = TextBox(text, width: Int(area.right) - Int(area.left), wraps: tags & 0x200 == 0, flushness: flushness,
                       lineHeight: Int(info.ascent) + Int(info.descent) + Int(info.leading)) { line in
        let line = bytes(line)
        return line.withUnsafeBytes { Double(TextWidth($0.baseAddress, 0, Int16(clamping: line.count))) }
    }
    if tags & 0x40 == 0 {
        let clip = NewRgn(), inside = NewRgn()
        GetClip(clip)
        RectRgn(inside, &area)
        SectRgn(clip, inside, inside)
        SetClip(inside)
        for line in laid.lines {
            let shown = bytes(line.text)
            guard !shown.isEmpty else { continue }
            MoveTo(Int16(clamping: Int(area.left) + line.left), Int16(clamping: Int(area.top) + line.top + Int(info.ascent)))
            shown.withUnsafeBytes { DrawText($0.baseAddress, 0, Int16(clamping: shown.count)) }
        }
        SetClip(clip)
        DisposeRgn(clip)
        DisposeRgn(inside)
    }
    if tags & 0x20 == 0 {
        area.left = Int16(clamping: Int(area.left) + laid.left)
        area.right = Int16(clamping: Int(area.left) + laid.width)
        area.bottom = Int16(clamping: Int(area.top) + laid.height)
        box.pointee = area
    }
    return noError
}

/// TXNDrawUnicodeTextBox: UTF-16 text drawn once in a rectangle, which
/// becomes the smallest around the text.
@c(TXNDrawUnicodeTextBox)
public func txnDrawUnicodeTextBox(_ text: UnsafePointer<UInt16>?, _ count: UInt, _ box: UnsafeMutablePointer<HIToolboxHeaders.Rect>?,
                                  _ style: OpaquePointer?, _ options: UnsafePointer<TXNTextBoxOptionsData>?) -> Int32 {
    guard let text else { return parameterError }
    return drawTextBox(String(decoding: UnsafeBufferPointer(start: text, count: Int(count)), as: UTF16.self), box, options)
}

/// TXNDrawCFStringTextBox: a string drawn once in a rectangle, which
/// becomes the smallest around the text.
@c(TXNDrawCFStringTextBox)
public func txnDrawCFStringTextBox(_ source: UnsafeRawPointer?, _ box: UnsafeMutablePointer<HIToolboxHeaders.Rect>?,
                                   _ style: OpaquePointer?, _ options: UnsafePointer<TXNTextBoxOptionsData>?) -> Int32 {
    guard let text = string(source) else { return parameterError }
    return drawTextBox(text, box, options)
}

/// GetTextAndEncodingFromCFString: a string's first run of Mac OS Roman
/// text, as much as there is room for.
@c(GetTextAndEncodingFromCFString)
public func getTextAndEncodingFromCFString(_ source: UnsafeRawPointer?, _ output: UnsafeMutablePointer<UInt8>?, _ room: UInt,
                                           _ length: UnsafeMutablePointer<UInt>?, _ encoding: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let text = string(source), let output else { return parameterError }
    let bytes = SingleEncodingText.roman(text).prefix(Int(clamping: room))
    for (index, byte) in bytes.enumerated() { output[index] = byte }
    length?.pointee = UInt(bytes.count)
    encoding?.pointee = 0
    return noError
}
#endif
