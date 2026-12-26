/* Moving, turning and scaling points of the plane. See NSAffineTransform in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_AFFINETRANSFORM_H
#define _SYSROOT_NS_AFFINETRANSFORM_H

#include <CoreFoundation/CFCGTypes.h>
#include <Foundation/NSGeometry.h>
#include <Foundation/NSObject.h>

NS_ASSUME_NONNULL_BEGIN

/* A point (x, y) goes to (x m11 + y m21 + tX, x m12 + y m22 + tY). */
typedef struct NS_SWIFT_SENDABLE {
    CGFloat m11, m12, m21, m22;
    CGFloat tX, tY;
} NSAffineTransformStruct;

FOUNDATION_EXPORT _SYSROOT_SWIFT_BRIDGED("AffineTransform")
@interface NSAffineTransform : NSObject <NSCopying, NSSecureCoding>

/* One that changes nothing, or what another does. */
+ (NSAffineTransform *)transform;
- (instancetype)init NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithTransform:(NSAffineTransform *)transform;
@property NSAffineTransformStruct transformStruct;

/* Each of these is done before what the transform did already, */
- (void)translateXBy:(CGFloat)x yBy:(CGFloat)y;
- (void)rotateByDegrees:(CGFloat)angle;
- (void)rotateByRadians:(CGFloat)angle;
- (void)scaleBy:(CGFloat)factor;
- (void)scaleXBy:(CGFloat)x yBy:(CGFloat)y;
- (void)prependTransform:(NSAffineTransform *)transform;
/* and this one after it. */
- (void)appendTransform:(NSAffineTransform *)transform;
- (void)invert;

/* A size is not moved. */
- (NSPoint)transformPoint:(NSPoint)point;
- (NSSize)transformSize:(NSSize)size;

@end

NS_ASSUME_NONNULL_END

#endif
