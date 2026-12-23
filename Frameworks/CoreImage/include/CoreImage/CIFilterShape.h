#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>
#include <CoreImage/CoreImageDefines.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// The area that something covers.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface CIFilterShape : NSObject <NSCopying> {
@protected
    uint32_t _pad;
    void *_priv;
}
/// A new shape of a rectangle.
+ (nonnull instancetype)shapeWithRect:(CGRect)r;
/// Makes a shape of a rectangle.
- (nonnull instancetype)initWithRect:(CGRect)r;
/// The shape after a transform, as whole pixels inside or around it.
- (nonnull CIFilterShape *)transformBy:(CGAffineTransform)m interior:(BOOL)flag;
/// The shape, smaller on each side.
- (nonnull CIFilterShape *)insetByX:(int)dx Y:(int)dy;
/// Both shapes together.
- (nonnull CIFilterShape *)unionWith:(nonnull CIFilterShape *)s2;
/// The shape together with a rectangle.
- (nonnull CIFilterShape *)unionWithRect:(CGRect)r;
/// What both shapes cover.
- (nonnull CIFilterShape *)intersectWith:(nonnull CIFilterShape *)s2;
/// What is inside a rectangle.
- (nonnull CIFilterShape *)intersectWithRect:(CGRect)r;
/// The rectangle around it.
@property (readonly) CGRect extent;
@end

#endif

#ifdef __cplusplus
}
#endif
