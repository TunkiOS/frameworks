#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreGraphics/CGAffineTransform.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFArray.h>

/// An immutable outline, or a mutable outline under construction.
typedef const struct CF_BRIDGED_TYPE(id) CGPath *CGPathRef;
typedef struct CF_BRIDGED_TYPE(id) CGPath *CGMutablePathRef;

typedef CF_ENUM(int32_t, CGLineJoin) { kCGLineJoinMiter, kCGLineJoinRound, kCGLineJoinBevel };
typedef CF_ENUM(int32_t, CGLineCap) { kCGLineCapButt, kCGLineCapRound, kCGLineCapSquare };

CF_IMPLICIT_BRIDGING_ENABLED

CG_EXTERN CFTypeID CGPathGetTypeID(void)
    CF_SWIFT_NAME(getter:CGPath.typeID()) API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN CGMutablePathRef _Nonnull CGPathCreateMutable(void)
    CF_SWIFT_NAME(CGMutablePath.init()) API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN CGPathRef _Nullable CGPathCreateCopy(CGPathRef _Nullable path)
    CF_SWIFT_NAME(CGPath.copy(self:)) API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN CGPathRef _Nullable CGPathCreateCopyByTransformingPath(CGPathRef _Nullable path, const CGAffineTransform * _Nullable transform)
    CF_SWIFT_NAME(CGPath.copy(self:using:)) API_AVAILABLE(macos(10.7), ios(5.0));
CG_EXTERN CGMutablePathRef _Nullable CGPathCreateMutableCopy(CGPathRef _Nullable path)
    CF_SWIFT_NAME(CGPath.mutableCopy(self:)) API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN CGMutablePathRef _Nullable CGPathCreateMutableCopyByTransformingPath(CGPathRef _Nullable path, const CGAffineTransform * _Nullable transform)
    CF_SWIFT_NAME(CGPath.mutableCopy(self:using:)) API_AVAILABLE(macos(10.7), ios(5.0));
CG_EXTERN CGPathRef _Nonnull CGPathCreateWithRect(CGRect rect, const CGAffineTransform * _Nullable transform)
    CF_SWIFT_NAME(CGPath.init(rect:transform:)) API_AVAILABLE(macos(10.5), ios(4.0));
CG_EXTERN CGPathRef _Nonnull CGPathCreateWithEllipseInRect(CGRect rect, const CGAffineTransform * _Nullable transform)
    CF_SWIFT_NAME(CGPath.init(ellipseIn:transform:)) API_AVAILABLE(macos(10.7), ios(5.0));
CG_EXTERN CGPathRef _Nonnull CGPathCreateWithRoundedRect(CGRect rect, CGFloat cornerWidth, CGFloat cornerHeight, const CGAffineTransform * _Nullable transform)
    CF_SWIFT_NAME(CGPath.init(roundedRect:cornerWidth:cornerHeight:transform:)) API_AVAILABLE(macos(10.9), ios(7.0));
CG_EXTERN void CGPathAddRoundedRect(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable transform, CGRect rect, CGFloat cornerWidth, CGFloat cornerHeight)
    CF_SWIFT_NAME(CGMutablePath.__addRoundedRect(self:transform:rect:cornerWidth:cornerHeight:)) API_AVAILABLE(macos(10.9), ios(7.0));
CG_EXTERN CGPathRef _Nullable CGPathCreateCopyByDashingPath(CGPathRef _Nullable path, const CGAffineTransform * _Nullable transform, CGFloat phase, const CGFloat * _Nullable lengths, size_t count)
    CF_SWIFT_NAME(CGPath.init(__byDashing:transform:phase:lengths:count:)) API_AVAILABLE(macos(10.7), ios(5.0));
CG_EXTERN CGPathRef _Nullable CGPathCreateCopyByStrokingPath(CGPathRef _Nullable path, const CGAffineTransform * _Nullable transform, CGFloat lineWidth, CGLineCap lineCap, CGLineJoin lineJoin, CGFloat miterLimit)
    CF_SWIFT_NAME(CGPath.init(__byStroking:transform:lineWidth:lineCap:lineJoin:miterLimit:)) API_AVAILABLE(macos(10.7), ios(5.0));
