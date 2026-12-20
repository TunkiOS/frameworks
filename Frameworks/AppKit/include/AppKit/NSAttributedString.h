#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// The attribute that holds the NSFont of a run of text.
static NSAttributedStringKey const NSFontAttributeName NS_SWIFT_NAME(font) = @"NSFont";
/// The attribute that holds the NSParagraphStyle of a paragraph.
static NSAttributedStringKey const NSParagraphStyleAttributeName NS_SWIFT_NAME(paragraphStyle) = @"NSParagraphStyle";
/// The attribute that holds the NSColor of the glyphs.
static NSAttributedStringKey const NSForegroundColorAttributeName NS_SWIFT_NAME(foregroundColor) = @"NSColor";
/// The attribute that holds the NSColor painted behind the glyphs.
static NSAttributedStringKey const NSBackgroundColorAttributeName NS_SWIFT_NAME(backgroundColor) = @"NSBackgroundColor";
/// The attribute that holds an NSNumber, an NSUnderlineStyle, for the underline.
static NSAttributedStringKey const NSUnderlineStyleAttributeName NS_SWIFT_NAME(underlineStyle) = @"NSUnderline";
/// The attribute that holds an NSNumber, an NSUnderlineStyle, for the strike through the glyphs.
static NSAttributedStringKey const NSStrikethroughStyleAttributeName NS_SWIFT_NAME(strikethroughStyle) = @"NSStrikethrough";
/// The attribute that holds the NSColor of the underline; the glyph color if absent.
static NSAttributedStringKey const NSUnderlineColorAttributeName NS_SWIFT_NAME(underlineColor) = @"NSUnderlineColor";
/// The attribute that holds the NSColor of the strike through; the glyph color if absent.
static NSAttributedStringKey const NSStrikethroughColorAttributeName NS_SWIFT_NAME(strikethroughColor) = @"NSStrikethroughColor";
/// The attribute that holds an NSNumber, the extra distance after each glyph in points.
static NSAttributedStringKey const NSKernAttributeName NS_SWIFT_NAME(kern) = @"NSKern";
/// The attribute that holds an NSNumber, how far the glyphs are raised above the baseline in points.
static NSAttributedStringKey const NSBaselineOffsetAttributeName NS_SWIFT_NAME(baselineOffset) = @"NSBaselineOffset";
/// The attribute that holds the NSTextAttachment shown in place of a character.
static NSAttributedStringKey const NSAttachmentAttributeName NS_SWIFT_NAME(attachment) = @"NSAttachment";

/// The ways a line is underlined or struck through. The pattern values combine with the line style.
typedef NS_OPTIONS(NSInteger, NSUnderlineStyle) {
    /// No line.
    NSUnderlineStyleNone = 0x00,
    /// A thin line.
    NSUnderlineStyleSingle = 0x01,
    /// A thick line.
    NSUnderlineStyleThick = 0x02,
    /// Two thin lines.
    NSUnderlineStyleDouble = 0x09,
    /// A solid line, the default pattern.
    NSUnderlineStylePatternSolid = 0x0000,
    /// A dotted line.
    NSUnderlineStylePatternDot = 0x0100,
    /// A dashed line.
    NSUnderlineStylePatternDash = 0x0200,
    /// Gaps between words only.
    NSUnderlineStyleByWord = 0x8000,
};

NS_ASSUME_NONNULL_END
