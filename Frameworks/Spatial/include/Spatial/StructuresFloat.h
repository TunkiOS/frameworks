#pragma once
#include <os/availability.h>
#include <Spatial/Base.h>
#include <simd/simd.h>
#include <stdbool.h>

typedef struct {
    float radians;
} SPAngleFloat __attribute__((swift_name("Angle2DFloat"))) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0));

typedef union {
    struct {
        float x __attribute__((swift_private));
        float y __attribute__((swift_private));
        float z __attribute__((swift_private));
    };
    simd_float3 vector;
} SPRotationAxis3DFloat __attribute__((aligned(16))) __attribute__((swift_name("RotationAxis3DFloat"))) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0));

typedef union {
    struct {
        simd_float4 vector;
    };
    simd_quatf quaternion;
} SPRotation3DFloat __attribute__((aligned(16))) __attribute__((swift_name("Rotation3DFloat"))) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0));

typedef union {
    struct {
        float x;
        float y;
        float z;
        float _padding __attribute__((swift_private));
    };
    simd_float3 vector;
} SPPoint3DFloat __attribute__((aligned(16))) __attribute__((swift_name("Point3DFloat"))) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0));

typedef union {
    struct {
        float x;
        float y;
        float z;
        float _padding __attribute__((swift_private));
    };
    simd_float3 vector;
} SPVector3DFloat __attribute__((aligned(16))) __attribute__((swift_name("Vector3DFloat"))) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0));

typedef union {
    struct {
        float width;
        float height;
        float depth;
        float _padding __attribute__((swift_private));
    };
    simd_float3 vector;
} SPSize3DFloat __attribute__((aligned(16))) __attribute__((swift_name("Size3DFloat"))) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0));

typedef struct {
    SPPoint3DFloat origin;
    SPSize3DFloat size;
} SPRect3DFloat __attribute__((swift_name("Rect3DFloat"))) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0));

typedef struct {
    SPPoint3DFloat origin;
    SPVector3DFloat direction;
} SPRay3DFloat __attribute__((swift_name("Ray3DFloat"))) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0));

typedef struct {
    SPPoint3DFloat position;
    SPRotation3DFloat rotation;
} SPPose3DFloat __attribute__((swift_name("Pose3DFloat"))) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0));

typedef struct {
    SPPoint3DFloat position;
    SPRotation3DFloat rotation;
    float scale;
} SPScaledPose3DFloat __attribute__((swift_name("ScaledPose3DFloat")));

typedef struct {
    simd_float4x3 matrix;
} SPAffineTransform3DFloat __attribute__((swift_name("AffineTransform3DFloat"))) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0));

typedef struct {
    simd_float4x4 matrix;
} SPProjectiveTransform3DFloat __attribute__((swift_name("ProjectiveTransform3DFloat"))) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0));

typedef union {
    struct {
        float radius;
        SPAngleFloat inclination;
        SPAngleFloat azimuth;
        float _padding;
    };
    simd_float3 vector;
} SPSphericalCoordinates3DFloat __attribute__((aligned(16))) __attribute__((swift_name("SphericalCoordinates3DFloat"))) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0));

