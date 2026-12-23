#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MKDirectionsTransportType : NSUInteger;
typedef enum MKDirectionsTransportType MKDirectionsTransportType;

/// By what someone goes.
enum API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2), watchos(1.0)) MKDirectionsTransportType : NSUInteger {
    /// By car.
    MKDirectionsTransportTypeAutomobile = 1 << 0,
    /// On foot.
    MKDirectionsTransportTypeWalking = 1 << 1,
    /// By bus or train.
    MKDirectionsTransportTypeTransit API_AVAILABLE(ios(9.0), macos(10.11)) = 1 << 2,
    /// By bicycle.
    MKDirectionsTransportTypeCycling API_AVAILABLE(ios(14.0), macos(11.0), watchos(7.0), tvos(14.0), visionos(1.0)) = 1 << 3,
    /// By anything.
    MKDirectionsTransportTypeAny = 268435455
};

#ifdef __cplusplus
}
#endif
