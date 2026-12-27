import CoreGraphics
@_exported import CoreText
internal import CoreTextPrivate
import Foundation

/// What a CTTextTabRef is to: a place in a line that a tab goes to.
final class NativeTextTab: NSObject {
    let alignment: UInt8
    let location: Double
    let options: NSDictionary?

    init(alignment: UInt8, location: Double, options: NSDictionary? = nil) { (self.alignment, self.location, self.options) = (alignment, location, options) }

    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeTextTypeID.textTab }
    override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NativeTextTab else { return false }
        return alignment == other.alignment && location == other.location && options == other.options
    }
    override var hash: Int { location.hashValue }

    /// The tab stop an object is: one of these, or of a framework above this.
    static func tab(_ object: AnyObject) -> Paragraph.Tab? {
        if let tab = object as? NativeTextTab { return Paragraph.Tab(location: tab.location, alignment: Int(tab.alignment), terminators: terminators(tab.options)) }
        guard let location = (property(object, "location") as? NSNumber)?.doubleValue, let alignment = (property(object, "alignment") as? NSNumber)?.intValue else { return nil }
        return Paragraph.Tab(location: location, alignment: NativeParagraphStyle.alignment(ofInterface: alignment), terminators: terminators(property(object, "options") as? NSDictionary))
    }

    private static func terminators(_ options: NSDictionary?) -> Set<Unicode.Scalar> {
        guard let set = options?[kCTTabColumnTerminatorsAttributeName] as? NSCharacterSet else { return [] }
        // The characters of a set can't be listed, but these are what a column of numbers may line up at.
        return Set((0x20 ... 0xFF).compactMap(Unicode.Scalar.init as (UInt32) -> Unicode.Scalar?).filter { set.longCharacterIsMember($0.value) })
    }
}

/// What an object says a property of its is; nil if it has none of that name.
private func property(_ object: AnyObject, _ name: String) -> Any? {
    object.responds(to: NSSelectorFromString(name)) ? object.value(forKey: name) : nil
}

/// What a CTParagraphStyleRef is to.
final class NativeParagraphStyle: NSObject {
    let paragraph: Paragraph
    /// The tab stops as they were given; nil for Core Text's own.
    let tabs: NSArray?

    init(_ paragraph: Paragraph, tabs: NSArray?) { (self.paragraph, self.tabs) = (paragraph, tabs) }

    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeTextTypeID.paragraphStyle }
    override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NativeParagraphStyle else { return false }
        return paragraph == other.paragraph && tabs == other.tabs
    }
    override var hash: Int { paragraph.hashValue }

    /// Core Text's own tab stops.
    // QUIRK: a style that was given none has twelve, 28 points apart. Observed on macOS 27.0.1; checkParagraphStyles pins it.
    nonisolated(unsafe) static let standardTabs = (1 ... 12).map { NativeTextTab(alignment: 0, location: Double($0) * 28) } as NSArray

    /// An alignment of the frameworks above this, which number right and center the other way round but on Intel Macs, as it is here.
    static func alignment(ofInterface value: Int) -> Int {
        #if arch(x86_64) && (os(macOS) || targetEnvironment(macCatalyst))
        value
        #else
        value == 1 ? 2 : value == 2 ? 1 : value
        #endif
    }

    /// The style a reference is to. One of a framework above this has the same key in strings, and says the same by its properties.
    static func of(_ object: AnyObject) -> NativeParagraphStyle? {
        if let style = object as? NativeParagraphStyle { return style }
        func number(_ name: String) -> Double? { (property(object, name) as? NSNumber)?.doubleValue }
        guard let indent = number("headIndent") else { return nil }
        var paragraph = Paragraph()
        paragraph.headIndent = indent
        paragraph.alignment = alignment(ofInterface: Int(number("alignment") ?? 4))
        paragraph.lineBreakMode = Int(number("lineBreakMode") ?? 0)
        paragraph.direction = Int(number("baseWritingDirection") ?? -1)
        for (name, property) in [("firstLineHeadIndent", \.firstLineHeadIndent), ("tailIndent", \.tailIndent), ("defaultTabInterval", \.tabInterval), ("lineHeightMultiple", \.lineHeightMultiple),
                                 ("minimumLineHeight", \.minimumLineHeight), ("maximumLineHeight", \.maximumLineHeight), ("lineSpacing", \.lineSpacing), ("paragraphSpacing", \.spacing),
                                 ("paragraphSpacingBefore", \.spacingBefore)] as [(String, WritableKeyPath<Paragraph, Double>)] {
            if let value = number(name) { paragraph[keyPath: property] = value }
        }
        let tabs = property(object, "tabStops") as? NSArray
        paragraph.tabs = tabs.map { $0.compactMap { NativeTextTab.tab($0 as AnyObject) } }
        return NativeParagraphStyle(paragraph, tabs: tabs)
    }

    /// What a style in a string's attributes says.
    static func paragraph(_ object: AnyObject) -> Paragraph { of(object)?.paragraph ?? Paragraph() }
}

private extension CTParagraphStyleSpecifier {
    /// Which number of a style it is, if it is one.
    var number: WritableKeyPath<Paragraph, Double>? {
        // The number 10 is what the least line spacing was called before.
        if rawValue == 10 { return \.minimumLineSpacing }
        return switch self {
        case .firstLineHeadIndent: \.firstLineHeadIndent
        case .headIndent: \.headIndent
        case .tailIndent: \.tailIndent
        case .defaultTabInterval: \.tabInterval
        case .lineHeightMultiple: \.lineHeightMultiple
        case .maximumLineHeight: \.maximumLineHeight
        case .minimumLineHeight: \.minimumLineHeight
        case .paragraphSpacing: \.spacing
        case .paragraphSpacingBefore: \.spacingBefore
        case .maximumLineSpacing: \.maximumLineSpacing
        case .minimumLineSpacing: \.minimumLineSpacing
        case .lineSpacingAdjustment: \.lineSpacing
        default: nil
        }
    }
}

