// UIKit's attribute scope for attributed strings: each key is the Swift face of
// one of UIKit's attributed string keys, named by that key's string, the value
// its exported constant holds.
import Foundation

@available(iOS 15, tvOS 15, watchOS 8, *)
extension Foundation.AttributeScopes {
  /// UIKit's attributes, for use as `\.uiKit` and in `AttributeContainer`'s dynamic members.
  public var uiKit: Foundation.AttributeScopes.UIKitAttributes.Type { Foundation.AttributeScopes.UIKitAttributes.self }
  #if compiler(>=5.3) && $TildeSendable
  /// The attributes UIKit draws text with.
  public struct UIKitAttributes : Foundation.AttributeScope, ~Swift.Sendable {
    /// The font.
    public let font: Foundation.AttributeScopes.UIKitAttributes.FontAttribute
    /// The paragraph style.
    public let paragraphStyle: Foundation.AttributeScopes.UIKitAttributes.ParagraphStyleAttribute
    /// The text color.
    public let foregroundColor: Foundation.AttributeScopes.UIKitAttributes.ForegroundColorAttribute
    /// The color behind the text.
    public let backgroundColor: Foundation.AttributeScopes.UIKitAttributes.BackgroundColorAttribute
    /// Which ligatures are used.
    public let ligature: Foundation.AttributeScopes.UIKitAttributes.LigatureAttribute
    /// The extra space after each character, in points.
    public let kern: Foundation.AttributeScopes.UIKitAttributes.KernAttribute
    /// The spacing added between all characters, in points.
    public let tracking: Foundation.AttributeScopes.UIKitAttributes.TrackingAttribute
    /// The line drawn through the text.
    public let strikethroughStyle: Foundation.AttributeScopes.UIKitAttributes.StrikethroughStyleAttribute
    /// The line drawn under the text.
    public let underlineStyle: Foundation.AttributeScopes.UIKitAttributes.UnderlineStyleAttribute
    /// The outline color.
    public let strokeColor: Foundation.AttributeScopes.UIKitAttributes.StrokeColorAttribute
    /// The outline width, as a percentage of the font size.
    public let strokeWidth: Foundation.AttributeScopes.UIKitAttributes.StrokeWidthAttribute
    /// The shadow.
    public let shadow: Foundation.AttributeScopes.UIKitAttributes.ShadowAttribute
    /// The text effect.
    public let textEffect: Foundation.AttributeScopes.UIKitAttributes.TextEffectAttribute
    @available(watchOS, unavailable)
    /// The attached image or file.
    public let attachment: Foundation.AttributeScopes.UIKitAttributes.AttachmentAttribute
    /// How far the text is raised from the baseline, in points.
    public let baselineOffset: Foundation.AttributeScopes.UIKitAttributes.BaselineOffsetAttribute
    /// The underline's color.
    public let underlineColor: Foundation.AttributeScopes.UIKitAttributes.UnderlineColorAttribute
    /// The strikethrough's color.
    public let strikethroughColor: Foundation.AttributeScopes.UIKitAttributes.StrikethroughColorAttribute
    @available(iOS, introduced: 15.0, deprecated: 100000.0, message: "This attribute is not supported with TextKit 2")
    /// The slant of the glyphs.
    public let obliqueness: Foundation.AttributeScopes.UIKitAttributes.ObliquenessAttribute
    @available(iOS, introduced: 15.0, deprecated: 100000.0, message: "This attribute is not supported with TextKit 2")
    /// The horizontal stretch of the glyphs.
    public let expansion: Foundation.AttributeScopes.UIKitAttributes.ExpansionAttribute
    @available(iOS 17.0, *)
    @available(tvOS, unavailable)
    /// A tag naming a text item.
    public let textItemTag: Foundation.AttributeScopes.UIKitAttributes.TextItemTagAttribute
    /// The image glyph shown in place of a character.
    @available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
    public let adaptiveImageGlyph: Foundation.AttributeScopes.UIKitAttributes.AdaptiveImageGlyphAttribute
    /// The accessibility attributes.
    public let accessibility: Foundation.AttributeScopes.AccessibilityAttributes
    /// Foundation's attributes.
    public let foundation: Foundation.AttributeScopes.FoundationAttributes
    /// How the scope's attributes are decoded.
    @available(macOS 12, iOS 15, tvOS 15, watchOS 8, *)
    public typealias DecodingConfiguration = Foundation.AttributeScopeCodableConfiguration
    /// How the scope's attributes are encoded.
    @available(macOS 12, iOS 15, tvOS 15, watchOS 8, *)
    public typealias EncodingConfiguration = Foundation.AttributeScopeCodableConfiguration
  }
  #else
  /// The attributes UIKit draws text with.
  public struct UIKitAttributes : Foundation.AttributeScope {
    /// The font.
    public let font: Foundation.AttributeScopes.UIKitAttributes.FontAttribute
    /// The paragraph style.
    public let paragraphStyle: Foundation.AttributeScopes.UIKitAttributes.ParagraphStyleAttribute
    /// The text color.
    public let foregroundColor: Foundation.AttributeScopes.UIKitAttributes.ForegroundColorAttribute
    /// The color behind the text.
    public let backgroundColor: Foundation.AttributeScopes.UIKitAttributes.BackgroundColorAttribute
    /// Which ligatures are used.
    public let ligature: Foundation.AttributeScopes.UIKitAttributes.LigatureAttribute
    /// The extra space after each character, in points.
    public let kern: Foundation.AttributeScopes.UIKitAttributes.KernAttribute
    /// The spacing added between all characters, in points.
    public let tracking: Foundation.AttributeScopes.UIKitAttributes.TrackingAttribute
    /// The line drawn through the text.
    public let strikethroughStyle: Foundation.AttributeScopes.UIKitAttributes.StrikethroughStyleAttribute
    /// The line drawn under the text.
    public let underlineStyle: Foundation.AttributeScopes.UIKitAttributes.UnderlineStyleAttribute
    /// The outline color.
    public let strokeColor: Foundation.AttributeScopes.UIKitAttributes.StrokeColorAttribute
    /// The outline width, as a percentage of the font size.
    public let strokeWidth: Foundation.AttributeScopes.UIKitAttributes.StrokeWidthAttribute
    /// The shadow.
    public let shadow: Foundation.AttributeScopes.UIKitAttributes.ShadowAttribute
    /// The text effect.
    public let textEffect: Foundation.AttributeScopes.UIKitAttributes.TextEffectAttribute
    @available(watchOS, unavailable)
    /// The attached image or file.
    public let attachment: Foundation.AttributeScopes.UIKitAttributes.AttachmentAttribute
    /// How far the text is raised from the baseline, in points.
    public let baselineOffset: Foundation.AttributeScopes.UIKitAttributes.BaselineOffsetAttribute
    /// The underline's color.
    public let underlineColor: Foundation.AttributeScopes.UIKitAttributes.UnderlineColorAttribute
    /// The strikethrough's color.
    public let strikethroughColor: Foundation.AttributeScopes.UIKitAttributes.StrikethroughColorAttribute
    @available(iOS, introduced: 15.0, deprecated: 100000.0, message: "This attribute is not supported with TextKit 2")
    /// The slant of the glyphs.
    public let obliqueness: Foundation.AttributeScopes.UIKitAttributes.ObliquenessAttribute
    @available(iOS, introduced: 15.0, deprecated: 100000.0, message: "This attribute is not supported with TextKit 2")
    /// The horizontal stretch of the glyphs.
    public let expansion: Foundation.AttributeScopes.UIKitAttributes.ExpansionAttribute
    @available(iOS 17.0, *)
    @available(tvOS, unavailable)
    /// A tag naming a text item.
    public let textItemTag: Foundation.AttributeScopes.UIKitAttributes.TextItemTagAttribute
    /// The image glyph shown in place of a character.
    @available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
    public let adaptiveImageGlyph: Foundation.AttributeScopes.UIKitAttributes.AdaptiveImageGlyphAttribute
    /// The accessibility attributes.
    public let accessibility: Foundation.AttributeScopes.AccessibilityAttributes
    /// Foundation's attributes.
    public let foundation: Foundation.AttributeScopes.FoundationAttributes
    /// How the scope's attributes are decoded.
    @available(macOS 12, iOS 15, tvOS 15, watchOS 8, *)
    public typealias DecodingConfiguration = Foundation.AttributeScopeCodableConfiguration
    /// How the scope's attributes are encoded.
    @available(macOS 12, iOS 15, tvOS 15, watchOS 8, *)
    public typealias EncodingConfiguration = Foundation.AttributeScopeCodableConfiguration
  }
  #endif
}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension Foundation.AttributeDynamicLookup {
  /// Lets an attribute container name UIKit's attributes as members.
  @_disfavoredOverload public subscript<T>(dynamicMember keyPath: Swift.KeyPath<Foundation.AttributeScopes.UIKitAttributes, T>) -> T where T : Foundation.AttributedStringKey {
    get { self[T.self] }
  }
}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension NSUnderlineStyle : Swift.Hashable {
}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension Foundation.AttributeScopes.UIKitAttributes {
  /// The key for the font.
  @frozen public enum FontAttribute : Foundation.CodableAttributedStringKey {
    /// The value's type.
    public typealias Value = UIFont
    /// The key's name in an attribute dictionary.
    public static let name: Swift.String = "NSFont"
  }
  /// The key for the paragraph style.
  @frozen public enum ParagraphStyleAttribute : Foundation.CodableAttributedStringKey {
    /// The value's type.
    public typealias Value = NSParagraphStyle
    /// The key's name in an attribute dictionary.
    public static let name: Swift.String = "NSParagraphStyle"
  }
  /// The key for the text color.
  @frozen public enum ForegroundColorAttribute : Foundation.CodableAttributedStringKey {
    /// The value's type.
    public typealias Value = UIColor
    /// The key's name in an attribute dictionary.
    public static let name: Swift.String = "NSColor"
  }
  /// The key for the color behind the text.
  @frozen public enum BackgroundColorAttribute : Foundation.CodableAttributedStringKey {
    /// The value's type.
    public typealias Value = UIColor
    /// The key's name in an attribute dictionary.
    public static let name: Swift.String = "NSBackgroundColor"
  }
  /// The key for which ligatures are used.
  @frozen public enum LigatureAttribute : Foundation.CodableAttributedStringKey {
    /// The value's type.
    public typealias Value = Swift.Int
    /// The key's name in an attribute dictionary.
    public static let name: Swift.String = "NSLigature"
  }
  /// The key for the extra space after each character, in points.
  @frozen public enum KernAttribute : Foundation.CodableAttributedStringKey {
    /// The value's type.
    public typealias Value = CoreFoundation.CGFloat
    /// The key's name in an attribute dictionary.
    public static let name: Swift.String = "NSKern"
  }
  /// The key for the spacing added between all characters, in points.
  @frozen public enum TrackingAttribute : Foundation.CodableAttributedStringKey {
    /// The value's type.
    public typealias Value = CoreFoundation.CGFloat
    /// The key's name in an attribute dictionary.
    public static let name: Swift.String = "CTTracking"
  }
  /// The key for the line drawn through the text.
  @frozen public enum StrikethroughStyleAttribute : Foundation.CodableAttributedStringKey, Foundation.ObjectiveCConvertibleAttributedStringKey {
    /// The value's type.
    public typealias Value = NSUnderlineStyle
    /// The style's Objective-C value.
    public typealias ObjectiveCValue = Foundation.NSNumber
    /// The key's name in an attribute dictionary.
    public static let name: Swift.String = "NSStrikethrough"
    /// Writes the style as its raw number.
    public static func encode(_ value: NSUnderlineStyle, to encoder: any Swift.Encoder) throws {
      var container = encoder.singleValueContainer()
      try container.encode(value.rawValue)
    }
    /// Reads a style written as its raw number.
    public static func decode(from decoder: any Swift.Decoder) throws -> NSUnderlineStyle {
      NSUnderlineStyle(rawValue: try decoder.singleValueContainer().decode(Swift.Int.self))
    }
  }
  /// The key for the line drawn under the text.
  @frozen public enum UnderlineStyleAttribute : Foundation.CodableAttributedStringKey, Foundation.ObjectiveCConvertibleAttributedStringKey {
    /// The value's type.
    public typealias Value = NSUnderlineStyle
    /// The style's Objective-C value.
    public typealias ObjectiveCValue = Foundation.NSNumber
    /// The key's name in an attribute dictionary.
    public static let name: Swift.String = "NSUnderline"
    /// Writes the style as its raw number.
    public static func encode(_ value: NSUnderlineStyle, to encoder: any Swift.Encoder) throws {
      var container = encoder.singleValueContainer()
      try container.encode(value.rawValue)
    }
    /// Reads a style written as its raw number.
    public static func decode(from decoder: any Swift.Decoder) throws -> NSUnderlineStyle {
      NSUnderlineStyle(rawValue: try decoder.singleValueContainer().decode(Swift.Int.self))
    }
  }
  /// The key for the outline color.
  @frozen public enum StrokeColorAttribute : Foundation.CodableAttributedStringKey {
    /// The value's type.
    public typealias Value = UIColor
    /// The key's name in an attribute dictionary.
    public static let name: Swift.String = "NSStrokeColor"
  }
  /// The key for the outline width, as a percentage of the font size.
  @frozen public enum StrokeWidthAttribute : Foundation.CodableAttributedStringKey {
    /// The value's type.
    public typealias Value = CoreFoundation.CGFloat
    /// The key's name in an attribute dictionary.
    public static let name: Swift.String = "NSStrokeWidth"
  }
  /// The key for the shadow.
  @frozen public enum ShadowAttribute : Foundation.CodableAttributedStringKey {
    /// The value's type.
    public typealias Value = NSShadow
    /// The key's name in an attribute dictionary.
    public static let name: Swift.String = "NSShadow"
  }
  /// The key for the text effect.
  @frozen public enum TextEffectAttribute : Foundation.CodableAttributedStringKey {
    /// The value's type.
    public typealias Value = Foundation.NSAttributedString.TextEffectStyle
    /// The key's name in an attribute dictionary.
    public static let name: Swift.String = "NSTextEffect"
    /// Writes the effect as its name.
    public static func encode(_ value: Foundation.NSAttributedString.TextEffectStyle, to encoder: any Swift.Encoder) throws {
      var container = encoder.singleValueContainer()
      try container.encode(value.rawValue)
    }
    /// Reads an effect written as its name.
    public static func decode(from decoder: any Swift.Decoder) throws -> Foundation.NSAttributedString.TextEffectStyle {
      Foundation.NSAttributedString.TextEffectStyle(rawValue: try decoder.singleValueContainer().decode(Swift.String.self))
    }
  }
  @available(watchOS, unavailable)
  /// The key for the attached image or file.
  @frozen public enum AttachmentAttribute : Foundation.CodableAttributedStringKey {
    /// The value's type.
    public typealias Value = NSTextAttachment
    /// The key's name in an attribute dictionary.
    public static let name: Swift.String = "NSAttachment"
  }
  /// The key for how far the text is raised from the baseline, in points.
  @frozen public enum BaselineOffsetAttribute : Foundation.CodableAttributedStringKey {
    /// The value's type.
    public typealias Value = CoreFoundation.CGFloat
    /// The key's name in an attribute dictionary.
    public static let name: Swift.String = "NSBaselineOffset"
  }
  /// The key for the underline's color.
  @frozen public enum UnderlineColorAttribute : Foundation.CodableAttributedStringKey {
    /// The value's type.
    public typealias Value = UIColor
    /// The key's name in an attribute dictionary.
    public static let name: Swift.String = "NSUnderlineColor"
  }
  /// The key for the strikethrough's color.
  @frozen public enum StrikethroughColorAttribute : Foundation.CodableAttributedStringKey {
    /// The value's type.
    public typealias Value = UIColor
    /// The key's name in an attribute dictionary.
    public static let name: Swift.String = "NSStrikethroughColor"
  }
  @available(iOS, introduced: 15.0, deprecated: 100000.0, message: "This attribute is not supported with TextKit 2")
  /// The key for the slant of the glyphs.
  @frozen public enum ObliquenessAttribute : Foundation.CodableAttributedStringKey {
    /// The value's type.
    public typealias Value = CoreFoundation.CGFloat
    /// The key's name in an attribute dictionary.
    public static let name: Swift.String = "NSObliqueness"
  }
  @available(iOS, introduced: 15.0, deprecated: 100000.0, message: "This attribute is not supported with TextKit 2")
  /// The key for the horizontal stretch of the glyphs.
  @frozen public enum ExpansionAttribute : Foundation.CodableAttributedStringKey {
    /// The value's type.
    public typealias Value = CoreFoundation.CGFloat
    /// The key's name in an attribute dictionary.
    public static let name: Swift.String = "NSExpansion"
  }
  @available(iOS 17.0, *)
  @available(tvOS, unavailable)
  /// The key for a tag naming a text item.
  @frozen public enum TextItemTagAttribute : Foundation.CodableAttributedStringKey {
    /// The value's type.
    public typealias Value = Swift.String
    /// The key's name in an attribute dictionary.
    public static let name: Swift.String = "UITextItemTagAttribute"
  }
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.FontAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.ParagraphStyleAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.ForegroundColorAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.BackgroundColorAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.LigatureAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.KernAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.TrackingAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.StrikethroughStyleAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.UnderlineStyleAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.StrokeColorAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.StrokeWidthAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.ShadowAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.TextEffectAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.AttachmentAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.BaselineOffsetAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.UnderlineColorAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.StrikethroughColorAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.ObliquenessAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.ExpansionAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.TextItemTagAttribute : Swift.Sendable {
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
extension Foundation.AttributedString.AdaptiveImageGlyph {
  /// The Swift value of an image glyph, with the same image data.
  public init(_ nsAdaptiveImageGlyph: NSAdaptiveImageGlyph) { self.init(imageContent: nsAdaptiveImageGlyph.imageContent) }
}
/// Whether image content makes a glyph. `-[NSAdaptiveImageGlyph initWithImageContent:]` gives nil for content that
/// makes none, though the SDK's header says it gives an object, so Swift cannot ask an imported initializer.
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
private func makesAdaptiveImageGlyph(_ content: Foundation.Data) -> Swift.Bool {
  typealias Initializer = @convention(c) (Unmanaged<AnyObject>, Selector, NSData) -> Unmanaged<AnyObject>?
  let selector = #selector(NSAdaptiveImageGlyph.init(imageContent:))
  guard let allocated = NSAdaptiveImageGlyph.perform(NSSelectorFromString("alloc")),
        let implementation = class_getMethodImplementation(NSAdaptiveImageGlyph.self, selector) else { return false }
  // The initializer takes over the reference `alloc` gave and gives back one of its own, or nil.
  guard let made = unsafeBitCast(implementation, to: Initializer.self)(allocated, selector, content as NSData) else { return false }
  made.release()
  return true
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
extension NSAdaptiveImageGlyph {
  /// The Objective-C object of an image glyph, with the same image data.
  /// QUIRK: content that makes no glyph stops the program, as the system's does with a failed assertion;
  /// observed with four bytes that are no image on Mac Catalyst 27.0, pinned by SharedClassTests.
  convenience public init(_ adaptiveImageGlypth: Foundation.AttributedString.AdaptiveImageGlyph) {
    precondition(makesAdaptiveImageGlyph(adaptiveImageGlypth.imageContent), "the image content makes no adaptive image glyph")
    self.init(imageContent: adaptiveImageGlypth.imageContent)
  }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
extension Foundation.AttributeScopes.UIKitAttributes {
  /// The key for an image glyph shown in place of a character.
  @frozen public enum AdaptiveImageGlyphAttribute : Foundation.CodableAttributedStringKey, Foundation.ObjectiveCConvertibleAttributedStringKey, Swift.Sendable {
    /// The value's type.
    public typealias Value = Foundation.AttributedString.AdaptiveImageGlyph
    /// The glyph's Objective-C value.
    public typealias ObjectiveCValue = NSAdaptiveImageGlyph
    /// The key's name in an attribute dictionary.
    public static let name: Swift.String = "CTAdaptiveImageProvider"
    /// Whether text typed after a glyph takes it on; it does not.
    public static var inheritedByAddedText: Swift.Bool = false
    /// A glyph's run is bounded by the object replacement character it stands on.
    public static var runBoundaries: Foundation.AttributedString.AttributeRunBoundaries? {
      get { .character("\u{FFFC}") }
    }
    /// The Objective-C object of a glyph.
    /// QUIRK: content that makes no glyph stops the program here too, and throws nothing; observed by converting an
    /// attributed string whose glyph is four bytes that are no image on Mac Catalyst 27.0, pinned by SharedClassTests.
    public static func objectiveCValue(for value: Foundation.AttributedString.AdaptiveImageGlyph) throws -> NSAdaptiveImageGlyph { NSAdaptiveImageGlyph(value) }
    /// The Swift value of a glyph object.
    public static func value(for object: NSAdaptiveImageGlyph) throws -> Foundation.AttributedString.AdaptiveImageGlyph { Value(object) }
    /// Writes a glyph with its own coding.
    public static func encode(_ value: Foundation.AttributedString.AdaptiveImageGlyph, to encoder: any Swift.Encoder) throws { try value.encode(to: encoder) }
    /// Reads a glyph with its own coding.
    public static func decode(from decoder: any Swift.Decoder) throws -> Foundation.AttributedString.AdaptiveImageGlyph { try Value(from: decoder) }
  }
}
