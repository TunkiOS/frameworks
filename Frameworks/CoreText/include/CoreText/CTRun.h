/// CTRun: glyphs that share attributes.
#ifndef __CTRUN__
#define __CTRUN__
#include <CoreText/CTDefines.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreGraphics/CoreGraphics.h>
CF_IMPLICIT_BRIDGING_ENABLED
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

/// A reference to a run.
typedef const struct CF_BRIDGED_TYPE(id) __CTRun *CTRunRef;

/// Values for run status.
typedef CF_OPTIONS(uint32_t, CTRunStatus) {
    /// Run status no status.
    kCTRunStatusNoStatus = 0,
    /// Run status right to left.
    kCTRunStatusRightToLeft = (1 << 0),
    /// Run status non monotonic.
    kCTRunStatusNonMonotonic = (1 << 1),
    /// Run status has non identity matrix.
    kCTRunStatusHasNonIdentityMatrix = (1 << 2)
};

/// The Core Foundation type of glyph runs.
CT_EXPORT CFTypeID CTRunGetTypeID(void) CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// How many glyphs the run has.
CT_EXPORT CFIndex CTRunGetGlyphCount(CTRunRef run)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The attributes of the run's text.
CT_EXPORT CFDictionaryRef CTRunGetAttributes(CTRunRef run)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Facts about the run that say how it may be drawn.
CT_EXPORT CTRunStatus CTRunGetStatus(CTRunRef run)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The run's glyphs, if they are stored side by side.
CT_EXPORT const CGGlyph *_Nullable CTRunGetGlyphsPtr(CTRunRef run)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Copies glyphs of the run.
CT_EXPORT void CTRunGetGlyphs(CTRunRef run, CFRange range, CGGlyph buffer[_Nonnull])
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The run's glyph positions, if they are stored side by side.
CT_EXPORT const CGPoint *_Nullable CTRunGetPositionsPtr(CTRunRef run)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Copies glyph positions, relative to the line's start and before the run's text matrix, which a program draws them with.
CT_EXPORT void CTRunGetPositions(CTRunRef run, CFRange range, CGPoint buffer[_Nonnull])
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The run's glyph advances, if they are stored side by side.
CT_EXPORT const CGSize *_Nullable CTRunGetAdvancesPtr(CTRunRef run)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Copies glyph advances.
CT_EXPORT void CTRunGetAdvances(CTRunRef run, CFRange range, CGSize buffer[_Nonnull])
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The run's string indexes, if they are stored side by side.
CT_EXPORT const CFIndex *_Nullable CTRunGetStringIndicesPtr(CTRunRef run)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Copies the index of the character each glyph is for.
CT_EXPORT void CTRunGetStringIndices(CTRunRef run, CFRange range, CFIndex buffer[_Nonnull])
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The characters the run draws.
CT_EXPORT CFRange CTRunGetStringRange(CTRunRef run)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The width of a range of glyphs, with their ascent, descent and leading.
CT_EXPORT double CTRunGetTypographicBounds(CTRunRef run, CFRange range, CGFloat *_Nullable ascent, CGFloat *_Nullable descent, CGFloat *_Nullable leading)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The box of a range of glyphs' outlines in a context.
CT_EXPORT CGRect CTRunGetImageBounds(CTRunRef run, CGContextRef _Nullable context, CFRange range)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The text matrix the run needs.
CT_EXPORT CGAffineTransform CTRunGetTextMatrix(CTRunRef run)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Copies glyph advances and the offsets of glyphs from where those put them.
CT_EXPORT void CTRunGetBaseAdvancesAndOrigins(CTRunRef runRef, CFRange range, CGSize advancesBuffer[_Nullable], CGPoint originsBuffer[_Nullable])
    CT_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0));

/// Draws a range of the run's glyphs.
CT_EXPORT void CTRunDraw(CTRunRef run, CGContextRef context, CFRange range)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));
CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
CF_IMPLICIT_BRIDGING_DISABLED
#endif
