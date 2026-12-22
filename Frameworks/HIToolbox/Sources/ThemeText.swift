#if os(macOS)
import CoreText
import HIToolboxPrivate
#if canImport(HIToolboxHeaders)
import HIToolboxHeaders
#endif

// HIThemeGetTextDimensions over Core Text. Off Apple platforms there is no
// font engine here yet, so this is built on macOS only.

private let paramErr = ThemeStatus.parameter.rawValue
/// memFullErr.
private let memoryFull: Int32 = -108
/// kHIThemeTextTruncationNone.
private let noTruncation: UInt32 = 0

/// Lays a string out in a theme font, wrapped to `width` (0 for one line),
/// or cut to `maxLines` lines with an ellipsis where it is truncated.
private func lines(_ string: CFAttributedString, width: Double, truncation: UInt32, maxLines: UInt32) -> (lines: [CTLine], truncated: Bool) {
    let typesetter = CTTypesetterCreateWithAttributedString(string)
    let length = CFAttributedStringGetLength(string)
    guard width > 0 else {
        return ([CTTypesetterCreateLine(typesetter, CFRange(location: 0, length: length))], false)
    }
    var result: [CTLine] = []
    var start = 0
    while start < length {
        let count = CTTypesetterSuggestLineBreak(typesetter, start, width)
        guard count > 0 else { break }
        result.append(CTTypesetterCreateLine(typesetter, CFRange(location: start, length: count)))
        start += count
    }
    guard truncation != noTruncation, maxLines > 0, result.count > Int(maxLines) || (result.first.map { CTLineGetTypographicBounds($0, nil, nil, nil) > width } ?? false) else {
        return (result, false)
    }
    // Keep the lines that fit, and cut the rest into the last one.
    var kept = Array(result.prefix(Int(maxLines) - 1))
    let rest = CFRange(location: kept.reduce(0) { $0 + CTLineGetStringRange($1).length }, length: 0)
    let tail = CTTypesetterCreateLine(typesetter, CFRange(location: rest.location, length: length - rest.location))
    let ellipsis = CTLineCreateWithAttributedString(CFAttributedStringCreate(nil, "\u{2026}" as CFString,
        CFAttributedStringGetAttributes(string, 0, nil)))
    kept.append(CTLineCreateTruncatedLine(tail, width, .end, ellipsis) ?? tail)
    return (kept, true)
}

/// Measures a string as the theme would draw it.
@c(HIThemeGetTextDimensions)
public func themeTextDimensions(_ text: UnsafeRawPointer?, _ width: CGFloat, _ info: UnsafeMutablePointer<HIThemeTextInfo>?,
                                _ outWidth: UnsafeMutablePointer<CGFloat>?, _ outHeight: UnsafeMutablePointer<CGFloat>?,
                                _ outBaseline: UnsafeMutablePointer<CGFloat>?) -> Int32 {
    guard let text, let info, info.pointee.version <= 1 else { return paramErr }
    let font: CTFont
    switch ThemeText.font(info.pointee.fontID) {
    case .unknown: return paramErr
    case .currentPort:
        // An empty string measures nothing without needing the font.
        outWidth?.pointee = 0
        outHeight?.pointee = 0
        outBaseline?.pointee = 0
        let object = Unmanaged<AnyObject>.fromOpaque(text).takeUnretainedValue()
        let isEmpty = CFGetTypeID(object) == CFStringGetTypeID() && CFStringGetLength((object as! CFString)) == 0
        return isEmpty ? ThemeStatus.noError.rawValue : memoryFull
    case .ui(let type):
        guard let made = CTFontCreateUIFontForLanguage(CTFontUIFontType(rawValue: UInt32(type)) ?? .system, 0, nil) else { return memoryFull }
        font = made
    }
    let object = Unmanaged<AnyObject>.fromOpaque(text).takeUnretainedValue()
    let attributes = [kCTFontAttributeName: font] as CFDictionary
    let string: CFAttributedString
    if CFGetTypeID(object) == CFAttributedStringGetTypeID() {
        let copy = CFAttributedStringCreateMutableCopy(nil, 0, (object as! CFAttributedString))!
        CFAttributedStringSetAttributes(copy, CFRange(location: 0, length: CFAttributedStringGetLength(copy)), attributes, false)
        string = copy
    } else if CFGetTypeID(object) == CFStringGetTypeID() {
        string = CFAttributedStringCreate(nil, (object as! CFString), attributes)
    } else {
        return paramErr
    }
    let truncation = info.pointee.version >= 1 ? UInt32(info.pointee.truncationPosition) : noTruncation
    let laid = lines(string, width: Double(width), truncation: truncation, maxLines: info.pointee.truncationMaxLines)
    let measured = laid.lines.filter { CTLineGetStringRange($0).length > 0 }.map { line -> ThemeText.Line in
        var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
        let width = CTLineGetTypographicBounds(line, &ascent, &descent, &leading)
        return ThemeText.Line(width: width, ascent: Double(ascent), descent: Double(descent), leading: Double(leading))
    }
    let size = ThemeText.dimensions(of: measured)
    outWidth?.pointee = CGFloat(size.width)
    outHeight?.pointee = CGFloat(size.height)
    outBaseline?.pointee = CGFloat(size.baseline)
    if info.pointee.version >= 1 { info.pointee.truncationHappened = DarwinBoolean(laid.truncated) }
    return ThemeStatus.noError.rawValue
}
#endif
