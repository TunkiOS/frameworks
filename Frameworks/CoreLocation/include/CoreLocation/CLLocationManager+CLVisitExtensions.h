#pragma once
#include <os/availability.h>
#import <CoreLocation/CLLocationManager.h>
#import <CoreLocation/CLAvailability.h>

@interface CLLocationManager(CLVisitExtensions)
- (void)startMonitoringVisits API_AVAILABLE(ios(8.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
- (void)stopMonitoringVisits API_AVAILABLE(ios(8.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
@end
