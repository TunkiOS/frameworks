// Theme text for the 32-bit HIToolbox's Appearance Manager off Apple
// platforms. GraphiteAppearance names the theme's fonts and breaks and cuts
// text; QuickDraw measures it in the current port, in the theme font's
// size and style, and draws it there. Text comes as Core Foundation
// strings and is drawn in Mac OS Roman.

#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CoreFoundation
import GraphiteAppearance
import GraphiteCore
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
private let memoryFull: Int32 = -108

/// kThemeCurrentPortFont: whatever font the current port has.
private let currentPortFont: UInt16 = 200
/// truncMiddle; anything else cuts at the end.
private let truncateMiddle: Int16 = 0x4000

/// A font the text is set in: a theme font, or the current port's.
private struct Face {
    var family: Int16
    var size: Int16
    var style: UInt8
    var lineHeight: Int
    var ascent: Int

    /// nil for an ID that is no font.
    init?(id: UInt16) {
        if id == currentPortFont {
            var port: GrafPtr?
            GetPort(&port)
            guard port != nil else { return nil }
            let size = GetPortTextSize(port)
            family = GetPortTextFont(port)
            self.size = size == 0 ? 12 : size
            style = UInt8(truncatingIfNeeded: GetPortTextFace(port))
            lineHeight = 0
            ascent = 0
            var info = FontInfo(ascent: 0, descent: 0, widMax: 0, leading: 0)
            apply { GetFontInfo(&info) }
            lineHeight = Int(info.ascent) + Int(info.descent) + Int(info.leading)
            ascent = Int(info.ascent)
        } else {
            guard let font = ThemeFont(id: id) else { return nil }
            // The theme's family is the system font's here.
            family = 0
            size = font.size
            style = font.style
            lineHeight = font.lineHeight
            ascent = font.ascent
        }
    }

    /// Runs work with the current port in this font, putting its own back.
    func apply<T>(_ work: () -> T) -> T {
        var port: GrafPtr?
        GetPort(&port)
        let saved = (GetPortTextFont(port), GetPortTextFace(port), GetPortTextSize(port))
        TextFont(family)
        TextFace(StyleParameter(style))
        TextSize(size)
        let result = work()
        TextFont(saved.0)
        TextFace(saved.1)
        TextSize(saved.2)
        return result
    }

    /// How wide text is in this font, in the current port.
    func measure(_ text: String) -> Double {
        let bytes = roman(text)
        guard !bytes.isEmpty else { return 0 }
        return apply { bytes.withUnsafeBytes { Double(TextWidth($0.baseAddress, 0, Int16(clamping: bytes.count))) } }
    }
}

/// Text in Mac OS Roman, a question mark for what it lacks.
private func roman(_ text: String) -> [UInt8] {
    Array(text.map { MacRoman.encode(String($0)) ?? [UInt8(ascii: "?")] }.joined())
}

/// The lines text is broken into: only where it breaks itself, or also
/// where a line would pass a width.
private func lines(_ text: String, wrapping width: Int?, _ face: Face) -> [String] {
    ThemeText.lines(text, width: width.map(Double.init), measure: face.measure)
}

// MARK: Fonts

/// GetThemeFont: a theme font's family name, size and style.
@c(GetThemeFont)
public func getThemeFont(_ id: UInt16, _ script: Int16, _ name: UnsafeMutablePointer<UInt8>?,
                         _ size: UnsafeMutablePointer<Int16>?, _ style: UnsafeMutablePointer<UInt8>?) -> Int32 {
    guard let font = ThemeFont(id: id) else { return parameterError }
    if let name {
        let bytes = Array(ThemeFont.family.utf8.prefix(255))
        name[0] = UInt8(bytes.count)
        for (index, byte) in bytes.enumerated() { name[index + 1] = byte }
    }
    size?.pointee = font.size
    style?.pointee = font.style
    return noError
}

/// UseThemeFont: the current port set in a theme font.
@c(UseThemeFont)
public func useThemeFont(_ id: UInt16, _ script: Int16) -> Int32 {
    guard id != currentPortFont else { return noError }
    guard let face = Face(id: id) else { return parameterError }
    TextFont(face.family)
    TextFace(StyleParameter(face.style))
    TextSize(face.size)
    return noError
}

