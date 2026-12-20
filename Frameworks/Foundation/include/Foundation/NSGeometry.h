#pragma once
#import <TargetConditionals.h>
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
#import <objc/objc.h>
#import <objc/NSObjCRuntime.h>
#import <CoreFoundation/CFCGTypes.h>

/// A Cartesian point.
typedef CGPoint NSPoint;
/// A width and height.
typedef CGSize NSSize;
/// A rectangle described by origin and size.
typedef CGRect NSRect;
/// Pointer to a point.
typedef NSPoint *NSPointPointer;
/// Array of points.
typedef NSPoint *NSPointArray;
/// Pointer to a size.
typedef NSSize *NSSizePointer;
/// Array of sizes.
typedef NSSize *NSSizeArray;
/// Pointer to a rectangle.
typedef NSRect *NSRectPointer;
/// Array of rectangles.
typedef NSRect *NSRectArray;
#define NSGEOMETRY_TYPES_SAME_AS_CGGEOMETRY_TYPES 1

/// Identifies the edge from which a rectangle is divided.
typedef CF_ENUM(NSUInteger, NSRectEdge) {
    NSRectEdgeMinX = 0, NSRectEdgeMinY = 1, NSRectEdgeMaxX = 2, NSRectEdgeMaxY = 3,
    NSMinXEdge = 0, NSMinYEdge = 1, NSMaxXEdge = 2, NSMaxYEdge = 3
};

#define NSEDGEINSETS_DEFINED 1
/// Distances along each edge of a rectangle.
typedef struct NSEdgeInsets {
    CGFloat top, left, bottom, right;
} NSEdgeInsets;

/// Specifies integral alignment of rectangle coordinates and dimensions.
typedef CF_OPTIONS(unsigned long long, NSAlignmentOptions) {
    NSAlignMinXInward = 1ULL << 0,
    NSAlignMinYInward = 1ULL << 1,
    NSAlignMaxXInward = 1ULL << 2,
    NSAlignMaxYInward = 1ULL << 3,
    NSAlignWidthInward = 1ULL << 4,
    NSAlignHeightInward = 1ULL << 5,
    NSAlignMinXOutward = 1ULL << 8,
    NSAlignMinYOutward = 1ULL << 9,
    NSAlignMaxXOutward = 1ULL << 10,
    NSAlignMaxYOutward = 1ULL << 11,
    NSAlignWidthOutward = 1ULL << 12,
    NSAlignHeightOutward = 1ULL << 13,
    NSAlignMinXNearest = 1ULL << 16,
    NSAlignMinYNearest = 1ULL << 17,
    NSAlignMaxXNearest = 1ULL << 18,
    NSAlignMaxYNearest = 1ULL << 19,
    NSAlignWidthNearest = 1ULL << 20,
    NSAlignHeightNearest = 1ULL << 21,
    NSAlignRectFlipped = 1ULL << 63,
    NSAlignAllEdgesInward = NSAlignMinXInward | NSAlignMinYInward | NSAlignMaxXInward | NSAlignMaxYInward,
    NSAlignAllEdgesOutward = NSAlignMinXOutward | NSAlignMinYOutward | NSAlignMaxXOutward | NSAlignMaxYOutward,
    NSAlignAllEdgesNearest = NSAlignMinXNearest | NSAlignMinYNearest | NSAlignMaxXNearest | NSAlignMaxYNearest,
};

/// A zero-valued NSPoint.
extern const NSPoint NSZeroPoint;
/// A zero-valued NSSize.
extern const NSSize NSZeroSize;
/// A zero-valued NSRect.
extern const NSRect NSZeroRect;
/// A zero-valued NSEdgeInsets.
extern const NSEdgeInsets NSEdgeInsetsZero;

