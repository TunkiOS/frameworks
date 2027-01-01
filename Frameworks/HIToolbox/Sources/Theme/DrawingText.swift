// HIToolbox is a macOS framework; the C interface also builds where there is no SDK.
#if os(macOS) || !canImport(Darwin)
import Foundation
import GraphiteAppearance
import HIToolboxPrivate
#if canImport(HIToolboxHeaders)
import HIToolboxHeaders
#endif

// HIThemeDrawTextBox: text in a theme font, set by Core Text in the
// context's fill color. ThemeTextLayout places the lines; Core Text measures
// and draws each one.

/// The Core Foundation and Core Text functions text is set with.
private enum TextCalls {
    typealias Object = UnsafeRawPointer
    static let typeID = drawingSymbol("CFGetTypeID", as: (@convention(c) (Object?) -> UInt).self)
    static let attributedStringTypeID = drawingSymbol("CFAttributedStringGetTypeID", as: (@convention(c) () -> UInt).self)
    static let stringTypeID = drawingSymbol("CFStringGetTypeID", as: (@convention(c) () -> UInt).self)
    static let attributedString = drawingSymbol("CFAttributedStringGetString", as: (@convention(c) (Object?) -> Object?).self)
    static let length = drawingSymbol("CFStringGetLength", as: (@convention(c) (Object?) -> Int).self)
    static let characters = drawingSymbol("CFStringGetCharacters", as: (@convention(c) (Object?, CFRange, UnsafeMutablePointer<UInt16>?) -> Void).self)
    static let makeString = drawingSymbol("CFStringCreateWithCharacters",
                                          as: (@convention(c) (Object?, UnsafePointer<UInt16>?, Int) -> Object?).self)
    static let makeDictionary = drawingSymbol("CFDictionaryCreate",
                                              as: (@convention(c) (Object?, UnsafePointer<Object?>?, UnsafePointer<Object?>?, Int, Object?, Object?) -> Object?).self)
    static let makeAttributedString = drawingSymbol("CFAttributedStringCreate", as: (@convention(c) (Object?, Object?, Object?) -> Object?).self)
    static let release = drawingSymbol("CFRelease", as: (@convention(c) (Object?) -> Void).self)
    static let keyCallBacks = drawingSymbol("kCFTypeDictionaryKeyCallBacks", as: Object.self)
    static let valueCallBacks = drawingSymbol("kCFTypeDictionaryValueCallBacks", as: Object.self)
    static let trueValue = drawingSymbol("kCFBooleanTrue", as: UnsafePointer<Object?>.self)?.pointee

    static let uiFont = drawingSymbol("CTFontCreateUIFontForLanguage", as: (@convention(c) (UInt32, Double, Object?) -> Object?).self)
    static let ascent = drawingSymbol("CTFontGetAscent", as: (@convention(c) (Object?) -> Double).self)
    static let descent = drawingSymbol("CTFontGetDescent", as: (@convention(c) (Object?) -> Double).self)
    static let leading = drawingSymbol("CTFontGetLeading", as: (@convention(c) (Object?) -> Double).self)
    static let makeLine = drawingSymbol("CTLineCreateWithAttributedString", as: (@convention(c) (Object?) -> Object?).self)
    static let lineWidth = drawingSymbol("CTLineGetTypographicBounds",
                                         as: (@convention(c) (Object?, UnsafeMutablePointer<Double>?, UnsafeMutablePointer<Double>?,
                                                              UnsafeMutablePointer<Double>?) -> Double).self)
    static let drawLine = drawingSymbol("CTLineDraw", as: (@convention(c) (Object?, OpaquePointer?) -> Void).self)
    static let fontKey = drawingSymbol("kCTFontAttributeName", as: UnsafePointer<Object?>.self)?.pointee
    static let contextColorKey = drawingSymbol("kCTForegroundColorFromContextAttributeName", as: UnsafePointer<Object?>.self)?.pointee
}

/// A CFString's or CFAttributedString's characters; nil for anything else.
private func characters(of object: UnsafeRawPointer) -> String? {
    guard let typeID = TextCalls.typeID, let attributedType = TextCalls.attributedStringTypeID, let stringType = TextCalls.stringTypeID,
          let length = TextCalls.length, let read = TextCalls.characters else { return nil }
    var string: UnsafeRawPointer? = object
    if typeID(object) == attributedType() { string = TextCalls.attributedString?(object) }
    guard let string, typeID(string) == stringType() else { return nil }
    let count = length(string)
    var units = [UInt16](repeating: 0, count: count)
    units.withUnsafeMutableBufferPointer { read(string, CFRange(location: 0, length: count), $0.baseAddress) }
    return String(decoding: units, as: UTF16.self)
}

/// A font text is set in, with Core Text's calls to measure and draw lines
/// in it.
private final class TextSetter {
    let font: UnsafeRawPointer
    let ownsFont: Bool
    let attributes: UnsafeRawPointer

