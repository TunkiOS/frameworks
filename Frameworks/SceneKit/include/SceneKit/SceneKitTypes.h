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

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCNActionTimingMode : NSInteger;
typedef enum SCNActionTimingMode SCNActionTimingMode;

enum API_AVAILABLE(macos(10.10), ios(8.0)) SCNActionTimingMode : NSInteger {
    SCNActionTimingModeLinear,
    SCNActionTimingModeEaseIn,
    SCNActionTimingModeEaseOut,
    SCNActionTimingModeEaseInEaseOut
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SCNColorMask : NSInteger;
typedef enum SCNColorMask SCNColorMask;

enum API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) SCNColorMask : NSInteger {
    SCNColorMaskNone = 0,
    SCNColorMaskRed = 1 << 3,
    SCNColorMaskGreen = 1 << 2,
    SCNColorMaskBlue = 1 << 1,
    SCNColorMaskAlpha = 1 << 0,
    SCNColorMaskAll = 15
};

struct SCNVector3 {
    CGFloat x;
    CGFloat y;
    CGFloat z;
};
typedef struct SCNVector3 SCNVector3;

struct SCNVector4 {
    CGFloat x;
    CGFloat y;
    CGFloat z;
    CGFloat w;
};
typedef struct SCNVector4 SCNVector4;
__attribute__((visibility("default"))) extern const SCNVector3 SCNVector3Zero API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNVector4 SCNVector4Zero API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern bool SCNVector3EqualToVector3(SCNVector3 a, SCNVector3 b);
__attribute__((visibility("default"))) extern bool SCNVector4EqualToVector4(SCNVector4 a, SCNVector4 b);
typedef SCNVector4 SCNQuaternion;
typedef CATransform3D SCNMatrix4;
__attribute__((visibility("default"))) extern const SCNMatrix4 SCNMatrix4Identity API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern bool SCNMatrix4IsIdentity(SCNMatrix4 m) API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern bool SCNMatrix4EqualToMatrix4(SCNMatrix4 a, SCNMatrix4 b) API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern SCNMatrix4 SCNMatrix4MakeRotation(CGFloat angle, CGFloat x, CGFloat y, CGFloat z) API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern SCNMatrix4 SCNMatrix4Scale(SCNMatrix4 m, CGFloat sx, CGFloat sy, CGFloat sz) API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern SCNMatrix4 SCNMatrix4Rotate(SCNMatrix4 m, CGFloat angle, CGFloat x, CGFloat y, CGFloat z) API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern SCNMatrix4 SCNMatrix4Invert(SCNMatrix4 m) API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern SCNMatrix4 SCNMatrix4Mult(SCNMatrix4 a, SCNMatrix4 b) API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern GLKMatrix4 SCNMatrix4ToGLKMatrix4(SCNMatrix4 mat) API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern SCNMatrix4 SCNMatrix4FromGLKMatrix4(GLKMatrix4 mat) API_AVAILABLE(macos(10.10));

@interface NSValue(SceneKitAdditions)
+ (nonnull NSValue *)valueWithSCNVector3:(SCNVector3)v;
+ (nonnull NSValue *)valueWithSCNVector4:(SCNVector4)v;
+ (nonnull NSValue *)valueWithSCNMatrix4:(SCNMatrix4)v API_AVAILABLE(macos(10.10));
@property (readonly, nonatomic) SCNVector3 SCNVector3Value;
@property (readonly, nonatomic) SCNVector4 SCNVector4Value;
@property (readonly, nonatomic) SCNMatrix4 SCNMatrix4Value API_AVAILABLE(macos(10.10));
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNErrorDomain;

enum {
    SCNProgramCompilationError = 1
};

#ifdef __cplusplus
}
#endif
