import CoreGraphics
import CoreText
import Foundation
import UIKitPrivate

// A CTFont is a UIFont, and the other way round. This repository's Core Text finds FontBridge at run time,
// makes the objects it hands out with it, and gets its own back from those it is given. Over the system's Core Text
// nothing calls it, and its fonts are used beside this framework's.

/// Finding the Core Text object behind one of this framework's.
enum CoreTextBridge {
    /// Guards what a font finds out late, as any thread may draw.
    static let lock = NSLock()

    /// What a Core Text object that may be one of ours holds; the object itself if it isn't.
    static func held(_ object: AnyObject, by selector: String) -> AnyObject {
        let selector = Selector(selector)
        return object.responds(to: selector) ? object.perform(selector)?.takeUnretainedValue() ?? object : object
    }

    static func font(_ object: AnyObject) -> CTFont { unsafeBitCast(object, to: CTFont.self) }
    static func descriptor(_ object: AnyObject) -> CTFontDescriptor { unsafeBitCast(object, to: CTFontDescriptor.self) }
}

extension UIFont {
    /// A font that is one of Core Text's. Its size is Core Text's times the height the matrix gives, as an NSFont's is.
    @nonobjc class func _font(coreText object: AnyObject) -> UIFont {
        let held = CoreTextBridge.held(object, by: "_coreTextFont"), source = CoreTextBridge.font(held)
        let name = CTFontCopyPostScriptName(source) as String
        // The system font is called .SFNS on a Mac, and .SFUI on a phone.
        let font = make(name: FontTable.phoneName(of: name), size: CTFontGetSize(source) * abs(CTFontGetMatrix(source).d))
        font.record.hold(source)
        if let usage = CTFontCopyAttribute(source, FontDescriptions.usage as CFString) as? String {
            font.record.style = TextStyleForm(named: usage).map { StyledFont(form: $0) }
        }
        return font
    }

    /// The font as an object of Core Text's: the one it was made of, or one of its name and size.
    @objc(_coreTextFont) var _coreTextFont: AnyObject { record.coreText }

    /// The font of a Core Text font, which is one already where the two are bridged.
    @nonobjc class func bridged(_ font: CTFont) -> UIFont { (font as AnyObject) as? UIFont ?? _font(coreText: font) }
}

extension UIFontDescriptor {
    /// A descriptor that is one of Core Text's.
    @nonobjc class func _fontDescriptor(coreText object: AnyObject) -> UIFontDescriptor {
        let held = CoreTextBridge.descriptor(CoreTextBridge.held(object, by: "_coreTextFontDescriptor"))
        let attributes = CTFontDescriptorCopyAttributes(held) as? [String: Any] ?? [:]
        let descriptor = UIFontDescriptor(fontAttributes: Dictionary(uniqueKeysWithValues: attributes.map { (UIFontDescriptor.AttributeName(rawValue: $0.key), $0.value) }))
        descriptor.values.coreText = held
        return descriptor
    }

    /// The descriptor as an object of Core Text's: the one it was made of, or one of its attributes.
    @objc(_coreTextFontDescriptor) var _coreTextFontDescriptor: AnyObject {
        if let own = values.coreText { return own }
        // A text style's font is described by what it is, so that Core Text needs to know nothing of text styles.
        if let styled = styledFont { return CTFontCopyFontDescriptor(styled.coreTextFont(size: pointSize > 0 ? pointSize : 12)) }
        var attributes = UIFontDescriptor.plain(fontAttributes)
        // Core Text has a matrix under another name, as its numbers.
        if attributes.removeValue(forKey: "NSFontMatrixAttribute") != nil {
            attributes[kCTFontMatrixAttribute as String] = withUnsafeBytes(of: matrix) { Data($0) }
        }
        return CoreTextBridge.held(CTFontDescriptorCreateWithAttributes(attributes as CFDictionary), by: "_coreTextFontDescriptor")
    }

    /// The descriptor of a Core Text descriptor, which is one already where the two are bridged.
    @nonobjc class func bridged(_ descriptor: CTFontDescriptor) -> UIFontDescriptor {
        (descriptor as AnyObject) as? UIFontDescriptor ?? _fontDescriptor(coreText: descriptor)
    }
}

/// Makes this framework's objects for Core Text, which finds the class by its name.
@objc(UIKitFontBridge) final class FontBridge: NSObject {
    /// A font that is one of Core Text's.
    @objc(fontWithCoreTextFont:) static func font(coreText object: AnyObject) -> UIFont { ._font(coreText: object) }
    /// A descriptor that is one of Core Text's.
    @objc(fontDescriptorWithCoreTextFontDescriptor:) static func fontDescriptor(coreText object: AnyObject) -> UIFontDescriptor { ._fontDescriptor(coreText: object) }
}
