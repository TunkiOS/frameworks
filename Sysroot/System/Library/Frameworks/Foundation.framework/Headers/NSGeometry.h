/* Points, sizes and rectangles: Core Graphics' own, under Foundation's
 * names. See "Numbers, Data, and Basic Values" in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_GEOMETRY_H
#define _SYSROOT_NS_GEOMETRY_H

#include <CoreFoundation/CFCGTypes.h>
#include <Foundation/NSCoder.h>
#include <Foundation/NSValue.h>

@class NSString;

typedef CGPoint NSPoint;
typedef CGSize NSSize;
typedef CGRect NSRect;
typedef NSPoint *NSPointPointer;
typedef NSSize *NSSizePointer;
typedef NSRect *NSRectPointer;

NS_ASSUME_NONNULL_BEGIN

/* The sides, by the axis and the end of it, and their older names. */
typedef NS_ENUM(NSUInteger, NSRectEdge) {
    NSRectEdgeMinX = CGRectMinXEdge,
    NSRectEdgeMinY = CGRectMinYEdge,
    NSRectEdgeMaxX = CGRectMaxXEdge,
    NSRectEdgeMaxY = CGRectMaxYEdge,
    NSMinXEdge NS_SWIFT_UNAVAILABLE("use NSRectEdge.minX") = NSRectEdgeMinX,
    NSMinYEdge NS_SWIFT_UNAVAILABLE("use NSRectEdge.minY") = NSRectEdgeMinY,
    NSMaxXEdge NS_SWIFT_UNAVAILABLE("use NSRectEdge.maxX") = NSRectEdgeMaxX,
    NSMaxYEdge NS_SWIFT_UNAVAILABLE("use NSRectEdge.maxY") = NSRectEdgeMaxY
};

typedef struct NSEdgeInsets {
    CGFloat top;
    CGFloat left;
    CGFloat bottom;
    CGFloat right;
} NSEdgeInsets;

FOUNDATION_EXPORT const NSPoint NSZeroPoint;
FOUNDATION_EXPORT const NSSize NSZeroSize;
FOUNDATION_EXPORT const NSRect NSZeroRect;
FOUNDATION_EXPORT const NSEdgeInsets NSEdgeInsetsZero;

NS_INLINE NSPoint NSMakePoint(CGFloat x, CGFloat y) {
    return (NSPoint){x, y};
}
NS_INLINE NSSize NSMakeSize(CGFloat width, CGFloat height) {
    return (NSSize){width, height};
}
NS_INLINE NSRect NSMakeRect(CGFloat x, CGFloat y, CGFloat width, CGFloat height) {
    return (NSRect){{x, y}, {width, height}};
}
NS_INLINE NSEdgeInsets NSEdgeInsetsMake(CGFloat top, CGFloat left, CGFloat bottom, CGFloat right) {
    return (NSEdgeInsets){top, left, bottom, right};
}

/* Coordinates of a rectangle. */
NS_INLINE CGFloat NSMinX(NSRect rect) {
    return rect.origin.x;
}
NS_INLINE CGFloat NSMinY(NSRect rect) {
    return rect.origin.y;
}
NS_INLINE CGFloat NSWidth(NSRect rect) {
    return rect.size.width;
}
NS_INLINE CGFloat NSHeight(NSRect rect) {
    return rect.size.height;
}
NS_INLINE CGFloat NSMaxX(NSRect rect) {
    return NSMinX(rect) + NSWidth(rect);
}
NS_INLINE CGFloat NSMaxY(NSRect rect) {
    return NSMinY(rect) + NSHeight(rect);
}
NS_INLINE CGFloat NSMidX(NSRect rect) {
    return NSMinX(rect) + NSWidth(rect) / 2;
}
NS_INLINE CGFloat NSMidY(NSRect rect) {
    return NSMinY(rect) + NSHeight(rect) / 2;
}