    init?(font: UnsafeRawPointer, owned: Bool) {
        guard let make = TextCalls.makeDictionary, let fontKey = TextCalls.fontKey, let colorKey = TextCalls.contextColorKey,
              let yes = TextCalls.trueValue else {
            if owned { TextCalls.release?(font) }
            return nil
        }
        let keys: [UnsafeRawPointer?] = [fontKey, colorKey], values: [UnsafeRawPointer?] = [font, yes]
        guard let attributes = make(nil, keys, values, 2, TextCalls.keyCallBacks, TextCalls.valueCallBacks) else {
            if owned { TextCalls.release?(font) }
            return nil
        }
        self.font = font
        ownsFont = owned
        self.attributes = attributes
    }

    deinit {
        TextCalls.release?(attributes)
        if ownsFont { TextCalls.release?(font) }
    }

    var ascent: Double { (TextCalls.ascent?(font) ?? 0).rounded(.up) }
    var lineHeight: Double { ((TextCalls.ascent?(font) ?? 0) + (TextCalls.descent?(font) ?? 0) + (TextCalls.leading?(font) ?? 0)).rounded(.up) }

    /// A line of Core Text for a string, for the caller to release.
    func line(_ text: String) -> UnsafeRawPointer? {
        guard let makeString = TextCalls.makeString, let makeAttributed = TextCalls.makeAttributedString, let makeLine = TextCalls.makeLine else {
            return nil
        }
        let units = Array(text.utf16)
        guard let string = units.withUnsafeBufferPointer({ makeString(nil, $0.baseAddress, $0.count) }) else { return nil }
        defer { TextCalls.release?(string) }
        guard let attributed = makeAttributed(nil, string, attributes) else { return nil }
        defer { TextCalls.release?(attributed) }
        return makeLine(attributed)
    }

    func width(_ text: String) -> Double {
        guard let line = line(text) else { return 0 }
        defer { TextCalls.release?(line) }
        return TextCalls.lineWidth?(line, nil, nil, nil) ?? 0
    }
}

/// The font an HIThemeTextInfo names: one of the theme's by its ThemeFontID,
/// or, from version 1, its own font for kThemeSpecifiedFont. nil if there
/// is none; the theme's system font for kThemeCurrentPortFont, there being
/// no current port.
private func setter(for info: UnsafeMutablePointer<HIThemeTextInfo>) -> TextSetter?? {
    let id = info.pointee.fontID
    if id == 201, info.pointee.version >= 1, let font = info.pointee.font {
        return .some(TextSetter(font: unsafeBitCast(font, to: UnsafeRawPointer.self), owned: false))
    }
    guard let theme = ThemeFont(id: id == 200 || id == 201 ? 0 : id) else { return .none }
    guard let make = TextCalls.uiFont, let font = make(theme.uiFontType, Double(theme.size), nil) else { return .some(nil) }
    return .some(TextSetter(font: font, owned: true))
}

/// Draws text in a box, in a theme font and the context's fill color.
@c(HIThemeDrawTextBox)
public func themeDrawTextBox(_ string: UnsafeRawPointer?, _ bounds: UnsafePointer<HIRect>?, _ info: UnsafeMutablePointer<HIThemeTextInfo>?,
                             _ context: OpaquePointer?, _ orientation: HIThemeOrientation) -> OSStatus {
    guard let string, let bounds, let info, let context else { return drawingParamErr }
    guard let found = setter(for: info) else { return drawingParamErr }
    guard let text = characters(of: string) else { return drawingParamErr }
    guard let font = found, let save = DrawingGraphics.saveState, let restore = DrawingGraphics.restoreState,
          let position = DrawingGraphics.setTextPosition, let setMatrix = DrawingGraphics.setTextMatrix,
          let getMatrix = DrawingGraphics.textMatrix, let drawLine = TextCalls.drawLine else { return drawingUnimplemented }
    let box = bounds.pointee
    let layout = ThemeTextLayout(text, x: Double(box.origin.x), y: Double(box.origin.y), width: Double(box.size.width), height: Double(box.size.height),
                                 horizontal: info.pointee.horizontalFlushness, vertical: info.pointee.verticalFlushness,
                                 truncation: info.pointee.truncationPosition, maximumLines: info.pointee.truncationMaxLines,
                                 lineHeight: font.lineHeight, ascent: font.ascent, measure: font.width)
    if info.pointee.truncationPosition != 0 { withUnsafeMutableBytes(of: &info.pointee.truncationHappened) { $0[0] = layout.isTruncated ? 1 : 0 } }
    let canvas = ThemeCanvas(area: box.themePixels, orientation: orientation)
    save(context)
    if info.pointee.options & ThemeTextLayout.dontClip == 0 {
        _ = performDrawing([.clipToRects([ThemeCanvasRect(x: Double(box.origin.x), y: Double(box.origin.y),
                                                          width: Double(box.size.width), height: Double(box.size.height))])], in: context)
    }
    let saved = getMatrix(context)
    // Where y goes down, letters are turned over to stand up.
    var matrix = CGAffineTransform()
    matrix.a = 1
    matrix.d = canvas.isInverted ? 1 : -1
    setMatrix(context, matrix)
    for line in layout.lines where !line.text.isEmpty {
        guard let made = font.line(line.text) else { continue }
        position(context, ThemeFloat(line.x), ThemeFloat(canvas.isInverted ? canvas.row(line.baseline) : line.baseline))
        drawLine(made, context)
        TextCalls.release?(made)
    }
    setMatrix(context, saved)
    restore(context)
    return 0
}
#endif
