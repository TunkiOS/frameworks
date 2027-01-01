// The Icon Utilities that take a Point by value, which Swift can't spell for
// C: each hands the point's two numbers to Icons.swift.
#if !defined(__APPLE__) && !defined(__LP64__)
#include <stddef.h>
#include <stdint.h>

typedef struct { int16_t v, h; } Point;
typedef struct { int16_t top, left, bottom, right; } Rect;
typedef unsigned char Boolean;

extern Boolean HIServicesPointInIconSuite(int16_t v, int16_t h, const Rect *iconRect, int16_t align, void *suite);
extern Boolean HIServicesPointInIconMethod(int16_t v, int16_t h, const Rect *iconRect, int16_t align, void *getter, void *data);
extern Boolean HIServicesPointInIconID(int16_t v, int16_t h, const Rect *iconRect, int16_t align, int16_t iconID);

Boolean PtInIconSuite(Point testPt, const Rect *iconRect, int16_t align, void *theIconSuite) {
    return HIServicesPointInIconSuite(testPt.v, testPt.h, iconRect, align, theIconSuite);
}

Boolean PtInIconMethod(Point testPt, const Rect *iconRect, int16_t align, void *theMethod, void *yourDataPtr) {
    return HIServicesPointInIconMethod(testPt.v, testPt.h, iconRect, align, theMethod, yourDataPtr);
}

Boolean PtInIconID(Point testPt, const Rect *iconRect, int16_t align, int16_t iconID) {
    return HIServicesPointInIconID(testPt.v, testPt.h, iconRect, align, iconID);
}

// Core Graphics', which takes a rectangle by value: IconRefs.swift's pixels, alpha first and multiplied by it, drawn as
// an image in a context.
typedef struct { float x, y, width, height; } CGRect;
extern void *CGColorSpaceCreateDeviceRGB(void);
extern void CGColorSpaceRelease(void *space);
extern void *CGDataProviderCreateWithData(void *info, const void *data, size_t size, void (*release)(void *, const void *, size_t));
extern void CGDataProviderRelease(void *provider);
extern void *CGImageCreate(size_t width, size_t height, size_t bitsPerComponent, size_t bitsPerPixel, size_t bytesPerRow, void *space,
                           uint32_t bitmapInfo, void *provider, const float *decode, _Bool shouldInterpolate, int32_t intent);
extern void CGImageRelease(void *image);
extern void CGContextDrawImage(void *context, CGRect rect, void *image);

Boolean HIServicesDrawIconPixels(void *context, const float *rect, const uint8_t *pixels, size_t width, size_t height) {
    enum { premultipliedFirst = 2 };
    void *space = CGColorSpaceCreateDeviceRGB();
    void *provider = CGDataProviderCreateWithData(NULL, pixels, width * height * 4, NULL);
    void *image = space && provider ? CGImageCreate(width, height, 8, 32, width * 4, space, premultipliedFirst, provider, NULL, 0, 0) : NULL;
    if (image) {
        CGContextDrawImage(context, (CGRect){ rect[0], rect[1], rect[2], rect[3] }, image);
        CGImageRelease(image);
    }
    if (provider) CGDataProviderRelease(provider);
    if (space) CGColorSpaceRelease(space);
    return image != NULL;
}
#endif