CG_EXTERN CGPathRef _Nullable CGPathRetain(CGPathRef _Nullable path)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN void CGPathRelease(CGPathRef _Nullable path)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN bool CGPathEqualToPath(CGPathRef _Nullable path1, CGPathRef _Nullable path2)
    CF_SWIFT_NAME(CGPath.__equalTo(self:_:)) API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN void CGPathMoveToPoint(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable m, CGFloat x, CGFloat y)
    CF_SWIFT_NAME(CGMutablePath.__moveTo(self:transform:x:y:)) API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN void CGPathAddLineToPoint(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable m, CGFloat x, CGFloat y)
    CF_SWIFT_NAME(CGMutablePath.__addLineTo(self:transform:x:y:)) API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN void CGPathAddQuadCurveToPoint(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable m, CGFloat cpx, CGFloat cpy, CGFloat x, CGFloat y)
    CF_SWIFT_NAME(CGMutablePath.__addQuadCurve(self:transform:cpx:cpy:endingAtX:y:)) API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN void CGPathAddCurveToPoint(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable m, CGFloat cp1x, CGFloat cp1y, CGFloat cp2x, CGFloat cp2y, CGFloat x, CGFloat y)
    CF_SWIFT_NAME(CGMutablePath.__addCurve(self:transform:cp1x:cp1y:cp2x:cp2y:endingAtX:y:)) API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN void CGPathCloseSubpath(CGMutablePathRef _Nullable path)
    CF_SWIFT_NAME(CGMutablePath.closeSubpath(self:)) API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN void CGPathAddRect(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable m, CGRect rect)
    CF_SWIFT_NAME(CGMutablePath.__addRect(self:transform:rect:)) API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN void CGPathAddRects(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable m, const CGRect * _Nullable rects, size_t count)
    CF_SWIFT_NAME(CGMutablePath.__addRects(self:transform:rects:count:)) API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN void CGPathAddLines(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable m, const CGPoint * _Nullable points, size_t count)
    CF_SWIFT_NAME(CGMutablePath.__addLines(self:transform:between:count:)) API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN void CGPathAddEllipseInRect(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable m, CGRect rect)
    CF_SWIFT_NAME(CGMutablePath.__addEllipse(self:transform:rect:)) API_AVAILABLE(macos(10.4), ios(2.0));
CG_EXTERN void CGPathAddRelativeArc(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable m, CGFloat x, CGFloat y, CGFloat radius, CGFloat startAngle, CGFloat delta)
    CF_SWIFT_NAME(CGMutablePath.__addRelativeArc(self:transform:x:y:radius:startAngle:delta:)) API_AVAILABLE(macos(10.7), ios(5.0));
CG_EXTERN void CGPathAddArc(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable m, CGFloat x, CGFloat y, CGFloat radius, CGFloat startAngle, CGFloat endAngle, bool clockwise)
    CF_SWIFT_NAME(CGMutablePath.__addArc(self:transform:x:y:radius:startAngle:endAngle:clockwise:)) API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN void CGPathAddArcToPoint(CGMutablePathRef _Nullable path, const CGAffineTransform * _Nullable m, CGFloat x1, CGFloat y1, CGFloat x2, CGFloat y2, CGFloat radius)
    CF_SWIFT_NAME(CGMutablePath.__addArc(self:transform:x1:y1:x2:y2:radius:)) API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN void CGPathAddPath(CGMutablePathRef _Nullable path1, const CGAffineTransform * _Nullable m, CGPathRef _Nullable path2)
    CF_SWIFT_NAME(CGMutablePath.__addPath(self:transform:path:)) API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN bool CGPathIsEmpty(CGPathRef _Nullable path)
    CF_SWIFT_NAME(getter:CGPath.isEmpty(self:)) API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN bool CGPathIsRect(CGPathRef _Nullable path, CGRect * _Nullable rect)
    CF_SWIFT_NAME(CGPath.isRect(self:_:)) API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN CGPoint CGPathGetCurrentPoint(CGPathRef _Nullable path)
    CF_SWIFT_NAME(getter:CGPath.currentPoint(self:)) API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN CGRect CGPathGetBoundingBox(CGPathRef _Nullable path)
    CF_SWIFT_NAME(getter:CGPath.boundingBox(self:)) API_AVAILABLE(macos(10.2), ios(2.0));
CG_EXTERN CGRect CGPathGetPathBoundingBox(CGPathRef _Nullable path)
    CF_SWIFT_NAME(getter:CGPath.boundingBoxOfPath(self:)) API_AVAILABLE(macos(10.6), ios(4.0));
CG_EXTERN bool CGPathContainsPoint(CGPathRef _Nullable path, const CGAffineTransform * _Nullable m, CGPoint point, bool eoFill)
    CF_SWIFT_NAME(CGPath.__containsPoint(self:transform:point:eoFill:)) API_AVAILABLE(macos(10.4), ios(2.0));

