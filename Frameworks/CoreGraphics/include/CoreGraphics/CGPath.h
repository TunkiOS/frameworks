#pragma once
#include <CoreGraphics/CGAffineTransform.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFArray.h>

/// An immutable outline, or a mutable outline under construction.
typedef const struct CF_BRIDGED_TYPE(id) CGPath *CGPathRef;
typedef struct CF_BRIDGED_TYPE(id) CGPath *CGMutablePathRef;

typedef CF_ENUM(int32_t, CGLineJoin) { kCGLineJoinMiter, kCGLineJoinRound, kCGLineJoinBevel };
typedef CF_ENUM(int32_t, CGLineCap) { kCGLineCapButt, kCGLineCapRound, kCGLineCapSquare };

extern CFTypeID CGPathGetTypeID(void) API_AVAILABLE(macos(10.2), ios(2.0));
extern CGMutablePathRef CGPathCreateMutable(void) API_AVAILABLE(macos(10.2), ios(2.0));
extern CGPathRef _Nullable CGPathCreateCopy(CGPathRef _Nullable path) API_AVAILABLE(macos(10.2), ios(2.0));
extern CGPathRef _Nullable CGPathCreateCopyByTransformingPath(CGPathRef _Nullable path, const CGAffineTransform * _Nullable transform) API_AVAILABLE(macos(10.7), ios(5.0));
extern CGMutablePathRef _Nullable CGPathCreateMutableCopy(CGPathRef _Nullable path) API_AVAILABLE(macos(10.2), ios(2.0));
extern CGMutablePathRef _Nullable CGPathCreateMutableCopyByTransformingPath(CGPathRef _Nullable path, const CGAffineTransform * _Nullable transform) API_AVAILABLE(macos(10.7), ios(5.0));
extern CGPathRef CGPathCreateWithRect(CGRect rect, const CGAffineTransform * _Nullable transform) API_AVAILABLE(macos(10.5), ios(4.0));
extern CGPathRef CGPathCreateWithEllipseInRect(CGRect rect, const CGAffineTransform * _Nullable transform) API_AVAILABLE(macos(10.7), ios(5.0));
extern CGPathRef CGPathCreateWithRoundedRect(CGRect rect, CGFloat cornerWidth, CGFloat cornerHeight, const CGAffineTransform * _Nullable transform) API_AVAILABLE(macos(10.9), ios(7.0));
extern void CGPathAddRoundedRect(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable transform, CGRect rect, CGFloat cornerWidth, CGFloat cornerHeight) API_AVAILABLE(macos(10.9), ios(7.0));
extern CGPathRef _Nullable CGPathCreateCopyByDashingPath(CGPathRef _Nullable path, const CGAffineTransform * _Nullable transform, CGFloat phase, const CGFloat * _Nullable lengths, size_t count) API_AVAILABLE(macos(10.7), ios(5.0));
extern CGPathRef _Nullable CGPathCreateCopyByStrokingPath(CGPathRef _Nullable path, const CGAffineTransform * _Nullable transform, CGFloat lineWidth, CGLineCap lineCap, CGLineJoin lineJoin, CGFloat miterLimit) API_AVAILABLE(macos(10.7), ios(5.0));
extern CGPathRef _Nullable CGPathRetain(CGPathRef _Nullable path) API_AVAILABLE(macos(10.2), ios(2.0));
extern void CGPathRelease(CGPathRef _Nullable path) API_AVAILABLE(macos(10.2), ios(2.0));
extern bool CGPathEqualToPath(CGPathRef _Nullable path1, CGPathRef _Nullable path2) API_AVAILABLE(macos(10.2), ios(2.0));
extern void CGPathMoveToPoint(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable m, CGFloat x, CGFloat y) API_AVAILABLE(macos(10.2), ios(2.0));
extern void CGPathAddLineToPoint(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable m, CGFloat x, CGFloat y) API_AVAILABLE(macos(10.2), ios(2.0));
extern void CGPathAddQuadCurveToPoint(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable m, CGFloat cpx, CGFloat cpy, CGFloat x, CGFloat y) API_AVAILABLE(macos(10.2), ios(2.0));
extern void CGPathAddCurveToPoint(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable m, CGFloat cp1x, CGFloat cp1y, CGFloat cp2x, CGFloat cp2y, CGFloat x, CGFloat y) API_AVAILABLE(macos(10.2), ios(2.0));
extern void CGPathCloseSubpath(CGMutablePathRef _Nullable path) API_AVAILABLE(macos(10.2), ios(2.0));
extern void CGPathAddRect(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable m, CGRect rect) API_AVAILABLE(macos(10.2), ios(2.0));
extern void CGPathAddRects(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable m, const CGRect * _Nullable rects, size_t count) API_AVAILABLE(macos(10.2), ios(2.0));
extern void CGPathAddLines(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable m, const CGPoint * _Nullable points, size_t count) API_AVAILABLE(macos(10.2), ios(2.0));
extern void CGPathAddEllipseInRect(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable m, CGRect rect) API_AVAILABLE(macos(10.4), ios(2.0));
extern void CGPathAddRelativeArc(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable m, CGFloat x, CGFloat y, CGFloat radius, CGFloat startAngle, CGFloat delta) API_AVAILABLE(macos(10.7), ios(5.0));
extern void CGPathAddArc(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable m, CGFloat x, CGFloat y, CGFloat radius, CGFloat startAngle, CGFloat endAngle, bool clockwise) API_AVAILABLE(macos(10.2), ios(2.0));
extern void CGPathAddArcToPoint(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable m, CGFloat x1, CGFloat y1, CGFloat x2, CGFloat y2, CGFloat radius) API_AVAILABLE(macos(10.2), ios(2.0));
extern void CGPathAddPath(CGMutablePathRef _Nullable path1, const CGAffineTransform * _Nullable m, CGPathRef _Nullable path2) API_AVAILABLE(macos(10.2), ios(2.0));
extern bool CGPathIsEmpty(CGPathRef _Nullable path) API_AVAILABLE(macos(10.2), ios(2.0));
extern bool CGPathIsRect(CGPathRef _Nullable path, CGRect * _Nullable rect) API_AVAILABLE(macos(10.2), ios(2.0));
extern CGPoint CGPathGetCurrentPoint(CGPathRef _Nullable path) API_AVAILABLE(macos(10.2), ios(2.0));
extern CGRect CGPathGetBoundingBox(CGPathRef _Nullable path) API_AVAILABLE(macos(10.2), ios(2.0));
extern CGRect CGPathGetPathBoundingBox(CGPathRef _Nullable path) API_AVAILABLE(macos(10.6), ios(4.0));
extern bool CGPathContainsPoint(CGPathRef _Nullable path, const CGAffineTransform * _Nullable m, CGPoint point, bool eoFill) API_AVAILABLE(macos(10.4), ios(2.0));

