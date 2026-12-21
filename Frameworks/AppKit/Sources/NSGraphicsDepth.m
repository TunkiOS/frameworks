#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// The window depth functions. Their Swift names make them properties of the
// depth, so they are defined here over the Swift engine's entry points.

extern int32_t _AppKitBestDepth(const char *colorSpace, NSInteger bitsPerSample, BOOL *exact);
extern int32_t _AppKitDepthColorSpace(int32_t depth);
extern BOOL _AppKitDepthIsPlanar(int32_t depth);
extern NSInteger _AppKitDepthBitsPerSample(int32_t depth);
extern NSInteger _AppKitDepthBitsPerPixel(int32_t depth);
extern NSInteger _AppKitColorSpaceComponents(const char *name);
extern const int32_t *_AppKitAvailableDepths(void);

NSWindowDepth NSBestDepth(NSColorSpaceName colorSpace, NSInteger bps, NSInteger bpp, BOOL planar, BOOL * _Nullable exactMatch) {
    return (NSWindowDepth)_AppKitBestDepth(colorSpace.UTF8String, bps, exactMatch);
}

BOOL NSPlanarFromDepth(NSWindowDepth depth) { return _AppKitDepthIsPlanar((int32_t)depth); }

NSColorSpaceName _Nullable NSColorSpaceFromDepth(NSWindowDepth depth) {
    switch (_AppKitDepthColorSpace((int32_t)depth)) {
    case 0: return NSCalibratedBlackColorSpace;
    case 1: return NSCalibratedWhiteColorSpace;
    case 2: return NSCalibratedRGBColorSpace;
    default: return nil;
    }
}

NSInteger NSBitsPerSampleFromDepth(NSWindowDepth depth) { return _AppKitDepthBitsPerSample((int32_t)depth); }

NSInteger NSBitsPerPixelFromDepth(NSWindowDepth depth) { return _AppKitDepthBitsPerPixel((int32_t)depth); }

NSInteger NSNumberOfColorComponents(NSColorSpaceName colorSpaceName) { return _AppKitColorSpaceComponents(colorSpaceName.UTF8String); }

const NSWindowDepth *NSAvailableWindowDepths(void) { return (const NSWindowDepth *)_AppKitAvailableDepths(); }
#endif
