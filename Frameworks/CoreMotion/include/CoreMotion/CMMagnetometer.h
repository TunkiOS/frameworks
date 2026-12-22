#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMLogItem.h>
#import <CoreMotion/CMAvailability.h>

typedef struct {
    double x;
    double y;
    double z;
} CMMagneticField;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(visionos)
@interface CMMagnetometerData : CMLogItem {
@private
    id _internal;
}
@property (readonly, nonatomic) CMMagneticField magneticField;
@end

#ifdef __cplusplus
}
#endif
