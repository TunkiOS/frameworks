#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMLogItem.h>
#import <CoreMotion/CMAvailability.h>

typedef struct {
    double x;
    double y;
    double z;
} CMAcceleration;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(4.0)) API_UNAVAILABLE(tvos)
@interface CMAccelerometerData : CMLogItem {
@private
    id _internal;
}
@property (readonly, nonatomic) CMAcceleration acceleration;
@end

#ifdef __cplusplus
}
#endif