/// The type of paragraph styles.
@c(CTParagraphStyleGetTypeID)
public func paragraphStyleTypeID() -> UInt { NativeTextTypeID.paragraphStyle }

/// Makes a style of some settings; those of another size than their value has are left out.
@c(CTParagraphStyleCreate)
public func createParagraphStyle(_ settings: UnsafeRawPointer?, _ count: Int) -> OpaquePointer? {
    var paragraph = Paragraph(), tabs: NSArray?
    for setting in UnsafeBufferPointer(start: settings?.assumingMemoryBound(to: CTParagraphStyleSetting.self), count: settings == nil ? 0 : count) {
        let value = setting.value, size = setting.valueSize
        if let number = setting.spec.number {
            // QUIRK: a number may be of either size. Observed on macOS 27.0.1; checkParagraphStyles pins it.
            if size == 8 { paragraph[keyPath: number] = value.loadUnaligned(as: Double.self) } else if size == 4 { paragraph[keyPath: number] = Double(value.loadUnaligned(as: Float.self)) }
            continue
        }
        switch (setting.spec, size) {
        case (.alignment, 1): paragraph.alignment = Int(value.load(as: UInt8.self))
        case (.lineBreakMode, 1): paragraph.lineBreakMode = Int(value.load(as: UInt8.self))
        case (.baseWritingDirection, 1): paragraph.direction = Int(value.load(as: Int8.self))
        case (.tabStops, MemoryLayout<OpaquePointer?>.size): tabs = object(value.loadUnaligned(as: OpaquePointer?.self), as: NSArray.self)?.copy() as? NSArray
        case (.lineBoundsOptions, MemoryLayout<UInt>.size): paragraph.lineBounds = value.loadUnaligned(as: UInt.self)
        default: break
        }
    }
    paragraph.tabs = tabs.map { $0.compactMap { NativeTextTab.tab($0 as AnyObject) } }
    return retained(NativeParagraphStyle(paragraph, tabs: tabs))
}

/// Makes a style that is the same as another.
@c(CTParagraphStyleCreateCopy)
public func copyParagraphStyle(_ style: OpaquePointer?) -> OpaquePointer? {
    object(style, as: NSObject.self).flatMap(NativeParagraphStyle.of).flatMap { retained(NativeParagraphStyle($0.paragraph, tabs: $0.tabs)) }
}

/// Copies one of a style's settings, set or not, to a buffer; false if the buffer is too small. Tab stops are for the caller to borrow.
@c(CTParagraphStyleGetValueForSpecifier)
public func paragraphStyleValue(_ style: OpaquePointer?, _ specifier: UInt32, _ size: Int, _ buffer: UnsafeMutableRawPointer?) -> Bool {
    guard let style = object(style, as: NSObject.self).flatMap(NativeParagraphStyle.of), let buffer, let specifier = CTParagraphStyleSpecifier(rawValue: specifier) else { return false }
    func copy<Value>(_ value: Value) -> Bool {
        guard size >= MemoryLayout<Value>.size else { return false }
        buffer.storeBytes(of: value, as: Value.self)
        return true
    }
    if let number = specifier.number { return copy(CGFloat(style.paragraph[keyPath: number])) }
    return switch specifier {
    case .alignment: copy(UInt8(truncatingIfNeeded: style.paragraph.alignment))
    case .lineBreakMode: copy(UInt8(truncatingIfNeeded: style.paragraph.lineBreakMode))
    case .baseWritingDirection: copy(Int8(truncatingIfNeeded: style.paragraph.direction))
    case .lineBoundsOptions: copy(style.paragraph.lineBounds)
    case .tabStops: copy(unretained(style.tabs ?? NativeParagraphStyle.standardTabs))
    default: false
    }
}

/// The type of tab stops.
@c(CTTextTabGetTypeID)
public func textTabTypeID() -> UInt { NativeTextTypeID.textTab }

/// Makes a tab stop: how the text after the tab is there, where it is, and characters to line up at it.
@c(CTTextTabCreate)
public func createTextTab(_ alignment: UInt8, _ location: Double, _ options: OpaquePointer?) -> OpaquePointer? {
    retained(NativeTextTab(alignment: alignment, location: location, options: object(options, as: NSDictionary.self)))
}

/// How the text after a tab is at its stop.
@c(CTTextTabGetAlignment)
public func textTabAlignment(_ tab: OpaquePointer?) -> UInt8 { object(tab, as: NSObject.self).flatMap(NativeTextTab.tab).map { UInt8(truncatingIfNeeded: $0.alignment) } ?? 0 }

/// Where a tab stop is.
@c(CTTextTabGetLocation)
public func textTabLocation(_ tab: OpaquePointer?) -> Double { object(tab, as: NSObject.self).flatMap(NativeTextTab.tab)?.location ?? 0 }

/// What a tab stop was made with besides.
@c(CTTextTabGetOptions)
public func textTabOptions(_ tab: OpaquePointer?) -> OpaquePointer? {
    guard let tab: NSObject = object(tab) else { return nil }
    return unretained((tab as? NativeTextTab)?.options ?? property(tab, "options") as? NSDictionary)
}