#ifdef __cplusplus
extern "C" {
#endif

static inline SPPoint3DFloat SPPoint3DFloatMake(float x, float y, float z) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPPoint3DFloat SPPoint3DFloatMakeWithVector(simd_float3 xyz) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPVector3DFloat SPVector3DFloatMake(float x, float y, float z) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPVector3DFloat SPVector3DFloatMakeWithVector(simd_float3 xyz) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPSize3DFloat SPSize3DFloatMake(float width, float height, float depth) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPSize3DFloat SPSize3DFloatMakeWithVector(simd_float3 xyz) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPSphericalCoordinates3DFloat SPSphericalCoordinates3DFloatMake(float radius, SPAngleFloat inclination, SPAngleFloat azimuth) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("SphericalCoordinates3DFloat.init(radius:inclination:azimuth:)")));
__attribute__((swift_name("Angle2DFloat.zero"))) static const SPAngleFloat SPAngleFloatZero = {0};
__attribute__((swift_name("RotationAxis3DFloat.zero"))) static const SPRotationAxis3DFloat SPRotationAxis3DFloatZero = {0};
__attribute__((swift_name("Rotation3DFloat.identity"))) static const SPRotation3DFloat SPRotation3DFloatIdentity = (SPRotation3DFloat){.vector = {0, 0, 0, 1}};
__attribute__((swift_private)) static const SPRotation3DFloat SPRotation3DFloatInvalid = {{.vector = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}}};
__attribute__((swift_private)) static const SPPose3DFloat SPPose3DFloatInvalid = {.position = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}, .rotation = (SPRotation3DFloat){.vector = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}}};
__attribute__((swift_private)) static const SPScaledPose3DFloat SPScaledPose3DFloatInvalid = {.position = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}, .rotation = (SPRotation3DFloat){.vector = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}}, .scale = __builtin_huge_valf()};
__attribute__((swift_name("Point3DFloat.zero"))) static const SPPoint3DFloat SPPoint3DFloatZero = {0, 0, 0, 1.};
__attribute__((swift_name("Point3DFloat.infinity"))) static const SPPoint3DFloat SPPoint3DFloatInfinity = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), 1.};
__attribute__((swift_name("Vector3DFloat.zero"))) static const SPVector3DFloat SPVector3DFloatZero = {0};
__attribute__((swift_name("Vector3DFloat.infinity"))) static const SPVector3DFloat SPVector3DFloatInfinity = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), 0};
__attribute__((swift_name("Size3DFloat.zero"))) static const SPSize3DFloat SPSize3DFloatZero = {0};
__attribute__((swift_name("Size3DFloat.infinity"))) static const SPSize3DFloat SPSize3DFloatInfinity = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), 0};
__attribute__((swift_private)) static const SPSize3DFloat SPSize3DFloatInvalid = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), 0};
__attribute__((swift_name("Rect3DFloat.zero"))) static const SPRect3DFloat SPRect3DFloatZero = {0};
__attribute__((swift_name("Rect3DFloat.infinity"))) static const SPRect3DFloat SPRect3DFloatInfinity = {.origin = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), 1.}, .size = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), 0.}};
__attribute__((swift_private)) static const SPRect3DFloat SPRect3DFloatNull = {.origin = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), 1.}, .size = {0}};
__attribute__((swift_name("AffineTransform3DFloat.identity"))) static const SPAffineTransform3DFloat SPAffineTransform3DFloatIdentity = {.matrix = {(simd_float3){1, 0, 0}, (simd_float3){0, 1, 0}, (simd_float3){0, 0, 1}, (simd_float3){0, 0, 0}}};
__attribute__((swift_private)) static const SPAffineTransform3DFloat SPAffineTransform3DFloatInvalid = {(simd_float3){__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}, (simd_float3){__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}, (simd_float3){__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}, (simd_float3){__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}};
__attribute__((swift_name("ProjectiveTransform3DFloat.identity"))) static const SPProjectiveTransform3DFloat SPProjectiveTransform3DFloatIdentity = {.matrix = {(simd_float4){1, 0, 0, 0}, (simd_float4){0, 1, 0, 0}, (simd_float4){0, 0, 1, 0}, (simd_float4){0, 0, 0, 1}}};
__attribute__((swift_private)) static const SPProjectiveTransform3DFloat SPProjectiveTransform3DFloatInvalid = {(simd_float4){__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}, (simd_float4){__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}, (simd_float4){__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}, (simd_float4){__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}};
static inline bool SPRotationAxis3DFloatIsZero(SPRotationAxis3DFloat axis) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline bool SPPoint3DFloatIsZero(SPPoint3DFloat point) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("getter:Point3DFloat.isZero(self:)")));
static inline bool SPPoint3DFloatIsFinite(SPPoint3DFloat point) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("getter:Point3DFloat.isFinite(self:)")));
static inline bool SPPoint3DFloatIsNaN(SPPoint3DFloat point) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("getter:Point3DFloat.isNaN(self:)")));
static inline bool SPVector3DFloatIsZero(SPVector3DFloat vector) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("getter:Vector3DFloat.isZero(self:)")));
static inline bool SPVector3DFloatIsFinite(SPVector3DFloat vector) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("getter:Vector3DFloat.isFinite(self:)")));
static inline bool SPVector3DFloatIsNaN(SPVector3DFloat vector) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("getter:Vector3DFloat.isNaN(self:)")));
static inline bool SPSize3DFloatIsZero(SPSize3DFloat size) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("getter:Size3DFloat.isZero(self:)")));
static inline bool SPSize3DFloatIsFinite(SPSize3DFloat size) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("getter:Size3DFloat.isFinite(self:)")));
static inline bool SPSize3DFloatIsNaN(SPSize3DFloat size) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("getter:Size3DFloat.isNaN(self:)")));
static inline bool SPSize3DFloatIsValid(SPSize3DFloat size) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline bool SPRotation3DFloatIsValid(SPRotation3DFloat rotation) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline bool SPPose3DFloatIsValid(SPPose3DFloat pose) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline bool SPScaledPose3DFloatIsValid(SPScaledPose3DFloat pose) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline bool SPRect3DFloatIsNull(SPRect3DFloat rect) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("getter:Rect3DFloat.isNull(self:)")));
static inline bool SPRect3DFloatIsZero(SPRect3DFloat rect) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("getter:Rect3DFloat.isZero(self:)")));
static inline bool SPRect3DFloatIsFinite(SPRect3DFloat rect) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("getter:Rect3DFloat.isFinite(self:)")));
static inline bool SPRect3DFloatIsNaN(SPRect3DFloat rect) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("getter:Rect3DFloat.isNaN(self:)")));

#ifdef __cplusplus
}
#endif
