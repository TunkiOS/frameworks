#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <NearbyInteraction/NIExport.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@protocol NIDeviceCapability
@property (readonly, nonatomic) BOOL supportsPreciseDistanceMeasurement;
@property (readonly, nonatomic) BOOL supportsDirectionMeasurement;
@property (readonly, nonatomic) BOOL supportsCameraAssistance;
@property (readonly, nonatomic) BOOL supportsExtendedDistanceMeasurement API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (readonly, nonatomic) BOOL supportsDLTDOAMeasurement API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos, visionos);
@property (readonly, nonatomic) BOOL supportsBluetoothChannelSounding API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
