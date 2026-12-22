#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMLogItem.h>
#import <CoreMotion/CMAvailability.h>

typedef struct {
    double x;
    double y;
    double z;
} CMRotationRate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(4.0))
@interface CMGyroData : CMLogItem {
@private
    id _internal;
}
@property (readonly, nonatomic) CMRotationRate rotationRate;
@end

#ifdef __cplusplus
}
#endif