/* The same structures: nothing is converted. */
NS_INLINE CGPoint NSPointToCGPoint(NSPoint point) {
    return point;
}
NS_INLINE NSPoint NSPointFromCGPoint(CGPoint point) {
    return point;
}
NS_INLINE CGSize NSSizeToCGSize(NSSize size) {
    return size;
}
NS_INLINE NSSize NSSizeFromCGSize(CGSize size) {
    return size;
}
NS_INLINE CGRect NSRectToCGRect(NSRect rect) {
    return rect;
}
NS_INLINE NSRect NSRectFromCGRect(CGRect rect) {
    return rect;
}

FOUNDATION_EXPORT BOOL NSEqualPoints(NSPoint left, NSPoint right);
FOUNDATION_EXPORT BOOL NSEqualSizes(NSSize left, NSSize right);
FOUNDATION_EXPORT BOOL NSEqualRects(NSRect left, NSRect right);
FOUNDATION_EXPORT BOOL NSEdgeInsetsEqual(NSEdgeInsets left, NSEdgeInsets right);

/* Rectangles made of others, and what they cover. */
FOUNDATION_EXPORT BOOL NSIsEmptyRect(NSRect rect);
FOUNDATION_EXPORT NSRect NSInsetRect(NSRect rect, CGFloat x, CGFloat y);
FOUNDATION_EXPORT NSRect NSOffsetRect(NSRect rect, CGFloat x, CGFloat y);
FOUNDATION_EXPORT NSRect NSIntegralRect(NSRect rect);
FOUNDATION_EXPORT NSRect NSUnionRect(NSRect left, NSRect right);
FOUNDATION_EXPORT NSRect NSIntersectionRect(NSRect left, NSRect right);
FOUNDATION_EXPORT void NSDivideRect(NSRect rect, NSRect *slice, NSRect *rest, CGFloat amount, NSRectEdge edge);
FOUNDATION_EXPORT BOOL NSPointInRect(NSPoint point, NSRect rect);
FOUNDATION_EXPORT BOOL NSMouseInRect(NSPoint point, NSRect rect, BOOL flipped);
FOUNDATION_EXPORT BOOL NSContainsRect(NSRect outer, NSRect inner);
FOUNDATION_EXPORT BOOL NSIntersectsRect(NSRect left, NSRect right);

/* "{x, y}", "{width, height}" and "{{x, y}, {width, height}}". */
FOUNDATION_EXPORT NSString *NSStringFromPoint(NSPoint point);
FOUNDATION_EXPORT NSString *NSStringFromSize(NSSize size);
FOUNDATION_EXPORT NSString *NSStringFromRect(NSRect rect);
FOUNDATION_EXPORT NSPoint NSPointFromString(NSString *string);
FOUNDATION_EXPORT NSSize NSSizeFromString(NSString *string);
FOUNDATION_EXPORT NSRect NSRectFromString(NSString *string);

@interface NSValue (NSValueGeometryExtensions)
+ (NSValue *)valueWithPoint:(NSPoint)point;
+ (NSValue *)valueWithSize:(NSSize)size;
+ (NSValue *)valueWithRect:(NSRect)rect;
+ (NSValue *)valueWithEdgeInsets:(NSEdgeInsets)insets;
@property (readonly) NSPoint pointValue;
@property (readonly) NSSize sizeValue;
@property (readonly) NSRect rectValue;
@property (readonly) NSEdgeInsets edgeInsetsValue;
@end

@interface NSCoder (NSGeometryKeyedCoding)
- (void)encodePoint:(NSPoint)point forKey:(NSString *)key;
- (void)encodeSize:(NSSize)size forKey:(NSString *)key;
- (void)encodeRect:(NSRect)rect forKey:(NSString *)key;
- (NSPoint)decodePointForKey:(NSString *)key;
- (NSSize)decodeSizeForKey:(NSString *)key;
- (NSRect)decodeRectForKey:(NSString *)key;
@end

NS_ASSUME_NONNULL_END

#endif
