#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitAvailability.h>
#import <CoreGraphics/CoreGraphics.h>
#import <simd/simd.h>

#define SCN_ENABLE_METAL 1
#define SCN_ENABLE_OPENGL 1

#import <Metal/Metal.h>
#import <GLKit/GLKMathTypes.h>
#import <QuartzCore/QuartzCore.h>

#define SCN_ENABLE_METAL 1
#define SCN_ENABLE_OPENGL 1

// Declarations for OpenGL warn of its deprecation, unless a program asks for quiet.
#ifdef SCN_SILENCE_GL_DEPRECATION
#define SCN_GL_DEPRECATED_MAC(from, to) API_AVAILABLE(macos(from))
#define SCN_GL_DEPRECATED_IOS(from, to) API_AVAILABLE(ios(from))
#define SCN_GL_DEPRECATED(fromM, toM, fromI, toI) API_AVAILABLE(macos(fromM), ios(fromI))
#else
#define SCN_GL_DEPRECATED_MAC(from, to) API_DEPRECATED("Draw with Metal: OpenGL is deprecated.", macos(from, to))
#define SCN_GL_DEPRECATED_IOS(from, to) API_DEPRECATED("Draw with Metal: OpenGL is deprecated.", ios(from, to))
#define SCN_GL_DEPRECATED(fromM, toM, fromI, toI) API_DEPRECATED("Draw with Metal: OpenGL is deprecated.", macos(fromM, toM), ios(fromI, toI))
#endif

#define SCNColor NSColor

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCNActionTimingMode : NSInteger;
typedef enum SCNActionTimingMode SCNActionTimingMode;

/// How an action speeds up and slows down.
enum API_AVAILABLE(macos(10.10), ios(8.0)) SCNActionTimingMode : NSInteger {
    /// Not at all.
    SCNActionTimingModeLinear,
    /// It starts slowly.
    SCNActionTimingModeEaseIn,
    /// It ends slowly.
    SCNActionTimingModeEaseOut,
    /// It starts and ends slowly.
    SCNActionTimingModeEaseInEaseOut
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SCNColorMask : NSInteger;
typedef enum SCNColorMask SCNColorMask;

/// Parts of a color.
enum API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) SCNColorMask : NSInteger {
    /// None.
    SCNColorMaskNone = 0,
    /// Red.
    SCNColorMaskRed = 1 << 3,
    /// Green.
    SCNColorMaskGreen = 1 << 2,
    /// Blue.
    SCNColorMaskBlue = 1 << 1,
    /// Alpha.
    SCNColorMaskAlpha = 1 << 0,
    /// All of them.
    SCNColorMaskAll = 15
};

/// Three numbers: a place, a direction or a size.
struct SCNVector3 {
    /// The number x.
    CGFloat x;
    /// The number y.
    CGFloat y;
    /// The number z.
    CGFloat z;
};
typedef struct SCNVector3 SCNVector3;

/// Four numbers: a turn or a color.
struct SCNVector4 {
    /// The number x.
    CGFloat x;
    /// The number y.
    CGFloat y;
    /// The number z.
    CGFloat z;
    /// The number w.
    CGFloat w;
};
typedef struct SCNVector4 SCNVector4;
/// Three zeros.
__attribute__((visibility("default"))) extern const SCNVector3 SCNVector3Zero API_AVAILABLE(macos(10.10));
/// Four zeros.
__attribute__((visibility("default"))) extern const SCNVector4 SCNVector4Zero API_AVAILABLE(macos(10.10));
/// Whether two vectors are the same.
__attribute__((visibility("default"))) extern bool SCNVector3EqualToVector3(SCNVector3 a, SCNVector3 b);
/// Whether two vectors are the same.
__attribute__((visibility("default"))) extern bool SCNVector4EqualToVector4(SCNVector4 a, SCNVector4 b);
/// A turn, w last.
typedef SCNVector4 SCNQuaternion;
/// A matrix whose fourth row is where it moves things.
typedef CATransform3D SCNMatrix4;
/// The matrix that changes nothing.
__attribute__((visibility("default"))) extern const SCNMatrix4 SCNMatrix4Identity API_AVAILABLE(macos(10.10));
/// Whether a matrix changes nothing.
__attribute__((visibility("default"))) extern bool SCNMatrix4IsIdentity(SCNMatrix4 m) API_AVAILABLE(macos(10.10));
/// Whether two matrices are the same.
__attribute__((visibility("default"))) extern bool SCNMatrix4EqualToMatrix4(SCNMatrix4 a, SCNMatrix4 b) API_AVAILABLE(macos(10.10));
/// The matrix of a turn about an axis, in radians.
__attribute__((visibility("default"))) extern SCNMatrix4 SCNMatrix4MakeRotation(CGFloat angle, CGFloat x, CGFloat y, CGFloat z) API_AVAILABLE(macos(10.10));
/// A scale first, then the matrix.
__attribute__((visibility("default"))) extern SCNMatrix4 SCNMatrix4Scale(SCNMatrix4 m, CGFloat sx, CGFloat sy, CGFloat sz) API_AVAILABLE(macos(10.10));
/// A turn first, then the matrix.
__attribute__((visibility("default"))) extern SCNMatrix4 SCNMatrix4Rotate(SCNMatrix4 m, CGFloat angle, CGFloat x, CGFloat y, CGFloat z) API_AVAILABLE(macos(10.10));
/// The matrix that undoes one, or the same if none does.
__attribute__((visibility("default"))) extern SCNMatrix4 SCNMatrix4Invert(SCNMatrix4 m) API_AVAILABLE(macos(10.10));
/// The first matrix, then the second.
__attribute__((visibility("default"))) extern SCNMatrix4 SCNMatrix4Mult(SCNMatrix4 a, SCNMatrix4 b) API_AVAILABLE(macos(10.10));
/// The same matrix as GLKit's type.
__attribute__((visibility("default"))) extern GLKMatrix4 SCNMatrix4ToGLKMatrix4(SCNMatrix4 mat) API_AVAILABLE(macos(10.10));
/// The same matrix from GLKit's type.
__attribute__((visibility("default"))) extern SCNMatrix4 SCNMatrix4FromGLKMatrix4(GLKMatrix4 mat) API_AVAILABLE(macos(10.10));

