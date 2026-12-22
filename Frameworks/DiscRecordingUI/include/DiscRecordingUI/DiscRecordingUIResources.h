#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <AvailabilityMacros.h>
#import <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios) extern NSString *const DRBurnIcon API_AVAILABLE(macos(10.2));
API_UNAVAILABLE(ios) extern NSString *const DREraseIcon API_AVAILABLE(macos(10.2));

#ifdef __cplusplus
}
#endif
