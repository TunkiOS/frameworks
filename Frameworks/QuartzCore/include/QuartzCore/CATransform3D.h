// C includes this too: the classes of Foundation are for Objective-C alone.
#ifdef __OBJC__
#import <Foundation/Foundation.h>
#endif
#import <CoreGraphics/CoreGraphics.h>
#import <QuartzCore/CABase.h>

CF_ASSUME_NONNULL_BEGIN

/// A 4x4 matrix that moves points in three dimensions. A point is a row
/// vector multiplied on the left, so the translation lives in the fourth
/// row (m41, m42, m43) and perspective in the fourth column.
struct API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1)) CATransform3D {
    CGFloat m11, m12, m13, m14;
    CGFloat m21, m22, m23, m24;
    CGFloat m31, m32, m33, m34;
    CGFloat m41, m42, m43, m44;
};
typedef struct CA_BOXABLE CATransform3D CATransform3D;

/// The transform that leaves every point where it is.
extern const CATransform3D CATransform3DIdentity API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));

CF_EXTERN_C_BEGIN

/// Whether the transform is exactly the identity.
CG_EXTERN bool CATransform3DIsIdentity(CATransform3D t) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// Whether every element of the two transforms is equal.
CG_EXTERN bool CATransform3DEqualToTransform(CATransform3D a, CATransform3D b) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));

/// A transform that moves by the given distances.
CG_EXTERN CATransform3D CATransform3DMakeTranslation(CGFloat tx, CGFloat ty, CGFloat tz) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// A transform that scales by the given factors along each axis.
CG_EXTERN CATransform3D CATransform3DMakeScale(CGFloat sx, CGFloat sy, CGFloat sz) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// A transform that turns by an angle in radians about the axis (x, y, z);
/// the identity if the axis has no length.
CG_EXTERN CATransform3D CATransform3DMakeRotation(CGFloat angle, CGFloat x, CGFloat y, CGFloat z) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));

/// The transform followed by a translation: the translation is applied first.
CG_EXTERN CATransform3D CATransform3DTranslate(CATransform3D t, CGFloat tx, CGFloat ty, CGFloat tz) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// The transform with a scale applied before it.
CG_EXTERN CATransform3D CATransform3DScale(CATransform3D t, CGFloat sx, CGFloat sy, CGFloat sz) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// The transform with a rotation applied before it.
CG_EXTERN CATransform3D CATransform3DRotate(CATransform3D t, CGFloat angle, CGFloat x, CGFloat y, CGFloat z) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));

/// The product a x b: a point goes through a, then through b.
CG_EXTERN CATransform3D CATransform3DConcat(CATransform3D a, CATransform3D b) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// The inverse of the transform; the transform itself when it has none.
CG_EXTERN CATransform3D CATransform3DInvert(CATransform3D t) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));

/// The 3D form of a two-dimensional transform.
CG_EXTERN CATransform3D CATransform3DMakeAffineTransform(CGAffineTransform m) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// Whether the transform acts on the plane alone: no depth, no perspective.
CG_EXTERN bool CATransform3DIsAffine(CATransform3D t) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// The planar part of the transform (m11, m12, m21, m22, m41, m42).
CG_EXTERN CGAffineTransform CATransform3DGetAffineTransform(CATransform3D t) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));

CF_EXTERN_C_END

CF_ASSUME_NONNULL_END

#ifdef __OBJC__
NS_ASSUME_NONNULL_BEGIN
/// NSValue support for homogeneous 3D transforms.
API_AVAILABLE(macos(10.5), ios(2.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface NSValue (CATransform3DAdditions)
/// Wraps the 16 transform coefficients in an NSValue.
+ (NSValue *)valueWithCATransform3D:(CATransform3D)t;
/// Returns the wrapped transform.
@property (readonly) CATransform3D CATransform3DValue;
@end
NS_ASSUME_NONNULL_END
#endif
