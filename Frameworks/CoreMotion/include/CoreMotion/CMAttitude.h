#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMAvailability.h>

typedef struct {
    double m11;
    double m12;
    double m13;
    double m21;
    double m22;
    double m23;
    double m31;
    double m32;
    double m33;
} CMRotationMatrix;

typedef struct {
    double x;
    double y;
    double z;
    double w;
} CMQuaternion;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CMAttitudeReferenceFrame : NSUInteger;
typedef enum CMAttitudeReferenceFrame CMAttitudeReferenceFrame;

enum CMAttitudeReferenceFrame : NSUInteger {
    CMAttitudeReferenceFrameXArbitraryZVertical = 1 << 0,
    CMAttitudeReferenceFrameXArbitraryCorrectedZVertical = 1 << 1,
    CMAttitudeReferenceFrameXMagneticNorthZVertical = 1 << 2,
    CMAttitudeReferenceFrameXTrueNorthZVertical = 1 << 3
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(4.0)) API_UNAVAILABLE(tvos)
@interface CMAttitude : NSObject <NSCopying, NSSecureCoding> {
@private
    id _internal;
}
@property (readonly, nonatomic) double roll;
@property (readonly, nonatomic) double pitch;
@property (readonly, nonatomic) double yaw;
@property (readonly, nonatomic) CMRotationMatrix rotationMatrix;
@property (readonly, nonatomic) CMQuaternion quaternion;
- (void)multiplyByInverseOfAttitude:(nonnull CMAttitude *)attitude;
@end

#ifdef __cplusplus
}
#endif