/// Makes a vector of three numbers.
NS_INLINE SCNVector3 SCNVector3Make(CGFloat x, CGFloat y, CGFloat z) { return (SCNVector3){x, y, z}; }
/// Makes a vector of four numbers.
NS_INLINE SCNVector4 SCNVector4Make(CGFloat x, CGFloat y, CGFloat z, CGFloat w) { return (SCNVector4){x, y, z, w}; }

/// A matrix that moves by a distance along each axis.
NS_INLINE SCNMatrix4 SCNMatrix4MakeTranslation(CGFloat tx, CGFloat ty, CGFloat tz) {
    return (SCNMatrix4){.m11 = 1, .m22 = 1, .m33 = 1, .m41 = tx, .m42 = ty, .m43 = tz, .m44 = 1};
}
/// A matrix that sizes by a factor along each axis.
NS_INLINE SCNMatrix4 SCNMatrix4MakeScale(CGFloat sx, CGFloat sy, CGFloat sz) {
    return (SCNMatrix4){.m11 = sx, .m22 = sy, .m33 = sz, .m44 = 1};
}
/// A matrix with distances added to where it moves things, after all else it does.
NS_INLINE SCNMatrix4 SCNMatrix4Translate(SCNMatrix4 m, CGFloat tx, CGFloat ty, CGFloat tz) {
    m.m41 += tx;
    m.m42 += ty;
    m.m43 += tz;
    return m;
}

/// The vector as GLKit's type.
NS_INLINE GLKVector3 SCNVector3ToGLKVector3(SCNVector3 vector) { return (GLKVector3){{(float)vector.x, (float)vector.y, (float)vector.z}}; }
/// The vector from GLKit's type.
NS_INLINE SCNVector3 SCNVector3FromGLKVector3(GLKVector3 vector) { return SCNVector3Make(vector.v[0], vector.v[1], vector.v[2]); }
/// The vector as GLKit's type.
NS_INLINE GLKVector4 SCNVector4ToGLKVector4(SCNVector4 vector) { return (GLKVector4){{(float)vector.x, (float)vector.y, (float)vector.z, (float)vector.w}}; }
/// The vector from GLKit's type.
NS_INLINE SCNVector4 SCNVector4FromGLKVector4(GLKVector4 vector) { return SCNVector4Make(vector.v[0], vector.v[1], vector.v[2], vector.v[3]); }
#define GLKMatrix4FromCATransform3D(X) SCNMatrix4ToGLKMatrix4(X)
#define GLKMatrix4ToCATransform3D(X) SCNMatrix4FromGLKMatrix4(X)

/// The vector as three floats.
NS_INLINE simd_float3 SCNVector3ToFloat3(SCNVector3 v) { return simd_make_float3((float)v.x, (float)v.y, (float)v.z); }
/// The vector as four floats.
NS_INLINE simd_float4 SCNVector4ToFloat4(SCNVector4 v) { return simd_make_float4((float)v.x, (float)v.y, (float)v.z, (float)v.w); }
/// The vector of three floats.
NS_INLINE SCNVector3 SCNVector3FromFloat3(simd_float3 v) { return SCNVector3Make(v.x, v.y, v.z); }
/// The vector of four floats.
NS_INLINE SCNVector4 SCNVector4FromFloat4(simd_float4 v) { return SCNVector4Make(v.x, v.y, v.z, v.w); }
/// The matrix as columns of floats, each a row here.
NS_INLINE simd_float4x4 SCNMatrix4ToMat4(SCNMatrix4 m) {
    simd_float4x4 made;
    for (int row = 0; row < 4; row++) for (int part = 0; part < 4; part++) made.columns[row][part] = (float)(&m.m11)[row * 4 + part];
    return made;
}
/// The matrix whose rows are the columns of floats given.
NS_INLINE SCNMatrix4 SCNMatrix4FromMat4(simd_float4x4 m) {
    SCNMatrix4 made;
    for (int row = 0; row < 4; row++) for (int part = 0; part < 4; part++) (&made.m11)[row * 4 + part] = m.columns[row][part];
    return made;
}

/// Vectors and matrices in objects.
@interface NSValue(SceneKitAdditions)
/// Puts a vector in an object.
+ (nonnull NSValue *)valueWithSCNVector3:(SCNVector3)v;
/// Puts a vector in an object.
+ (nonnull NSValue *)valueWithSCNVector4:(SCNVector4)v;
/// Puts a matrix in an object.
+ (nonnull NSValue *)valueWithSCNMatrix4:(SCNMatrix4)v API_AVAILABLE(macos(10.10));
/// The vector in it.
@property (readonly, nonatomic) SCNVector3 SCNVector3Value;
/// The vector in it.
@property (readonly, nonatomic) SCNVector4 SCNVector4Value;
/// The matrix in it.
@property (readonly, nonatomic) SCNMatrix4 SCNMatrix4Value API_AVAILABLE(macos(10.10));
@end

/// The domain of SceneKit's errors.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNErrorDomain;

enum {
    /// The code of the error for shaders that have a mistake.
    SCNProgramCompilationError = 1
};

#ifdef __cplusplus
}
#endif
