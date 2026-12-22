#pragma once
#include <os/availability.h>
#include <ApplicationServices/ApplicationServices.h>
#include <JavaRuntimeSupport/JRSDefines.h>
#ifdef __OBJC__

typedef uint32_t JRSFontRenderingStyle API_UNAVAILABLE(ios);
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) JRSFontRenderingStyle JRSFontGetRenderingStyleForHints(const int fmHint, const int aaHint);
#else
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) int JRSFontGetRenderingStyleForHints(const int fmHint, const int aaHint);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) JRSFontRenderingStyle JRSFontAlignStyleForFractionalMeasurement(const JRSFontRenderingStyle style);
#else
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) int JRSFontAlignStyleForFractionalMeasurement(const int style);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) JRSFontRenderingStyle JRSFontAlignStyleForIntegerMeasurement(JRSFontRenderingStyle style) API_DEPRECATED("No longer supported.", macos(10.10, 11.0));
#else
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) int JRSFontAlignStyleForIntegerMeasurement(int style) API_DEPRECATED("No longer supported.", macos(10.10, 11.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) bool JRSFontStyleUsesFractionalMetrics(const JRSFontRenderingStyle style);
#else
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) bool JRSFontStyleUsesFractionalMetrics(const int style);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) bool JRSFontStyleIsAntialiased(const JRSFontRenderingStyle style) API_DEPRECATED("No longer supported.", macos(10.10, 11.0));
#else
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) bool JRSFontStyleIsAntialiased(const int style) API_DEPRECATED("No longer supported.", macos(10.10, 11.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) JRSFontRenderingStyle JRSFontGetRenderingStyleForContext(const CGContextRef context);
#else
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) int JRSFontGetRenderingStyleForContext(const CGContextRef context);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSFontSetRenderingStyleOnContext(const CGContextRef context, const JRSFontRenderingStyle style);
#else
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSFontSetRenderingStyleOnContext(const CGContextRef context, const int style);
#endif
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) CTFontRef JRSFontCreateFallbackFontForCharacters(const CTFontRef font, const UTF16Char *unichars, const CFIndex length);
#ifdef __OBJC__
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) CGFloat JRSFontGetAdvancesForGlyphsAndStyle(const CTFontRef font, const CGAffineTransform *tx, const JRSFontRenderingStyle style, const CGGlyph glyphs[], size_t count, CGSize advances[]) API_DEPRECATED("No longer supported.", macos(10.10, 11.0));
#else
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) CGFloat JRSFontGetAdvancesForGlyphsAndStyle(const CTFontRef font, const CGAffineTransform *tx, const int style, const CGGlyph glyphs[], size_t count, CGSize advances[]) API_DEPRECATED("No longer supported.", macos(10.10, 11.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) CGRect JRSFontGetBoundingBoxesForGlyphsAndStyle(const CTFontRef font, const CGAffineTransform *tx, const JRSFontRenderingStyle style, const CGGlyph glyphs[], size_t count, CGRect bboxes[]);
#else
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) CGRect JRSFontGetBoundingBoxesForGlyphsAndStyle(const CTFontRef font, const CGAffineTransform *tx, const int style, const CGGlyph glyphs[], size_t count, CGRect bboxes[]);
#endif

#ifdef __cplusplus
}
#endif
