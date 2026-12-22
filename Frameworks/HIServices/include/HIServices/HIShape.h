#pragma once
#include <os/availability.h>
#include <QD/Quickdraw.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __HIShape;
typedef const struct __HIShape *HIShapeRef;
typedef struct __HIShape *HIMutableShapeRef;

enum {
    kHIShapeEnumerateInit = 1,
    kHIShapeEnumerateRect = 2,
    kHIShapeEnumerateTerminate = 3
};

enum {
    kHIShapeParseFromTop = 0,
    kHIShapeParseFromBottom = (1 << 0),
    kHIShapeParseFromLeft = 0,
    kHIShapeParseFromRight = (1 << 1),
    kHIShapeParseFromTopLeft = kHIShapeParseFromTop | kHIShapeParseFromLeft,
    kHIShapeParseFromBottomRight = kHIShapeParseFromBottom | kHIShapeParseFromRight
};
typedef OSStatus (*HIShapeEnumerateProcPtr)(int, HIShapeRef, const CGRect *, void *);
extern CFTypeID HIShapeGetTypeID(void) API_AVAILABLE(macos(10.2));
extern HIShapeRef HIShapeCreateEmpty(void) API_AVAILABLE(macos(10.4));
extern HIShapeRef HIShapeCreateWithQDRgn(RgnHandle inRgn) API_AVAILABLE(macos(10.2));
extern HIShapeRef HIShapeCreateWithRect(const CGRect *inRect) API_AVAILABLE(macos(10.2));
extern HIShapeRef HIShapeCreateCopy(HIShapeRef inShape) API_AVAILABLE(macos(10.2));
extern HIShapeRef HIShapeCreateIntersection(HIShapeRef inShape1, HIShapeRef inShape2) API_AVAILABLE(macos(10.2));
extern HIShapeRef HIShapeCreateDifference(HIShapeRef inShape1, HIShapeRef inShape2) API_AVAILABLE(macos(10.2));
extern HIShapeRef HIShapeCreateUnion(HIShapeRef inShape1, HIShapeRef inShape2) API_AVAILABLE(macos(10.2));
extern HIShapeRef HIShapeCreateXor(HIShapeRef inShape1, HIShapeRef inShape2) API_AVAILABLE(macos(10.5));
extern Boolean HIShapeIsEmpty(HIShapeRef inShape) API_AVAILABLE(macos(10.2));
extern Boolean HIShapeIsRectangular(HIShapeRef inShape) API_AVAILABLE(macos(10.2));
extern Boolean HIShapeContainsPoint(HIShapeRef inShape, const CGPoint *inPoint) API_AVAILABLE(macos(10.2));
extern Boolean HIShapeIntersectsRect(HIShapeRef inShape, const CGRect *inRect) API_AVAILABLE(macos(10.4));
extern CGRect *HIShapeGetBounds(HIShapeRef inShape, CGRect *outRect) API_AVAILABLE(macos(10.2));
extern OSStatus HIShapeGetAsQDRgn(HIShapeRef inShape, RgnHandle outRgn) API_AVAILABLE(macos(10.2));
extern OSStatus HIShapeReplacePathInCGContext(HIShapeRef inShape, CGContextRef inContext) API_AVAILABLE(macos(10.2));
extern OSStatus HIShapeEnumerate(HIShapeRef inShape, OptionBits inOptions, HIShapeEnumerateProcPtr inProc, void *inRefcon) API_AVAILABLE(macos(10.5));
extern HIMutableShapeRef HIShapeCreateMutable(void) API_AVAILABLE(macos(10.2));
extern HIMutableShapeRef HIShapeCreateMutableCopy(HIShapeRef inOrig) API_AVAILABLE(macos(10.2));
extern HIMutableShapeRef HIShapeCreateMutableWithRect(const CGRect *inRect) API_AVAILABLE(macos(10.5));
extern OSStatus HIShapeSetEmpty(HIMutableShapeRef inShape) API_AVAILABLE(macos(10.2));
extern OSStatus HIShapeSetWithShape(HIMutableShapeRef inDestShape, HIShapeRef inSrcShape) API_AVAILABLE(macos(10.5));
extern OSStatus HIShapeIntersect(HIShapeRef inShape1, HIShapeRef inShape2, HIMutableShapeRef outResult) API_AVAILABLE(macos(10.2));
extern OSStatus HIShapeDifference(HIShapeRef inShape1, HIShapeRef inShape2, HIMutableShapeRef outResult) API_AVAILABLE(macos(10.2));
extern OSStatus HIShapeUnion(HIShapeRef inShape1, HIShapeRef inShape2, HIMutableShapeRef outResult) API_AVAILABLE(macos(10.2));
extern OSStatus HIShapeXor(HIShapeRef inShape1, HIShapeRef inShape2, HIMutableShapeRef outResult) API_AVAILABLE(macos(10.5));
extern OSStatus HIShapeOffset(HIMutableShapeRef inShape, CGFloat inDX, CGFloat inDY) API_AVAILABLE(macos(10.2));
extern OSStatus HIShapeInset(HIMutableShapeRef inShape, CGFloat inDX, CGFloat inDY) API_AVAILABLE(macos(10.5));
extern OSStatus HIShapeUnionWithRect(HIMutableShapeRef inShape, const CGRect *inRect) API_AVAILABLE(macos(10.5));

#ifdef __cplusplus
}
#endif
