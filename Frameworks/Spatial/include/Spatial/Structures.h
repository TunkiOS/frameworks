#pragma once
#include <os/availability.h>
#include <Spatial/Base.h>
#include <simd/simd.h>
#include <stdbool.h>

typedef struct {
    double radians;
} SPAngle __attribute__((swift_name("Angle2D"))) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));

typedef union {
    struct {
        double x __attribute__((swift_private));
        double y __attribute__((swift_private));
        double z __attribute__((swift_private));
    };
    simd_double3 vector;
} SPRotationAxis3D __attribute__((aligned(16))) __attribute__((swift_name("RotationAxis3D"))) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));

typedef union {
    struct {
        simd_double4 vector;
    };
    simd_quatd quaternion;
} SPRotation3D __attribute__((aligned(16))) __attribute__((swift_name("Rotation3D"))) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));

typedef union {
    struct {
        double x;
        double y;
        double z;
        double _padding;
    };
    simd_double3 vector;
} SPPoint3D __attribute__((aligned(16))) __attribute__((swift_name("Point3D"))) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));

typedef union {
    struct {
        double x;
        double y;
        double z;
        double _padding;
    };
    simd_double3 vector;
} SPVector3D __attribute__((aligned(16))) __attribute__((swift_name("Vector3D"))) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));

typedef union {
    struct {
        double width;
        double height;
        double depth;
        double _padding;
    };
    simd_double3 vector;
} SPSize3D __attribute__((aligned(16))) __attribute__((swift_name("Size3D"))) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));

typedef struct {
    SPPoint3D origin;
    SPSize3D size;
} SPRect3D __attribute__((swift_name("Rect3D"))) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));

typedef struct {
    SPPoint3D origin;
    SPVector3D direction;
} SPRay3D __attribute__((swift_name("Ray3D"))) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));

typedef struct {
    SPPoint3D position;
    SPRotation3D rotation;
} SPPose3D __attribute__((swift_name("Pose3D"))) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));

typedef struct {
    SPPoint3D position;
    SPRotation3D rotation;
    double scale;
} SPScaledPose3D __attribute__((swift_name("ScaledPose3D")));

typedef struct {
    simd_double4x3 matrix;
} SPAffineTransform3D __attribute__((swift_name("AffineTransform3D"))) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));

#ifdef __cplusplus
extern "C" {
#endif

static inline SPPoint3D SPPoint3DMake(double x, double y, double z) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPPoint3D SPPoint3DMakeWithVector(simd_double3 xyz) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DMake(double x, double y, double z) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DMakeWithVector(simd_double3 xyz) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPSize3D SPSize3DMake(double width, double height, double depth) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPSize3D SPSize3DMakeWithVector(simd_double3 xyz) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));

typedef struct {
    simd_double4x4 matrix;
} SPProjectiveTransform3D __attribute__((swift_name("ProjectiveTransform3D"))) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));

