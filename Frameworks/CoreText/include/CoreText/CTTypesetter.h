/// CTTypesetter: breaking text into lines.
#ifndef __CTTYPESETTER__
#define __CTTYPESETTER__
#include <CoreText/CTLine.h>
CF_IMPLICIT_BRIDGING_ENABLED
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

/// A reference to a typesetter.
typedef const struct CF_BRIDGED_TYPE(id) __CTTypesetter *CTTypesetterRef;

/// The Core Foundation type of typesetters.
CT_EXPORT CFTypeID CTTypesetterGetTypeID(void) CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Typesetter option allow unbounded layout.
CT_EXPORT const CFStringRef kCTTypesetterOptionAllowUnboundedLayout
    CT_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));

/// Typesetter option disable bidi processing.
CT_EXPORT const CFStringRef kCTTypesetterOptionDisableBidiProcessing
    CT_DEPRECATED("Deprecated", macos(10.5, 10.8), ios(3.2, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));

/// Typesetter option forced embedding level.
CT_EXPORT const CFStringRef kCTTypesetterOptionForcedEmbeddingLevel
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A typesetter for an attributed string.
CT_EXPORT CTTypesetterRef CTTypesetterCreateWithAttributedString(CFAttributedStringRef string)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A typesetter for an attributed string, with options; nothing if the text is too costly to lay out.
CT_EXPORT CTTypesetterRef _Nullable CTTypesetterCreateWithAttributedStringAndOptions(CFAttributedStringRef string, CFDictionaryRef _Nullable options)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A line of a range of the text that starts at an offset, for its tabs; a length of 0 takes the rest.
CT_EXPORT CTLineRef CTTypesetterCreateLineWithOffset(CTTypesetterRef typesetter, CFRange stringRange, double offset)
    CT_AVAILABLE(macos(10.6), ios(3.2), watchos(2.0), tvos(9.0));

/// A line of a range of the text; a length of 0 takes the rest.
CT_EXPORT CTLineRef CTTypesetterCreateLine(CTTypesetterRef typesetter, CFRange stringRange)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// How many characters from an index fit a width from an offset, broken between words.
CT_EXPORT CFIndex CTTypesetterSuggestLineBreakWithOffset(CTTypesetterRef typesetter, CFIndex startIndex, double width, double offset)
    CT_AVAILABLE(macos(10.6), ios(3.2), watchos(2.0), tvos(9.0));

/// How many characters from an index fit a width, broken between words.
CT_EXPORT CFIndex CTTypesetterSuggestLineBreak(CTTypesetterRef typesetter, CFIndex startIndex, double width)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// How many characters from an index fit a width from an offset, broken between any two.
CT_EXPORT CFIndex CTTypesetterSuggestClusterBreakWithOffset(CTTypesetterRef typesetter, CFIndex startIndex, double width, double offset)
    CT_AVAILABLE(macos(10.6), ios(3.2), watchos(2.0), tvos(9.0));

/// How many characters from an index fit a width, broken between any two.
CT_EXPORT CFIndex CTTypesetterSuggestClusterBreak(CTTypesetterRef typesetter, CFIndex startIndex, double width)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));
CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
CF_IMPLICIT_BRIDGING_DISABLED
#endif
