#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <CoreImage/CoreImageDefines.h>
#include <Foundation/Foundation.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// A few numbers that belong together.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface CIVector : NSObject <NSCopying, NSSecureCoding> {
@protected
    size_t _count;
    union {
    CGFloat vec[4];
    CGFloat * _Nonnull ptr;
} _u;
}
/// A new vector of numbers.
+ (nonnull instancetype)vectorWithValues:(nonnull const CGFloat *)values count:(size_t)count;
/// A new vector of these numbers.
+ (nonnull instancetype)vectorWithX:(CGFloat)x;
/// A new vector of these numbers.
+ (nonnull instancetype)vectorWithX:(CGFloat)x Y:(CGFloat)y;
/// A new vector of these numbers.
+ (nonnull instancetype)vectorWithX:(CGFloat)x Y:(CGFloat)y Z:(CGFloat)z;
/// A new vector of these numbers.
+ (nonnull instancetype)vectorWithX:(CGFloat)x Y:(CGFloat)y Z:(CGFloat)z W:(CGFloat)w;
/// A new vector of a point.
+ (nonnull instancetype)vectorWithCGPoint:(CGPoint)p API_AVAILABLE(macos(10.9));
/// A new vector of a rectangle: x, y, width and height.
+ (nonnull instancetype)vectorWithCGRect:(CGRect)r API_AVAILABLE(macos(10.9));
/// A new vector of a transform's six numbers.
+ (nonnull instancetype)vectorWithCGAffineTransform:(CGAffineTransform)t API_AVAILABLE(macos(10.9));
/// A new vector from text such as `[1 2 3]`.
+ (nonnull instancetype)vectorWithString:(nonnull NSString *)representation;
/// Takes numbers.
- (nonnull instancetype)initWithValues:(nonnull const CGFloat *)values count:(size_t)count __attribute__((objc_designated_initializer));
/// Takes these numbers.
- (nonnull instancetype)initWithX:(CGFloat)x;
/// Takes these numbers.
- (nonnull instancetype)initWithX:(CGFloat)x Y:(CGFloat)y;
/// Takes these numbers.
- (nonnull instancetype)initWithX:(CGFloat)x Y:(CGFloat)y Z:(CGFloat)z;
/// Takes these numbers.
- (nonnull instancetype)initWithX:(CGFloat)x Y:(CGFloat)y Z:(CGFloat)z W:(CGFloat)w;
/// Takes a point.
- (nonnull instancetype)initWithCGPoint:(CGPoint)p API_AVAILABLE(macos(10.9));
/// Takes a rectangle: x, y, width and height.
- (nonnull instancetype)initWithCGRect:(CGRect)r API_AVAILABLE(macos(10.9));
/// Takes a transform's six numbers.
- (nonnull instancetype)initWithCGAffineTransform:(CGAffineTransform)t API_AVAILABLE(macos(10.9));
/// Reads text such as `[1 2 3]`.
- (nonnull instancetype)initWithString:(nonnull NSString *)representation;
/// One of the numbers; 0 past the end.
- (CGFloat)valueAtIndex:(size_t)index;
/// How many numbers there are.
@property (readonly) size_t count;
/// The first number, or 0.
@property (readonly) CGFloat X;
/// The second number, or 0.
@property (readonly) CGFloat Y;
/// The third number, or 0.
@property (readonly) CGFloat Z;
/// The fourth number, or 0.
@property (readonly) CGFloat W;
/// The first two numbers as a point.
@property (readonly) CGPoint CGPointValue API_AVAILABLE(macos(10.9));
/// The first four numbers as a rectangle.
@property (readonly) CGRect CGRectValue API_AVAILABLE(macos(10.9));
/// The first six numbers as a transform.
@property (readonly) CGAffineTransform CGAffineTransformValue API_AVAILABLE(macos(10.9));
/// The numbers as text, which `vectorWithString:` reads.
@property (readonly) NSString * _Nonnull stringRepresentation;
@end

#endif

#ifdef __cplusplus
}
#endif
