#pragma once
#include <os/availability.h>
#import <SensorKit/SRSensors.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos)
@interface NSString(SRDeletionRecord)
- (nullable SRSensor)sr_sensorForDeletionRecordsFromSensor;
@end

#ifdef __cplusplus
}
#endif
