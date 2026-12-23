import CoreFoundation
import CoreGraphicsPrivate
import Foundation

/// What a CGFontRef is to.
final class NativeGraphicsFont: NSObject {
    let font: GraphicsFont

    init(_ font: GraphicsFont) { self.font = font }

    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeGraphicsTypeID.font }
}

private func font(_ reference: OpaquePointer?) -> GraphicsFont? { nativeFont(reference)?.font }

func nativeFont(_ reference: OpaquePointer?) -> NativeGraphicsFont? {
    reference.map { Unmanaged<NativeGraphicsFont>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

private func retained(_ font: GraphicsFont?) -> OpaquePointer? {
    font.map { OpaquePointer(Unmanaged.passRetained(NativeGraphicsFont($0)).toOpaque()) }
}

private func retained(_ value: AnyObject?) -> OpaquePointer? { value.map { OpaquePointer(Unmanaged.passRetained($0).toOpaque()) } }

private func string(_ reference: OpaquePointer?) -> String? {
    reference.map { Unmanaged<NSString>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() as String }
}

private func rect(_ box: GraphicsFont.Box?) -> CGRect {
    guard let box else { return CGRect(origin: CGPoint(x: 0, y: 0), size: CGSize(width: 0, height: 0)) }
    return CGRect(origin: CGPoint(x: box.x, y: box.y), size: CGSize(width: box.width, height: box.height))
}

/// The type of fonts.
@c(CGFontGetTypeID)
public func fontTypeID() -> UInt { NativeGraphicsTypeID.font }

#if os(macOS)
/// There are no fonts of older systems to make one of.
@c(CGFontCreateWithPlatformFont)
public func createFont(platformFont: UnsafeMutableRawPointer?) -> OpaquePointer? { nil }
#endif

/// Makes a font of a font file's bytes; the first of a collection.
@c(CGFontCreateWithDataProvider)
public func createFont(provider: OpaquePointer?) -> OpaquePointer? {
    retained(dataProvider(provider)?.storage.data().flatMap { GraphicsFont(data: $0) })
}

/// Finds one of the machine's fonts by name.
@c(CGFontCreateWithFontName)
public func createFont(name: OpaquePointer?) -> OpaquePointer? {
    retained(string(name).flatMap(FontIndex.shared.font))
}

// QUIRK: a font without axes isn't copied but retained. Observed on macOS 27.0.1 with Georgia; TextABI pins it.
/// Copies a font, moved along the axes that are named.
@c(CGFontCreateCopyWithVariations)
public func createFont(varying reference: OpaquePointer?, _ variations: OpaquePointer?) -> OpaquePointer? {
    guard let native = nativeFont(reference) else { return nil }
    guard !native.font.axes.isEmpty else { return retained(native as AnyObject) }
    let given = variations.map { Unmanaged<NSDictionary>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
    var values: [String: Double] = [:]
    for (name, value) in given ?? [:] {
        if let name = name as? String, let value = value as? NSNumber { values[name] = value.doubleValue }
    }
    return retained(native.font.varied(values))
}

/// Retains a font.
@c(CGFontRetain)
public func retainFont(_ reference: OpaquePointer?) -> OpaquePointer? { retained(nativeFont(reference) as AnyObject?) }

/// Releases a font.
@c(CGFontRelease)
public func releaseFont(_ reference: OpaquePointer?) {
    if let reference { Unmanaged<NativeGraphicsFont>.fromOpaque(UnsafeRawPointer(reference)).release() }
}

/// How many glyphs a font has.
@c(CGFontGetNumberOfGlyphs)
public func fontGlyphCount(_ reference: OpaquePointer?) -> Int { font(reference)?.glyphCount ?? 0 }

/// How many units a font's size is.
@c(CGFontGetUnitsPerEm)
public func fontUnits(_ reference: OpaquePointer?) -> Int32 { Int32(font(reference)?.unitsPerEm ?? 0) }

/// The name that says exactly which font it is.
@c(CGFontCopyPostScriptName)
public func fontPostScriptName(_ reference: OpaquePointer?) -> OpaquePointer? { retained(font(reference)?.postScriptName as NSString?) }

/// The name people see.
@c(CGFontCopyFullName)
public func fontFullName(_ reference: OpaquePointer?) -> OpaquePointer? { retained(font(reference)?.fullName as NSString?) }

/// How far lines reach above the baseline.
@c(CGFontGetAscent)
public func fontAscent(_ reference: OpaquePointer?) -> Int32 { Int32(font(reference)?.ascent ?? 0) }

/// How far lines reach below the baseline.
@c(CGFontGetDescent)
public func fontDescent(_ reference: OpaquePointer?) -> Int32 { Int32(font(reference)?.descent ?? 0) }

/// The room between lines.
@c(CGFontGetLeading)
public func fontLeading(_ reference: OpaquePointer?) -> Int32 { Int32(font(reference)?.leading ?? 0) }

/// How tall capital letters are.
@c(CGFontGetCapHeight)
public func fontCapHeight(_ reference: OpaquePointer?) -> Int32 { Int32(font(reference)?.capHeight ?? 0) }

/// How tall small letters are.
@c(CGFontGetXHeight)
public func fontXHeight(_ reference: OpaquePointer?) -> Int32 { Int32(font(reference)?.xHeight ?? 0) }

/// A box all glyphs fit in.
@c(CGFontGetFontBBox)
public func fontBounds(_ reference: OpaquePointer?) -> CGRect { rect(font(reference)?.box) }

/// How far upright strokes lean.
@c(CGFontGetItalicAngle)
public func fontItalicAngle(_ reference: OpaquePointer?) -> CGFloat { CGFloat(font(reference)?.italicAngle ?? 0) }

/// How thick upright strokes are.
@c(CGFontGetStemV)
public func fontStemWidth(_ reference: OpaquePointer?) -> CGFloat { CGFloat(font(reference)?.stemWidth ?? 0) }

/// Describes each axis of a variable font.
@c(CGFontCopyVariationAxes)
public func fontAxes(_ reference: OpaquePointer?) -> OpaquePointer? {
    guard let font = font(reference), !font.axes.isEmpty else { return nil }
    return retained(font.axes.map { axis in
        [kCGFontVariationAxisName as String: axis.name, kCGFontVariationAxisMinValue as String: axis.minimum,
         kCGFontVariationAxisMaxValue as String: axis.maximum, kCGFontVariationAxisDefaultValue as String: axis.defaultValue] as NSDictionary
    } as NSArray)
}

/// Where a variable font is on each of its axes.
@c(CGFontCopyVariations)
public func fontVariations(_ reference: OpaquePointer?) -> OpaquePointer? {
    guard let font = font(reference), !font.axes.isEmpty else { return nil }
    return retained(NSDictionary(objects: font.location.map { $0 as NSNumber }, forKeys: font.axes.map { $0.name as NSString }))
}

// QUIRK: a glyph the font doesn't have is no failure, and measures nothing. Observed on macOS 27.0.1 with nine fonts; TextABI pins it.
/// Gets how far glyphs move the next ones.
@c(CGFontGetGlyphAdvances)
public func fontAdvances(_ reference: OpaquePointer?, _ glyphs: UnsafePointer<UInt16>?, _ count: Int, _ advances: UnsafeMutablePointer<Int32>?) -> Bool {
    guard let font = font(reference), let glyphs, let advances else { return false }
    for index in 0 ..< max(count, 0) { advances[index] = Int32(font.advance(of: glyphs[index])) }
    return true
}

/// Gets the boxes around glyphs.
@c(CGFontGetGlyphBBoxes)
public func fontGlyphBounds(_ reference: OpaquePointer?, _ glyphs: UnsafePointer<UInt16>?, _ count: Int, _ boxes: UnsafeMutablePointer<CGRect>?) -> Bool {
    guard let font = font(reference), let glyphs, let boxes else { return false }
    for index in 0 ..< max(count, 0) { boxes[index] = rect(font.box(of: glyphs[index])) }
    return true
}

/// The glyph of a name.
@c(CGFontGetGlyphWithGlyphName)
public func fontGlyph(_ reference: OpaquePointer?, _ name: OpaquePointer?) -> UInt16 {
    string(name).flatMap { font(reference)?.glyph(named: $0) } ?? 0
}

/// The name of a glyph.
@c(CGFontCopyGlyphNameForGlyph)
public func fontGlyphName(_ reference: OpaquePointer?, _ glyph: UInt16) -> OpaquePointer? { retained(font(reference)?.name(of: glyph) as NSString?) }

/// Whether some glyphs can be made into a PostScript font, which isn't done here.
@c(CGFontCanCreatePostScriptSubset)
public func canCreateSubset(_ reference: OpaquePointer?, _ format: Int32) -> Bool { false }

/// Makes no PostScript font, as CGFontCanCreatePostScriptSubset says.
@c(CGFontCreatePostScriptSubset)
public func createSubset(_ reference: OpaquePointer?, _ name: OpaquePointer?, _ format: Int32, _ glyphs: UnsafePointer<UInt16>?, _ count: Int,
                         _ encoding: UnsafePointer<UInt16>?) -> OpaquePointer? { nil }

/// Makes no encoding for a PostScript font either.
@c(CGFontCreatePostScriptEncoding)
public func createEncoding(_ reference: OpaquePointer?, _ encoding: UnsafePointer<UInt16>?) -> OpaquePointer? { nil }

/// The tags of a font's tables: an array of numbers that aren't objects.
@c(CGFontCopyTableTags)
public func fontTableTags(_ reference: OpaquePointer?) -> OpaquePointer? {
    guard let font = font(reference) else { return nil }
    var tags = font.tables.tags.map { UnsafeRawPointer(bitPattern: UInt($0)) }
    return CFArrayCreate(nil, &tags, tags.count, nil).map { OpaquePointer(Unmanaged.passRetained($0).toOpaque()) }
}

/// A table's bytes.
@c(CGFontCopyTableForTag)
public func fontTable(_ reference: OpaquePointer?, _ tag: UInt32) -> OpaquePointer? { retained(font(reference)?.tables.table(tag) as NSData?) }
