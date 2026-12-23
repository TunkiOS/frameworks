#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMAvailability.h>

/// A rotation as a matrix.
typedef struct {
    /// Row 1, column 1.
    double m11;
    /// Row 1, column 2.
    double m12;
    /// Row 1, column 3.
    double m13;
    /// Row 2, column 1.
    double m21;
    /// Row 2, column 2.
    double m22;
    /// Row 2, column 3.
    double m23;
    /// Row 3, column 1.
    double m31;
    /// Row 3, column 2.
    double m32;
    /// Row 3, column 3.
    double m33;
} CMRotationMatrix;

/// A rotation as a quaternion.
typedef struct {
    /// The x part.
    double x;
    /// The y part.
    double y;
    /// The z part.
    double z;
    /// The real part.
    double w;
} CMQuaternion;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CMAttitudeReferenceFrame : NSUInteger;
typedef enum CMAttitudeReferenceFrame CMAttitudeReferenceFrame;

/// What the attitude of a device is measured from. Its z axis always points up.
enum CMAttitudeReferenceFrame : NSUInteger {
    /// The x axis is anywhere.
    CMAttitudeReferenceFrameXArbitraryZVertical = 1 << 0,
    /// The x axis is anywhere, and the magnetometer keeps it from drifting.
    CMAttitudeReferenceFrameXArbitraryCorrectedZVertical = 1 << 1,
    /// The x axis points to magnetic north.
    CMAttitudeReferenceFrameXMagneticNorthZVertical = 1 << 2,
    /// The x axis points to true north, for which the position must be known.
    CMAttitudeReferenceFrameXTrueNorthZVertical = 1 << 3
};

/// How a device is turned.
__attribute__((visibility("default"))) API_AVAILABLE(ios(4.0)) API_UNAVAILABLE(tvos)
@interface CMAttitude : NSObject <NSCopying, NSSecureCoding> {
@private
    id _internal;
}
/// The turn around the y axis, in radians.
@property (readonly, nonatomic) double roll;
/// The turn around the x axis, in radians.
@property (readonly, nonatomic) double pitch;
/// The turn around the z axis, in radians.
@property (readonly, nonatomic) double yaw;
/// The turn as a matrix.
@property (readonly, nonatomic) CMRotationMatrix rotationMatrix;
/// The turn as a quaternion.
@property (readonly, nonatomic) CMQuaternion quaternion;
/// Changes this to the turn from another attitude to it.
- (void)multiplyByInverseOfAttitude:(nonnull CMAttitude *)attitude;
@end

#ifdef __cplusplus
}
#endif