typedef CF_ENUM(int32_t, CGPathElementType) {
    kCGPathElementMoveToPoint, kCGPathElementAddLineToPoint, kCGPathElementAddQuadCurveToPoint,
    kCGPathElementAddCurveToPoint, kCGPathElementCloseSubpath
};
struct CGPathElement { CGPathElementType type; CGPoint * _Nonnull points; };
typedef struct CGPathElement CGPathElement;
typedef void (*CGPathApplierFunction)(void * _Nullable info, const CGPathElement * _Nonnull element);
CG_EXTERN void CGPathApply(CGPathRef _Nullable path, void * _Nullable info, CGPathApplierFunction _Nonnull function)
    CF_SWIFT_NAME(CGPath.apply(self:info:function:)) API_AVAILABLE(macos(10.2), ios(2.0));
#if __has_feature(blocks)
typedef void (^CGPathApplyBlock)(const CGPathElement * _Nonnull element);
CG_EXTERN void CGPathApplyWithBlock(CGPathRef _Nonnull path, CGPathApplyBlock CF_NOESCAPE _Nonnull block)
    CF_SWIFT_NAME(CGPath.applyWithBlock(self:_:)) API_AVAILABLE(macos(10.13), ios(11.0));
#endif
CG_EXTERN CGPathRef _Nullable CGPathCreateCopyByNormalizing(CGPathRef _Nullable path, bool evenOddFillRule)
    CF_SWIFT_NAME(CGPath.__normalized(self:eoFill:)) API_AVAILABLE(macos(13.0), ios(16.0));
CG_EXTERN CGPathRef _Nullable CGPathCreateCopyByUnioningPath(CGPathRef _Nullable path, CGPathRef _Nullable maskPath, bool evenOddFillRule)
    CF_SWIFT_NAME(CGPath.__union(self:other:eoFill:)) API_AVAILABLE(macos(13.0), ios(16.0));
CG_EXTERN CGPathRef _Nullable CGPathCreateCopyByIntersectingPath(CGPathRef _Nullable path, CGPathRef _Nullable maskPath, bool evenOddFillRule)
    CF_SWIFT_NAME(CGPath.__intersection(self:other:eoFill:)) API_AVAILABLE(macos(13.0), ios(16.0));
CG_EXTERN CGPathRef _Nullable CGPathCreateCopyBySubtractingPath(CGPathRef _Nullable path, CGPathRef _Nullable maskPath, bool evenOddFillRule)
    CF_SWIFT_NAME(CGPath.__subtracting(self:other:eoFill:)) API_AVAILABLE(macos(13.0), ios(16.0));
CG_EXTERN CGPathRef _Nullable CGPathCreateCopyBySymmetricDifferenceOfPath(CGPathRef _Nullable path, CGPathRef _Nullable maskPath, bool evenOddFillRule)
    CF_SWIFT_NAME(CGPath.__symmetricDifference(self:other:eoFill:)) API_AVAILABLE(macos(13.0), ios(16.0));
CG_EXTERN CGPathRef _Nullable CGPathCreateCopyOfLineBySubtractingPath(CGPathRef _Nullable path, CGPathRef _Nullable maskPath, bool evenOddFillRule)
    CF_SWIFT_NAME(CGPath.__lineSubtracting(self:other:eoFill:)) API_AVAILABLE(macos(13.0), ios(16.0));
CG_EXTERN CGPathRef _Nullable CGPathCreateCopyOfLineByIntersectingPath(CGPathRef _Nullable path, CGPathRef _Nullable maskPath, bool evenOddFillRule)
    CF_SWIFT_NAME(CGPath.__lineIntersection(self:other:eoFill:)) API_AVAILABLE(macos(13.0), ios(16.0));
CG_EXTERN CFArrayRef _Nullable CGPathCreateSeparateComponents(CGPathRef _Nullable path, bool evenOddFillRule)
    CF_SWIFT_NAME(CGPath.__componentsSeparated(self:eoFill:)) API_AVAILABLE(macos(13.0), ios(16.0));
CG_EXTERN CGPathRef _Nullable CGPathCreateCopyByFlattening(CGPathRef _Nullable path, CGFloat flatteningThreshold)
    CF_SWIFT_NAME(CGPath.__flattened(self:threshold:)) API_AVAILABLE(macos(13.0), ios(16.0));
CG_EXTERN bool CGPathIntersectsPath(CGPathRef _Nullable path1, CGPathRef _Nullable path2, bool evenOddFillRule)
    CF_SWIFT_NAME(CGPath.__intersects(self:other:eoFill:)) API_AVAILABLE(macos(13.0), ios(16.0));

CF_IMPLICIT_BRIDGING_DISABLED