typedef union {
    struct {
        double radius;
        SPAngle inclination;
        SPAngle azimuth;
        double _padding;
    };
    simd_double3 vector;
} SPSphericalCoordinates3D __attribute__((aligned(16))) __attribute__((swift_name("SphericalCoordinates3D"))) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
static inline SPSphericalCoordinates3D SPSphericalCoordinates3DMake(double radius, SPAngle inclination, SPAngle azimuth) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_name("SphericalCoordinates3D.init(radius:inclination:azimuth:)")));
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Angle2D.zero"))) static const SPAngle SPAngleZero = {0};
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("RotationAxis3D.zero"))) static const SPRotationAxis3D SPRotationAxis3DZero = {0};
API_DEPRECATED("No longer supported.", macos(13.0, 14.0), ios(16.0, 17.0), watchos(9.0, 10.0), tvos(16.0, 17.0)) __attribute__((swift_name("Rotation3D.zero"))) static const SPRotation3D SPRotation3DZero = (SPRotation3D){.vector = {0, 0, 0, 1}};
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_name("Rotation3D.identity"))) static const SPRotation3D SPRotation3DIdentity = (SPRotation3D){.vector = {0, 0, 0, 1}};
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private)) static const SPRotation3D SPRotation3DInvalid = {{.vector = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}}};
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private)) static const SPPose3D SPPose3DInvalid = {.position = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}, .rotation = (SPRotation3D){.vector = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}}};
__attribute__((swift_private)) static const SPScaledPose3D SPScaledPose3DInvalid = {.position = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}, .rotation = (SPRotation3D){.vector = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}}, .scale = __builtin_huge_valf()};
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Point3D.zero"))) static const SPPoint3D SPPoint3DZero = {0, 0, 0, 1.};
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Point3D.infinity"))) static const SPPoint3D SPPoint3DInfinity = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), 1.};
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Vector3D.zero"))) static const SPVector3D SPVector3DZero = {0};
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Vector3D.infinity"))) static const SPVector3D SPVectorInfinity = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), 0.};
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Size3D.zero"))) static const SPSize3D SPSize3DZero = {0};
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Size3D.infinity"))) static const SPSize3D SPSize3DInfinity = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), 0.};
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private)) static const SPSize3D SPSize3DInvalid = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), 0.};
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Rect3D.zero"))) static const SPRect3D SPRect3DZero = {0};
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Rect3D.infinity"))) static const SPRect3D SPRect3DInfinity = {.origin = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), 1.}, .size = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), 0.}};
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private)) static const SPRect3D SPRect3DNull = {.origin = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), 1.}, .size = {0}};
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("AffineTransform3D.identity"))) static const SPAffineTransform3D SPAffineTransform3DIdentity = {.matrix = {(simd_double3){1, 0, 0}, (simd_double3){0, 1, 0}, (simd_double3){0, 0, 1}, (simd_double3){0, 0, 0}}};
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private)) static const SPAffineTransform3D SPAffineTransform3DInvalid = {(simd_double3){__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}, (simd_double3){__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}, (simd_double3){__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}, (simd_double3){__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}};
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("ProjectiveTransform3D.identity"))) static const SPProjectiveTransform3D SPProjectiveTransform3DIdentity = {.matrix = {(simd_double4){1, 0, 0, 0}, (simd_double4){0, 1, 0, 0}, (simd_double4){0, 0, 1, 0}, (simd_double4){0, 0, 0, 1}}};
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private)) static const SPProjectiveTransform3D SPProjectiveTransform3DInvalid = {(simd_double4){__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}, (simd_double4){__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}, (simd_double4){__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}, (simd_double4){__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}};
static inline bool SPRotationAxis3DIsZero(SPRotationAxis3D axis) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:RotationAxis3D.isZero(self:)")));
static inline bool SPPoint3DIsZero(SPPoint3D point) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:Point3D.isZero(self:)")));
static inline bool SPPoint3DIsFinite(SPPoint3D point) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:Point3D.isFinite(self:)")));
static inline bool SPPoint3DIsNaN(SPPoint3D point) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:Point3D.isNaN(self:)")));
static inline bool SPVector3DIsZero(SPVector3D vector) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:Vector3D.isZero(self:)")));
static inline bool SPVector3DIsFinite(SPVector3D vector) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:Vector3D.isFinite(self:)")));
static inline bool SPVector3DIsNaN(SPVector3D vector) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:Vector3D.isNaN(self:)")));
static inline bool SPSize3DIsZero(SPSize3D size) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:Size3D.isZero(self:)")));
static inline bool SPSize3DIsFinite(SPSize3D size) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:Size3D.isFinite(self:)")));
static inline bool SPSize3DIsNaN(SPSize3D size) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:Size3D.isNaN(self:)")));
static inline bool SPSize3DIsValid(SPSize3D size) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline bool SPRotation3DIsValid(SPRotation3D rotation) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline bool SPPose3DIsValid(SPPose3D pose) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline bool SPScaledPose3DIsValid(SPScaledPose3D pose) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline bool SPRect3DIsNull(SPRect3D rect) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline bool SPRect3DIsZero(SPRect3D rect) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:Rect3D.isZero(self:)")));
static inline bool SPRect3DIsFinite(SPRect3D rect) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:Rect3D.isFinite(self:)")));
static inline bool SPRect3DIsNaN(SPRect3D rect) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:Rect3D.isNaN(self:)")));

#ifdef __cplusplus
}
#endif
