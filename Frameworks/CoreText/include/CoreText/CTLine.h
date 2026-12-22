/// CTLine: a line of text.
#ifndef __CTLINE__
#define __CTLINE__
#include <CoreText/CTDefines.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreGraphics/CoreGraphics.h>
CF_IMPLICIT_BRIDGING_ENABLED
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

/// A reference to a line.
typedef const struct CF_BRIDGED_TYPE(id) __CTLine *CTLineRef;

/// Values for line bounds options.
typedef CF_OPTIONS(CFOptionFlags, CTLineBoundsOptions) {
    /// Line bounds exclude typographic leading.
    kCTLineBoundsExcludeTypographicLeading = 1 << 0,
    /// Line bounds exclude typographic shifts.
    kCTLineBoundsExcludeTypographicShifts = 1 << 1,
    /// Line bounds use hanging punctuation.
    kCTLineBoundsUseHangingPunctuation = 1 << 2,
    /// Line bounds use glyph path bounds.
    kCTLineBoundsUseGlyphPathBounds = 1 << 3,
    /// Line bounds use optical bounds.
    kCTLineBoundsUseOpticalBounds = 1 << 4,
    /// Line bounds include language extents.
    kCTLineBoundsIncludeLanguageExtents = 1 << 5
};

/// Values for line truncation type.
typedef CF_ENUM(uint32_t, CTLineTruncationType) {
    /// Line truncation start.
    kCTLineTruncationStart = 0,
    /// Line truncation end.
    kCTLineTruncationEnd = 1,
    /// Line truncation middle.
    kCTLineTruncationMiddle = 2
};

/// The Core Foundation type of lines.
CT_EXPORT CFTypeID CTLineGetTypeID(void) CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A line of an attributed string, however long it is.
CT_EXPORT CTLineRef CTLineCreateWithAttributedString(CFAttributedStringRef attrString)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A line cut to a width with a token where text was left out; nothing if the token is wider.
CT_EXPORT CTLineRef _Nullable CTLineCreateTruncatedLine(CTLineRef line, double width, CTLineTruncationType truncationType, CTLineRef _Nullable truncationToken)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A line stretched toward a width by a factor from 0 to 1.
CT_EXPORT CTLineRef _Nullable CTLineCreateJustifiedLine(CTLineRef line, CGFloat justificationFactor, double justificationWidth)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// How many glyphs the line has.
CT_EXPORT CFIndex CTLineGetGlyphCount(CTLineRef line)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The line's glyph runs, left to right.
CT_EXPORT CFArrayRef CTLineGetGlyphRuns(CTLineRef line)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The characters the line draws.
CT_EXPORT CFRange CTLineGetStringRange(CTLineRef line)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// How far to move the line to align it in a width: 0 is left, 0.5 centered, 1 right.
CT_EXPORT double CTLineGetPenOffsetForFlush(CTLineRef line, CGFloat flushFactor, double flushWidth)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Draws the line at the context's text position.
CT_EXPORT void CTLineDraw(CTLineRef line, CGContextRef context)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The line's width, with its ascent, descent and leading.
CT_EXPORT double CTLineGetTypographicBounds(CTLineRef line, CGFloat *_Nullable ascent, CGFloat *_Nullable descent, CGFloat *_Nullable leading)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The line's box, measured as the options say.
CT_EXPORT CGRect CTLineGetBoundsWithOptions(CTLineRef line, CTLineBoundsOptions options)
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// The width of the spaces at the line's end.
CT_EXPORT double CTLineGetTrailingWhitespaceWidth(CTLineRef line)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The box of the line's glyph outlines in a context.
CT_EXPORT CGRect CTLineGetImageBounds(CTLineRef line, CGContextRef _Nullable context)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The character closest to a point on the line, or `kCFNotFound`.
CT_EXPORT CFIndex CTLineGetStringIndexForPosition(CTLineRef line, CGPoint position)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Where the caret before a character goes, and the second place between two directions.
CT_EXPORT CGFloat CTLineGetOffsetForStringIndex(CTLineRef line, CFIndex charIndex, CGFloat *_Nullable secondaryOffset)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

#if defined(__BLOCKS__)
/// Calls a block with each caret position in the line.
CT_EXPORT void CTLineEnumerateCaretOffsets(CTLineRef line, void (^block)(double offset, CFIndex charIndex, bool leadingEdge, bool* stop))
    CT_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0));
#endif
CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
CF_IMPLICIT_BRIDGING_DISABLED
#endif