typedef CF_ENUM(int32_t, CGPathElementType) {
    kCGPathElementMoveToPoint, kCGPathElementAddLineToPoint, kCGPathElementAddQuadCurveToPoint,
    kCGPathElementAddCurveToPoint, kCGPathElementCloseSubpath
};
struct CGPathElement { CGPathElementType type; CGPoint *points; };
typedef struct CGPathElement CGPathElement;
typedef void (*CGPathApplierFunction)(void * _Nullable info, const CGPathElement *element);
extern void CGPathApply(CGPathRef _Nullable path, void * _Nullable info, CGPathApplierFunction _Nullable function) API_AVAILABLE(macos(10.2), ios(2.0));
#if __has_feature(blocks)
typedef void (^CGPathApplyBlock)(const CGPathElement *element);
extern void CGPathApplyWithBlock(CGPathRef path, CGPathApplyBlock CF_NOESCAPE block) API_AVAILABLE(macos(10.13), ios(11.0));
#endif
extern CGPathRef _Nullable CGPathCreateCopyByNormalizing(CGPathRef _Nullable path, bool evenOddFillRule) API_AVAILABLE(macos(13.0), ios(16.0));
extern CGPathRef _Nullable CGPathCreateCopyByUnioningPath(CGPathRef _Nullable path, CGPathRef _Nullable maskPath, bool evenOddFillRule) API_AVAILABLE(macos(13.0), ios(16.0));
extern CGPathRef _Nullable CGPathCreateCopyByIntersectingPath(CGPathRef _Nullable path, CGPathRef _Nullable maskPath, bool evenOddFillRule) API_AVAILABLE(macos(13.0), ios(16.0));
extern CGPathRef _Nullable CGPathCreateCopyBySubtractingPath(CGPathRef _Nullable path, CGPathRef _Nullable maskPath, bool evenOddFillRule) API_AVAILABLE(macos(13.0), ios(16.0));
extern CGPathRef _Nullable CGPathCreateCopyBySymmetricDifferenceOfPath(CGPathRef _Nullable path, CGPathRef _Nullable maskPath, bool evenOddFillRule) API_AVAILABLE(macos(13.0), ios(16.0));
extern CGPathRef _Nullable CGPathCreateCopyOfLineBySubtractingPath(CGPathRef _Nullable path, CGPathRef _Nullable maskPath, bool evenOddFillRule) API_AVAILABLE(macos(13.0), ios(16.0));
extern CGPathRef _Nullable CGPathCreateCopyOfLineByIntersectingPath(CGPathRef _Nullable path, CGPathRef _Nullable maskPath, bool evenOddFillRule) API_AVAILABLE(macos(13.0), ios(16.0));
extern CFArrayRef _Nullable CGPathCreateSeparateComponents(CGPathRef _Nullable path, bool evenOddFillRule) API_AVAILABLE(macos(13.0), ios(16.0));
extern CGPathRef _Nullable CGPathCreateCopyByFlattening(CGPathRef _Nullable path, CGFloat flatteningThreshold) API_AVAILABLE(macos(13.0), ios(16.0));
extern bool CGPathIntersectsPath(CGPathRef _Nullable path1, CGPathRef _Nullable path2, bool evenOddFillRule) API_AVAILABLE(macos(13.0), ios(16.0));
