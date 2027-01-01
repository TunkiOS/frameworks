// Placeholder bodies for the HIToolbox functions not written yet.
// Written by Scripts/hitoolbox-placeholders.py: do not edit.
#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif
#if !defined(__APPLE__) || TARGET_OS_OSX
#include <HIToolbox/HIToolbox.h>
#include <stdio.h>
#include <stdlib.h>

/// unimpErr: what a routine that is not implemented returns.
static const OSStatus unimplemented = -4;

__attribute__((noreturn)) static void HIToolboxPlaceholder(const char *name) {
    fprintf(stderr, "HIToolbox: %s is not implemented\n", name);
    abort();
}


#if !defined(__APPLE__)
// Written for Apple platforms only so far.
OSStatus HIThemeGetTextDimensions(CFTypeRef inString, CGFloat inWidth, HIThemeTextInfo *inTextInfo, CGFloat *outWidth, CGFloat *outHeight, CGFloat *outBaseline) { return unimplemented; }
#endif

#if !defined(__APPLE__) && defined(__LP64__)
// Written for macOS and 32-bit Linux only so far.
OSStatus HIThemeGetButtonShape(const HIRect *inBounds, const HIThemeButtonDrawInfo *inDrawInfo, HIShapeRef *outShape) { return unimplemented; }
OSStatus HIThemeGetMenuBackgroundShape(const HIRect *inMenuRect, const HIThemeMenuDrawInfo *inMenuDrawInfo, HIShapeRef *outShape) { return unimplemented; }
OSStatus HIThemeGetTabDrawShape(const HIRect *inRect, const HIThemeTabDrawInfo *inDrawInfo, HIShapeRef *outShape) { return unimplemented; }
OSStatus HIThemeGetTabPaneContentShape(const HIRect *inRect, ThemeTabDirection inDirection, HIThemeTabSize inTabSize, HIShapeRef *outShape) { return unimplemented; }
OSStatus HIThemeGetTabPaneDrawShape(const HIRect *inRect, ThemeTabDirection inDirection, HIThemeTabSize inTabSize, HIShapeRef *outShape) { return unimplemented; }
OSStatus HIThemeGetTabShape(const HIRect *inRect, const HIThemeTabDrawInfo *inDrawInfo, HIShapeRef *outShape) { return unimplemented; }
OSStatus HIThemeGetTrackThumbShape(const HIThemeTrackDrawInfo *inDrawInfo, HIShapeRef *outThumbShape) { return unimplemented; }
OSStatus HIThemeGetWindowShape(const HIRect *inContRect, const HIThemeWindowDrawInfo *inDrawInfo, WindowRegionCode inWinRegion, HIShapeRef *outShape) { return unimplemented; }
#endif
#endif
