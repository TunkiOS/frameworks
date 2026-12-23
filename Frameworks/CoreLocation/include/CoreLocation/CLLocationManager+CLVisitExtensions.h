#pragma once
#include <os/availability.h>
#import <CoreLocation/CLLocationManager.h>
#import <CoreLocation/CLAvailability.h>

/// Places where the user stays for a while.
@interface CLLocationManager(CLVisitExtensions)
/// Starts to tell of them.
- (void)startMonitoringVisits API_AVAILABLE(ios(8.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
/// Stops telling of them.
- (void)stopMonitoringVisits API_AVAILABLE(ios(8.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
@end
