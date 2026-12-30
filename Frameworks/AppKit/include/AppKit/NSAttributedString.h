#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// The attribute that holds the NSFont of a run of text.
extern NSAttributedStringKey const NSFontAttributeName NS_SWIFT_NAME(font);
/// The attribute that holds the NSParagraphStyle of a paragraph.
extern NSAttributedStringKey const NSParagraphStyleAttributeName NS_SWIFT_NAME(paragraphStyle);
/// The attribute that holds the NSColor of the glyphs.
extern NSAttributedStringKey const NSForegroundColorAttributeName NS_SWIFT_NAME(foregroundColor);
/// The attribute that holds the NSColor painted behind the glyphs.
extern NSAttributedStringKey const NSBackgroundColorAttributeName NS_SWIFT_NAME(backgroundColor);
/// The attribute that holds an NSNumber, an NSUnderlineStyle, for the underline.
extern NSAttributedStringKey const NSUnderlineStyleAttributeName NS_SWIFT_NAME(underlineStyle);
/// The attribute that holds an NSNumber, an NSUnderlineStyle, for the strike through the glyphs.
extern NSAttributedStringKey const NSStrikethroughStyleAttributeName NS_SWIFT_NAME(strikethroughStyle);
/// The attribute that holds the NSColor of the underline; the glyph color if absent.
extern NSAttributedStringKey const NSUnderlineColorAttributeName NS_SWIFT_NAME(underlineColor);
/// The attribute that holds the NSColor of the strike through; the glyph color if absent.
extern NSAttributedStringKey const NSStrikethroughColorAttributeName NS_SWIFT_NAME(strikethroughColor);
/// The attribute that holds an NSNumber, the extra distance after each glyph in points.
extern NSAttributedStringKey const NSKernAttributeName NS_SWIFT_NAME(kern);
/// The attribute that holds an NSNumber, how far the glyphs are raised above the baseline in points.
extern NSAttributedStringKey const NSBaselineOffsetAttributeName NS_SWIFT_NAME(baselineOffset);
/// The attribute that holds the NSTextAttachment shown in place of a character.
extern NSAttributedStringKey const NSAttachmentAttributeName NS_SWIFT_NAME(attachment);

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
    /// A line of a dash and a dot in turn.
    NSUnderlineStylePatternDashDot = 0x0300,
    /// A line of a dash and two dots in turn.
    NSUnderlineStylePatternDashDotDot = 0x0400,
    /// Gaps between words only.
    NSUnderlineStyleByWord = 0x8000
};

#else
typedef NS_OPTIONS(NSInteger, NSUnderlineStyle);
#endif

NS_ASSUME_NONNULL_END