/// GetThemeTextShadowOutset: the theme's text has no shadow.
@c(GetThemeTextShadowOutset)
public func getThemeTextShadowOutset(_ id: UInt16, _ state: UInt32, _ outset: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    guard let outset else { return parameterError }
    outset.pointee = HIToolboxHeaders.Rect()
    return noError
}

// MARK: Text

/// GetThemeTextDimensions: the text's height, and its width unless it
/// wraps to the width given; the baseline is the first line's, from the
/// bottom of the last.
@c(GetThemeTextDimensions)
public func getThemeTextDimensions(_ source: UnsafeRawPointer?, _ id: UInt16, _ state: UInt32, _ wraps: UInt8,
                                   _ bounds: UnsafeMutablePointer<HIToolboxHeaders.Point>?,
                                   _ baseline: UnsafeMutablePointer<Int16>?) -> Int32 {
    guard let text = string(source), let bounds, let face = Face(id: id) else { return parameterError }
    let set = lines(text, wrapping: wraps != 0 ? Int(bounds.pointee.h) : nil, face)
    let height = set.count * face.lineHeight
    bounds.pointee.v = Int16(clamping: height)
    if wraps == 0 { bounds.pointee.h = Int16(clamping: Int((set.map(face.measure).max() ?? 0).rounded(.up))) }
    baseline?.pointee = height == 0 ? 0 : Int16(clamping: face.ascent - height)
    return noError
}

/// DrawThemeTextBox: the text from the top of a rectangle of the current
/// port, aligned in its width and kept inside it. Drawing in a CGContext
/// is not supported here.
@c(DrawThemeTextBox)
public func drawThemeTextBox(_ source: UnsafeRawPointer?, _ id: UInt16, _ state: UInt32, _ wraps: UInt8,
                             _ box: UnsafePointer<HIToolboxHeaders.Rect>?, _ just: Int16, _ context: UnsafeMutableRawPointer?) -> Int32 {
    guard context == nil, let text = string(source), let box, let face = Face(id: id) else { return parameterError }
    var area = box.pointee
    let width = Int(area.right) - Int(area.left)
    let set = lines(text, wrapping: wraps != 0 ? width : nil, face)
    let clip = NewRgn()
    GetClip(clip)
    let inside = NewRgn()
    RectRgn(inside, &area)
    SectRgn(clip, inside, inside)
    SetClip(inside)
    face.apply {
        for (index, line) in set.enumerated() {
            let room = width - Int(face.measure(line).rounded())
            let inset = just == 1 ? room / 2 : just == -1 ? room : 0
            let bytes = roman(line)
            MoveTo(Int16(clamping: Int(area.left) + inset), Int16(clamping: Int(area.top) + face.ascent + index * face.lineHeight))
            if !bytes.isEmpty { bytes.withUnsafeBytes { DrawText($0.baseAddress, 0, Int16(clamping: bytes.count)) } }
        }
    }
    SetClip(clip)
    DisposeRgn(clip)
    DisposeRgn(inside)
    return noError
}

/// TruncateThemeText: the string cut, with an ellipsis at its end or in its
/// middle, to fit a width; left alone if it fits.
@c(TruncateThemeText)
public func truncateThemeText(_ source: UnsafeMutableRawPointer?, _ id: UInt16, _ state: UInt32, _ width: Int16,
                              _ position: Int16, _ truncated: UnsafeMutablePointer<UInt8>?) -> Int32 {
    guard let source, let text = string(source), let face = Face(id: id) else { return parameterError }
    let cut = ThemeText.truncate(text, width: Double(width), at: position == truncateMiddle ? .middle : .end,
                                 measure: face.measure)
    if let cut {
        let characters = Array(cut.utf16)
        guard let made = CFStringCreateWithCharacters(nil, characters, characters.count) else { return memoryFull }
        let target = unsafeBitCast(Unmanaged<CFTypeRef>.fromOpaque(source).takeUnretainedValue(), to: CFMutableString.self)
        CFStringReplaceAll(target, made)
    }
    truncated?.pointee = cut == nil ? 0 : 1
    return noError
}
#endif