/// Constructs a point from its coordinates.
static inline NSPoint NSMakePoint(CGFloat x, CGFloat y) { return (NSPoint){x, y}; }
/// Constructs a size from its dimensions.
static inline NSSize NSMakeSize(CGFloat w, CGFloat h) { return (NSSize){w, h}; }
/// Constructs a rectangle from its origin and dimensions.
static inline NSRect NSMakeRect(CGFloat x, CGFloat y, CGFloat w, CGFloat h) {
    return (NSRect){{x, y}, {w, h}};
}
/// Constructs the four edge distances.
static inline NSEdgeInsets NSEdgeInsetsMake(CGFloat top, CGFloat left, CGFloat bottom, CGFloat right) {
    return (NSEdgeInsets){top, left, bottom, right};
}
/// Returns the rectangle's minx value.
static inline CGFloat NSMinX(NSRect r) { return r.origin.x; }
/// Returns the rectangle's miny value.
static inline CGFloat NSMinY(NSRect r) { return r.origin.y; }
/// Returns the rectangle's maxx value.
static inline CGFloat NSMaxX(NSRect r) { return r.origin.x + r.size.width; }
/// Returns the rectangle's maxy value.
static inline CGFloat NSMaxY(NSRect r) { return r.origin.y + r.size.height; }
/// Returns the rectangle's midx value.
static inline CGFloat NSMidX(NSRect r) { return r.origin.x + r.size.width * 0.5; }
/// Returns the rectangle's midy value.
static inline CGFloat NSMidY(NSRect r) { return r.origin.y + r.size.height * 0.5; }
/// Returns the rectangle's width value.
static inline CGFloat NSWidth(NSRect r) { return r.size.width; }
/// Returns the rectangle's height value.
static inline CGFloat NSHeight(NSRect r) { return r.size.height; }
/// Converts a Core Graphics point to Foundation.
static inline NSPoint NSPointFromCGPoint(CGPoint value) { return value; }
/// Converts a Foundation point to Core Graphics.
static inline CGPoint NSPointToCGPoint(NSPoint value) { return value; }
/// Converts a Core Graphics size to Foundation.
static inline NSSize NSSizeFromCGSize(CGSize value) { return value; }
/// Converts a Foundation size to Core Graphics.
static inline CGSize NSSizeToCGSize(NSSize value) { return value; }
/// Converts a Core Graphics rect to Foundation.
static inline NSRect NSRectFromCGRect(CGRect value) { return value; }
/// Converts a Foundation rect to Core Graphics.
static inline CGRect NSRectToCGRect(NSRect value) { return value; }
/// Compares the coordinates of two points.
extern BOOL NSEqualPoints(NSPoint aPoint, NSPoint bPoint);
/// Compares the dimensions of two sizes.
extern BOOL NSEqualSizes(NSSize aSize, NSSize bSize);
/// Compares the origin and dimensions of two rectangles.
extern BOOL NSEqualRects(NSRect aRect, NSRect bRect);
/// Tests whether a rectangle has area.
extern BOOL NSIsEmptyRect(NSRect aRect);
/// Compares the four edge offsets.
extern BOOL NSEdgeInsetsEqual(NSEdgeInsets aInsets, NSEdgeInsets bInsets);
/// Moves the sides inward by the specified amounts.
extern NSRect NSInsetRect(NSRect aRect, CGFloat dX, CGFloat dY);
/// Returns the smallest containing integral rectangle.
extern NSRect NSIntegralRect(NSRect aRect);
/// Aligns the rectangle to integral boundaries.
extern NSRect NSIntegralRectWithOptions(NSRect aRect, NSAlignmentOptions opts);
/// Returns the enclosing rectangle.
extern NSRect NSUnionRect(NSRect aRect, NSRect bRect);
/// Returns the overlapping rectangle.
extern NSRect NSIntersectionRect(NSRect aRect, NSRect bRect);
/// Translates the rectangle.
extern NSRect NSOffsetRect(NSRect aRect, CGFloat dX, CGFloat dY);
/// Divides a rectangle along an edge.
extern void NSDivideRect(NSRect inRect, NSRect *slice, NSRect *rem, CGFloat amount, NSRectEdge edge);
/// Tests point membership.
extern BOOL NSPointInRect(NSPoint aPoint, NSRect aRect);
/// Tests point membership in the selected coordinate orientation.
extern BOOL NSMouseInRect(NSPoint aPoint, NSRect aRect, BOOL flipped);
/// Tests rectangle containment.
extern BOOL NSContainsRect(NSRect aRect, NSRect bRect);
/// Tests whether two rectangles overlap.
extern BOOL NSIntersectsRect(NSRect aRect, NSRect bRect);

#ifdef __OBJC__
@class NSString;
/// Formats a point as a string.
extern NSString *NSStringFromPoint(NSPoint value);
/// Reads a point from a string.
extern NSPoint NSPointFromString(NSString *aString);
/// Formats a size as a string.
extern NSString *NSStringFromSize(NSSize value);
/// Reads a size from a string.
extern NSSize NSSizeFromString(NSString *aString);
/// Formats a rect as a string.
extern NSString *NSStringFromRect(NSRect value);
/// Reads a rect from a string.
extern NSRect NSRectFromString(NSString *aString);
#endif
#endif

#if defined(__OBJC__) && (TARGET_OS_OSX || TARGET_OS_MACCATALYST)
#import <Foundation/NSValue.h>
#pragma clang assume_nonnull begin
@interface NSValue (NSValueGeometryExtensions)
+ (NSValue *)valueWithPoint:(NSPoint)point __attribute__((swift_name("value(point:)")));
+ (NSValue *)valueWithSize:(NSSize)size __attribute__((swift_name("value(size:)")));
+ (NSValue *)valueWithRect:(NSRect)rect __attribute__((swift_name("value(rect:)")));
+ (NSValue *)valueWithEdgeInsets:(NSEdgeInsets)insets API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0)) __attribute__((swift_name("value(edgeInsets:)")));
@property (readonly) NSPoint pointValue;
@property (readonly) NSSize sizeValue;
@property (readonly) NSRect rectValue;
@property (readonly) NSEdgeInsets edgeInsetsValue API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0));
@end
#pragma clang assume_nonnull end
#endif
